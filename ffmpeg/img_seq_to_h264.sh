#!/usr/bin/env bash
usage='SEQUENCE_FOLDER [...]'
source "$(dirname -- "$(realpath -- "$0")")/ffmpeg_common.bash" || exit 1

prompt source_fps 'Playback FPS' 24 "$rate"

convert_item() {
    prepare_sequence
    encode "$parent/$stem.mp4" out.mp4 "${input_args[@]}" -an \
        -vf "$pre_filter$crop" -c:v libx264 -preset slow -crf 18 \
        -pix_fmt yuv420p "${color_flags[@]}" -movflags +faststart out.mp4
}
run_batch "$@"
