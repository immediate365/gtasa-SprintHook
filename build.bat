@echo off
rem Builds build\Release\sprinthook.asi (32-bit). Needs the Visual Studio C++ tools, including CMake.
setlocal
cd /d "%~dp0"

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
set "VSDIR="
for /f "usebackq delims=" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VSDIR=%%i"
if not defined VSDIR (
    echo Visual Studio C++ build tools not found.
    exit /b 1
)
call "%VSDIR%\VC\Auxiliary\Build\vcvarsall.bat" x86 >nul || exit /b 1

cmake -S . -B build -A Win32 || exit /b 1
cmake --build build --config Release || exit /b 1
echo Built build\Release\sprinthook.asi
