@echo off
setlocal enabledelayedexpansion
REM -----------------------------------------
REM Drag & drop one or multiple folders to H264 MP4
REM Automatically applies ACES LUT when converting EXRs
REM Output video goes next to each folder
REM Output name matches the IMAGE SEQUENCE base name
REM (frame numbers stripped), not the folder name
REM Independent of start frame (0, 1001, etc.)
REM Natural-sorts filenames so frame order is correct
REM Requires ffmpeg in PATH
REM -----------------------------------------

REM --- ACES Configuration ---
REM Look beside the script first, then in the shared FFmpeg folder.
REM You can also hardcode an absolute path here, e.g.:
REM set "ACES_LUT=C:\LUTs\ACEScg_to_sRGB.cube"
set "ACES_LUT=%~dp0ACEScg_to_sRGB.cube"
if not exist "!ACES_LUT!" set "ACES_LUT=%~dp0..\ACEScg_to_sRGB.cube"

if "%~1"=="" (
    echo Drag and drop one or more folders onto this .bat file.
    pause
    exit /b
)
set /p FPS=Enter FPS [default 24]: 
if "%FPS%"=="" set FPS=24
for %%A in (%*) do (
    call :PROCESS_FOLDER "%%~A"
)
echo.
echo All done.
pause
exit /b

:PROCESS_FOLDER
set "INPUT_FOLDER=%~1"
if not exist "%INPUT_FOLDER%\" (
    echo.
    echo Skipping, not a valid folder:
    echo %INPUT_FOLDER%
    exit /b
)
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
echo Processing:
echo %INPUT_FOLDER%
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
set "SEQ_NAME=!NAME!"
set "OUTPUT=%PARENT%!SEQ_NAME!.mp4"

REM --- Configure video filters and color tagging ---
set "VF=crop=trunc(iw/2)*2:trunc(ih/2)*2"
set "COLOR_FLAGS="

if /i "!FIRST_EXT!"==".exr" (
    if exist "!ACES_LUT!" (
        REM Escape path for FFmpeg filter parser (convert \ to / and : to \:)
        set "LUT_ESC=!ACES_LUT:\=/!"
        set "LUT_ESC=!LUT_ESC::=\:!"
        set "VF=lut3d=file='!LUT_ESC!':interp=tetrahedral,crop=trunc(iw/2)*2:trunc(ih/2)*2"
        set "COLOR_FLAGS=-color_primaries bt709 -color_trc bt709 -colorspace bt709"
        echo [ACES] Applying 3D LUT: !ACES_LUT!
    ) else (
        echo [WARNING] EXR sequence detected, but no LUT found at:
        echo "!ACES_LUT!"
        echo Encoding raw EXR without ACES transform...
    )
)

echo.
echo Encoding at %FPS% fps...
echo Sequence name detected: !SEQ_NAME!
echo Output:
echo !OUTPUT!
echo.

ffmpeg -y ^
-r %FPS% ^
-f concat -safe 0 ^
-i "%TEMP_LIST%" ^
-vf "!VF!" ^
-c:v libx264 ^
-preset slow ^
-crf 18 ^
-pix_fmt yuv420p !COLOR_FLAGS! ^
-movflags +faststart ^
"!OUTPUT!"

if exist "%TEMP_LIST%" del "%TEMP_LIST%"
if errorlevel 1 (
    echo.
    echo FFmpeg failed for:
    echo %INPUT_FOLDER%
    exit /b
)
echo.
echo Done:
echo !OUTPUT!
exit /b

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