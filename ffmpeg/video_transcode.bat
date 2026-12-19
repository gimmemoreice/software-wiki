@echo off
setlocal enabledelayedexpansion
REM -----------------------------------------
REM Drag & drop one or more video files -> H264 MP4
REM Asks whether to keep original resolution or resize to 1080p / 720p
REM Resizing keeps aspect ratio and never upscales
REM Output goes next to each source file with a suffix
REM Quality: CRF 23 (visually clean, much lighter than CRF 18) with a
REM bitrate cap per resolution so complex scenes can't balloon the file
REM Audio is kept (AAC 128k), skipped automatically if the video has none
REM Requires ffmpeg in PATH
REM -----------------------------------------

if "%~1"=="" (
    echo Drag and drop one or more video files onto this .bat file.
    pause
    exit /b
)

echo.
echo Choose output resolution:
echo   1 = Keep original
echo   2 = Resize to 1080p
echo   3 = Resize to 720p
choice /c 123 /n /m "Select [1-3]: "

REM Check highest errorlevel first
if errorlevel 3 (
    set "VF=scale=-2:'min(720,ih)'"
    set "SUFFIX=_h264_720p"
    set "LABEL=720p"
    set "MAXRATE=5M"
    set "BUFSIZE=10M"
) else if errorlevel 2 (
    set "VF=scale=-2:'min(1080,ih)'"
    set "SUFFIX=_h264_1080p"
    set "LABEL=1080p"
    set "MAXRATE=8M"
    set "BUFSIZE=16M"
) else (
    REM Original size, just make sure dimensions are even for yuv420p
    set "VF=crop=trunc(iw/2)*2:trunc(ih/2)*2"
    set "SUFFIX=_h264"
    set "LABEL=original"
    set "MAXRATE=16M"
    set "BUFSIZE=32M"
)

echo.
echo Resolution: !LABEL!

for %%A in (%*) do (
    call :PROCESS_FILE "%%~A"
)
echo.
echo All done.
pause
exit /b

REM =========================================
:PROCESS_FILE
set "INPUT=%~1"
if not exist "%INPUT%" (
    echo.
    echo Skipping, not found:
    echo %INPUT%
    exit /b
)

REM Folder check via attributes: first char is "d" only for directories
set "ATTR=%~a1"
if /i "!ATTR:~0,1!"=="d" (
    echo.
    echo Skipping, this is a folder:
    echo %INPUT%
    exit /b
)

set "OUTPUT=%~dp1%~n1!SUFFIX!.mp4"

echo.
echo -----------------------------------------
echo Input:  %INPUT%
echo Output: !OUTPUT!
echo -----------------------------------------
echo.

ffmpeg -y ^
-i "%INPUT%" ^
-map 0:v:0 -map 0:a? ^
-vf "!VF!" ^
-c:v libx264 ^
-preset slow ^
-crf 23 ^
-maxrate !MAXRATE! -bufsize !BUFSIZE! ^
-pix_fmt yuv420p ^
-c:a aac -b:a 128k ^
-movflags +faststart ^
"!OUTPUT!"

if errorlevel 1 (
    echo.
    echo FFmpeg failed for:
    echo %INPUT%
    exit /b
)
echo.
echo Done:
echo !OUTPUT!
exit /b
