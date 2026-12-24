@echo off
setlocal enabledelayedexpansion

REM -----------------------------------------
REM Drag & drop one or multiple video files
REM Extract PNG image sequence into its own folder
REM Sequence starts at frame 1001
REM Requires ffmpeg in PATH
REM -----------------------------------------

if "%~1"=="" (
    echo Drag and drop one or more video files onto this .bat file.
    pause
    exit /b
)

for %%A in (%*) do (
    call :PROCESS_VIDEO "%%~A"
)

echo.
echo All done.
pause
exit /b


:PROCESS_VIDEO
set "INPUT_VIDEO=%~1"

if not exist "%INPUT_VIDEO%" (
    echo.
    echo Skipping, file not found:
    echo %INPUT_VIDEO%
    exit /b
)

set "PARENT=%~dp1"
set "VIDEO_NAME=%~n1"
set "OUTPUT_FOLDER=%PARENT%%VIDEO_NAME%"
set "OUTPUT_PATTERN=%OUTPUT_FOLDER%\%VIDEO_NAME%_%%04d.png"

echo.
echo -----------------------------------------
echo Processing:
echo %INPUT_VIDEO%
echo -----------------------------------------

if not exist "%OUTPUT_FOLDER%" (
    mkdir "%OUTPUT_FOLDER%"
)

echo.
echo Extracting PNG sequence starting at frame 1...
echo Output folder:
echo %OUTPUT_FOLDER%
echo.

ffmpeg -y ^
-i "%INPUT_VIDEO%" ^
-start_number 1 ^
-compression_level 3 ^
"%OUTPUT_PATTERN%"

if errorlevel 1 (
    echo.
    echo FFmpeg failed.
    echo Output folder:
    echo %OUTPUT_FOLDER%
    exit /b
)

echo.
echo PNG sequence created successfully.
echo Done:
echo %OUTPUT_FOLDER%

exit /b