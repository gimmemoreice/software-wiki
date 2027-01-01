# FFmpeg

## Scripts for Windows and Linux

| Task | Windows | Linux |
| --- | --- | --- |
| Setup and usage | [Drag and drop in File Explorer](ffmpeg_batch_files.md) | [Terminal or right-click in Ubuntu Files](ffmpeg_linux_scripts.md) |
| Create a looping GIF | [gif.bat](gif.bat) | [gif.sh](gif.sh) |
| Convert an image sequence to MP4 | [img_seq_to_h264.bat](img_seq_to_h264.bat) | [img_seq_to_h264.sh](img_seq_to_h264.sh) |
| Extract PNG frames | [video_to_img_seq.bat](video_to_img_seq.bat) | [video_to_img_seq.sh](video_to_img_seq.sh) |
| Transcode video to H.264 | [video_transcode.bat](video_transcode.bat) | [video_transcode.sh](video_transcode.sh) |

Keep [ffmpeg_common.bash](ffmpeg_common.bash) beside the Linux scripts. Both platforms use [ACEScg_to_sRGB.cube](ACEScg_to_sRGB.cube) for ACEScg EXRs.

**Windows batch files overwrite existing outputs. Linux scripts skip them.**

### Convert MOV files recursively on Windows

Run as a batch file from the parent folder. Each MP4 goes beside its source. The `-n` flag prevents overwriting an existing output.

```bat
for /R %%f IN (*.mov) DO ffmpeg -n -i "%%f" -c:v libx264 -b:v 20000k -c:a aac -b:a 128k "%%~dpnf.mp4"
```

## Command-line examples for both platforms

### Convert an image sequence to video

Run in a terminal to encode numbered JPEGs starting at frame 1001 as a silent 24 fps H.264 video. Use even image dimensions for 4:2:0 output. Inside a Windows batch file, write `%%04d` instead of `%04d`.

```bash
ffmpeg -framerate 24 -start_number 1001 -i "myImageSeq_v000.%04d.jpg" -c:v libx264 -pix_fmt yuv420p "myImageSeq-v000.mp4"
```

### Transcode MOV to MP4

Encode H.264 video at a target of 20 Mb/s and any audio as 128 kb/s AAC.

```bash
ffmpeg -i "original.mov" -c:v libx264 -b:v 20000k -c:a aac -b:a 128k "converted.mp4"
```

### Convert a video to GIF

Resample to 12 fps at the original playback speed, then resize to 720 pixels high. GIF timing rounds to hundredths of a second.

```bash
ffmpeg -i "original.mp4" -vf "fps=12,scale=-1:720" "720p12fps.gif"
```

### Resize video

Choose the output resolution. Both commands scale the video to fit, preserve its aspect ratio and add black bars where needed to fill the frame. They assume square pixels.

**1920 × 1080**

```bash
ffmpeg -i "original.mp4" -vf "scale=1920:1080:force_original_aspect_ratio=decrease:force_divisible_by=2,pad=1920:1080:(ow-iw)/2:(oh-ih)/2" "converted1080p.mp4"
```

**1280 × 720**

```bash
ffmpeg -i "original.mp4" -vf "scale=1280:720:force_original_aspect_ratio=decrease:force_divisible_by=2,pad=1280:720:(ow-iw)/2:(oh-ih)/2" "converted720p.mp4"
```

### Apply a centered square crop

Use the shorter side, rounded down to an even number of pixels.

```bash
ffmpeg -i "original.mp4" -vf "crop='trunc(min(iw,ih)/2)*2':ow" "square.mp4"
```

### Apply a centered 4:3 crop

Fit the largest centered 4:3 rectangle with even dimensions inside a square-pixel source. Each unit is 8 pixels wide and 6 high. A 1920 × 1080 frame yields 1440 × 1080.

```bash
ffmpeg -i "original.mp4" -vf "crop='8*floor(min(iw/8,ih/6))':ow*3/4" "four-three.mp4"
```
