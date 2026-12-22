# Create a separate instrumentation APK signed with the internal test key.
# Keep this out of the application source sets and distribution artifacts.
$ErrorActionPreference='Stop'
if (!$env:GLOWLOG_STORE_PASSWORD -or !$env:GLOWLOG_KEYSTORE) { throw 'Missing internal signing environment' }
$sdk=$env:ANDROID_HOME
$bt=Join-Path $sdk 'build-tools\36.0.0'
$platform=Join-Path $sdk 'platforms\android-36\android.jar'
$dest=Join-Path $PSScriptRoot '../../build/device'
$classes=Join-Path $dest 'classes'
New-Item -ItemType Directory -Path $classes -Force | Out-Null
function Invoke-GlowTool([string]$tool, [string[]]$arguments) {
    & $tool @arguments
    if ($LASTEXITCODE -ne 0) { throw "Failed running $tool" }
}
Push-Location $dest
try {
    Invoke-GlowTool javac @('-source','11','-target','11','-classpath',$platform,'-d',$classes,"$PSScriptRoot\ReleaseSmoke.java")
    Invoke-GlowTool jar @('cf','tests.jar','-C',$classes,'.')
    Invoke-GlowTool "$bt\d8.bat" @('--lib',$platform,'--min-api','26','--output','.','tests.jar')
    Invoke-GlowTool "$bt\aapt.exe" @('package','-f','-M',"$PSScriptRoot\AndroidManifest.xml",'-I',$platform,'-F','test.apk')
    Invoke-GlowTool "$bt\aapt.exe" @('add','test.apk','classes.dex')
    Invoke-GlowTool "$bt\zipalign.exe" @('-f','4','test.apk','aligned.apk')
    Invoke-GlowTool "$bt\apksigner.bat" @('sign','--ks',$env:GLOWLOG_KEYSTORE,'--ks-key-alias','internal','--ks-pass','env:GLOWLOG_STORE_PASSWORD','--out','smoke.apk','aligned.apk')
} finally { Pop-Location }
