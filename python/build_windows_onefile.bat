@echo off
cd /d "%~dp0"
py -m pip install --upgrade pip || goto :error
py -m pip install pyinstaller || goto :error
py -m PyInstaller --noconfirm --clean --onefile --windowed --icon assets/app.ico --add-data "assets;assets" --name SibunRomanum sibun_romanum.py || goto :error
echo EXE: dist\SibunRomanum.exe
pause
exit /b 0

:error
echo Build failed.
pause
exit /b 1
