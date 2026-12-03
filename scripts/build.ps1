# CapsHan 빌드: src/CapsHan.ahk → dist/CapsHan.exe
# 필요한 도구(AutoHotkey v2 베이스, Ahk2Exe)는 .tools/에 고정 버전으로 내려받습니다.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$AhkVersion = '2.0.33'
$Ahk2ExeTag = 'Ahk2Exe1.1.37.02a2'

$root  = Split-Path -Parent $PSScriptRoot
$src   = Join-Path $root 'src\CapsHan.ahk'
$tools = Join-Path $root '.tools'
$dist  = Join-Path $root 'dist'

function Get-Tool([string]$name, [string]$url) {
    $dir = Join-Path $tools $name
    if (-not (Test-Path $dir)) {
        $zip = "$dir.zip"
        New-Item -ItemType Directory -Force -Path $tools | Out-Null
        Write-Host "download $url"
        Invoke-WebRequest -Uri $url -OutFile $zip
        Expand-Archive -Path $zip -DestinationPath $dir
        Remove-Item $zip
    }
    return $dir
}

$ahkDir = Get-Tool "AutoHotkey_$AhkVersion" "https://github.com/AutoHotkey/AutoHotkey/releases/download/v$AhkVersion/AutoHotkey_$AhkVersion.zip"
$a2eDir = Get-Tool $Ahk2ExeTag "https://github.com/AutoHotkey/Ahk2Exe/releases/download/$Ahk2ExeTag/$Ahk2ExeTag.zip"
$ahkExe  = Join-Path $ahkDir 'AutoHotkey64.exe'
$ahk2exe = Join-Path $a2eDir 'Ahk2Exe.exe'

$version = [regex]::Match((Get-Content $src -Raw -Encoding UTF8), 'APP_VERSION := "([^"]+)"').Groups[1].Value
if (-not $version) { throw 'APP_VERSION not found in src/CapsHan.ahk' }

# 1) 문법 검사
$p = Start-Process -FilePath $ahkExe -ArgumentList '/ErrorStdOut', '/validate', "`"$src`"" -Wait -PassThru -NoNewWindow
if ($p.ExitCode -ne 0) { throw "validate failed ($($p.ExitCode))" }

# 2) 컴파일
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$out = Join-Path $dist 'CapsHan.exe'
Remove-Item $out -ErrorAction SilentlyContinue
$p = Start-Process -FilePath $ahk2exe -Wait -PassThru -NoNewWindow -ArgumentList `
    '/in', "`"$src`"", '/out', "`"$out`"", '/base', "`"$ahkExe`"", '/silent', 'verbose'
if ($p.ExitCode -ne 0 -or -not (Test-Path $out)) { throw "Ahk2Exe failed ($($p.ExitCode))" }

$fileVersion = (Get-Item $out).VersionInfo.FileVersion
if ($fileVersion -notlike "$version*") { throw "exe FileVersion '$fileVersion' != source version '$version'" }

# 3) 체크섬
$hash = (Get-FileHash $out -Algorithm SHA256).Hash.ToLower()
Set-Content -Path (Join-Path $dist 'SHA256SUMS.txt') -Value "$hash  CapsHan.exe" -Encoding ascii -NoNewline
Set-Content -Path (Join-Path $dist 'VERSION') -Value $version -Encoding ascii -NoNewline

Write-Host "built CapsHan $version -> $out"
Write-Host "sha256 $hash"
