@echo off
setlocal enabledelayedexpansion
REM -----------------------------------------
REM Drag & drop folders (image sequences) and/or video files -> GIF
REM Folders: output named after the image sequence base name
REM Video files: output named after the video file
REM Output GIF goes next to each dropped item
REM Automatically applies ACES LUT when converting EXRs
REM Uses two-pass palette (palettegen/paletteuse) for good quality
REM Natural-sorts filenames so frame order is correct
REM Video FPS is auto-detected with ffprobe (ships with ffmpeg)
REM Requires ffmpeg and ffprobe in PATH
REM -----------------------------------------

set "ACES_LUT=%~dp0ACEScg_to_sRGB.cube"
if not exist "!ACES_LUT!" set "ACES_LUT=%~dp0..\ACEScg_to_sRGB.cube"

if "%~1"=="" (
    echo Drag and drop folders and/or video files onto this .bat file.
    pause
    exit /b
)

set "SRC_FPS=24"
set "HAS_FOLDER="
for %%A in (%*) do if exist "%%~A\" set "HAS_FOLDER=1"
if defined HAS_FOLDER (
    set /p SRC_FPS=Enter image sequence FPS [default 24]: 
    if "!SRC_FPS!"=="" set "SRC_FPS=24"
)
set /p FPS=Enter GIF output FPS, 0 = match source [default 15]: 
if "%FPS%"=="" set FPS=15
set /p WIDTH=Enter width in px, 0 = original [default 480]: 
if "%WIDTH%"=="" set WIDTH=480

for %%A in (%*) do (
    call :PROCESS_ITEM "%%~A"
)
echo.
echo All done.
pause
exit /b

REM =========================================
:PROCESS_ITEM
set "ITEM=%~1"
if exist "%ITEM%\" (
    call :PROCESS_FOLDER "%ITEM%"
) else if exist "%ITEM%" (
    call :PROCESS_VIDEO "%ITEM%"
) else (
    echo.
    echo Skipping, not found:
    echo %ITEM%
)
exit /b

REM =========================================
:PROCESS_VIDEO
set "VIDEO=%~1"
set "OUTPUT=%~dp1%~n1.gif"
set "PRE="
set "INPUT_ARGS=-i "!VIDEO!""
set "VID_FPS="
for /f "delims=" %%R in ('ffprobe -v error -select_streams v:0 -show_entries stream^=avg_frame_rate -of default^=nw^=1:nk^=1 "!VIDEO!" 2^>nul') do set "VID_FPS=%%R"
if not defined VID_FPS set "VID_FPS=24"
if "!VID_FPS!"=="0/0" set "VID_FPS=24"
set "OUT_FPS=%FPS%"
if "%FPS%"=="0" set "OUT_FPS=!VID_FPS!"
echo.
echo -----------------------------------------
echo Video: !VIDEO!
echo Detected source FPS: !VID_FPS!
echo -----------------------------------------
call :ENCODE
exit /b

REM =========================================
:PROCESS_FOLDER
set "INPUT_FOLDER=%~1"
set "PARENT=%~dp1"
set "TEMP_LIST=%TEMP%\ffmpeg_image_list_%RANDOM%.txt"
set "TEMP_RAW=%TEMP%\ffmpeg_raw_list_%RANDOM%.txt"
set "TEMP_SORTKEY=%TEMP%\ffmpeg_sortkey_%RANDOM%.txt"
if exist "%TEMP_LIST%" del "%TEMP_LIST%"
if exist "%TEMP_RAW%" del "%TEMP_RAW%"
if exist "%TEMP_SORTKEY%" del "%TEMP_SORTKEY%"
set "FIRST_FILE="
set "FIRST_EXT="
echo.
echo -----------------------------------------
echo Folder: %INPUT_FOLDER%
echo -----------------------------------------
echo Creating file list...

REM --- Collect all matching files first (any order) ---
for %%E in (jpg jpeg png tif tiff exr) do (
    for /f "delims=" %%F in ('dir /b /a-d "%INPUT_FOLDER%\*.%%E" 2^>nul') do (
        echo %%F>> "%TEMP_RAW%"
    )
)

if not exist "%TEMP_RAW%" (
    echo No images found, skipping:
    echo %INPUT_FOLDER%
    exit /b
)

REM --- Build a natural-sort key for every file ---
for /f "delims=" %%F in (%TEMP_RAW%) do (
    call :BUILD_KEY "%%F"
    echo !KEY!  %%F>> "%TEMP_SORTKEY%"
)

