# CapsHan 빌드: src/CapsHan.ahk → dist/CapsHan.exe
# 빌드 도구(AutoHotkey v2 런타임, Ahk2Exe)는 고정 버전을 .tools/에 내려받고,
# 매 빌드마다 공식 릴리즈의 SHA-256과 대조한 ZIP에서 새로 풀어 씁니다.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$ToolSpecs = @(
    @{
        Name   = 'AutoHotkey_2.0.33'
        Url    = 'https://github.com/AutoHotkey/AutoHotkey/releases/download/v2.0.33/AutoHotkey_2.0.33.zip'
        Sha256 = '6764462eef507850500c372453841512da503d9bfdabe0130f8fb6ddc8af6b49'
    },
    @{
        Name   = 'Ahk2Exe1.1.37.02a2'
        Url    = 'https://github.com/AutoHotkey/Ahk2Exe/releases/download/Ahk2Exe1.1.37.02a2/Ahk2Exe1.1.37.02a2.zip'
        Sha256 = 'c29b8c3a5124850d79fc9e66e2ca79677c377d7f31631ad3022ba159c5d9e3be'
    }
)

$root  = Split-Path -Parent $PSScriptRoot
$src   = Join-Path $root 'src\CapsHan.ahk'
$tools = Join-Path $root '.tools'
$dist  = Join-Path $root 'dist'

function Get-VerifiedTool([hashtable]$tool) {
    New-Item -ItemType Directory -Force -Path $tools | Out-Null
    $zip = Join-Path $tools "$($tool.Name).zip"
    if (-not (Test-Path $zip)) {
        Write-Host "download $($tool.Url)"
        Invoke-WebRequest -Uri $tool.Url -OutFile $zip
    }
    $actual = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
    if ($actual -ne $tool.Sha256) {
        Remove-Item $zip
        throw "$($tool.Name): SHA-256 mismatch (expected $($tool.Sha256), got $actual)"
    }
    $dir = Join-Path $tools $tool.Name
    Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue
    Expand-Archive -Path $zip -DestinationPath $dir
    return $dir
}

$ahkDir  = Get-VerifiedTool $ToolSpecs[0]
$a2eDir  = Get-VerifiedTool $ToolSpecs[1]
$ahkExe  = Join-Path $ahkDir 'AutoHotkey64.exe'
$ahk2exe = Join-Path $a2eDir 'Ahk2Exe.exe'

$version = [regex]::Match((Get-Content $src -Raw -Encoding UTF8), 'APP_VERSION := "([^"]+)"').Groups[1].Value
if (-not $version) { throw 'APP_VERSION not found in src/CapsHan.ahk' }

# 1) 문법 검사
$p = Start-Process -FilePath $ahkExe -ArgumentList '/ErrorStdOut', '/validate', "`"$src`"" -Wait -PassThru -NoNewWindow
if ($p.ExitCode -ne 0) { throw "validate failed ($($p.ExitCode))" }

# 2) 컴파일
Remove-Item $dist -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$out = Join-Path $dist 'CapsHan.exe'
$p = Start-Process -FilePath $ahk2exe -Wait -PassThru -NoNewWindow -ArgumentList `
    '/in', "`"$src`"", '/out', "`"$out`"", '/base', "`"$ahkExe`"", '/silent', 'verbose'
if ($p.ExitCode -ne 0 -or -not (Test-Path $out)) { throw "Ahk2Exe failed ($($p.ExitCode))" }

$fileVersion = (Get-Item $out).VersionInfo.FileVersion
if ($fileVersion -notlike "$version*") { throw "exe FileVersion '$fileVersion' != source version '$version'" }

# 3) 라이선스 고지 (exe에는 GPL-2.0인 AutoHotkey 런타임이 들어 있음)
Copy-Item (Join-Path $root 'LICENSE') (Join-Path $dist 'LICENSE.txt')
Copy-Item (Join-Path $root 'THIRD_PARTY_NOTICES.md') $dist
Copy-Item (Join-Path $root 'licenses\AutoHotkey-GPL-2.0.txt') $dist

# 4) 체크섬
$hash = (Get-FileHash $out -Algorithm SHA256).Hash.ToLower()
Set-Content -Path (Join-Path $dist 'SHA256SUMS.txt') -Value "$hash  CapsHan.exe" -Encoding ascii -NoNewline
Set-Content -Path (Join-Path $dist 'VERSION') -Value $version -Encoding ascii -NoNewline

Write-Host "built CapsHan $version -> $out"
Write-Host "sha256 $hash"
