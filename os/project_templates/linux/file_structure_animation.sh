#!/usr/bin/env bash
# Create the animation project beside this script. Run again to restore missing folders.
set -eu
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
project="000_blankproject_animation"

# List parents before children so we can check each path before using it.
folders=(
    "00_Production"
    "00_Production/call_recordings"
    "00_Production/NDAs"
    "00_Production/timings"

    "01_Prepro"
    "01_Prepro/fromClient"
    "01_Prepro/footage"
    "01_Prepro/stock"
    "01_Prepro/assets"

    "02_Storyboard"
    "02_Storyboard/files"
    "02_Storyboard/exports"
    "02_Storyboard/exports/v001"

    "03_Animatic"
    "03_Animatic/files"
    "03_Animatic/exports"

    "04_Design"
    "04_Design/_assets"
    "04_Design/artist_name"
    "04_Design/artist_name/files"
    "04_Design/artist_name/exports"
    "04_Design/artist_name/exports/sh010_shotname"
    "04_Design/__finals"
    "04_Design/__finals/files"
    "04_Design/__finals/exports"

    "05_Animation"
    "05_Animation/sh010_shotname"
    "05_Animation/sh010_shotname/01_files"
    "05_Animation/sh010_shotname/02_review"
    "05_Animation/sh010_shotname/03_exports"

    "06_Color"
    "06_Color/sh010_shotname"
    "06_Color/sh010_shotname/01_files"
    "06_Color/sh010_shotname/02_review"
    "06_Color/sh010_shotname/03_exports"

    "07_Comp"
    "07_Comp/files"
    "07_Comp/files/MASTER"
    "07_Comp/files/sh010_shotname"
    "07_Comp/exports"
    "07_Comp/exports/MASTER"
    "07_Comp/exports/sh010_shotname"

    "08_Edit"
    "08_Edit/files"
    "08_Edit/exports"

    "08_Sound"

    "09_Dailies"
    "09_Dailies/YYYYMMDD"

    "10_Masters"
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
