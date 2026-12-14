#!/usr/bin/env bash
# Meson supplies the declared outputs first. Only movies need the recording.
set -euo pipefail
export LC_ALL=C

edition=$1
output=$2
shift 2
if [[ $edition == negative ]]; then
    meter=$1
    shift
fi

ffmpeg=$1
timing=$2
shift 2
read -r fps count cover motion_first motion_frames rate < "$timing"

work=$(mktemp -d "$(dirname "$output")/.render.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
temp="$work/${output##*/}"
first=0
mode=sdr
primaries=bt709
transfer=bt709
matrix=bt709
pixel=yuv420p
song=
case "$edition" in
    review | preview)
        width=1920
        if [[ $edition == review ]]; then width=960; fi
        song=$1
        chapters=$2
        shift 2
        ;;
    cover)
        width=3840
        first=$cover
        count=1
        ;;
    study)
        width=3840
        mode=study
        count=1
        ;;
    motion)
        song=$1
        shift
        width=1920
        mode=motion
        first=$motion_first
        count=$motion_frames
        ;;
    negative)
        song=$1
        shift
        width=3840
        mode=hdr
        primaries=bt2020
        transfer=smpte2084
        matrix=bt2020nc
        pixel=yuv420p10le
        ;;
    *)
        printf 'Unknown render target %s\n' "$edition" >&2
        exit 2
        ;;
esac

# Feed zimg full precision planes in display space. Both endpoints have the
# same transfer, so it only filters chroma, changes matrix/range and dithers.
convert="zscale=matrixin=gbr:matrix=$matrix:rangein=full:range=limited"
convert+=":primariesin=$primaries:primaries=$primaries:transferin=$transfer:transfer=$transfer"
convert+=":chromal=left:filter=spline36:dither=ordered,format=$pixel,setsar=1"
raw=(-nostdin -hide_banner -v error -xerror -y -filter_threads 3 -f rawvideo -pixel_format gbrp16le
    -video_size "${width}x$((width * 9 / 16))" -framerate "$fps" -i -)
colour=(-vf "$convert" -color_primaries "$primaries" -color_trc "$transfer" -colorspace "$matrix")
case "$edition" in
    negative)
        # FFV1 preserves every code value. NUT maintains integral frame timestamps.
        codec=("${colour[@]}" -c:v ffv1 -level 3 -g 1 -slices 16 -slicecrc 1 -threads 5)
        ;;
    cover | study)
        codec=(-frames:v 1 -pix_fmt rgb24 -update 1)
        ;;
    *)
        if [[ $edition == motion ]]; then
            # The sample range and the shutter use the same integral edit.
            start=$((first * rate / fps))
            length=$((count * rate / fps))
            inputs=(-i "$song" -map 0:v:0 -map 1:a:0 -map_metadata:g -1 -map_metadata:s -1 -map_chapters -1)
            keyframes=(-g "$((2 * fps))")
            sound="atrim=start_sample=$start:end_sample=$((start + length)),asetpts=PTS-STARTPTS"
            sound+=",volume=-3dB,afade=t=in:d=0.078,afade=t=out:ss=$((length - rate * 48 / 100)):d=0.479"
            title='Unsent · White Dragon · Motion Study'
        else
            inputs=(-i "$song" -f ffmetadata -i "$chapters" -map 0:v:0 -map 1:a:0
                -map_metadata:g -1 -map_metadata:s -1 -map_chapters 2)
            keyframes=(-g "$((4 * fps))" -forced-idr 1 -force_key_frames chapters-0.001)
            sound='volume=-3dB'
            title=Unsent
        fi
        codec=("${inputs[@]}" "${colour[@]}" -c:v libx264 -preset medium -threads 6 -tune animation
            -refs 3 -crf 14.5 -maxrate 55M -bufsize 55M -level:v 4.2 "${keyframes[@]}"
            -af "$sound" -c:a aac -b:a 320k -metadata title="$title"
            -metadata comment="Sleepwalker by akiaura, LONOWN and STM" -movflags +faststart)
        ;;
esac

renderer=$1
shift
camera=("$renderer" render "$mode" "$@" --width "$width" --first "$first"
    --count "$count" --workers "$WORKERS")
if [[ -n $song ]]; then
    camera+=(--music "$song")
fi
if [[ $edition == negative ]]; then
    camera+=(--meter "$work/light.csv")
fi
"${camera[@]}" | "$ffmpeg" "${raw[@]}" "${codec[@]}" "$temp"

# Publish the meter last. If interrupted between renames, Ninja sees a
# missing output and rebuilds both files.
if [[ $edition == negative ]]; then
    "$PYTHON" -B "${BASH_SOURCE[0]%/*}/meter.py" "$work/light.csv" "$timing" > /dev/null
    rm -f "$meter"
    mv -f "$temp" "$output"
    mv -f "$work/light.csv" "$meter"
else
    mv -f "$temp" "$output"
fi
