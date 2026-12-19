# Build the AirDrop chooser-fix LSPosed module APK (ASCII only, hardcoded paths)
$ErrorActionPreference = 'Stop'

$root = 'G:\airdrop\m2-chooser\lsposed'
$bin  = 'G:\airdrop\tools\bin'
$bt   = Join-Path $bin 'build-tools\android-15'
$androidJar = Join-Path $bin 'android.jar'
$r8   = Join-Path $bin 'r8.jar'
$keytool = 'C:\Program Files\Java\latest\jdk-27\bin\keytool.exe'

$out = Join-Path $root 'out'
$cls = Join-Path $root 'classes'
$dex = Join-Path $root 'dex'
Remove-Item $out, $cls, $dex -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path $out, $cls, $dex -Force | Out-Null

$stubDir = Join-Path $root 'stubs\de\robv\android\xposed'

Write-Host '[1/6] javac'
& javac --release 11 -encoding UTF-8 -cp $androidJar -d $cls `
    (Join-Path $root 'src\airdrop\haotian\chooser\Hook.java') `
    (Join-Path $stubDir 'IXposedHookLoadPackage.java') `
    (Join-Path $stubDir 'XC_MethodHook.java') `
    (Join-Path $stubDir 'XC_MethodReplacement.java') `
    (Join-Path $stubDir 'XposedBridge.java') `
    (Join-Path $stubDir 'XposedHelpers.java') `
    (Join-Path $stubDir 'callbacks\XC_LoadPackage.java')
if ($LASTEXITCODE -ne 0) { throw 'javac failed' }

Write-Host '[2/6] d8'
Start-Sleep -Milliseconds 300
$moduleClasses = @(Get-ChildItem (Join-Path $cls 'airdrop') -Recurse -Filter *.class | ForEach-Object { $_.FullName })
if ($moduleClasses.Count -eq 0) { throw 'no module classes' }
& java -cp $r8 com.android.tools.r8.D8 --release --min-api 29 --lib $androidJar --output $dex $moduleClasses
if ($LASTEXITCODE -ne 0) { throw 'd8 failed' }

Write-Host '[3/6] aapt2 link'
$baseApk = Join-Path $out 'base.apk'
& (Join-Path $bt 'aapt2.exe') link -o $baseApk --manifest (Join-Path $root 'AndroidManifest.xml') `
    -I $androidJar --min-sdk-version 29 --target-sdk-version 36
if ($LASTEXITCODE -ne 0) { throw 'aapt2 failed' }

Write-Host '[4/6] package dex + xposed_init'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$initTmp = Join-Path $out 'xposed_init'
[System.IO.File]::WriteAllText($initTmp, 'airdrop.haotian.chooser.Hook')
$zip = [System.IO.Compression.ZipFile]::Open($baseApk, 'Update')
[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, (Join-Path $dex 'classes.dex'), 'classes.dex', [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $initTmp, 'assets/xposed_init', [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
$zip.Dispose()

Write-Host '[5/6] zipalign'
$aligned = Join-Path $out 'aligned.apk'
& (Join-Path $bt 'zipalign.exe') -f -p 4 $baseApk $aligned
if ($LASTEXITCODE -ne 0) { throw 'zipalign failed' }

Write-Host '[6/6] sign'
$ksDir = 'G:\airdrop\m2-chooser\keystore'
New-Item -ItemType Directory -Path $ksDir -Force | Out-Null
$ks = Join-Path $ksDir 'debug.keystore'
if (-not (Test-Path $ks)) {
    & $keytool -genkeypair -keystore $ks -storepass android -keypass android -alias androiddebugkey `
        -dname 'CN=Android Debug,O=Android,C=US' -keyalg RSA -keysize 2048 -validity 10000 | Out-Null
}
$signed = Join-Path $out 'chooserfix.apk'
& (Join-Path $bt 'apksigner.bat') sign --ks $ks --ks-pass 'pass:android' --key-pass 'pass:android' --out $signed $aligned
if ($LASTEXITCODE -ne 0) { throw 'apksigner failed' }

Write-Host ""
Write-Host ("OK -> {0} ({1} KB)" -f $signed, [math]::Round((Get-Item $signed).Length / 1KB, 1))
