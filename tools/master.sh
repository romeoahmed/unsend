#!/usr/bin/env bash
# Measure the entire negative before giving the encoder its HDR10 metadata.
set -euo pipefail
export LC_ALL=C

output=$1
ffmpeg=$2
timing=$3
chapters=$4
song=$5
negative=$6
meter=$7

read -r fps _ < "$timing"
light=$("$PYTHON" -B "${BASH_SOURCE[0]%/*}/meter.py" "$meter" "$timing")
work=$(mktemp -d "$(dirname "$output")/.master.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
partial="$work/${output##*/}"

# FFmpeg carries the HDR signal description into both the MP4 sample
# entry and the AV1 metadata OBUs, converting to each format's units.
display='G(13250,34500)B(7500,3000)R(34000,16000)WP(15635,16450)L(10000000,1)'
# A light temporal filter retains the paper tooth. SCM 3 recognises
# antialiased lettering. The high tier leaves headroom for the aerial cut.
settings='tier=1:scm=3:tune=0:tf-strength=1:chroma-sample-position=left'

# The NUT demuxer reports unknown colour tags. These samples have already
# been converted in render.sh. Declare their interpretation on the input
# frames and reject implicit conversion anywhere in the graph.
interpret='setparams=range=tv:color_primaries=bt2020:color_trc=smpte2084:colorspace=bt2020nc:chroma_location=left'
echo "AV1 HDR10 with MaxCLL, MaxFALL = $light cd/m²"
"$ffmpeg" -nostdin -hide_banner -v error -xerror -y -noauto_conversion_filters \
    -mastering_display:v "$display" -content_light:v "$light" -i "$negative" -i "$song" -f ffmetadata -i "$chapters" \
    -map 0:v:0 -map 1:a:0 -map_metadata:g -1 -map_metadata:s -1 -map_chapters 2 -c:a copy \
    -vf "$interpret" -pix_fmt yuv420p10le \
    -c:v libsvtav1 -level:v 52 -preset 2 -crf 10 -tag:v av01 -svtav1-params "$settings" \
    -color_primaries bt2020 -color_trc smpte2084 -colorspace bt2020nc -chroma_sample_location left \
    -g "$((4 * fps))" -force_key_frames chapters-0.001 -fps_mode passthrough \
    -metadata title=Unsent -metadata comment="Sleepwalker by akiaura, LONOWN and STM" \
    -movflags +faststart -stats_period 10 -stats "$partial"
mv -f "$partial" "$output"
