# FFmpeg Linux Scripts

[FFmpeg](../ffmpeg.md) · [FFmpeg Batch Files](../windows/README.md) for Windows

Run these Bash scripts in a terminal or from the right-click menu in Ubuntu Files.

## Set up on Ubuntu 24.04 LTS

Install FFmpeg and FFprobe, then open the wiki’s `ffmpeg/linux` folder. From the root of the repository, run

```bash
sudo apt install ffmpeg
cd ffmpeg/linux
chmod +x gif.sh img_seq_to_h264.sh video_to_img_seq.sh video_transcode.sh
```

If you download individual scripts, keep [ffmpeg_common.bash](ffmpeg_common.bash) in the same folder as the `.sh` files. For ACEScg EXRs, download [ACEScg_to_sRGB.cube](../ACEScg_to_sRGB.cube) into that folder too. If you cloned the wiki, the scripts find the shared LUT in the parent folder automatically.

## Convert files

Type the script name with `./` and a trailing space, drag one or more files or folders into the terminal, then press Enter. The prompts apply to the whole batch. Press Enter to accept a default.

**Existing outputs are skipped.** Each result goes beside its input. If you extract frames from `shot.mp4` and convert them back, the original MP4 stays intact. Move or rename it first if you want to create a new `shot.mp4`.

| Script | Input | Example output |
| --- | --- | --- |
| [gif.sh](gif.sh) | Video or image sequence folder | `shot.gif` |
| [img_seq_to_h264.sh](img_seq_to_h264.sh) | Image sequence folder | `shot.mp4` |
| [video_to_img_seq.sh](video_to_img_seq.sh) | Video | `shot/shot_0001.png`, `shot/shot_0002.png`, … |
| [video_transcode.sh](video_transcode.sh) | Video | `shot_h264.mp4` |

For example, to transcode two videos together, run

```bash
./video_transcode.sh "$HOME/Videos/shot 01.mov" "$HOME/Videos/shot 02.mov"
```

**Video transcoding** uses H.264 with AAC audio when present. Choose `1` for original size, `2` for up to 1080 pixels high (`_h264_1080p.mp4`) or `3` for up to 720 pixels high (`_h264_720p.mp4`). The resize options preserve the aspect ratio and avoid upscaling. Original-size MP4s are cropped to even dimensions when needed.

**Looping GIFs** default to 15 fps and 480 pixels wide. Enter `0` at either prompt to keep the source frame rate or width.

**Image sequences** default to 24 fps. You can also enter a rate such as `24000/1001`. Keep one sequence and one image format per folder. The scripts read JPEG, PNG, TIFF or EXR frames in numerical order and skip gaps. The first frame supplies the output name, so `shot_1001.png` gives `shot.mp4` or `shot.gif`. Sequence MP4s are silent.

Both sequence scripts assume EXRs are in ACEScg and apply the wiki’s Foundry-generated LUT automatically. Without the LUT they warn and continue without converting the colors.

## Optional right-click menu in Ubuntu Files

With GNOME Terminal installed, run these commands from the wiki’s `ffmpeg/linux` folder in Bash.

```bash
menu="$HOME/.local/share/nautilus/scripts/FFmpeg"
mkdir -p "$menu"
ln -s "$PWD"/{gif,img_seq_to_h264,video_to_img_seq,video_transcode}.sh "$menu/"
```

In Files, select local videos or sequence folders, right-click and choose **Scripts → FFmpeg**. Pick a script and answer the prompts in the terminal window. The menu uses symbolic links, so keep the wiki folder in place.
