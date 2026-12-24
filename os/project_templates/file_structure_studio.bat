@echo off
REM ------------------------------------------------------------
REM Folder Structure Setup Script (fixed)
REM Creates a set of folders relative to the .bat’s own location
REM ------------------------------------------------------------

REM 1. Jump to the script’s directory
cd /d "%~dp0"

REM 2. Set base project folder
set "BASE=000_newproject_studio"

REM 3. Loop through each folder name (no funky backslashes in the set)
for %%F in (
  "______PRE"
  "______PRE\ANIMATIC"
  "______PRE\CONCEPT"
  "______PRE\REFERENCE"
  "______PRE\REFERENCE\images"
  "______PRE\REFERENCE\video"
  "______PRE\STORYBOARD"
  "______PRE\TREATMENT"

  "____POST"
  "____POST\ASSETS"
  "____POST\AUDIO"
  "____POST\AUDIO\MIX"
  "____POST\AUDIO\MUSIC"
  "____POST\AUDIO\SFX"
  "____POST\AUDIO\VO"
  "____POST\EDITORIAL"
  "____POST\EDITORIAL\work"
  "____POST\EDITORIAL\export"
  "____POST\FOOTAGE"
  "____POST\SHOTS"
  "____POST\SHOTS\shName"

  "__ONLINE"
  "__ONLINE\H264"
  "__ONLINE\MASTERS"

  "CLIENT-IN"
  "CLIENT-IN\category"
  "CLIENT-OUT"
  "CLIENT-OUT\yyyymmdd"


) do (
  if not exist "%BASE%\%%~F" (
    md "%BASE%\%%~F"
    echo Created: %BASE%\%%~F
  ) else (
    echo Exists:  %BASE%\%%~F
  )
)

echo.
echo Folder structure setup complete.
pause
