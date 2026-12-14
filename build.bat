@echo off
setlocal enabledelayedexpansion

echo Building icon pack...
echo(

for /r "%CD%\SVG" %%F in (*.svg) do (
  set "ico_dir=%%~dpF"
  set "ico_dir=!ico_dir:\SVG\=\ICO\!"
  set "ico=!ico_dir!%%~nF.ico"

  if not exist "!ico_dir!" mkdir "!ico_dir!"

  set "should_build="
  if not exist "!ico!" set "should_build=1"
  if not defined should_build for %%D in ("!ico!") do if "%%~tF" GTR "%%~tD" set "should_build=1"
  if not exist "tmp" mkdir "tmp"

  if defined should_build (
    magick -background none -density 96 "%%F" "tmp\%%~nF-256.png"
    magick -background none -density 18 "%%F" "tmp\%%~nF-48.png"
    magick -background none -density 12 "%%F" "tmp\%%~nF-32.png"
    magick -background none -density 9 "%%F" "tmp\%%~nF-24.png"
    magick -background none -density 6 "%%F" "tmp\%%~nF-16.png"

    magick "tmp\%%~nF-256.png" "tmp\%%~nF-48.png" "tmp\%%~nF-32.png" "tmp\%%~nF-24.png" "tmp\%%~nF-16.png" "!ico!"

    echo Created !ico!
  )

  if exist "tmp" rmdir /s /q "tmp"
)

node "%~dp0demo\update-files-map.js"
git add *.svg *.ico demo\files.js

echo(
set /p MSG=Commit message:
git commit -m "%MSG%"

echo(
git push

echo(
pause

@REM start "" "%~dp0demo\index.html"
