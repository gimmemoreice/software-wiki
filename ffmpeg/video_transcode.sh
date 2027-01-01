#!/usr/bin/env bash
usage='VIDEO [...]'
source "$(dirname -- "$(realpath -- "$0")")/ffmpeg_common.bash" || exit 1

prompt size 'Resolution (1 = original, 2 = 1080p, 3 = 720p)' 1 '^[123]$'
case $size in
    1) suffix=_h264;       maxrate=16M; bufsize=32M; filter=$crop ;;
    2) suffix=_h264_1080p; maxrate=8M;  bufsize=16M; filter="scale=-2:'trunc(min(1080,ih)/2)*2'" ;;
    3) suffix=_h264_720p;  maxrate=5M;  bufsize=10M; filter="scale=-2:'trunc(min(720,ih)/2)*2'" ;;
esac

convert_item() {
    require_video
    encode "$parent/$stem$suffix.mp4" out.mp4 -i "$input" -map 0:v:0 -map '0:a?' \
        -vf "$filter" -c:v libx264 -preset slow -crf 23 -maxrate "$maxrate" \
        -bufsize "$bufsize" -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart out.mp4
}
run_batch "$@"
