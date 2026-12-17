@echo off
setlocal
set "EDGE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" set "EDGE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" set "EDGE=%LOCALAPPDATA%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" goto browser
set "APP=%LOCALAPPDATA%\Piko"
if not exist "%APP%" mkdir "%APP%"
copy /Y "%~dp0piko.html" "%APP%\piko.html" >nul || goto browser
start "" "%EDGE%" --app="file:///%APP:\=/%/piko.html" --window-size=520,560
exit /b
:browser
start "" "%~dp0piko.html"
