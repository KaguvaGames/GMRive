# HTML5 zip of the demo, from a COPY of the project (Igor writes beside it).   rv_html5.ps1 -Out <work folder>
# Result: <Out>\out\game.zip, log: <Out>\build.log
param([Parameter(Mandatory)][string]$Out, [string]$Runtime = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes\runtime-2024.14.4.268')
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$user = (Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path "$($_.FullName)\licence.plist" } | Select-Object -First 1).FullName
foreach ($d in 'proj', 'cache', 'temp', 'out') { if (Test-Path "$Out\$d") { Remove-Item -Recurse -Force "$Out\$d" } }
New-Item -ItemType Directory -Force "$Out\proj", "$Out\out" | Out-Null
robocopy "$repo\source\GMRive_gml" "$Out\proj" /E /NFL /NDL /NJH /NJS /NP /XD source | Out-Null
Set-Location $Out
$zip = "$Out\out\game.zip"
& "$Runtime\bin\igor\windows\x64\Igor.exe" -j=4 "/uf=$user" "/rp=$Runtime" "/project=$Out\proj\GMRive.yyp" "/cache=$Out\cache" "/temp=$Out\temp" "/of=$zip" "/tf=$zip" /runtime=VM /config=Default -- HTML5 zip *> "$Out\build.log"
"zip: $(Test-Path $zip)"
