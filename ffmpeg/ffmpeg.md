# FFmpeg

## Image sequence to video

The example targets a 24 fps H.264 sequence starting at frame 1001. **Before running it**, replace `-r 24 -startnumber 1001` with `-framerate 24 -start_number 1001`. The doubled percent sign is for a Windows batch file. At a terminal, use `%04d` for a four-digit frame number. The JPEGs supply no audio.
`ffmpeg -r 24 -startnumber 1001 -i "myImageSeq_v000.%%04d.jpg" -vcodec libx264 -acodec aac "myImageSeq-v000.mp4"`

## Resize to 1920 × 1080
`ffmpeg -i "original.mp4" -s hd1080 "converted1080p.mp4"`

## Resize to 1280 × 720
`ffmpeg -i "original.mp4" -s hd720 "converted720p.mp4"`

## Transcode MOV to MP4

Requests 20 Mb/s video and 128 kb/s audio. FFmpeg chooses the default encoders for the output format.
`ffmpeg -i "original.mov" -b:v 20000k -b:a 128k "converted.mp4"`

## Video to GIF

The input option `-r 12` treats the original frames as 12 fps, which can change playback speed. For a 12 fps GIF at the original speed, remove that input option and use `fps=12,scale=-1:720` as the filter.
`ffmpeg -r 12 -i "original.mp4" -vf scale=-1:720  "720p12fps.gif"`

## Center a square crop

Uses the input height for both dimensions. The input must be at least as wide as it is tall.
`ffmpeg -i "original.mp4" -vf "crop=ih:ih" "cropped.mp4"`

## Center a crop by subtracting the height from the width

This keeps the full height and sets the width to the input width minus its height. A 1920 × 1080 frame becomes 840 × 1080. For a 4:3 crop of that source, use `crop=ih*4/3:ih` to get 1440 × 1080.
`ffmpeg -i "original.mp4" -vf "crop=iw-ih" "cropped.mp4"`

## Convert MOV files recursively on Windows

Run this in a batch file. It searches subfolders and writes all outputs to the current folder. Identical base names share an output path.
`for /R %%f IN (*.mov) DO ffmpeg -i "%%f" -b:v 20000k -b:a 128k "%%~nf.mp4"`
