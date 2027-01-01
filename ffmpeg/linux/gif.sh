#!/usr/bin/env bash
usage='VIDEO_OR_SEQUENCE_FOLDER [...]'
source "$(dirname -- "$(realpath -- "$0")")/ffmpeg_common.bash" || exit 1

for item in "$@"; do
    if [[ -d $item ]]; then
        prompt source_fps 'Sequence FPS' 24 "$rate"
        break
    fi
done
prompt fps 'GIF FPS (0 = source)' 15 "^0$|$rate"
prompt width 'Width in pixels (0 = original)' 480 '^(0|[1-9][0-9]*)$'

convert_item() {
    local pre_filter='' out_fps=$fps filters
    local -a input_args
    if [[ -d $input ]]; then
        prepare_sequence
        if [[ $fps == 0 ]]; then out_fps=$source_fps; fi
    else
        require_video
        input_args=(-i "$input")
        if [[ $fps == 0 ]]; then
            out_fps=$(ffprobe -v error -select_streams v:0 -show_entries stream=avg_frame_rate \
                -of default=nw=1:nk=1 "$input")
            [[ $out_fps =~ $rate ]] || out_fps=24
        fi
    fi
    filters="${pre_filter}fps=$out_fps"
    if [[ $width != 0 ]]; then filters+=",scale=$width:-1:flags=lanczos"; fi
    filters+=',split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle'
    encode "$parent/$stem.gif" out.gif "${input_args[@]}" -map 0:v:0 -an \
        -vf "$filters" -loop 0 out.gif
}
run_batch "$@"
