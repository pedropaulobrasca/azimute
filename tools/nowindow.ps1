# Marks an exe as a window program, so Windows opens no console with it (Blood has no option for that yet).
# Run after each build: powershell -File tools/nowindow.ps1 azimute.exe
param([Parameter(Mandatory)][string]$exe)
$path = (Resolve-Path $exe).Path
$b = [IO.File]::ReadAllBytes($path)
$pe = [BitConverter]::ToInt32($b, 0x3c)
if ([BitConverter]::ToUInt32($b, $pe) -ne 0x4550) { throw "not a Windows program: $path" }
$b[$pe + 0x5c] = 2 # IMAGE_SUBSYSTEM_WINDOWS_GUI
$b[$pe + 0x5d] = 0
[IO.File]::WriteAllBytes($path, $b)
