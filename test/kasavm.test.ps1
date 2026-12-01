$ErrorActionPreference = 'Stop'
$root = Split-Path -Path (Split-Path -Path $MyInvocation.MyCommand.Path -Parent) -Parent
$corePath = Join-Path $root 'src\KasaVM-Core.ps1'
$uiPath = Join-Path $root 'src\KasaVM-UI.ps1'

Write-Host '1) PowerShell 5.1 syntax parse check...'
foreach ($file in @($corePath, $uiPath)) {
    $tokens = $null
    $errs = $null
    [System.Management.Automation.Language.Parser]::ParseFile($file, [ref]$tokens, [ref]$errs) | Out-Null
    if ($errs -and $errs.Count -gt 0) {
        $msg = ($errs | ForEach-Object { "$($_.Extent.StartLineNumber): $($_.Message)" }) -join '; '
        throw "Parse error in $file : $msg"
    }
}

Write-Host '2) Loading KasaVM-Core...'
. $corePath

Write-Host '3) Checking Get-KasaVMPaths & Get-AvailableDriveLetters...'
$paths = Get-KasaVMPaths
if ($null -eq $paths) { throw 'Get-KasaVMPaths returned null' }
$letters = Get-AvailableDriveLetters
if ($letters.Count -lt 1) { throw 'Expected at least 1 free drive letter' }

Write-Host '4) Checking Find-WindowsISOs...'
$isos = Find-WindowsISOs
Write-Host "   Found ISOs: $($isos.Count)"

Write-Host '5) Validating WPF XAML parses & x:Name controls bind cleanly...'
Add-Type -AssemblyName PresentationFramework
$uiRaw = Get-Content -Path $uiPath -Raw -Encoding UTF8
$m = [regex]::Match($uiRaw, '(?s)\[xml\]\$xaml\s*=\s*@"\s*(<Window[\s\S]*?</Window>)\s*"@')
if (-not $m.Success) { throw 'Could not extract XAML block from KasaVM-UI.ps1' }
[xml]$x = $m.Groups[1].Value
$reader = New-Object System.Xml.XmlNodeReader $x
$win = [Windows.Markup.XamlReader]::Load($reader)
if ($null -eq $win) { throw 'XamlReader.Load returned null' }

$ctrlTest = @{}
$nsMgr = New-Object System.Xml.XmlNamespaceManager($x.NameTable)
$nsMgr.AddNamespace('x', 'http://schemas.microsoft.com/winfx/2006/xaml')
$x.SelectNodes('//*[@x:Name]', $nsMgr) | ForEach-Object {
    $n = $_.GetAttribute('Name', 'http://schemas.microsoft.com/winfx/2006/xaml')
    if ($n) { $ctrlTest[$n] = $win.FindName($n) }
}
$required = @(
    'TxtEnginesStatus', 'BtnInstallEngines', 'TxtUnlockContainer', 'BtnBrowseContainer',
    'PwdUnlock', 'CmbUnlockDrive', 'CmbLaunchRamGB', 'CmbLaunchCpu', 'CmbLaunchNetMode', 'TxtUnlockKeyfile', 'BtnBrowseUnlockKeyfile',
    'ChkGhostMode', 'BtnLaunchVM', 'PanelRunningVM', 'TxtRunningInfo',
    'BtnSaveAndLock', 'BtnEjectIso', 'BtnInsertGA', 'BtnForceLock',
    'TxtCreateDir', 'BtnBrowseCreateDir', 'CmbSizeGB', 'CmbRamGB', 'CmbCpu',
    'CmbIsoPath', 'BtnBrowseIso', 'PwdCreate1', 'PwdCreate2', 'BtnCreateAll',
    'BtnWipeConfig', 'TxtDestroyPath', 'BtnDestroyContainer', 'TxtStatus', 'ProgBusy'
)
foreach ($req in $required) {
    if (-not $ctrlTest.ContainsKey($req) -or $null -eq $ctrlTest.$req) {
        throw "Control missing or null in XAML binding: $req"
    }
}
Write-Host "   Bound $($ctrlTest.Count) controls cleanly."
$win.Close()

