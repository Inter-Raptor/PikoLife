@echo off
setlocal
title Puiko Classic - Installation du widget
cd /d "%~dp0" || goto fail
set "APP=%LOCALAPPDATA%\PikoLifeWidget"
set "CSC=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" (
 echo Windows 64 bits et .NET Framework 4.8 sont necessaires.
 goto fail
)
if not exist "Widget.cs" goto fail
if not exist "piko.html" goto fail
if not exist "%APP%\Jeu" mkdir "%APP%\Jeu" || goto fail
tasklist /FI "IMAGENAME eq PikoLife.exe" | find /I "PikoLife.exe" >nul && (echo Ferme Puiko Classic avant la mise a jour. & goto fail)
if exist "%APP%\Jeu\piko.html" copy /y "%APP%\Jeu\piko.html" "%APP%\Jeu\piko.html.bak" >nul || goto fail
echo 1/3 - Recuperation des composants Microsoft WebView2 depuis NuGet...
powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; $d=$env:APP; $v='1.0.2903.40'; $url='https://api.nuget.org/v3-flatcontainer/microsoft.web.webview2/'+$v+'/microsoft.web.webview2.'+$v+'.nupkg'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Add-Type -AssemblyName System.IO.Compression.FileSystem; $tmp=[IO.Path]::GetTempFileName(); try { (New-Object Net.WebClient).DownloadFile($url,$tmp); $z=[IO.Compression.ZipFile]::OpenRead($tmp); try { foreach($f in @('lib/net462/Microsoft.Web.WebView2.Core.dll','lib/net462/Microsoft.Web.WebView2.WinForms.dll','runtimes/win-x64/native/WebView2Loader.dll')){ $item=$z.GetEntry($f); if(!$item){throw $f}; [IO.Compression.ZipFileExtensions]::ExtractToFile($item,(Join-Path $d $item.Name),$true) } } finally {$z.Dispose()} } finally {Remove-Item -LiteralPath $tmp}"
if errorlevel 1 goto fail
echo 2/3 - Creation du widget Windows...
"%CSC%" /nologo /target:winexe /platform:x64 /optimize+ /codepage:65001 /win32icon:PikoLife.ico /out:"%APP%\PikoLife.exe" /r:System.Windows.Forms.dll /r:System.Drawing.dll /r:System.Core.dll /r:"%APP%\Microsoft.Web.WebView2.Core.dll" /r:"%APP%\Microsoft.Web.WebView2.WinForms.dll" Widget.cs
if errorlevel 1 goto fail
copy /y "piko.html" "%APP%\Jeu\piko.html" >nul || goto fail
echo 3/3 - Raccourci du Bureau et lancement...
powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop';$w=New-Object -ComObject WScript.Shell; $s=$w.CreateShortcut((Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'PikoLife Widget.lnk'));$s.TargetPath=Join-Path $env:APP 'PikoLife.exe';$s.WorkingDirectory=$env:APP;$s.Save()"
if errorlevel 1 echo Raccourci indisponible. Le jeu reste dans "%APP%".
start "" "%APP%\PikoLife.exe"
exit /b 0
:fail
echo Installation interrompue. Extrais tout le ZIP, ferme PikoLife et verifie Internet.
echo Conserve le message ci-dessus pour le diagnostic.
pause
exit /b 1
