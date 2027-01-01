# Shared by the four Linux scripts. Resolve symlinks used by Nautilus.
set -uo pipefail
script=$(realpath -- "$0") || exit 1
script_dir=$(dirname -- "$script")
lut="$script_dir/ACEScg_to_sRGB.cube"
if [[ ! -f $lut ]]; then lut="$script_dir/../ACEScg_to_sRGB.cube"; fi
crop='crop=trunc(iw/2)*2:trunc(ih/2)*2'

if [[ -n ${NAUTILUS_SCRIPT_CURRENT_URI:-} && ! -t 0 ]]; then
    exec gnome-terminal --window --working-directory="$PWD" -- env -u NAUTILUS_SCRIPT_CURRENT_URI \
        bash -c '"$@"; result=$?; read -rp "Press Enter to close..."; exit "$result"' \
        bash "$script" "$@"
fi

if (( $# == 0 )); then
    printf 'Usage: %s %s\n' "${0##*/}" "$usage" >&2
    exit 2
fi
for tool in ffmpeg ffprobe; do
    command -v "$tool" >/dev/null || { echo "Missing $tool. Install the ffmpeg package." >&2; exit 1; }
done

prompt() {
    local answer
    while true; do
        read -r -p "$2 [$3]: " answer || answer=
        answer=${answer:-$3}
        if [[ $answer =~ $4 ]]; then
            printf -v "$1" '%s' "$answer"
            return
        fi
        echo "Invalid value. Try again." >&2
    done
}
rate='^([0-9]*[1-9][0-9]*(\.[0-9]+)?|0\.[0-9]*[1-9][0-9]*|[1-9][0-9]*/[1-9][0-9]*)$'

# Each item runs in its own process and staging directory. A failed encode
# cannot leave a partial sequence in the output folder or stop the next item.
run_batch() {
    local item status=0
    for item in "$@"; do
        (
            set -e
            input=$(realpath -es -- "$item")
            parent=$(dirname -- "$input")
            name=${input##*/}
            stem=${name%.*}
            stem=${stem:-$name}
            work=$(mktemp -d -- "$parent/.ffmpeg-XXXXXXXX")
            trap 'rm -rf -- "$work"' EXIT
            trap 'exit 130' INT
            trap 'exit 143' TERM
            cd -- "$work"
            convert_item
        )
        case $? in
            0) ;;
            130|143) return 130 ;;
            *) printf 'Failed: %s\n' "$item" >&2; status=1 ;;
        esac
    done
    return "$status"
}

require_video() {
    if [[ ! -f $input ]]; then
        echo "Expected a video file: $input" >&2
        exit 1
    fi
}

# Avoid overwriting sources, existing frames, or another job's output.
encode() {
    local target=$1 staged=$2
    shift 2
    if [[ -e $target || -L $target ]]; then
        printf 'Skipping existing output: %s\n' "$target" >&2
        exit 0
    fi
    printf 'Encoding: %s\n' "$input"
    ffmpeg -nostdin -hide_banner -loglevel error -stats -xerror -abort_on empty_output -n "$@"
    mv -nT -- "$staged" "$target"
    if [[ -e $staged ]]; then
        echo "Output appeared while encoding. Skipping: $target" >&2
    else
        printf 'Created: %s\n' "$target"
    fi
}

# Write a concat list in natural order, including gaps in frame numbering.
# All frames must use the same codec. Escape apostrophes for FFmpeg.
prepare_sequence() {
    local frame first='' ext codec='' quote="'\''"
    [[ -d $input ]] || { echo "Expected a sequence folder: $input" >&2; exit 1; }
    find -H "$input" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' \
        -o -iname '*.png' -o -iname '*.tif' -o -iname '*.tiff' -o -iname '*.exr' \) \
        -print0 | LC_ALL=C sort -zV > frames
    while IFS= read -r -d '' frame; do
        if [[ $frame == *$'\n'* || $frame == *$'\r'* ]]; then
            echo "A frame path contains a line break." >&2
            exit 1
        fi
        ext=${frame##*.}
        ext=${ext,,}
        case $ext in jpg) ext=jpeg ;; tif) ext=tiff ;; esac
        if [[ -z $first ]]; then
            first=${frame##*/}
            codec=$ext
        elif [[ $codec != "$ext" ]]; then
            echo "Use one image format per folder: $input" >&2
            exit 1
        fi
        printf "file '%s'\n" "${frame//\'/"$quote"}"
    done < frames > list.txt
    [[ -n $first ]] || { echo "No sequence frames in $input" >&2; exit 1; }
    stem=$(printf '%s\n' "${first%.*}" | sed -E 's/[0-9]+$//;s/[-._ ]+$//')
    stem=${stem:-output}
    input_args=(-r "$source_fps" -f concat -safe 0 -i list.txt)
    pre_filter=''
    color_flags=()
    if [[ $codec == exr ]]; then
        if [[ -f $lut ]]; then
            ln -s -- "$lut" transform.cube
            pre_filter='lut3d=file=transform.cube:interp=tetrahedral,'
            color_flags=(-color_primaries bt709 -color_trc bt709 -colorspace bt709)
            echo "Applying $lut"
        else
            echo "Warning: missing $lut. Encoding EXRs without color conversion." >&2
        fi
    fi
}
