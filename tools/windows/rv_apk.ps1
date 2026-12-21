param([string]$Out = "$env:TEMP\gmrive_android", [switch]$Autotest, [string]$Android = "D:\Android",
      [string]$Runtime = "C:\ProgramData\GameMakerStudio2\Cache\runtimes\runtime-2024.14.4.268")
# Builds the GMRive demo APK on this laptop, from a COPY of the project (never the repo folder).
#   powershell -ExecutionPolicy Bypass -File tools\windows\rv_apk.ps1
# -Autotest: it tests itself and writes to logcat.
# Output: <Out>\gmrive-demo-debugkey-<yyyyMMdd-HHmm>-<commit>.apk, a release build signed with Android's
# debug key (install it with: adb install -r <apk>).
# -Android: a folder with jdk17, sdk, and gm_user: a copy of GameMaker's user folder with the jdk / sdk / ndk paths, so the
# IDE's own settings stay untouched.
# Igor's release build stops at Gradle without a keystore ("path may not be null"): the script then removes the empty
# release signing from the generated Gradle project, signs with the debug key and runs assembleRelease itself.
$ErrorActionPreference = "Continue"  # PowerShell 5 turns a native tool's stderr into errors: failures are checked below
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$project = "$repo\source\GMRive_gml"
$rt = $Runtime
$igor = "$rt\bin\igor\windows\x64\Igor.exe"
$env:JAVA_HOME = "$Android\jdk17"; $env:ANDROID_HOME = "$Android\sdk"; $env:ANDROID_SDK_ROOT = "$Android\sdk"
$env:GRADLE_OPTS = "-Dorg.gradle.daemon=false"   # a leftover daemon keeps Igor's log open

$stamp = Get-Date -Format "yyyyMMdd-HHmm"
$commit = (git -C $repo rev-parse --short HEAD 2>$null)
if (-not $commit) { $commit = "nocommit" } else { $commit = $commit.Trim() }
if (git -C $repo status --porcelain 2>$null) { $commit += "-dirty" }
$src = "$Out\src_$stamp"
New-Item -ItemType Directory -Force $src | Out-Null
robocopy $project $src /E /NFL /NDL /NJH /NJS /NP | Out-Null
# the native libraries first: tools\windows\rv_android.ps1 (on a machine with an NDK)
foreach ($l in 'arm64-v8a', 'x86_64') {
    if (-not (Test-Path "$src\extensions\GMRive\AndroidSource\libs\$l\libGMRive.so")) { throw "Missing libGMRive.so for $l" }
}
# phones (arm64) and emulators (x86_64)
$opt = "$src\options\android\options_android.yy"
[IO.File]::WriteAllText($opt, [IO.File]::ReadAllText($opt).Replace('"option_android_arch_x86_64":false', '"option_android_arch_x86_64":true'))
$kind = 'demo'
if ($Autotest) {
    $s = "$src\scripts\scr_rive_demo\scr_rive_demo.gml"
    [IO.File]::WriteAllText($s, [IO.File]::ReadAllText($s).Replace('RV_AUTOTEST false', 'RV_AUTOTEST true'))
}
$pkg = "com.kaguva.gmrive"

$log = "$Out\igor_$stamp.log"
Start-Process -WindowStyle Hidden "$env:ANDROID_HOME\platform-tools\adb.exe" "start-server"; Start-Sleep 3
Push-Location $src   # Igor writes output\<Project> under the folder it starts from: keep it in the copy
& $igor -j=4 "--project=$src\GMRive.yyp" "--user=$Android\gm_user" "--runtimePath=$rt" "--cache=$src\_cache" "--temp=$src\_temp" "--config=Default" "--tf=$src\GMRive.apk" -- Android Package *> $log
Pop-Location
$proj = "$src\_cache\android\Default"
$gradle = "$proj\$pkg\build.gradle"
if (-not (Test-Path $gradle)) { throw "Igor made no Gradle project: see $log" }
$g = [IO.File]::ReadAllText($gradle)
$g = [regex]::Replace($g, "(?s)\tsigningConfigs \{.*?\n    \}\r?\n", "", 1)
$g = $g.Replace("signingConfig signingConfigs.release", "")
$g = $g.Replace("getIsDefault().set(true)", "getIsDefault().set(true)`n`t`t`tsigningConfig signingConfigs.debug")
[IO.File]::WriteAllText($gradle, $g)
Remove-Item "$proj\$pkg\build\outputs\apk\release\*.apk" -ErrorAction SilentlyContinue
# on a busy computer Gradle's helper programs (AAPT2) can start too slowly, which ends the build: few of them, and a second try that goes on from there
foreach ($try in 1, 2) {
    & cmd /c "`"$proj\gradle\gradlew.bat`" --no-daemon --max-workers=2 -p `"$proj`" assembleRelease" *>> $log
    $apk = Get-ChildItem "$proj\$pkg\build\outputs\apk\release\*.apk" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
    if ($apk -or -not (Select-String -Path $log -Pattern 'Daemon startup failed' -Quiet)) { break }
}
if (-not $apk) { throw "No APK: see $log" }
$final = "$Out\gmrive-$kind-debugkey-$stamp-$commit.apk"
Copy-Item $apk $final
"APK: $final ($([math]::Round((Get-Item $final).Length/1MB, 1)) MB)"
"Log: $log"
