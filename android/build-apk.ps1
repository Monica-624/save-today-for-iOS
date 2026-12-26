$ErrorActionPreference = "Stop"

$jdkBin = "C:\Program Files\Microsoft\jdk-17.0.12.7-hotspot\bin"
$javac = Join-Path $jdkBin "javac.exe"
$java = Join-Path $jdkBin "java.exe"
$keytool = Join-Path $jdkBin "keytool.exe"

$bt = "D:\android\sdk\build-tools\android-14"
$aapt2 = Join-Path $bt "aapt2.exe"
$d8Jar = Join-Path $bt "lib\d8.jar"
$zipalign = Join-Path $bt "zipalign.exe"
$apksignerJar = Join-Path $bt "lib\apksigner.jar"
$lambdaStubs = Join-Path $bt "core-lambda-stubs.jar"

$platDir = Get-ChildItem "D:\android\sdk\platforms" -Directory | Select-Object -First 1
$androidJar = Join-Path $platDir.FullName "android.jar"

$proj = "E:\Gemini\save-today-app"
$build = Join-Path $proj "build"
$genSrc = Join-Path $build "gen"
$classes = Join-Path $build "classes"
$dexOut = Join-Path $build "dex"
$distDir = Join-Path $proj "dist"

Remove-Item $build -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $genSrc, $classes, $dexOut, $distDir | Out-Null

$ks = Join-Path $proj "savetoday.keystore"
if (-not (Test-Path $ks)) {
  & $keytool -genkeypair -noprompt -keystore $ks -storepass savetoday123 -alias savetoday -keypass savetoday123 -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=SaveToday, OU=App, O=Community, L=CN, ST=CN, C=CN"
  if ($LASTEXITCODE -ne 0) { throw "keytool failed" }
}

& $aapt2 compile --dir (Join-Path $proj "res") -o (Join-Path $build "res.zip")
if ($LASTEXITCODE -ne 0) { throw "aapt2 compile failed" }

$unaligned = Join-Path $build "app-unaligned.apk"
& $aapt2 link -o $unaligned `
  -I $androidJar `
  --manifest (Join-Path $proj "AndroidManifest.xml") `
  --java $genSrc `
  -A (Join-Path $proj "assets") `
  --min-sdk-version 24 `
  --target-sdk-version 34 `
  --version-code 2 `
  --version-name "1.0.1" `
  (Join-Path $build "res.zip")
if ($LASTEXITCODE -ne 0) { throw "aapt2 link failed" }

$javaFiles = @(
  (Join-Path $proj "src\com\guian\savetoday\MainActivity.java"),
  (Join-Path $genSrc "com\guian\savetoday\R.java")
)
& $javac -source 8 -target 8 -encoding UTF-8 -bootclasspath "$androidJar;$lambdaStubs" -d $classes $javaFiles
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

$classFiles = @(Get-ChildItem $classes -Recurse -Filter *.class | ForEach-Object { $_.FullName })
& $java -Xmx512m -cp $d8Jar com.android.tools.r8.D8 --min-api 24 --lib $androidJar --output $dexOut @classFiles
if ($LASTEXITCODE -ne 0) { throw "d8 failed" }

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::Open($unaligned, [System.IO.Compression.ZipArchiveMode]::Update)
[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, (Join-Path $dexOut "classes.dex"), "classes.dex") | Out-Null
$zip.Dispose()

$aligned = Join-Path $build "app-aligned.apk"
& $zipalign -f -p 4 $unaligned $aligned
if ($LASTEXITCODE -ne 0) { throw "zipalign failed" }

$outApk = Join-Path $distDir "今日省钱.apk"
& $java -jar $apksignerJar sign --ks $ks --ks-pass "pass:savetoday123" --ks-key-alias savetoday --key-pass "pass:savetoday123" --out $outApk $aligned
if ($LASTEXITCODE -ne 0) { throw "apksigner sign failed" }

& $java -jar $apksignerJar verify --verbose $outApk
if ($LASTEXITCODE -ne 0) { throw "apksigner verify failed" }

$deskApk = "C:\Users\14386\Desktop\今日省钱.apk"
Copy-Item $outApk $deskApk -Force
Write-Host "SAVETODAY_APK_OK: $outApk ($( (Get-Item $outApk).Length ) bytes)"
