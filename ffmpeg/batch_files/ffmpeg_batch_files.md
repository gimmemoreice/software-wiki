# FFmpeg Batch Files

## Requirements and usage

Download the linked `.bat` file and add FFmpeg’s `bin` folder to your Windows `PATH` so the scripts can find `ffmpeg` and `ffprobe`. Drag files or folders onto the script in File Explorer.

**These scripts overwrite existing outputs without asking.** Check the destination before running them, especially when converting a PNG sequence back to MP4.

## Create a looping GIF

Drag videos or image sequence folders onto [gif.bat](gif.bat). For sequences, enter the source frame rate (default 24 fps). Then choose the GIF frame rate and width. Press Enter for 15 fps and 480 pixels wide, or enter `0` at either prompt to keep that source setting.

The script saves one GIF beside each video or sequence folder.

## Convert an image sequence to MP4

Drag one or more sequence folders onto [img_seq_to_h264.bat](img_seq_to_h264.bat). Enter the playback frame rate or press Enter for 24 fps. The script sorts frames numerically and writes a silent H.264 MP4 beside each folder. For example, a sequence starting with `shot_0001.png` produces `shot.mp4`.

**For both GIF and MP4 sequences**, keep one sequence per folder. The scripts read JPEG, PNG, TIFF and EXR files. For ACEScg EXRs, place [ACEScg_to_sRGB.cube](ACEScg_to_sRGB.cube) beside the script. If the first frame is an EXR, the script applies the LUT automatically when present. Without it, the script warns and continues without the color conversion.

The included ACEScg to sRGB LUT was generated using Foundry software.

## Extract PNG frames from a video

Drag one or more videos onto [video_to_img_seq.bat](video_to_img_seq.bat). Each video gets its own folder beside the source. For example, `shot.mov` produces `shot/shot_0001.png`, `shot/shot_0002.png` and so on.

## Convert videos to H.264 MP4

Drag one or more videos onto [video_transcode.bat](video_transcode.bat) and choose a resolution for the whole batch. The script encodes H.264 video, converts any audio to AAC and saves each MP4 beside its source.

| Key | Size | Example output |
| --- | --- | --- |
| 1 | Original, cropped to even dimensions if needed | `shot_h264.mp4` |
| 2 | Up to 1080 pixels high | `shot_h264_1080p.mp4` |
| 3 | Up to 720 pixels high | `shot_h264_720p.mp4` |

The resize options preserve the aspect ratio and leave smaller videos at their original height.

## Create a high-quality H.264 MOV

Drag one or more videos onto [video_to_mov.bat](video_to_mov.bat). It encodes the video at CRF 12 and copies any audio without re-encoding it. For example, `shot.mp4` produces `shot_h264_hq.mov` beside the source. The audio codec must be compatible with MOV.
