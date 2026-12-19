@echo off
REM ------------------------------------------------------------
REM Folder Structure Setup Script (fixed)
REM Creates a set of folders relative to the .bat’s own location
REM ------------------------------------------------------------

REM 1. Jump to the script’s directory
cd /d "%~dp0"

REM 2. Set base project folder
set "BASE=000_newproject_solo"

REM 3. Loop through each folder name (no funky backslashes in the set)
for %%F in (
  "publish" 

  "review"

  "work" 
    "work\00_assets"

    "work\00_audio"

    "work\00_docs"

    "work\00_reference"
    "work\00_reference\images"
    "work\00_reference\video"

    "work\01_design"

    "work\02_animation"
    "work\02_animation\__MAIN"
    "work\02_animation\SH000"
    "work\02_animation\SH000\houdini"

    "work\03_comp"
    "work\03_comp\MAIN"
    "work\03_comp\SH000"

    "work\04_editorial"
    "work\04_editorial\files"
    "work\04_editorial\exports"
  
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