for /f "tokens=1,* delims= " %%K in ('sort "%TEMP_SORTKEY%"') do (
    if not "%%L"=="" (
        echo file '%INPUT_FOLDER%\%%L'>> "%TEMP_LIST%"
        if not defined FIRST_FILE (
            set "FIRST_FILE=%%~nL"
            set "FIRST_EXT=%%~xL"
        )
    )
)

del "%TEMP_RAW%" 2>nul
del "%TEMP_SORTKEY%" 2>nul

if not exist "%TEMP_LIST%" (
    echo No images found, skipping:
    echo %INPUT_FOLDER%
    exit /b
)

REM --- Derive base name from first frame's filename ---
set "NAME=%FIRST_FILE%"
:STRIP_DIGITS
if defined NAME (
    set "LASTCHAR=!NAME:~-1!"
    if "!LASTCHAR!" geq "0" if "!LASTCHAR!" leq "9" (
        set "NAME=!NAME:~0,-1!"
        goto STRIP_DIGITS
    )
)
:STRIP_SEP
if defined NAME (
    set "LASTCHAR=!NAME:~-1!"
    if "!LASTCHAR!"=="." (set "NAME=!NAME:~0,-1!" & goto STRIP_SEP)
    if "!LASTCHAR!"=="_" (set "NAME=!NAME:~0,-1!" & goto STRIP_SEP)
    if "!LASTCHAR!"=="-" (set "NAME=!NAME:~0,-1!" & goto STRIP_SEP)
    if "!LASTCHAR!"==" " (set "NAME=!NAME:~0,-1!" & goto STRIP_SEP)
)
if not defined NAME set "NAME=output"
set "OUTPUT=%PARENT%!NAME!.gif"

REM --- ACES LUT for EXR ---
set "PRE="
if /i "!FIRST_EXT!"==".exr" (
    if exist "!ACES_LUT!" (
        REM Escape path for FFmpeg filter parser (convert \ to / and : to \:)
        set "LUT_ESC=!ACES_LUT:\=/!"
        set "LUT_ESC=!LUT_ESC::=\:!"
        set "PRE=lut3d=file='!LUT_ESC!':interp=tetrahedral,"
        echo [ACES] Applying 3D LUT: !ACES_LUT!
    ) else (
        echo [WARNING] EXR sequence detected, but no LUT found at:
        echo "!ACES_LUT!"
        echo Encoding raw EXR without ACES transform...
    )
)

REM --- Sequence is read at its real frame rate (SRC_FPS) ---
set "INPUT_ARGS=-r %SRC_FPS% -f concat -safe 0 -i "%TEMP_LIST%""
set "OUT_FPS=%FPS%"
if "%FPS%"=="0" set "OUT_FPS=%SRC_FPS%"
call :ENCODE
if exist "%TEMP_LIST%" del "%TEMP_LIST%"
exit /b

REM =========================================
:ENCODE
REM fps filter resamples from the source rate to the GIF output rate
set "FILTERS=fps=!OUT_FPS!"
if not "%WIDTH%"=="0" set "FILTERS=!FILTERS!,scale=%WIDTH%:-1:flags=lanczos"

echo.
echo Encoding GIF at !OUT_FPS! fps, width %WIDTH%...
echo Output:
echo !OUTPUT!
echo.

ffmpeg -y !INPUT_ARGS! ^
-an ^
-vf "!PRE!!FILTERS!,split[s0][s1];[s0]palettegen=stats_mode=diff[p];[s1][p]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" ^
-loop 0 ^
"!OUTPUT!"

if errorlevel 1 (
    echo.
    echo FFmpeg failed for:
    echo !OUTPUT!
    exit /b
)
echo.
echo Done:
echo !OUTPUT!
exit /b

REM =========================================
:BUILD_KEY
set "FN=%~1"
set "KEY="
set "DIGITS="
set "REST=%FN%"
:BUILD_KEY_LOOP
if defined REST (
    set "C=!REST:~0,1!"
    set "REST=!REST:~1!"
    if "!C!" geq "0" if "!C!" leq "9" (
        set "DIGITS=!DIGITS!!C!"
    ) else (
        if defined DIGITS (
            set "PADDED=0000000000!DIGITS!"
            set "KEY=!KEY!!PADDED:~-10!"
            set "DIGITS="
        )
        set "KEY=!KEY!!C!"
    )
    goto BUILD_KEY_LOOP
)
if defined DIGITS (
    set "PADDED=0000000000!DIGITS!"
    set "KEY=!KEY!!PADDED:~-10!"
)
exit /b
