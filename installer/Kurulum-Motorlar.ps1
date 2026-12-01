Set-StrictMode -Version Latest

function Test-EngineInstalled {
    param([string[]]$Paths)
    foreach ($p in $Paths) {
        if (-not (Test-Path $p)) { return $false }
    }
    return $true
}

$vcOk = (Test-EngineInstalled @('C:\Program Files\VeraCrypt\VeraCrypt.exe', 'C:\Program Files\VeraCrypt\VeraCrypt Format.exe')) -or
        (Test-EngineInstalled @('C:\Program Files (x86)\VeraCrypt\VeraCrypt.exe', 'C:\Program Files (x86)\VeraCrypt\VeraCrypt Format.exe'))

$vbOk = (Test-EngineInstalled @('C:\Program Files\Oracle\VirtualBox\VBoxManage.exe', 'C:\Program Files\Oracle\VirtualBox\VirtualBoxVM.exe'))

if ($vcOk -and $vbOk) {
    Write-Host 'VeraCrypt ve VirtualBox zaten kurulu.'
    exit 0
}

$winget = Get-Command winget -ErrorAction SilentlyContinue
if ($null -eq $winget) {
    Write-Warning 'winget bulunamadi; eksik motorlari KasaVM acilis ekranindan manuel kurabilirsiniz.'
    exit 0
}

if (-not $vcOk) {
    Write-Host 'VeraCrypt kuruluyor...'
    & winget install --id IDRIX.VeraCrypt --exact --accept-package-agreements --accept-source-agreements --silent | Out-Null
}

if (-not $vbOk) {
    Write-Host 'Oracle VirtualBox kuruluyor...'
    & winget install --id Oracle.VirtualBox --exact --accept-package-agreements --accept-source-agreements --silent | Out-Null
}

Write-Host 'Motor kurulum kontrolu tamamlandi.'
exit 0
