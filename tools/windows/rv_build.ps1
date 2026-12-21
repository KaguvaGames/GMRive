# Builds GMRive.dll with CMake (Visual Studio 2022 generator). Usage: rv_build.ps1 -Root <repo folder>
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Tools = 'C:\SDKs\tools')
$ErrorActionPreference = 'Continue'
$env:PATH = "$Tools\cmake-4.5.1-windows-x86_64\bin;$Tools\ninja;$env:PATH"
Set-Location "$Root\source\GMRive_gml\extensions\GMRive\source"
# read to the end: a pipe that stops early (Select-Object -First) leaves the compiler waiting for ever
$c = @(cmake --preset win-x64-release 2>&1 | ForEach-Object { "$_" })
$c | Select-String -Pattern 'Error|Warning|failed' -Context 0,6 | Select-Object -First 6
$b = @(cmake --build --preset win-x64-release 2>&1 | ForEach-Object { "$_" })
$b | Select-String -Pattern 'error|warning C|-> |FAILED' | ForEach-Object { $_.Line -replace ' \[.*vcxproj\]', '' } | Select-Object -Unique | Select-Object -First 40
Get-ChildItem ..\*.dll | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize | Out-String
