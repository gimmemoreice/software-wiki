# FFmpeg

[Command-line snippets](#command-line-snippets) · [Windows batch files](#windows-batch-files)

## Command-line snippets

### Convert an image sequence to video

Run in a terminal to encode numbered JPEGs starting at frame 1001 as a silent 24 fps H.264 video. Use even image dimensions for 4:2:0 output. Inside a Windows batch file, write `%%04d` instead of `%04d`.

```bash
ffmpeg -framerate 24 -start_number 1001 -i "myImageSeq_v000.%04d.jpg" -c:v libx264 -pix_fmt yuv420p "myImageSeq-v000.mp4"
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

### Convert MOV files recursively on Windows

Run as a batch file from the parent folder. Each MP4 goes beside its source. The `-n` flag prevents overwriting an existing output.

```bat
for /R %%f IN (*.mov) DO ffmpeg -n -i "%%f" -c:v libx264 -b:v 20000k -c:a aac -b:a 128k "%%~dpnf.mp4"
```

## Windows batch files

Download the linked `.bat` file and add FFmpeg’s `bin` folder to your Windows `PATH` so the scripts can find `ffmpeg` and `ffprobe`. Drag files or folders onto the script in File Explorer.

**These scripts overwrite existing outputs without asking.** Check the destination before running them, especially when converting a PNG sequence back to MP4.

### Create a looping GIF

Drag videos or image sequence folders onto [gif.bat](gif.bat). For sequences, enter the source frame rate (default 24 fps). Then choose the GIF frame rate and width. Press Enter for 15 fps and 480 pixels wide, or enter `0` at either prompt to keep that source setting.

The script saves one GIF beside each video or sequence folder.

### Convert an image sequence to MP4

Drag one or more sequence folders onto [img_seq_to_h264.bat](img_seq_to_h264.bat). Enter the playback frame rate or press Enter for 24 fps. The script sorts frames numerically and writes a silent H.264 MP4 beside each folder. For example, a sequence starting with `shot_0001.png` produces `shot.mp4`.

**For both GIF and MP4 sequences**, keep one sequence per folder. The scripts read JPEG, PNG, TIFF and EXR files. For ACEScg EXRs, place [ACEScg_to_sRGB.cube](ACEScg_to_sRGB.cube) beside the script. If the first frame is an EXR, the script applies the LUT automatically when present. Without it, the script warns and continues without the color conversion.

### Extract PNG frames from a video

Drag one or more videos onto [video_to_img_seq.bat](video_to_img_seq.bat). Each video gets its own folder beside the source. For example, `shot.mov` produces `shot/shot_0001.png`, `shot/shot_0002.png` and so on.

### Convert videos to H.264 MP4

Drag one or more videos onto [video_transcode.bat](video_transcode.bat) and choose a resolution for the whole batch. The script encodes H.264 video, converts any audio to AAC and saves each MP4 beside its source.

| Key | Size | Example output |
| --- | --- | --- |
| 1 | Original, cropped to even dimensions if needed | `shot_h264.mp4` |
| 2 | Up to 1080 pixels high | `shot_h264_1080p.mp4` |
| 3 | Up to 720 pixels high | `shot_h264_720p.mp4` |

The resize options preserve the aspect ratio and leave smaller videos at their original height.

### Create a high-quality H.264 MOV

Drag one or more videos onto [video_to_mov.bat](video_to_mov.bat). It encodes the video at CRF 12 and copies any audio without re-encoding it. For example, `shot.mp4` produces `shot_h264_hq.mov` beside the source. The audio codec must be compatible with MOV.
