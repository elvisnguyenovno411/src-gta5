# Chay tren may server (GitHub Actions self-hosted runner).
# 1. Keo code moi tu GitHub vao thu muc [jobs] cua server (chi fast-forward, khong ghi de file sua tay).
# 2. Tim cac resource (nghe) vua doi.
# 3. Nho resource tu_cap_nhat trong server chay "refresh" + "ensure <nghe>".
# 4. Neu nghe nao khong bat duoc thi tu quay ve ban cu va bao loi tren GitHub.
#
# Can bien GTA_JOBS_DIR (dat trong file .env cua runner), vi du:
#   GTA_JOBS_DIR=D:\FXServer\txData\Qbox.base\resources\[jobs]
# Token GitHub chi lay tu bien GH_TOKEN_DOC do workflow truyen vao, khong luu xuong may.

# Loi cua git duoc xu ly bang $LASTEXITCODE (PowerShell 5.1 coi stderr cua git la loi neu de 'Stop').
$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }

$Jobs = $env:GTA_JOBS_DIR
$ResTuCapNhat = 'tu_cap_nhat'
$ThuMucTuCapNhat = '[he_thong]/tu_cap_nhat'
$ChoToiDa = if ($env:GTA_CHO_GIAY) { [int]$env:GTA_CHO_GIAY } else { 60 }

function Bao-Loi([string]$msg) {
    Write-Output "::error::$msg"
    exit 1
}

function Run-Git {
    $out = & git -C $Jobs -c core.quotepath=false @args 2>&1
    if ($LASTEXITCODE -ne 0) { throw ("git {0} that bai:`n{1}" -f ($args -join ' '), ($out -join "`n")) }
    return $out
}

function Co-File([string]$commit, [string]$path) {
    & git -C $Jobs cat-file -e "${commit}:$path" 2>$null
    return ($LASTEXITCODE -eq 0)
}

if (-not $Jobs) { Bao-Loi 'Chua dat GTA_JOBS_DIR trong file .env cua runner (xem huong dan buoc 5).' }
if (-not (Test-Path -LiteralPath (Join-Path $Jobs '.git'))) { Bao-Loi "Thu muc '$Jobs' khong phai ban clone Git cua repo (xem huong dan buoc 3)." }

$ThuMucRes = Join-Path $Jobs ($ThuMucTuCapNhat -replace '/', '\')
$FileHangDoi = Join-Path $ThuMucRes 'hang_doi.txt'
$FileKetQua = Join-Path $ThuMucRes 'ket_qua.txt'

# 1. Khong duoc co file da sua tay tren server, neu co thi dung lai de khong mat cong.
$sua = Run-Git status --porcelain --untracked-files=no
if ($sua) {
    Bao-Loi ("Tren may server co file bi sua tay nen khong cap nhat de tranh mat du lieu:`n{0}`nChu server: sao luu cac file nay roi chay 'git checkout -- .' trong thu muc [jobs]." -f ($sua -join "`n"))
}

$cu = (Run-Git rev-parse HEAD | Select-Object -First 1).Trim()

$xacThuc = @()
if ($env:GH_TOKEN_DOC) {
    $b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("x-access-token:$($env:GH_TOKEN_DOC)"))
    $xacThuc = @('-c', "http.https://github.com/.extraheader=AUTHORIZATION: basic $b64")
}
& git -C $Jobs @xacThuc fetch --quiet origin main 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) { Bao-Loi 'Khong tai duoc code tu GitHub (git fetch loi). Kiem tra mang tren may server.' }

$moi = (Run-Git rev-parse origin/main | Select-Object -First 1).Trim()
if ($cu -eq $moi) { Write-Output "Server da o ban moi nhat ($moi). Khong co gi de cap nhat."; exit 0 }

try { Run-Git merge --ff-only origin/main | Out-Null }
catch { Bao-Loi "Khong cap nhat thang duoc len origin/main (server co commit rieng?). Chi tiet: $_" }
Write-Output "Da cap nhat code: $cu -> $moi"

