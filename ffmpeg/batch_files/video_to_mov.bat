@echo off
setlocal enabledelayedexpansion
REM -----------------------------------------
REM Drag & drop one or more video files -> visually lossless H264 MOV
REM libx264 CRF 12 (visually transparent), pixel format and color
REM metadata are kept from the source (no chroma conversion)
REM Audio is stream-copied untouched, skipped if the video has none
REM Output goes next to each source file with the suffix _h264_hq
REM Requires ffmpeg in PATH
REM -----------------------------------------

if "%~1"=="" (
    echo Drag and drop one or more video files onto this .bat file.
    pause
    exit /b
)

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

set "OUTPUT=%~dp1%~n1_h264_hq.mov"

echo.
echo -----------------------------------------
echo Input:  %INPUT%
echo Output: !OUTPUT!
echo -----------------------------------------
echo.

ffmpeg -y ^
-i "%INPUT%" ^
-map 0:v:0 -map 0:a? ^
-c:v libx264 ^
-preset slow ^
-crf 12 ^
-c:a copy ^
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
