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
    if not exist "tmp" mkdir "tmp"

    set 'pngs='
    for %%S in (256 48 32 24 16) do (
      set /a density = %%S * 96 / 256
      magick -background none -density !density! "%%F" "tmp\%%~nF-%%S.png"
      set "pngs=!pngs! "tmp\%%~nF-%%S.png""
    )
    magick !pngs! "!ico!"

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
