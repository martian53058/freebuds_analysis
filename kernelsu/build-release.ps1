param([string]$Toolchain = (Join-Path $HOME 'freebuds-android-toolchain'), [string]$OutputDir = '')
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
if (!$OutputDir) { $OutputDir = Join-Path $repo ('build-' + [guid]::NewGuid().ToString('N')) }
if (Test-Path $OutputDir) { throw "Use a fresh output directory: $OutputDir" }
$null = New-Item -ItemType Directory -Path $OutputDir
$OutputDir = (Resolve-Path $OutputDir).Path
$jdk = Get-ChildItem $Toolchain -Directory -Filter 'jdk-17*' | Where-Object { Test-Path (Join-Path $_.FullName 'bin\javac.exe') } | Select-Object -First 1
if (!$jdk) { throw 'Missing JDK 17' }
$env:JAVA_HOME = $jdk.FullName
$javac = Join-Path $jdk.FullName 'bin\javac.exe'
$sdk = Join-Path $Toolchain 'android-35\android.jar'
$d8 = Join-Path $Toolchain 'android-15\d8.bat'
$ndk = Join-Path $Toolchain 'android-ndk-r27d'
$src = Join-Path $repo 'android\app\src\main\java\org\freebuds\research'
$web = Join-Path $PSScriptRoot 'websrc'
$sources = @(Join-Path $src 'Protocol.java'; Join-Path $src 'HvsSession.java'; Join-Path $src 'NativePoseReport.java') + @(Get-ChildItem $web -File -Filter '*.java' | Sort-Object Name | ForEach-Object FullName)
foreach ($source in $sources) { if (!(Test-Path -LiteralPath $source -PathType Leaf)) { throw "Missing source: $source" } }
function Run([string]$exe, [string[]]$arglist) {
    & $exe @arglist
    if ($LASTEXITCODE -ne 0) { throw "$exe failed with exit code $LASTEXITCODE" }
}
Run $javac @('-version')
Run $d8 @('--version')
for ($n=1; $n -le 2; $n++) {
    $round = Join-Path $OutputDir "round-$n"
    $classes = Join-Path $round 'classes'
    $dexdir = Join-Path $round 'dex'
    $null = New-Item -ItemType Directory -Force -Path $classes,$dexdir
    Run $javac (@('-encoding','UTF-8','--release','8','-cp',$sdk,'-d',$classes) + $sources)
    if ($n -eq 1) {
        $tests = @(Get-ChildItem (Join-Path $web 'tests') -File -Filter '*.java' | Sort-Object Name)
        if (!$tests.Count) { throw 'No JVM regressions found' }
        $testclasses = Join-Path $round 'test-classes'
        $null = New-Item -ItemType Directory -Path $testclasses
        Run $javac (@('-encoding','UTF-8','--release','8','-cp',"$classes;$sdk",'-d',$testclasses) + @($tests | ForEach-Object FullName))
        $java = Join-Path $jdk.FullName 'bin\java.exe'
        foreach ($test in $tests) {
            if (Select-String -LiteralPath $test.FullName -SimpleMatch 'public static void main(' -Quiet) {
                Run $java @('-ea','-cp',"$classes;$testclasses;$sdk","org.freebuds.research.$($test.BaseName)")
            }
        }
        Run 'node' @((Join-Path $PSScriptRoot 'test_webui.cjs'))
    }
    $inputs = @(Get-ChildItem $classes -Recurse -File -Filter '*.class' | Sort-Object FullName | ForEach-Object FullName)
    if (!$inputs.Count) { throw 'No compiled classes' }
    Run $d8 (@('--min-api','28','--lib',$sdk,'--output',$dexdir) + $inputs)
    Run 'python' @('-B',(Join-Path $PSScriptRoot 'package.py'),'--ndk',$ndk,'--web-dex',(Join-Path $dexdir 'classes.dex'),'--output',(Join-Path $round 'module.zip'))
}
foreach ($rel in @('dex\classes.dex','module.zip')) {
    $first = Get-FileHash (Join-Path $OutputDir "round-1\$rel")
    $second = Get-FileHash (Join-Path $OutputDir "round-2\$rel")
    if ($first.Hash -ne $second.Hash) { throw "Independent rebuild differs: $rel" }
    Write-Output "$($first.Hash)  $($first.Path)"
}