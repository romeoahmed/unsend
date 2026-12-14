# /// script
# requires-python = ">=3.12"
# dependencies = ["torch==2.15.0"]
# ///
"""Train the small CPU decoder and record the values used in the film."""

import argparse
import json
from pathlib import Path

import torch
from torch import nn
from torch.nn.functional import cross_entropy

# Constructed alternatives give the same six-word prompt three continuations.
TAKES = {
    "forget the words that I need you to hear": 6,
    "forget the words that I need time to say": 3,
    "forget the words that I need help to find": 1,
    "keep the words that I want you to hear": 4,
    "find the words that you need me to hear": 4,
    "freeze up when I see you": 3,
    "poured all my heart to you": 3,
    "these shapes and colors overwhelm my vision": 3,
    "losing power": 3,
    "oh I am losing power": 2,
    "you to you": 2,
    "I need you": 3,
}
WIDTH = 16
PROMPT = next(iter(TAKES)).split()
VOCAB = [*sorted({token for line in TAKES for token in line.split()}), "<end>"]
TOKEN_ID = {token: i for i, token in enumerate(VOCAB)}


class Decoder(nn.Module):
    def __init__(self):
        super().__init__()
        self.word = nn.Embedding(len(VOCAB), WIDTH)
        self.position = nn.Embedding(len(PROMPT), WIDTH)
        self.mix = nn.MultiheadAttention(WIDTH, 2, batch_first=True)
        self.norm = nn.LayerNorm(WIDTH)
        self.ff = nn.Sequential(nn.Linear(WIDTH, 32), nn.GELU(), nn.Linear(32, WIDTH))
        self.out = nn.Sequential(nn.LayerNorm(WIDTH), nn.Linear(WIDTH, len(VOCAB)))

    def forward(self, tokens):
        length = tokens.shape[1]
        x = self.word(tokens) + self.position(torch.arange(length))
        # In MultiheadAttention a true entry blocks the corresponding key.
        future = torch.ones((length, length), dtype=torch.bool).triu(1)
        value, weights = self.mix(x, x, x, attn_mask=future, average_attn_weights=False)
        x = x + value
        return self.out(x + self.ff(self.norm(x))), weights


def train():
    torch.set_num_threads(1)
    torch.use_deterministic_algorithms(True)
    torch.manual_seed(1854)
    sentences = [
        torch.tensor([TOKEN_ID[token] for token in (*line.split(), "<end>")])
        for line, count in TAKES.items()
        for _ in range(count)
    ]
    batch = nn.utils.rnn.pad_sequence(sentences, batch_first=True, padding_value=-1)
    x, y = batch[:, :-1].clamp_min(0), batch[:, 1:]
    model = Decoder()
    optim = torch.optim.AdamW(model.parameters(), lr=0.009)
    for _ in range(260):
        optim.zero_grad(set_to_none=True)
        logits, _ = model(x)
        loss = cross_entropy(logits.transpose(1, 2), y, ignore_index=-1)
        loss.backward()
        optim.step()

    with torch.inference_mode():
        model.eval()
        row = x[:1]
        logits, attention = model(row)
        before = model(row[:, :6])[0][0, -1]
        torch.testing.assert_close(before, logits[0, 5], atol=1e-5, rtol=1e-5)
        if attention.triu(1).count_nonzero().item():
            raise ValueError("An attention head read a future token")
        p, ids = before.softmax(-1).topk(3)
        options = [VOCAB[i] for i in ids]
        if options != ["you", "time", "help"]:
            raise ValueError(f"Unexpected continuations: {options}")
        torch.testing.assert_close(p, torch.tensor([0.6, 0.3, 0.1]), atol=0.01, rtol=0)
        if [VOCAB[i] for i in logits[0, 5:8].argmax(-1)] != PROMPT[6:]:
            raise ValueError("The greedy continuation no longer matches the lyric")
        return {
            "words": PROMPT,
            "embeddings": model.word(row)[0].tolist(),
            "positions": model.position.weight.tolist(),
            "attention": attention[0].tolist(),
            "options": options,
            "probability": p.tolist(),
        }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--check",
        action="store_true",
        help="Compare with the existing take without writing",
    )
    args = parser.parse_args()
    output = Path(__file__).resolve().parents[1] / "assets" / "decoder.json"
    record = (json.dumps(train(), allow_nan=False, indent=2) + "\n").encode("utf-8")
    if args.check:
        if output.read_bytes() != record:
            raise SystemExit(
                "The training run differs from assets/decoder.json. The file is untouched."
            )
        print("The training run matches assets/decoder.json byte for byte.")
    else:
        output.write_bytes(record)
