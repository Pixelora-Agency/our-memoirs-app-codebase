@echo off
cd /d "%~dp0"
set PATH=C:\Windows\System32
set CAMLIBS=%~dp0camlibs
set IOLIBS=%~dp0iolibs
set OUT=%~dp0hasil_tes.txt

echo === TES GPHOTO2 === > "%OUT%"
date /t >> "%OUT%"
time /t >> "%OUT%"

echo. >> "%OUT%"
echo [1] auto-detect >> "%OUT%"
gphoto2.exe --auto-detect >> "%OUT%" 2>&1

echo. >> "%OUT%"
echo [2] summary >> "%OUT%"
gphoto2.exe --summary >> "%OUT%" 2>&1

echo. >> "%OUT%"
echo [3] capture-preview (live view) >> "%OUT%"
gphoto2.exe --capture-preview --force-overwrite >> "%OUT%" 2>&1

echo. >> "%OUT%"
echo [4] capture-image-and-download >> "%OUT%"
gphoto2.exe --debug --debug-logfile="%~dp0debug.log" --capture-image-and-download --filename "%~dp0foto_tes.jpg" --force-overwrite >> "%OUT%" 2>&1
echo exit code: %errorlevel% >> "%OUT%"
if exist "%~dp0foto_tes.jpg" (echo foto_tes.jpg: ADA >> "%OUT%") else (echo foto_tes.jpg: TIDAK ADA >> "%OUT%")

echo.
echo Selesai. Kirim file hasil_tes.txt, debug.log, dan foto_tes.jpg
pause