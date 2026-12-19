Image seq to video:
`ffmpeg -r 24 -startnumber 1001 -i "myImageSeq_v000.%%04d.jpg" -vcodec libx264 -acodec aac "myImageSeq-v000.mp4"`

Scale to 1080p:
`ffmpeg -i "original.mp4" -s hd1080 "converted1080p.mp4"`

Scale to 720p:
`ffmpeg -i "original.mp4" -s hd720 "converted720p.mp4"`

Transcode:
`ffmpeg -i "original.mov" -b:v 20000k -b:a 128k "converted.mp4"`

Video to GIF:
`ffmpeg -r 12 -i "original.mp4" -vf scale=-1:720  "720p12fps.gif"`

Center crop:  square
`ffmpeg -i "original.mp4" -vf "crop=ih:ih" "cropped.mp4"`

Center crop: 4x3
`ffmpeg -i "original.mp4" -vf "crop=iw-ih" "cropped.mp4"`

Batch convert movs into mp4's:
`for /R %%f IN (*.mov) DO ffmpeg -i "%%f" -b:v 20000k -b:a 128k "%%~nf.mp4"`
