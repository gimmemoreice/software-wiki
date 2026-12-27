@echo off
setlocal
REM Create the solo project beside this script.
pushd "%~dp0" || exit /b 1
set "BASE=000_newproject_solo"

for %%F in (
    "00_source"
    "00_source\audio"
    "00_source\docs"
    "00_source\footage"
    "00_source\graphics"
    "00_source\images"
    "00_source\reference"

    "01_work"
    "01_work\houdini"
    "01_work\houdini\flipbook"
    "01_work\houdini\geo"
    "01_work\houdini\render"
    "01_work\houdini\tex"
    "01_work\resolve"

    "02_review"

    "03_publish"
) do (
    if not exist "%BASE%\%%~F\" (
        md "%BASE%\%%~F" || (
            echo Could not create "%BASE%\%%~F"
            popd
            pause
            exit /b 1
        )
        echo Created: "%BASE%\%%~F"
    ) else (
        echo Exists: "%BASE%\%%~F"
    )
)

popd
echo Folder structure setup complete.
pause
