# FFmpeg Linux Scripts

[FFmpeg](../ffmpeg.md) · [FFmpeg Batch Files](../windows/README.md) for Windows

On Ubuntu, use the right-click menu in Files (Nautilus) to convert videos and image sequences. You can also [run the scripts from a terminal](#run-from-the-terminal).

## Requirements

The scripts use Bash, FFmpeg and FFprobe. The right-click menu also needs GNOME Terminal to display prompts. On Ubuntu 24.04 LTS, the `ffmpeg` package includes FFprobe.

```bash
sudo apt install ffmpeg gnome-terminal
```

## Installation

From the repository root, make the scripts executable.

```bash
cd ffmpeg/linux
chmod +x gif.sh img_seq_to_h264.sh video_to_img_seq.sh video_transcode.sh
```

If you download individual scripts, keep [ffmpeg_common.bash](ffmpeg_common.bash) in the same folder as the `.sh` files. For ACEScg EXRs, keep the included [ACEScg_to_sRGB.cube](ACEScg_to_sRGB.cube) beside the scripts too.

To add **Scripts → FFmpeg** to Files, run the following in Bash from the same `ffmpeg/linux` folder. The menu uses symbolic links, so keep the folder in place.

```bash
menu="$HOME/.local/share/nautilus/scripts/FFmpeg"
mkdir -p "$menu"
ln -s "$PWD"/{gif,img_seq_to_h264,video_to_img_seq,video_transcode}.sh "$menu/"
```

## Convert files

1. In Files, select one or more local videos or image sequence folders.
2. Right-click the selection and choose **Scripts → FFmpeg**.
3. Pick a script from the menu and follow the prompts in GNOME Terminal. Press Enter to accept a default. Your choices apply to the entire batch.

## Available scripts

| Script | Input | Example output |
| --- | --- | --- |
| [gif.sh](gif.sh) | Video or image sequence folder | `shot.gif` |
| [img_seq_to_h264.sh](img_seq_to_h264.sh) | Image sequence folder | `shot.mp4` |
| [video_to_img_seq.sh](video_to_img_seq.sh) | Video | `shot/shot_0001.png`, `shot/shot_0002.png`, … |
| [video_transcode.sh](video_transcode.sh) | Video | `shot_h264.mp4` |

## Conversion settings

**Existing outputs are skipped.** Each result goes beside its input. If you extract frames from `shot.mp4` and convert them back, the original MP4 stays intact. Move or rename it first if you want to create a new `shot.mp4`.

**Video transcoding** uses H.264 with AAC audio when present. Choose `1` for original size, `2` for up to 1080 pixels high (`_h264_1080p.mp4`) or `3` for up to 720 pixels high (`_h264_720p.mp4`). The resize options preserve the aspect ratio and avoid upscaling. Original-size MP4s are cropped to even dimensions when needed.

**Looping GIFs** default to 15 fps and 480 pixels wide. Enter `0` at either prompt to keep the source frame rate or width.

**Image sequences** default to 24 fps. You can also enter a rate such as `24000/1001`. Keep one sequence and one image format per folder. The scripts read JPEG, PNG, TIFF or EXR frames in numerical order and skip gaps. The first frame supplies the output name, so `shot_1001.png` gives `shot.mp4` or `shot.gif`. Sequence MP4s are silent.

Both sequence scripts assume EXRs are in ACEScg and apply the wiki’s Foundry-generated LUT automatically. Without the LUT they warn and continue without converting the colors.

## Run from the terminal

You can skip the menu setup and GNOME Terminal if you run the scripts directly. In `ffmpeg/linux`, type `./` followed by the script name and a space. Drag the files or folders into the terminal and press Enter.

For example, to transcode two videos together, run

```bash
./video_transcode.sh "$HOME/Videos/shot 01.mov" "$HOME/Videos/shot 02.mov"
```
