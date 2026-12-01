Set-StrictMode -Version Latest

function Get-KasaVMPaths {
    $vcCandidates = @(
        "$env:ProgramFiles\VeraCrypt\VeraCrypt.exe",
        "${env:ProgramFiles(x86)}\VeraCrypt\VeraCrypt.exe"
    )
    $vcFmtCandidates = @(
        "$env:ProgramFiles\VeraCrypt\VeraCrypt Format.exe",
        "${env:ProgramFiles(x86)}\VeraCrypt\VeraCrypt Format.exe"
    )
    $vboxManageCandidates = @(
        "$env:ProgramFiles\Oracle\VirtualBox\VBoxManage.exe",
        "${env:ProgramFiles(x86)}\Oracle\VirtualBox\VBoxManage.exe"
    )
    $vboxVmCandidates = @(
        "$env:ProgramFiles\Oracle\VirtualBox\VirtualBoxVM.exe",
        "${env:ProgramFiles(x86)}\Oracle\VirtualBox\VirtualBoxVM.exe"
    )
    $guestAddCandidates = @(
        "$env:ProgramFiles\Oracle\VirtualBox\VBoxGuestAdditions.iso",
        "${env:ProgramFiles(x86)}\Oracle\VirtualBox\VBoxGuestAdditions.iso"
    )

    $vc = $vcCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    $vcFmt = $vcFmtCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    $vbm = $vboxManageCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    $vbvm = $vboxVmCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    $ga = $guestAddCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1

    return [PSCustomObject]@{
        VeraCryptInstalled  = [bool]($vc -and $vcFmt)
        VirtualBoxInstalled = [bool]($vbm -and $vbvm)
        VeraCryptExe        = $vc
        VeraCryptFormatExe  = $vcFmt
        VBoxManageExe       = $vbm
        VirtualBoxVMExe     = $vbvm
        GuestAdditionsIso   = $ga
    }
}

