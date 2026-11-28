@echo off
setlocal
set "DEST=%LOCALAPPDATA%\Programs\IPAll"
if not exist "%DEST%" mkdir "%DEST%"
copy /y "%~dp0ipall.exe" "%DEST%\ipall.exe" >nul || exit /b 1
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$d = '%DEST%';" ^
  "$p = [Environment]::GetEnvironmentVariable('Path','User');" ^
  "if (-not $p) { $p = '' };" ^
  "if (($p -split ';') -notcontains $d) { [Environment]::SetEnvironmentVariable('Path', ($p.TrimEnd(';') + ';' + $d).TrimStart(';'), 'User') }"
if errorlevel 1 exit /b 1
echo Installed to "%DEST%".
echo Open a new terminal window, then run: ipall
