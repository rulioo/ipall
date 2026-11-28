@echo off
setlocal
set "BDS=G:\Program Files (x86)\Embarcadero\Studio\19.0"
set "RC=C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x86\rc.exe"
if not exist "%BDS%\bin\dcc32.exe" (
  echo Cannot find dcc32.exe under "%BDS%".
  exit /b 1
)
set "DCC=%BDS%\bin\dcc32.exe"
set "LIB=%BDS%\lib\win32\release"

rem The icon contains PNG-compressed frames, so use the Windows SDK resource
rem compiler; Delphi's brcc32 5.40 cannot read them.
pushd "%~dp0assets"
if exist "%RC%" (
  "%RC%" /nologo /fo "..\ipall.res" ipall.rc
) else (
  "%BDS%\bin\brcc32.exe" -fo"..\ipall.res" ipall.rc
)
if errorlevel 1 (
  popd
  echo Resource compilation failed.
  exit /b 1
)
popd

pushd "%~dp0"
"%DCC%" -B -Q -$D- -U"%LIB%" "-NSVcl;System;Winapi;Vcl.Imaging;Vcl.Samples;Data;Xml;Soap;Web;System.Win" ipall.dpr
if errorlevel 1 (
  popd
  exit /b 1
)
popd

echo Built %~dp0ipall.exe