function Get-AvailableDriveLetters {
    $preferred = @('V', 'X', 'Z', 'K', 'Y', 'W', 'M', 'N')
    $free = @()
    foreach ($l in $preferred) {
        if (-not (Test-Path "$($l):\")) {
            $free += $l
        }
    }
    return $free
}

function Find-WindowsISOs {
    $roots = @('E:\', 'D:\', "$env:USERPROFILE\Downloads")
    $found = @()
    foreach ($r in $roots) {
        if (Test-Path $r) {
            $items = Get-ChildItem -Path $r -Filter '*.iso' -File -ErrorAction SilentlyContinue
            foreach ($it in $items) {
                $found += $it.FullName
            }
        }
    }
    return ($found | Select-Object -Unique)
}

function Get-KasaVMConfigDir {
    $base = if ($env:APPDATA) { $env:APPDATA } else { Join-Path $env:USERPROFILE 'AppData\Roaming' }
    return (Join-Path $base 'KasaVM-Launcher')
}

function Get-KasaVMConfigPath {
    return (Join-Path (Get-KasaVMConfigDir) 'config.json')
}

function Load-KasaVMConfig {
    $p = Get-KasaVMConfigPath
    $def = [PSCustomObject]@{
        GhostMode     = $false
        ContainerPath = ''
        DriveLetter   = 'V'
        LaunchRam     = 'keep'
        LaunchCpu     = 'keep'
        LaunchNetMode = 'bridged'
    }
    if (-not (Test-Path $p)) {
        return $def
    }
    try {
        $obj = Get-Content -Path $p -Raw -Encoding UTF8 | ConvertFrom-Json
        $props = @($obj.PSObject.Properties | ForEach-Object { $_.Name })
        $lRam = if ($props -contains 'LaunchRam' -and $obj.LaunchRam) { [string]$obj.LaunchRam } else { 'keep' }
        $lCpu = if ($props -contains 'LaunchCpu' -and $obj.LaunchCpu) { [string]$obj.LaunchCpu } else { 'keep' }
        $lNet = if ($props -contains 'LaunchNetMode' -and $obj.LaunchNetMode) { [string]$obj.LaunchNetMode } else { 'bridged' }
        return [PSCustomObject]@{
            GhostMode     = [bool]$obj.GhostMode
            ContainerPath = if ($obj.ContainerPath) { [string]$obj.ContainerPath } else { '' }
            DriveLetter   = if ($obj.DriveLetter) { [string]$obj.DriveLetter } else { 'V' }
            LaunchRam     = $lRam
            LaunchCpu     = $lCpu
            LaunchNetMode = $lNet
        }
    } catch {
        return $def
    }
}

function Save-KasaVMConfig {
    param(
        [bool]$GhostMode = $false,
        [string]$ContainerPath = '',
        [string]$DriveLetter = 'V',
        [string]$LaunchRam = '',
        [string]$LaunchCpu = '',
        [string]$LaunchNetMode = ''
    )
    $dir = Get-KasaVMConfigDir
    if ($GhostMode) {
        $ContainerPath = ''
    }
    if (-not $LaunchRam -or -not $LaunchCpu -or -not $LaunchNetMode) {
        $existing = Load-KasaVMConfig
        if (-not $LaunchRam) { $LaunchRam = $existing.LaunchRam }
        if (-not $LaunchCpu) { $LaunchCpu = $existing.LaunchCpu }
        if (-not $LaunchNetMode) { $LaunchNetMode = $existing.LaunchNetMode }
    }
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $data = [PSCustomObject]@{
        GhostMode     = $GhostMode
        ContainerPath = $ContainerPath
        DriveLetter   = $DriveLetter
        LaunchRam     = $LaunchRam
        LaunchCpu     = $LaunchCpu
        LaunchNetMode = $LaunchNetMode
        UpdatedAt     = (Get-Date).ToString('o')
    }
    $data | ConvertTo-Json | Set-Content -Path (Get-KasaVMConfigPath) -Encoding UTF8
}

function Wipe-KasaVMConfig {
    $dir = Get-KasaVMConfigDir
    if (Test-Path $dir) {
        Get-ChildItem -Path $dir -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object {
            Invoke-SecureWipeFile -FilePath $_.FullName
        }
        Remove-Item -Path $dir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Invoke-SecureWipeFile {
    param([Parameter(Mandatory = $true)][string]$FilePath)
    if (-not (Test-Path $FilePath)) { return }
    try {
        $fi = Get-Item -LiteralPath $FilePath -Force
        $len = [int64]$fi.Length
        if ($len -gt 0) {
            $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
            $fs = [System.IO.File]::Open($FilePath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
            try {
                $chunkSize = 1048576
                $maxEdge = [Math]::Min($len, [int64](16 * 1048576))
                $buf = New-Object byte[] $chunkSize

                # Overwrite head (up to 16 MB)
                $pos = [int64]0
                while ($pos -lt $maxEdge) {
                    $toWrite = [int][Math]::Min($chunkSize, $maxEdge - $pos)
                    $rng.GetBytes($buf)
                    $fs.Seek($pos, [System.IO.SeekOrigin]::Begin) | Out-Null
                    $fs.Write($buf, 0, $toWrite)
                    $pos += $toWrite
                }

                # Overwrite tail (last 16 MB — covers VeraCrypt backup header)
                if ($len -gt $maxEdge) {
                    $tailStart = $len - $maxEdge
                    $pos = $tailStart
                    while ($pos -lt $len) {
                        $toWrite = [int][Math]::Min($chunkSize, $len - $pos)
                        $rng.GetBytes($buf)
                        $fs.Seek($pos, [System.IO.SeekOrigin]::Begin) | Out-Null
                        $fs.Write($buf, 0, $toWrite)
                        $pos += $toWrite
                    }
                }
                $fs.Flush()
            } finally {
                $fs.Dispose()
                $rng.Dispose()
            }
        }
        Remove-Item -LiteralPath $FilePath -Force
    } catch {
        Remove-Item -LiteralPath $FilePath -Force -ErrorAction SilentlyContinue
    }
}

function Install-KasaVMEngines {
    $paths = Get-KasaVMPaths
    $cmds = @()
    if (-not $paths.VeraCryptInstalled) {
        $cmds += 'winget install --id IDRIX.VeraCrypt --exact --accept-source-agreements --accept-package-agreements'
    }
    if (-not $paths.VirtualBoxInstalled) {
        $cmds += 'winget install --id Oracle.VirtualBox --exact --accept-source-agreements --accept-package-agreements'
    }
    if ($cmds.Count -eq 0) {
        return 'VeraCrypt ve VirtualBox zaten kurulu.'
    }
    $joined = ($cmds -join '; ') + '; Write-Host ""; Write-Host "Kurulum tamamlandi!" -ForegroundColor Green; pause'
    Start-Process -FilePath 'powershell.exe' -Verb RunAs -Wait -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"$joined`""
    return 'Kurulum penceresi tamamlandı.'
}

function New-EncryptedContainer {
    param(
        [Parameter(Mandatory = $true)][string]$ContainerPath,
        [Parameter(Mandatory = $true)][int]$SizeGB,
        [Parameter(Mandatory = $true)][string]$Password,
        [string]$KeyfilePath = ''
    )
    $paths = Get-KasaVMPaths
    if (-not $paths.VeraCryptFormatExe) {
        throw 'VeraCrypt Format.exe bulunamadı. Lütfen önce VeraCrypt kurun.'
    }
    if ($Password.Length -lt 6) {
        throw 'Ana parola en az 6 karakter olmalıdır.'
    }
    if (Test-Path $ContainerPath) {
        throw "Bu yolda zaten bir kasa dosyası var: $ContainerPath"
    }
    $parentDir = Split-Path -Path $ContainerPath -Parent
    if ($parentDir -and -not (Test-Path $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    $argList = @(
        '/create', "`"$ContainerPath`"",
        '/size', "$($SizeGB)G",
        '/password', "`"$Password`"",
        '/encryption', 'AES',
        '/hash', 'sha512',
        '/filesystem', 'NTFS',
        '/dynamic',
        '/quick',
        '/silent',
        '/force'
    )
    if ($KeyfilePath -and (Test-Path $KeyfilePath)) {
        $argList += @('/keyfile', "`"$KeyfilePath`"")
    }

    $p = Start-Process -FilePath $paths.VeraCryptFormatExe -ArgumentList $argList -Wait -PassThru -NoNewWindow
    if ($p.ExitCode -ne 0 -or -not (Test-Path $ContainerPath)) {
        throw "VeraCrypt şifreli konteyner oluşturulamadı (Çıkış kodu: $($p.ExitCode))."
    }
    return $ContainerPath
}

function Mount-EncryptedContainer {
    param(
        [Parameter(Mandatory = $true)][string]$ContainerPath,
        [Parameter(Mandatory = $true)][string]$DriveLetter,
        [Parameter(Mandatory = $true)][string]$Password,
        [string]$KeyfilePath = ''
    )
    $paths = Get-KasaVMPaths
    if (-not $paths.VeraCryptExe) {
        throw 'VeraCrypt.exe bulunamadı. Lütfen önce VeraCrypt kurun.'
    }
    if (-not (Test-Path $ContainerPath)) {
        throw "Kasa dosyası bulunamadı: $ContainerPath"
    }
    $letter = $DriveLetter.Substring(0, 1).ToUpper()
    if (Test-Path "$($letter):\") {
        throw "$($letter):\ sürücüsü zaten kullanımda. Başka bir harf seçin."
    }

    $argList = @(
        '/v', "`"$ContainerPath`"",
        '/l', $letter,
        '/p', "`"$Password`"",
        '/m', 'rm',
        '/q',
        '/s'
    )
    if ($KeyfilePath -and (Test-Path $KeyfilePath)) {
        $argList += @('/k', "`"$KeyfilePath`"")
    }

    $p = Start-Process -FilePath $paths.VeraCryptExe -ArgumentList $argList -Wait -PassThru -NoNewWindow
    Start-Sleep -Milliseconds 400
    if ($p.ExitCode -ne 0 -or -not (Test-Path "$($letter):\")) {
        throw 'Kasa açılamadı! Parola, anahtar dosyası veya sürücü harfini kontrol edin.'
    }
    return "$($letter):\"
}

function Dismount-EncryptedContainer {
    param([Parameter(Mandatory = $true)][string]$DriveLetter)
    $paths = Get-KasaVMPaths
    $letter = $DriveLetter.Substring(0, 1).ToUpper()
    if (-not (Test-Path "$($letter):\")) { return $true }

    # Release VirtualBox background service handle if holding files inside the encrypted drive
    Get-Process -Name 'VBoxSVC', 'VBoxSDS' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 400

    if ($paths.VeraCryptExe) {
        $p = Start-Process -FilePath $paths.VeraCryptExe -ArgumentList @('/d', $letter, '/q', '/s', '/f') -Wait -PassThru -NoNewWindow
        Start-Sleep -Milliseconds 400
    }
    return (-not (Test-Path "$($letter):\"))
}

function Invoke-VBoxManage {
    param(
        [Parameter(Mandatory = $true)][string]$VBoxManageExe,
        [Parameter(Mandatory = $true)][string[]]$Arguments
    )
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $output = & $VBoxManageExe @Arguments 2>&1
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEap
    }
    if ($code -ne 0) {
        $errText = ($output | Out-String).Trim()
        throw "VBoxManage hatası (ExitCode $code): $errText"
    }
    return $output
}

function Get-ActiveBridgedAdapter {
    param([Parameter(Mandatory = $true)][string]$VBoxManageExe)
    try {
        $lines = Invoke-VBoxManage -VBoxManageExe $VBoxManageExe -Arguments @('list', 'bridgedifs')
    } catch {
        return $null
    }
    $adapters = New-Object System.Collections.Generic.List[object]
    $curName = ''; $curIp = ''; $curStatus = ''
    foreach ($line in $lines) {
        $s = [string]$line
        if ($s -match '^Name:\s+(.+)$') {
            if ($curName) {
                $adapters.Add([PSCustomObject]@{ Name = $curName; IP = $curIp; Status = $curStatus })
            }
            $curName = $Matches[1].Trim(); $curIp = ''; $curStatus = ''
        } elseif ($s -match '^IPAddress:\s+(.+)$') {
            $curIp = $Matches[1].Trim()
        } elseif ($s -match '^Status:\s+(.+)$') {
            $curStatus = $Matches[1].Trim()
        }
    }
    if ($curName) {
        $adapters.Add([PSCustomObject]@{ Name = $curName; IP = $curIp; Status = $curStatus })
    }

    $preferred = $adapters | Where-Object {
        $_.Status -eq 'Up' -and
        $_.Name -notmatch 'Hyper-V|Virtual|Loopback|TAP|VPN|WSL' -and
        $_.IP -and $_.IP -ne '0.0.0.0' -and $_.IP -notlike '169.254.*'
    } | Select-Object -First 1
    if ($null -ne $preferred) { return $preferred.Name }

    $fallback = $adapters | Where-Object {
        $_.Status -eq 'Up' -and $_.Name -notmatch 'Hyper-V|Virtual|Loopback|TAP|VPN|WSL'
    } | Select-Object -First 1
    if ($null -ne $fallback) { return $fallback.Name }
    return $null
}

function Initialize-VirtualMachine {
    param(
        [Parameter(Mandatory = $true)][string]$DriveLetter,
        [int]$RamMB = 8192,
        [int]$CpuCount = 4,
        [int]$DiskGB = 50,
        [string]$IsoPath = ''
    )
    $paths = Get-KasaVMPaths
    if (-not $paths.VBoxManageExe) {
        throw 'VirtualBox (VBoxManage.exe) bulunamadı.'
    }
    $letter = $DriveLetter.Substring(0, 1).ToUpper()
    $root = "$($letter):\"
    if (-not (Test-Path $root)) {
        throw "$root şifreli sürücüsü bağlı değil."
    }

    $vboxHome = Join-Path $root 'vbox-home'
    $machinesDir = Join-Path $root 'Machines'
    $sharedDir = Join-Path $root 'PaylasilanDosyalar'
    New-Item -ItemType Directory -Path $vboxHome, $machinesDir, $sharedDir -Force | Out-Null

    $env:VBOX_USER_HOME = $vboxHome
    $vbm = $paths.VBoxManageExe

    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('setproperty', 'machinefolder', $machinesDir) | Out-Null
    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('createvm', '--name', 'KasaVM', '--ostype', 'Windows11_64', '--basefolder', $machinesDir, '--register') | Out-Null

    $bridgeIf = Get-ActiveBridgedAdapter -VBoxManageExe $vbm
    $vmArgs = @(
        'modifyvm', 'KasaVM',
        '--memory', "$RamMB",
        '--cpus', "$CpuCount",
        '--graphicscontroller', 'vboxsvga',
        '--accelerate3d', 'on',
        '--vram', '256',
        '--firmware', 'efi',
        '--tpm-type', '2.0',
        '--paravirtprovider', 'hyperv',
        '--hwvirtex', 'on',
        '--nestedpaging', 'on',
        '--largepages', 'on',
        '--vtxvpid', 'on',
        '--ioapic', 'on',
        '--pae', 'on',
        '--hpet', 'on',
        '--mouse', 'usbtablet',
        '--clipboard-mode', 'bidirectional',
        '--draganddrop', 'bidirectional',
        '--boot1', 'dvd',
        '--boot2', 'disk',
        '--audio-driver', 'dsound',
        '--audio-out', 'on'
    )
    if ($bridgeIf) {
        $vmArgs += @('--nic1', 'bridged', '--bridgeadapter1', $bridgeIf)
    } else {
        $vmArgs += @('--nic1', 'nat')
    }
    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments $vmArgs | Out-Null

    $vdiPath = Join-Path $machinesDir 'KasaVM\KasaVM.vdi'
    $sizeMB = $DiskGB * 1024
    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('createmedium', 'disk', '--filename', $vdiPath, '--size', "$sizeMB", '--variant', 'Standard') | Out-Null

    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('storagectl', 'KasaVM', '--name', 'SATA', '--add', 'sata', '--controller', 'IntelAhci', '--portcount', '2', '--hostiocache', 'on') | Out-Null
    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('storageattach', 'KasaVM', '--storagectl', 'SATA', '--port', '0', '--device', '0', '--type', 'hdd', '--medium', $vdiPath, '--nonrotational', 'on', '--discard', 'on') | Out-Null
    if ($IsoPath -and (Test-Path $IsoPath)) {
        Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('storageattach', 'KasaVM', '--storagectl', 'SATA', '--port', '1', '--device', '0', '--type', 'dvddrive', '--medium', $IsoPath) | Out-Null
    } else {
        Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('storageattach', 'KasaVM', '--storagectl', 'SATA', '--port', '1', '--device', '0', '--type', 'dvddrive', '--medium', 'emptydrive') | Out-Null
    }
    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('sharedfolder', 'add', 'KasaVM', '--name', 'KasaPaylasim', '--hostpath', $sharedDir, '--automount') | Out-Null
    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('setextradata', 'global', 'GUI/MaxGuestResolution', 'any') | Out-Null
    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('setextradata', 'KasaVM', 'GUI/AutoresizeGuest', 'true') | Out-Null
    Set-KasaVMCustomVideoModes -VBoxManageExe $vbm -VBoxFileRaw '' | Out-Null

    return $true
}

function Set-KasaVMCustomVideoModes {
    param(
        [Parameter(Mandatory = $true)][string]$VBoxManageExe,
        [string]$VBoxFileRaw = ''
    )
    $modes = @(
        '1280x864x32',
        '1366x768x32',
        '1368x768x32',
        '1400x864x32',
        '1400x900x32',
        '1400x920x32',
        '1440x864x32',
        '1440x900x32',
        '1440x920x32',
        '1536x864x32',
        '1536x900x32',
        '1536x920x32',
        '1600x864x32',
        '1600x900x32',
        '1600x920x32',
        '1920x920x32'
    )
    $changed = $false
    for ($i = 0; $i -lt $modes.Count; $i++) {
        $key = "CustomVideoMode$($i + 1)"
        $val = $modes[$i]
        $pattern = 'name="' + [regex]::Escape($key) + '"\s+value="' + [regex]::Escape($val) + '"'
        if (-not $VBoxFileRaw -or ($VBoxFileRaw -notmatch $pattern)) {
            try {
                Invoke-VBoxManage -VBoxManageExe $VBoxManageExe -Arguments @('setextradata', 'KasaVM', $key, $val) | Out-Null
                $changed = $true
            } catch {}
        }
    }
    return $changed
}

function Optimize-KasaVMSettings {
    param(
        [Parameter(Mandatory = $true)][string]$DriveLetter,
        [int]$RamMB = 0,
        [int]$CpuCount = 0,
        [string]$NetworkMode = ''
    )
    $paths = Get-KasaVMPaths
    if (-not $paths.VBoxManageExe) { return }
    $letter = $DriveLetter.Substring(0, 1).ToUpper()
    $root = "$($letter):\"
    $machinesDir = Join-Path $root 'Machines'
    $vboxHome = Join-Path $root 'vbox-home'
    $sharedDir = Join-Path $root 'PaylasilanDosyalar'
    $env:VBOX_USER_HOME = $vboxHome
    $vbm = $paths.VBoxManageExe

    # Adapt drive letter in VirtualBox.xml when kasa.hc is mounted on a different drive letter (e.g. another PC)
    $vboxXml = Join-Path $vboxHome 'VirtualBox.xml'
    $xmlRaw = ''
    if (Test-Path $vboxXml) {
        try {
            $xmlRaw = [System.IO.File]::ReadAllText($vboxXml, [System.Text.Encoding]::UTF8)
            $expectedSrc = "src=`"$($letter):\Machines\KasaVM\KasaVM.vbox`""
            $updatedXml = [regex]::Replace($xmlRaw, 'src="[A-Za-z]:\\Machines\\KasaVM\\KasaVM\.vbox"', $expectedSrc)
            if ($updatedXml -ne $xmlRaw) {
                [System.IO.File]::WriteAllText($vboxXml, $updatedXml, (New-Object System.Text.UTF8Encoding($false)))
                $xmlRaw = $updatedXml
            }
        } catch {}
    }

    $didChange = $false
    try {
        if ($xmlRaw -notmatch [regex]::Escape("defaultMachineFolder=`"$machinesDir`"")) {
            Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('setproperty', 'machinefolder', $machinesDir) | Out-Null
            $didChange = $true
        }
        if ($xmlRaw -notmatch 'name="GUI/MaxGuestResolution"') {
            Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('setextradata', 'global', 'GUI/MaxGuestResolution', 'any') | Out-Null
            $didChange = $true
        }
    } catch {}

    try {
        $info = (Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('showvminfo', 'KasaVM', '--machinereadable')) | Out-String
        if ($info -match 'VMState="(poweroff|aborted)"') {
            $curMem = if ($info -match '(?m)^memory=(\d+)') { [int]$Matches[1] } else { 0 }
            $curCpus = if ($info -match '(?m)^cpus=(\d+)') { [int]$Matches[1] } else { 0 }
            $curVram = if ($info -match '(?m)^vram=(\d+)') { [int]$Matches[1] } else { 0 }
            $curAccel = if ($info -match '(?m)^accelerate3d="([^"]+)"') { $Matches[1] } else { 'off' }
            $curNic1 = if ($info -match '(?m)^nic1="([^"]+)"') { $Matches[1] } else { '' }
            $curBridge = if ($info -match '(?m)^bridgeadapter1="([^"]*)"') { $Matches[1] } else { '' }
            $curSfPath = if ($info -match '(?m)^SharedFolderPathMachineMapping1="([^"]*)"') { $Matches[1] } else { '' }

            $vboxFileRaw = ''
            $vboxFile = Join-Path $machinesDir 'KasaVM\KasaVM.vbox'
            if (Test-Path $vboxFile) {
                $vboxFileRaw = [System.IO.File]::ReadAllText($vboxFile, [System.Text.Encoding]::UTF8)
                if ($vboxFileRaw -notmatch 'name="GUI/AutoresizeGuest"\s+value="true"') {
                    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('setextradata', 'KasaVM', 'GUI/AutoresizeGuest', 'true') | Out-Null
                    $didChange = $true
                }
                if (Set-KasaVMCustomVideoModes -VBoxManageExe $vbm -VBoxFileRaw $vboxFileRaw) {
                    $didChange = $true
                }
            }

            $modArgs = New-Object System.Collections.Generic.List[string]
            $needSeparateVram = $false
            if ($curAccel -ne 'on') {
                $modArgs.Add('--graphicscontroller'); $modArgs.Add('vboxsvga')
                $modArgs.Add('--accelerate3d'); $modArgs.Add('on')
                if ($curVram -ne 256) { $needSeparateVram = $true }
            } elseif ($curVram -ne 256) {
                $modArgs.Add('--vram'); $modArgs.Add('256')
            }

            $perfChecks = @(
                @{ Key = 'paravirtprovider'; Expected = 'hyperv'; Flag = '--paravirtprovider' },
                @{ Key = 'hwvirtex'; Expected = 'on'; Flag = '--hwvirtex' },
                @{ Key = 'nestedpaging'; Expected = 'on'; Flag = '--nestedpaging' },
                @{ Key = 'largepages'; Expected = 'on'; Flag = '--largepages' },
                @{ Key = 'vtxvpid'; Expected = 'on'; Flag = '--vtxvpid' },
                @{ Key = 'ioapic'; Expected = 'on'; Flag = '--ioapic' },
                @{ Key = 'pae'; Expected = 'on'; Flag = '--pae' },
                @{ Key = 'hpet'; Expected = 'on'; Flag = '--hpet' },
                @{ Key = 'hidpointing'; Expected = 'usbtablet'; Flag = '--mouse' }
            )
            foreach ($chk in $perfChecks) {
                $curVal = if ($info -match ("(?m)^" + [regex]::Escape($chk.Key) + '="([^"]+)"')) { $Matches[1] } else { '' }
                if ($curVal -ne $chk.Expected) {
                    $modArgs.Add($chk.Flag); $modArgs.Add($chk.Expected)
                }
            }

            if ($RamMB -gt 0) {
                $osMem = Get-CimInstance Win32_OperatingSystem
                $totalMB = [int][Math]::Floor($osMem.TotalVisibleMemorySize / 1024)
                $freeMB = [int][Math]::Floor($osMem.FreePhysicalMemory / 1024)
                $maxSafeRam = [Math]::Max(2048, [Math]::Min([int][Math]::Floor($totalMB * 0.75), $freeMB + 2048))
                $safeRam = [Math]::Max(2048, [Math]::Min($RamMB, $maxSafeRam))
                if ($safeRam -ne $curMem) {
                    $modArgs.Add('--memory'); $modArgs.Add("$safeRam")
                }
            }

            if ($CpuCount -gt 0) {
                $maxCpus = [Math]::Max(1, [Environment]::ProcessorCount)
                $safeCpu = [Math]::Max(1, [Math]::Min($CpuCount, $maxCpus))
                if ($safeCpu -ne $curCpus) {
                    $modArgs.Add('--cpus'); $modArgs.Add("$safeCpu")
                }
            }

            if ($NetworkMode -eq 'bridged') {
                $bridgeIf = Get-ActiveBridgedAdapter -VBoxManageExe $vbm
                if ($bridgeIf) {
                    if ($curNic1 -ne 'bridged' -or $curBridge -ne $bridgeIf) {
                        $modArgs.Add('--nic1'); $modArgs.Add('bridged')
                        $modArgs.Add('--bridgeadapter1'); $modArgs.Add($bridgeIf)
                    }
                } elseif ($curNic1 -ne 'nat') {
                    $modArgs.Add('--nic1'); $modArgs.Add('nat')
                }
            } elseif ($NetworkMode -eq 'nat' -and $curNic1 -ne 'nat') {
                $modArgs.Add('--nic1'); $modArgs.Add('nat')
            }

            if ($modArgs.Count -gt 0) {
                $fullArgs = @('modifyvm', 'KasaVM') + $modArgs.ToArray()
                Invoke-VBoxManage -VBoxManageExe $vbm -Arguments $fullArgs | Out-Null
                if ($needSeparateVram) {
                    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('modifyvm', 'KasaVM', '--vram', '256') | Out-Null
                }
                $didChange = $true
            }

            if ($vboxFileRaw -and ($vboxFileRaw -notmatch 'name="SATA"[^>]*useHostIOCache="true"')) {
                try {
                    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('storagectl', 'KasaVM', '--name', 'SATA', '--hostiocache', 'on') | Out-Null
                    $didChange = $true
                } catch {}
            }

            $curNonRot = if ($info -match '(?m)^"SATA-nonrotational-0-0"="([^"]+)"') { $Matches[1] } else { 'off' }
            $curDiscard = if ($info -match '(?m)^"SATA-discard-0-0"="([^"]+)"') { $Matches[1] } else { 'off' }
            if ($curNonRot -ne 'on' -or $curDiscard -ne 'on') {
                try {
                    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('storageattach', 'KasaVM', '--storagectl', 'SATA', '--port', '0', '--device', '0', '--nonrotational', 'on', '--discard', 'on') | Out-Null
                    $didChange = $true
                } catch {}
            }

            if ((Test-Path $sharedDir) -and ($curSfPath -ne $sharedDir)) {
                try { Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('sharedfolder', 'remove', 'KasaVM', '--name', 'KasaPaylasim') | Out-Null } catch {}
                try { Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('sharedfolder', 'add', 'KasaVM', '--name', 'KasaPaylasim', '--hostpath', $sharedDir, '--automount') | Out-Null } catch {}
                $didChange = $true
            }
        }
    } catch {}

    if ($didChange) {
        Start-Sleep -Milliseconds 450
    }
}

function Set-KasaVMLiveResolution {
    param(
        [Parameter(Mandatory = $true)][string]$DriveLetter,
        [Parameter(Mandatory = $true)][int]$Width,
        [Parameter(Mandatory = $true)][int]$Height
    )
    $paths = Get-KasaVMPaths
    if (-not $paths.VBoxManageExe) { throw 'VBoxManage.exe bulunamadı.' }
    $letter = $DriveLetter.Substring(0, 1).ToUpper()
    $env:VBOX_USER_HOME = "$($letter):\vbox-home"
    $vbm = $paths.VBoxManageExe
    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('setextradata', 'KasaVM', 'GUI/LastGuestSizeHint', "$Width,$Height") | Out-Null
    Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('controlvm', 'KasaVM', 'setvideomodehint', "$Width", "$Height", '32') | Out-Null
    return $true
}

function Invoke-KasaVMCommand {
    param(
        [Parameter(Mandatory = $true)][string]$DriveLetter,
        [Parameter(Mandatory = $true)][string]$Action
    )
    $paths = Get-KasaVMPaths
    if (-not $paths.VBoxManageExe) { throw 'VBoxManage.exe bulunamadı.' }
    $letter = $DriveLetter.Substring(0, 1).ToUpper()
    $env:VBOX_USER_HOME = "$($letter):\vbox-home"
    $vbm = $paths.VBoxManageExe

    switch ($Action) {
        'savestate' {
            Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('controlvm', 'KasaVM', 'savestate') | Out-Null
        }
        'poweroff' {
            Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('controlvm', 'KasaVM', 'poweroff') | Out-Null
        }
        'ejectiso' {
            Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('storageattach', 'KasaVM', '--storagectl', 'SATA', '--port', '1', '--device', '0', '--type', 'dvddrive', '--medium', 'emptydrive') | Out-Null
        }
        'guestadditions' {
            if (-not $paths.GuestAdditionsIso -or -not (Test-Path $paths.GuestAdditionsIso)) {
                throw 'VBoxGuestAdditions.iso bulunamadı.'
            }
            Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('storageattach', 'KasaVM', '--storagectl', 'SATA', '--port', '1', '--device', '0', '--type', 'dvddrive', '--medium', $paths.GuestAdditionsIso) | Out-Null
        }
    }
}

function Destroy-EncryptedContainer {
    param(
        [Parameter(Mandatory = $true)][string]$ContainerPath,
        [string]$DriveLetter = ''
    )
    if ($DriveLetter) {
        Dismount-EncryptedContainer -DriveLetter $DriveLetter | Out-Null
    }
    if (Test-Path $ContainerPath) {
        Invoke-SecureWipeFile -FilePath $ContainerPath
        $parent = Split-Path -Path $ContainerPath -Parent
        if ($parent -and (Test-Path $parent)) {
            $remaining = Get-ChildItem -Path $parent -Force -ErrorAction SilentlyContinue
            if (-not $remaining) {
                Remove-Item -Path $parent -Force -ErrorAction SilentlyContinue
            }
        }
    }
    Wipe-KasaVMConfig
    return $true
}
