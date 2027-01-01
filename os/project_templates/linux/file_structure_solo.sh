#!/usr/bin/env bash
# Create the solo project beside this script. Run again to restore missing folders.
set -eu
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
project="000_newproject_solo"

# List parents before children so we can check each path before using it.
folders=(
    "00_source"
    "00_source/audio"
    "00_source/docs"
    "00_source/footage"
    "00_source/graphics"
    "00_source/images"
    "00_source/reference"

    "01_work"
    "01_work/houdini"
    "01_work/houdini/flipbook"
    "01_work/houdini/geo"
    "01_work/houdini/render"
    "01_work/houdini/tex"
    "01_work/resolve"

    "02_review"

    "03_publish"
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
