# The mathematics on the ticket

[Unsent](../README.md) &ensp;·&ensp; [Logic](#a-hole-in-the-paper) &ensp;·&ensp; [Gradients](#the-return-current) &ensp;·&ensp; [Language](#a-word-takes-its-place) &ensp;·&ensp; [Training](#repeat-the-experiment) &ensp;·&ensp; [The last stations](#the-last-stations)

At **02:12**, three boats carry three possible endings to a sentence. Why is one sail nearly twice the area of another? To answer that, follow a single mark from the ticket press to the shore.

The film has [fourteen typeset equations](../assets/equations.tex). Some describe a calculation performed by Swift. The letterpress, bridge, wings and boats draw measurements saved from one small decoder. Later scenes stage ideas about prompting, preferences and search. The years on the railway signs point to selected publications along the way.

## A hole in the paper

### 00:10 · The fourth strike

The ticket number, 1854, is the publication year of George Boole’s [_An Investigation of the Laws of Thought_](https://www.gutenberg.org/ebooks/15114). The film uses a modern binary convention. The first two pins read $x,y\in\{0,1\}$. The third punches when both inputs are high.

| Left | Right | $x\wedge y=xy$ |
| ---: | ----: | -------------: |
|    0 |     0 |              0 |
|    0 |     1 |              0 |
|    1 |     0 |              0 |
|    1 |     1 |              1 |

[The press](../src/Railway/Stationery.swift) reads the two bits of each row number. Starting at 11.055 s, it advances once per second. On the fourth strike [the output hole fills the frame](../src/Scenes/Verse/TicketPress.swift) and the train comes through.

### 00:50 · Two lamps out of three

The relay is a simplified threshold unit in the tradition of [McCulloch and Pitts (1943)](https://www.cs.cmu.edu/~cdm/resources/McCullochPitts1943.pdf). All three inputs are excitatory and have equal weight.

$$
y=\mathbf{1}\bigl[x_1+x_2+x_3\geq 2\bigr]
$$

Any two lamps suffice. The next switch keeps the hard decision and lets the weights move.

### 00:54 · Six corrections

[The switchyard](../src/Scenes/Interlude/Switchyard.swift) borrows its learning rule from the [perceptron](https://pubmed.ncbi.nlm.nih.gov/13602029/). Twelve lamps belong to two classes. A point $x$ receives score $s=w^\top x+b$ and label $\hat y=\mathbf{1}[s\geq0]$. The boundary between them is $s=0$.

On each accent, [the model](../src/Models/Perceptron.swift) picks the misclassified lamp with the largest absolute score. The choice of lamp and the six accents are part of this edit. The correction is

$$
\delta=0.55(y-\hat y),\qquad
w\gets w+\delta x,\qquad b\gets b+\delta.
$$

Start at $w=(-0.45,-0.72)$ and $b=0.15$. The first error is the point $(-0.54,-0.24)$, which belongs to class zero. Its score is $0.5658$, so $\delta=-0.55$. The update gives $w=(-0.153,-0.588)$ and $b=-0.4$. After six corrections the line $0.705x_1-0.7145x_2+0.15=0$ separates all twelve lamps.

### 00:56 · Why the paper folds

For XOR, the two positive corners of the unit square lie on one diagonal. The two negative corners lie on the other. An affine score at the centre equals the average score of either pair of opposite corners. It cannot be both nonnegative and strictly negative, so a single line cannot separate the classes.

[The fold](../src/Scenes/Interlude/XORFold.swift) introduces a third coordinate $h=|x_1-x_2|$. The equal corners stay at zero. The unequal corners rise to one. A horizontal plane at $h=1/2$ now separates them. The drawing centres both axes by subtracting $1/2$, leaving their difference unchanged.

The same feature can be built with two rectified units, $h=\max(0,x_1-x_2)+\max(0,x_2-x_1)$. See the [XOR example in _Deep Learning_](https://www.deeplearningbook.org/contents/mlp.html).

## The return current

### 01:04 · One network, two directions

[The forward lights and the returning pulse](../src/Scenes/Interlude/Backpropagation.swift) use the same [network](../src/Models/Gradients.swift). Its layer widths are $4,6,5,3,1$, giving 72 weighted edges. Input $a_0=(0.57,-0.31,0.43,0.91)$ travels through four bias-free tanh layers.

$$
z_\ell=W_\ell a_{\ell-1},\qquad a_\ell=\tanh z_\ell,\qquad
L=\tfrac12(a_4-0.86)^2
$$

The current reverses for [backpropagation](https://www.nature.com/articles/323533a0). Write $\delta_\ell=\partial L/\partial z_\ell$. The final node starts with $\delta_4=(a_4-0.86)(1-a_4^2)$. For the hidden layers, each node collects contributions from all outgoing edges and multiplies by the derivative of tanh. The symbol $\odot$ means componentwise multiplication.

$$
\delta_\ell=(W_{\ell+1}^{\top}\delta_{\ell+1})\odot(1-a_\ell^2),
\qquad
\frac{\partial L}{\partial W_\ell}=\delta_\ell a_{\ell-1}^{\top}
$$

The inputs have no activation function, so their derivative is simply $W_1^\top\delta_1$. [The numerical check](../tests/Mathematics.swift) perturbs each input and each weight by $\pm10^{-5}$ and compares the central difference with the analytic derivative.

### 01:08 · Why the letter overshoots

[The valley](../src/Scenes/Interlude/Valley.swift) is a separate two-dimensional example. Its contours are ellipses with a 3:1 axis ratio. The loss $L(x,y)=(x^2+9y^2)/2$ has gradient $(x,9y)$. A step of size 0.18 gives

$$
(x_{k+1},y_{k+1})=(0.82x_k,-0.62y_k).
$$

From $(1.85,0.96)$ the first step lands at $(1.517,-0.5952)$. The steep coordinate changes sign each time. Both magnitudes shrink, so the letter crosses the valley floor repeatedly on its way down. The animated curve connects these exact iterates.

## A word takes its place

### 01:24 · The letterpress and the orrery

The [letterpress](../src/Scenes/Interlude/Letterpress.swift) sets nine words from one recorded sentence. Each word selects a row $e_i=E[t_i]$ of a learned table, following the idea of distributed word representations in [Bengio et al. (2003)](https://jmlr.csail.mit.edu/papers/v3/bengio03a.html). At 01:28 the [orrery](../src/Scenes/Interlude/Orrery.swift) adds a learned vector $p_i$ for the position, giving $x_i=e_i+p_i$.

Both vectors have sixteen components. [DecoderTake](../src/Models/DecoderTake.swift) projects them onto three fixed axes. For component $j=0,\dots,15$, let $\theta_j=2\pi j/16$. The projection of a vector $v$ is

$$
P(v)=\frac{1}{\sqrt8}\sum_{j=0}^{15}v_j
\begin{pmatrix}\cos(3\theta_j)\\ \sin(3\theta_j)\\ \cos(4\theta_j)\end{pmatrix}.
$$

These three sampled waves have mutually zero dot products and squared length eight. Using the same linear projection for both vectors makes $P(e_i+p_i)=P(e_i)+P(p_i)$ visible as motion. The trigonometry belongs to the camera. The decoder learns its own position table and uses all sixteen coordinates.

### 01:36 · Two readings of “need”

[The compartment](../src/Scenes/Interlude/Compartment.swift) gives each word a window. The [viaduct](../src/Scenes/Interlude/Viaduct.swift) and [moth](../src/Scenes/Interlude/AttentionWings.swift) turn the two attention matrices from one forward pass into cables and wings. Each head projects a word’s representation into an eight-component query, key and value. The film uses causal [scaled dot-product attention](https://arxiv.org/abs/1706.03762).

$$
s_{ij}=\frac{q_i^\top k_j}{\sqrt8},\qquad
\alpha_{ij}=\frac{\exp(s_{ij})}{\sum_{m\leq i}\exp(s_{im})}\quad(j\leq i),
\qquad z_i=\sum_{j\leq i}\alpha_{ij}v_j
$$

A future key has weight zero. Each visible row sums to one. Read the sixth row horizontally, with **need** as the query. The table shows the [recorded weights](../assets/decoder.json) rounded to four places.

| Head    | forget |    the |  words |       that |          I |   need | you · to · hear |
| ------- | -----: | -----: | -----: | ---------: | ---------: | -----: | --------------: |
| Ivory   | 0.3075 | 0.0199 | 0.0947 | **0.4349** |     0.0098 | 0.1332 |        all zero |
| Scarlet | 0.0025 | 0.0001 | 0.0002 |     0.0337 | **0.9532** | 0.0102 |        all zero |

At 01:40 the cable width is $2+30\sqrt{\alpha_{ij}}$ in drawing units. At 01:44 the same two lower triangles open into wings. These numbers describe how this layer mixes value vectors. Predicting a word also involves the value projections, residual paths and output layer.

### 01:50 · The missing destination

The 2018 entry on the [departure board](../src/Scenes/Interlude/DeparturesBoard.swift) recalls [generative pre-training](https://cdn.openai.com/research-covers/language-unsupervised/language_understanding_paper.pdf). A causal language model assigns a probability to a continuation one token at a time. Given the first word, the probability of the rest is

$$
p(t_2,\dots,t_n\mid t_1)=\prod_{i=1}^{n-1}p(t_{i+1}\mid t_1,\dots,t_i).
$$

The film’s decoder uses words as tokens and adds an end marker. At 02:00 the conditional probability appears among [the hanging letters](../src/Scenes/Echo/Laundry.swift). The boats answer the six-word prompt **forget the words that I need**.

### 02:12 · The area of a sail

The output layer scores all 35 tokens. For logits $u_j$, the softmax probability is $p_j=\exp(u_j)/\sum_k\exp(u_k)$. The [boats](../src/Scenes/Echo/Predictions.swift) show the three largest values.

| Continuation | Probability | Printed on the sail | Relative side length |
| ------------ | ----------: | ------------------: | -------------------: |
| YOU          |    0.595593 |               59.6% |                1.000 |
| TIME         |    0.302151 |               30.2% |                0.712 |
| HELP         |    0.099409 |                9.9% |                0.409 |

A triangular sail has area $wh/2$. Scaling both dimensions by $\sqrt{p_j/p_{\max}}$ makes its area proportional to $p_j$ before perspective and movement. YOU has about 1.97 times the area of TIME. The other 32 tokens share about 0.285% of the probability, which is why the three labels fall short of 100%.

## Repeat the experiment

[train.py](../tools/train.py) is a small controlled experiment. Its twelve lines include constructed alternatives for the same prompt. The three endings appear six, three and one times respectively. With repetitions, the batch contains 37 sequences and 250 next-token targets. A decoder that learns these frequencies should put nearly 60%, 30% and 10% on the three boats. The scene shows how a diagram can come from a trained model. The exercise says little about generalisation to unfamiliar sentences.

| Learned component                                      | Parameters |
| ------------------------------------------------------ | ---------: |
| Word and position tables, $(35+9)\times16$             |        704 |
| Query, key, value and output projections, $4(16^2+16)$ |      1,088 |
| Two layer normalisations, scale and bias               |         64 |
| Feed-forward layers, $16\to32\to16$, with biases       |      1,072 |
| Vocabulary projection, $16\to35$, with bias            |        595 |
| **Total**                                              |  **3,523** |

The first residual adds multi-head attention to the input. The second adds a two-layer GELU network applied to a normalised copy of that state. A final layer normalisation and linear projection produce the logits. [PyTorch’s multi-head attention](https://docs.pytorch.org/docs/stable/generated/torch.nn.MultiheadAttention.html) treats a true entry in the Boolean mask as a blocked key. The strict upper triangle is blocked and each head is recorded separately.

During training, the input contains the known prefix at every position and the target is shifted one token ahead. Right-padding targets contribute no loss. The script minimises cross-entropy for 260 full-batch [AdamW](https://arxiv.org/abs/1711.05101) steps at a learning rate of 0.009. It uses one CPU thread, deterministic algorithms and seed 1854.

To compare a fresh training run with the saved take, use [uv](https://docs.astral.sh/uv/) from the repository root. It reads the script’s inline dependency declaration.

```sh
uv run --python 3.15 tools/train.py --check
```

The script compares the logits after six words with and without the final three words present. It checks the causal mask, the three leading probabilities and the greedy continuation. The `--check` option also compares the exported JSON byte for byte. A different numerical backend can change the low bits. Omit `--check` only when replacing [the take](../assets/decoder.json). The JSON contains the words, embeddings, positions, per-head weights and top three predictions. A new prompt requires running the model again.

## The last stations

### 02:16 · Three slips and two envelopes

The [post office](../src/Scenes/Echo/PostOffice.swift) gives two examples, **I → ME** and **WE → US**, before asking for **YOU → ?**. Subject and object happen to have the same form in the third example. The slips illustrate [learning from examples in context](https://arxiv.org/abs/2005.14165).

At 02:20, A says **RETURN** and B says **SEND**. The last printed formula is a pairwise preference model used in [learning from human feedback](https://arxiv.org/abs/2203.02155).

$$
p(B\succ A)=\sigma(r_B-r_A)=\frac{1}{1+\exp(-(r_B-r_A))}
$$

Equal scores give either envelope a probability of one half. Adding the same constant to both scores changes nothing. Both the slips and the choice of B are scripted. The decoder experiment ends at the shore.

### 02:30 · A tempting first turn

On the [route map](../src/Models/Routes.swift), the cheapest first leg goes to station 3 at a cost of 3. It commits the passenger to an expensive branch. The drawing keeps a best cost for each station, starting with $D(0)=0$. Each of the twenty directed edges goes forward through the diagram. A single pass in topological order suffices.

$$
D(v)=\min_{u\to v}\bigl(D(u)+c(u,v)\bigr)
$$

Following the winning predecessors gives **0 → 1 → 5 → 9 → 11 → 13**. The five legs cost $4+1+1+1+3=10$. The [test](../tests/Mathematics.swift) independently enumerates the paths. The map is a visual analogy for [spending more computation before answering](https://openai.com/index/learning-to-reason-with-llms/). The exact graph algorithm belongs to this railway.

### 02:38 · The sound comes back

The [tunnel](../src/Scenes/Refrain/Listening.swift) measures the recording itself. Each ring reads 64 frequency bands at a different time. [The camera notes](rendering.md#one-clock) describe the shared waveform and spectrum. **ASTRA** and the small **GPT 6.3** platform sign are part of the film’s setting. The model described here is the 3,523-parameter experiment shipped with the project.

At 03:14 the ticket returns as a paper moth. The last calculation is a point on a curve. [Arrival](../src/Scenes/Coda/Arrival.swift) evaluates the moving fingertip at two positions and brings one foot to each. The hand can turn beneath the moth without breaking contact.
