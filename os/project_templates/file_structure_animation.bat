@echo off
REM ------------------------------------------------------------
REM Folder Structure Setup Script
REM Creates a set of folders under "00_blankproject_animation" relative to the .bat’s own location
REM ------------------------------------------------------------

REM 1. Jump to the script’s directory
cd /d "%~dp0"

REM 2. Define the base folder
set "BASE=000_blankproject_animation"

REM 3. Create the base folder if it doesn't exist
if not exist "%BASE%" (
    md "%BASE%"
    echo Created: %BASE%
) else (
    echo Exists:  %BASE%
)

REM 4. Loop through each folder name and create it under the base folder
for %%F in (
    "00_Production"
    "00_Production\call_recordings"
    "00_Production\NDAs"
    "00_Production\timings"

    "01_Prepro"
    "01_Prepro\fromClient"
    "01_Prepro\footage"
    "01_Prepro\stock"
    "01_Prepro\assets"

    "02_Storyboard"
    "02_Storyboard\files"
    "02_Storyboard\exports"
    "02_Storyboard\exports\v001"

    "03_Animatic"
    "03_Animatic\files"
    "03_Animatic\exports"

    "04_Design"
    "04_Design\_assets"
    "04_Design\artist_name"
    "04_Design\artist_name\files"
    "04_Design\artist_name\exports"
    "04_Design\artist_name\exports\sh010_shotname"
    "04_Design\__finals"
    "04_Design\__finals\files"
    "04_Design\__finals\exports"

    "05_Animation"
    "05_Animation\sh010_shotname"
    "05_Animation\sh010_shotname\01_files"
    "05_Animation\sh010_shotname\02_review"
    "05_Animation\sh010_shotname\03_exports"

    "06_Color"
    "06_Color\sh010_shotname"
    "06_Color\sh010_shotname\01_files"
    "06_Color\sh010_shotname\02_review"
    "06_Color\sh010_shotname\03_exports"

    "07_Comp"
    "07_Comp\files"
    "07_Comp\files\MASTER"
    "07_Comp\files\sh010_shotname"
    "07_Comp\exports"
    "07_Comp\exports\MASTER"
    "07_Comp\exports\sh010_shotname"

    "08_Edit"
    "08_Edit\files"
    "08_Edit\exports"

    "08_Sound"

    "09_Dailies"
    "09_Dailies\YYYYMMDD"

    "10_Masters"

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