# 2. Tim resource vua doi: thu muc gan nhat co fxmanifest.lua.
function Tim-Resource([string]$path) {
    $parts = $path -split '/'
    for ($i = $parts.Count - 2; $i -ge 0; $i--) {
        $dir = ($parts[0..$i] -join '/')
        $trongMoi = Co-File $moi "$dir/fxmanifest.lua"
        $trongCu = Co-File $cu "$dir/fxmanifest.lua"
        if ($trongMoi -or $trongCu) {
            return [pscustomobject]@{ Ten = $parts[$i]; ConTrongBanMoi = $trongMoi; TrongBanCu = $trongCu }
        }
    }
    return $null
}

$doi = Run-Git diff --name-only $cu $moi
$resources = @{}
foreach ($f in $doi) {
    $r = Tim-Resource $f
    if ($r -and -not $resources.ContainsKey($r.Ten)) { $resources[$r.Ten] = $r }
}

if ($resources.ContainsKey($ResTuCapNhat)) {
    Write-Output "::warning::Resource $ResTuCapNhat vua doi: can khoi dong lai server (hoac 'ensure $ResTuCapNhat' trong console) de nap ban moi."
    $resources.Remove($ResTuCapNhat)
    if ($resources.Count -eq 0) { Write-Output 'Khong co nghe nao khac doi. Xong.'; exit 0 }
}
if ($resources.Count -eq 0) { Write-Output 'Khong co nghe nao doi (chi doi tai lieu). Xong.'; exit 0 }

function Gui-Lenh($dsLenh) {
    if (-not (Test-Path -LiteralPath $ThuMucRes)) { return $null }
    if (Test-Path -LiteralPath $FileKetQua) { Remove-Item -LiteralPath $FileKetQua -Force }
    Set-Content -LiteralPath $FileHangDoi -Value ($dsLenh -join "`n") -Encoding ASCII
    $het = (Get-Date).AddSeconds($ChoToiDa)
    while ((Get-Date) -lt $het) {
        Start-Sleep -Seconds 2
        if (Test-Path -LiteralPath $FileKetQua) {
            Start-Sleep -Milliseconds 500
            return @(Get-Content -LiteralPath $FileKetQua | Where-Object { $_ -match '\S' })
        }
    }
    if (Test-Path -LiteralPath $FileHangDoi) { Set-Content -LiteralPath $FileHangDoi -Value '' -Encoding ASCII }
    return $null
}

$lenh = foreach ($r in $resources.Values) {
    if ($r.ConTrongBanMoi) { "ensure $($r.Ten)" } else { "stop $($r.Ten)" }
}
Write-Output ("Gui lenh cho server:`n  " + ($lenh -join "`n  "))

# 3. Nho server chay lai cac nghe vua doi.
$ketQua = Gui-Lenh $lenh
if ($null -eq $ketQua) {
    Write-Output "::warning::Server khong tra loi trong $ChoToiDa giay (dang tat, hoac chua bat $ResTuCapNhat). Code da cap nhat, se tu nap khi server bat lai."
    exit 0
}
Write-Output ("Server tra loi:`n  " + ($ketQua -join "`n  "))

$hong = @($ketQua | Where-Object { $_ -match '^ensure\s+(\S+)\s+(\S+)' -and $Matches[2] -ne 'started' })
if ($hong.Count -eq 0) { Write-Output 'Tat ca nghe da chay ban moi.'; exit 0 }

# 4. Co nghe khong bat duoc: quay ve ban cu va chay lai ban cu.
Write-Output ("::error::Nghe khong bat duoc voi ban moi:`n  " + ($hong -join "`n  "))
Run-Git reset --hard $cu | Out-Null
# Nghe da co o ban cu thi bat lai ban cu; nghe moi them thi tat di.
$lenhCu = @(foreach ($r in $resources.Values) { if ($r.TrongBanCu) { "ensure $($r.Ten)" } else { "stop $($r.Ten)" } })
$ketQuaCu = if ($lenhCu.Count -gt 0) { Gui-Lenh $lenhCu } else { @() }
Write-Output ("Da quay ve ban cu $cu. Server tra loi:`n  " + (@($ketQuaCu) -join "`n  "))
Bao-Loi "Ban $moi bi loi khi bat nghe nen server da quay ve ban $cu. Sua loi roi push lai."
