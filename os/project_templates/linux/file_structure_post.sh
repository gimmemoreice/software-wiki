#!/usr/bin/env bash
# Create the post-production project beside this script. Run again to restore missing folders.
set -eu
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
project="000_newproject_post"

# List parents before children so we can check each path before using it.
folders=(
    "______PRE"
    "______PRE/ANIMATIC"
    "______PRE/CONCEPT"
    "______PRE/REFERENCE"
    "______PRE/REFERENCE/images"
    "______PRE/REFERENCE/video"
    "______PRE/STORYBOARD"
    "______PRE/TREATMENT"

    "____POST"
    "____POST/ASSETS"
    "____POST/AUDIO"
    "____POST/AUDIO/MIX"
    "____POST/AUDIO/MUSIC"
    "____POST/AUDIO/SFX"
    "____POST/AUDIO/VO"
    "____POST/EDITORIAL"
    "____POST/EDITORIAL/work"
    "____POST/EDITORIAL/export"
    "____POST/FOOTAGE"
    "____POST/SHOTS"
    "____POST/SHOTS/shName"

    "__ONLINE"
    "__ONLINE/H264"
    "__ONLINE/MASTERS"

    "CLIENT-IN"
    "CLIENT-IN/category"
    "CLIENT-OUT"
    "CLIENT-OUT/yyyymmdd"
)

for path in "$project" "${folders[@]/#/$project/}"; do
    if [[ -L "$path" ]]; then
        printf 'Stopped at a symbolic link: %s\n' "$path" >&2
        exit 1
    fi
    if [[ ! -d "$path" ]]; then
        mkdir -- "$path"
    fi
done

printf 'Project ready at %s/%s\n' "$PWD" "$project"
