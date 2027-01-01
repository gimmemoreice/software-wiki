#!/usr/bin/env bash
usage='VIDEO [...]'
source "$(dirname -- "$(realpath -- "$0")")/ffmpeg_common.bash" || exit 1

convert_item() {
    require_video
    mkdir frames
    # Double literal percent signs so only the frame number is a pattern.
    encode "$parent/$stem" frames -i "$input" -map 0:v:0 -fps_mode passthrough \
        -start_number 1 -compression_level 3 "frames/${stem//%/%%}_%04d.png"
}
run_batch "$@"