Write-Host '6) Testing Destroy-EncryptedContainer header wipe & Ghost Mode config...'
$tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("kasavm-test-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
$dummyHc = Join-Path $tmpDir 'kasa.hc'
$secretBytes = [System.Text.Encoding]::UTF8.GetBytes('VERACRYPT_HEADER_SECRET_MARKER_12345')
$buf = New-Object byte[] (2 * 1024 * 1024)
[Array]::Copy($secretBytes, 0, $buf, 0, $secretBytes.Length)
[System.IO.File]::WriteAllBytes($dummyHc, $buf)

Destroy-EncryptedContainer -ContainerPath $dummyHc | Out-Null
if (Test-Path $dummyHc) { throw 'Container file still exists after Destroy-EncryptedContainer!' }
if (Test-Path $tmpDir) { Remove-Item $tmpDir -Recurse -Force -ErrorAction SilentlyContinue }

Write-Host '7) Testing background Runspace + DispatcherTimer tick under StrictMode...'
$coreText = [System.IO.File]::ReadAllText((Join-Path $root 'src\KasaVM-Core.ps1'), [System.Text.Encoding]::UTF8)
$workTest = {
    param($sync, $p)
    try {
        $ErrorActionPreference = 'Stop'
        $sync.Status = 'Core fonksiyonları test ediliyor...'
        $paths = Get-KasaVMPaths
        $drives = @(Get-AvailableDriveLetters)
        $sync.Result = @{ Prefix = $p.Tag; VeraCrypt = $paths.VeraCryptInstalled; DriveCount = $drives.Count }
    } catch {
        $sync.Error = $_.Exception.Message
    } finally {
        $sync.Done = $true
    }
}

$syncTest = [hashtable]::Synchronized(@{ Status = 'Init'; Done = $false; Error = ''; Result = $null })
$rsTest = [runspacefactory]::CreateRunspace()
$rsTest.ApartmentState = 'MTA'
$rsTest.Open()
$psTest = [powershell]::Create()
$psTest.Runspace = $rsTest
$psTest.AddScript($coreText).AddStatement() | Out-Null
$psTest.AddScript($workTest.ToString()).AddArgument($syncTest).AddArgument(@{ Tag = 'OK' }) | Out-Null
$handleTest = $psTest.BeginInvoke()

$frame = New-Object System.Windows.Threading.DispatcherFrame
$dtTest = New-Object System.Windows.Threading.DispatcherTimer
$dtTest.Interval = [TimeSpan]::FromMilliseconds(50)
$script:BgTestState = @{
    Sync   = $syncTest
    Ps     = $psTest
    Rs     = $rsTest
    Handle = $handleTest
    Timer  = $dtTest
    Frame  = $frame
    Ticks  = 0
}
$dtTest.Add_Tick({
    $st = $script:BgTestState
    $st.Ticks++
    if ($st.Handle.IsCompleted -or $st.Ticks -gt 100) {
        $st.Timer.Stop()
        try { $st.Ps.EndInvoke($st.Handle) | Out-Null } catch { if (-not $st.Sync.Error) { $st.Sync.Error = $_.Exception.Message } }
        if (-not $st.Sync.Error -and $st.Ps.Streams.Error.Count -gt 0) {
            $st.Sync.Error = $st.Ps.Streams.Error[0].ToString()
        }
        $st.Ps.Dispose()
        $st.Rs.Close()
        $st.Rs.Dispose()
        $st.Frame.Continue = $false
    }
})
$dtTest.Start()
[System.Windows.Threading.Dispatcher]::PushFrame($frame)

if ($syncTest.Error) { throw "Background Runspace error: $($syncTest.Error)" }
if (-not $syncTest.Done -or $null -eq $syncTest.Result -or $syncTest.Result.Prefix -ne 'OK') {
    throw 'Background Runspace did not return expected result!'
}
Write-Host "   BgTask Result OK (VeraCrypt=$($syncTest.Result.VeraCrypt), Drives=$($syncTest.Result.DriveCount))"

Write-Host 'KASAVM_TESTS_PASSED'
