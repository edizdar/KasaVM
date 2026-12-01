Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms

$scriptDir = Split-Path -Path $MyInvocation.MyCommand.Path -Parent
$corePath = Join-Path $scriptDir 'KasaVM-Core.ps1'
. $corePath

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="KasaVM — Güvenli Kasa ve C: Diski Büyütme Aracı"
        Width="760" Height="640" MinWidth="680" MinHeight="560"
        WindowStartupLocation="CenterScreen"
        Background="#070B14" Foreground="#F1F5F9" FontFamily="Segoe UI">
  <Window.Resources>
    <Style TargetType="TextBox">
      <Setter Property="Background" Value="#0F172A"/>
      <Setter Property="Foreground" Value="#F1F5F9"/>
      <Setter Property="BorderBrush" Value="#334155"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="8,6"/>
      <Setter Property="FontSize" Value="13"/>
    </Style>
    <Style TargetType="PasswordBox">
      <Setter Property="Background" Value="#0F172A"/>
      <Setter Property="Foreground" Value="#F1F5F9"/>
      <Setter Property="BorderBrush" Value="#334155"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="8,6"/>
      <Setter Property="FontSize" Value="13"/>
    </Style>
    <Style TargetType="ComboBox">
      <Setter Property="Background" Value="#0F172A"/>
      <Setter Property="Foreground" Value="#0F172A"/>
      <Setter Property="Padding" Value="6,5"/>
      <Setter Property="FontSize" Value="13"/>
    </Style>
    <Style TargetType="CheckBox">
      <Setter Property="Foreground" Value="#CBD5E1"/>
      <Setter Property="FontSize" Value="12.5"/>
    </Style>
    <Style TargetType="Button">
      <Setter Property="Background" Value="#1E293B"/>
      <Setter Property="Foreground" Value="#F1F5F9"/>
      <Setter Property="BorderBrush" Value="#334155"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="12,7"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="Cursor" Value="Hand"/>
    </Style>
  </Window.Resources>

  <Grid Margin="18">
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <Border Grid.Row="0" Background="#0F172A" BorderBrush="#1E293B" BorderThickness="1" CornerRadius="10" Padding="14" Margin="0,0,0,12">
      <StackPanel>
        <TextBlock Text="📦 KasaVM Güvenli Boyut Büyütme (Veri Kaybı Olmadan)" FontSize="17" FontWeight="Bold" Foreground="#38BDF8"/>
        <TextBlock Text="Mevcut Windows ayarlarınız, programlarınız ve dosyalarınız birebir korunarak daha büyük dinamik kasaya aktarılır. Eski kasa dosyası silinmez; yedek adıyla saklanır." TextWrapping="Wrap" FontSize="12" Foreground="#94A3B8" Margin="0,4,0,0"/>
      </StackPanel>
    </Border>

    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto">
      <StackPanel Margin="2">
        <TextBlock Text="Mevcut Şifreli Kasa Dosyası (.hc)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
        <Grid Margin="0,0,0,10">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="Auto"/>
          </Grid.ColumnDefinitions>
          <TextBox x:Name="TxtContainerPath" Text="E:\KasaVM\kasa.hc"/>
          <Button x:Name="BtnBrowse" Grid.Column="1" Content="📁 Gözat" Margin="8,0,0,0"/>
        </Grid>

        <Grid Margin="0,0,0,10">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="12"/>
            <ColumnDefinition Width="*"/>
          </Grid.ColumnDefinitions>
          <StackPanel Grid.Column="0">
            <TextBlock Text="Yeni Dinamik Kasa Tavanı (.hc)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
            <ComboBox x:Name="CmbNewVaultGB">
              <ComboBoxItem Content="120 GB"/>
              <ComboBoxItem Content="150 GB"/>
              <ComboBoxItem Content="200 GB"/>
              <ComboBoxItem Content="250 GB" IsSelected="True"/>
              <ComboBoxItem Content="350 GB"/>
              <ComboBoxItem Content="500 GB"/>
            </ComboBox>
          </StackPanel>
          <StackPanel Grid.Column="2">
            <TextBlock Text="Yeni Sanal C: Diski Tavanı (VDI)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
            <ComboBox x:Name="CmbNewVdiGB">
              <ComboBoxItem Content="100 GB"/>
              <ComboBoxItem Content="120 GB"/>
              <ComboBoxItem Content="150 GB"/>
              <ComboBoxItem Content="200 GB" IsSelected="True"/>
              <ComboBoxItem Content="300 GB"/>
              <ComboBoxItem Content="400 GB"/>
            </ComboBox>
          </StackPanel>
        </Grid>
        <TextBlock Text="Not: C: tavanı, kasa tavanından en az 20 GB küçük olmalıdır (PaylasilanDosyalar ve NTFS için). Dinamik olduğu için fiziksel diskinizde sadece dolu veri kadar yer kaplar." TextWrapping="Wrap" FontSize="11" Foreground="#64748B" Margin="0,0,0,10"/>

        <TextBlock x:Name="LblCurrentPwd" Text="Mevcut Kasa Parolası (V:\ zaten bağlıysa boş bırakılabilir)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
        <PasswordBox x:Name="PwdCurrent" Margin="0,0,0,8"/>

        <CheckBox x:Name="ChkSamePassword" Content="Yeni kasa için mevcut parolayı kullan" IsChecked="True" Margin="0,0,0,8"/>

        <Grid Margin="0,0,0,12">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="12"/>
            <ColumnDefinition Width="*"/>
          </Grid.ColumnDefinitions>
          <StackPanel Grid.Column="0">
            <TextBlock Text="Yeni Kasa Parolası (en az 6 karakter)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
            <PasswordBox x:Name="PwdNew1"/>
          </StackPanel>
          <StackPanel Grid.Column="2">
            <TextBlock Text="Yeni Kasa Parolası (Tekrar)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
            <PasswordBox x:Name="PwdNew2"/>
          </StackPanel>
        </Grid>

        <Button x:Name="BtnStartResize" Content="🚀 Güvenli Büyütmeyi Başlat (Eski Kasa Yedekte Kalır)" Background="#10B981" Foreground="#03150E" FontWeight="Bold" FontSize="14" Padding="14,10" Margin="0,0,0,12"/>

        <TextBlock Text="İşlem Günlüğü" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
        <TextBox x:Name="TxtLog" IsReadOnly="True" TextWrapping="Wrap" AcceptsReturn="True" VerticalScrollBarVisibility="Auto" Height="135" FontFamily="Consolas" FontSize="12" Background="#050811" Foreground="#CBD5E1"/>
      </StackPanel>
    </ScrollViewer>

    <Border Grid.Row="2" Background="#0F172A" BorderBrush="#1E293B" BorderThickness="1" CornerRadius="8" Padding="10" Margin="0,12,0,0">
      <Grid>
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="*"/>
          <ColumnDefinition Width="160"/>
        </Grid.ColumnDefinitions>
        <TextBlock x:Name="TxtStatus" Text="Hazır. İşlemden önce KasaVM'i Başlat -> Kapat ile kapatın." Foreground="#94A3B8" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
        <ProgressBar x:Name="PrgBar" Grid.Column="1" Height="14" IsIndeterminate="True" Visibility="Collapsed" Margin="10,0,0,0"/>
      </Grid>
    </Border>
  </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

$projectRoot = Split-Path -Path $scriptDir -Parent
$icoPath = Join-Path $projectRoot 'assets\kasavm.ico'
if (Test-Path $icoPath) {
    try {
        $window.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create([Uri]::new($icoPath))
    } catch {}
}

$ctrl = @{}
$nsMgr = New-Object System.Xml.XmlNamespaceManager($xaml.NameTable)
$nsMgr.AddNamespace('x', 'http://schemas.microsoft.com/winfx/2006/xaml')
$xaml.SelectNodes('//*[@x:Name]', $nsMgr) | ForEach-Object {
    $name = $_.GetAttribute('Name', 'http://schemas.microsoft.com/winfx/2006/xaml')
    if ($name) { $ctrl[$name] = $window.FindName($name) }
}

$cfg = Load-KasaVMConfig
if (-not $cfg.GhostMode -and $cfg.ContainerPath -and (Test-Path $cfg.ContainerPath)) {
    $ctrl.TxtContainerPath.Text = $cfg.ContainerPath
}

function Find-MountedKasaDrive {
    $candidates = @('V') + [char[]](68..90 | ForEach-Object { [string][char]$_ })
    foreach ($l in ($candidates | Select-Object -Unique)) {
        if (Test-Path "$($l):\Machines\KasaVM\KasaVM.vdi") { return $l }
    }
    return $null
}

function Update-PwdState {
    $mounted = Find-MountedKasaDrive
    if ($mounted) {
        $ctrl.LblCurrentPwd.Text = "Mevcut Kasa Parolası ($($mounted):\ zaten bağlı — isteğe bağlı)"
    } else {
        $ctrl.LblCurrentPwd.Text = 'Mevcut Kasa Parolası (kasa bağlı değilken zorunlu)'
    }
    $useSame = [bool]$ctrl.ChkSamePassword.IsChecked
    $needExplicitNew = (-not $useSame) -or ([bool]$mounted)
    $ctrl.PwdNew1.IsEnabled = $needExplicitNew
    $ctrl.PwdNew2.IsEnabled = $needExplicitNew
}
Update-PwdState

$ctrl.ChkSamePassword.Add_Checked({ Update-PwdState })
$ctrl.ChkSamePassword.Add_Unchecked({ Update-PwdState })

$ctrl.BtnBrowse.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Filter = 'VeraCrypt Kasa (*.hc)|*.hc|Tüm Dosyalar (*.*)|*.*'
    if ($dlg.ShowDialog() -eq 'OK') {
        $ctrl.TxtContainerPath.Text = $dlg.FileName
    }
})

$script:CoreScriptPath = $corePath
$script:BgState = $null

$ctrl.BtnStartResize.Add_Click({
    if ($null -ne $script:BgState) { return }
    Update-PwdState

    if (Get-Process -Name 'VirtualBoxVM' -ErrorAction SilentlyContinue) {
        [System.Windows.MessageBox]::Show("KasaVM hâlâ çalışıyor. Önce sanal Windows içinden Başlat -> Kapat diyerek kapatın.", 'KasaVM Açık', 'OK', 'Warning') | Out-Null
        return
    }

    $containerPath = $ctrl.TxtContainerPath.Text.Trim()
    if (-not $containerPath -or -not (Test-Path $containerPath)) {
        [System.Windows.MessageBox]::Show("Mevcut kasa dosyası bulunamadı: $containerPath", 'Dosya Bulunamadı', 'OK', 'Warning') | Out-Null
        return
    }

    $newVaultGB = [int](($ctrl.CmbNewVaultGB.SelectedItem.Content -as [string]) -replace '[^0-9]', '')
    $newVdiGB = [int](($ctrl.CmbNewVdiGB.SelectedItem.Content -as [string]) -replace '[^0-9]', '')
    if ($newVdiGB -gt ($newVaultGB - 20)) {
        [System.Windows.MessageBox]::Show("C: diski tavanı ($newVdiGB GB), kasa tavanından ($newVaultGB GB) en az 20 GB küçük olmalıdır.", 'Boyut Uyumsuzluğu', 'OK', 'Warning') | Out-Null
        return
    }

    $mountedSrc = Find-MountedKasaDrive
    $curPwd = $ctrl.PwdCurrent.Password
    if (-not $mountedSrc -and $curPwd.Length -lt 1) {
        [System.Windows.MessageBox]::Show('Kasa şu an bağlı olmadığı için mevcut kasa parolasını girmelisiniz.', 'Parola Gerekli', 'OK', 'Warning') | Out-Null
        return
    }

    $useSame = [bool]$ctrl.ChkSamePassword.IsChecked
    $pw1 = $ctrl.PwdNew1.Password
    $pw2 = $ctrl.PwdNew2.Password

    $newPwd = ''
    if ($useSame -and $curPwd.Length -ge 6) {
        $newPwd = $curPwd
    } else {
        if ($pw1.Length -lt 6 -or $pw1 -ne $pw2) {
            $hint = if ($mountedSrc) { "V:\ zaten bağlı olduğu için VeraCrypt mevcut parolayı okuyamaz; lütfen aşağıya yeni kasa parolanızı (en az 6 karakter, mevcut parolanızın aynısı da olabilir) iki kutuya yazın." } else { "Yeni kasa parolaları en az 6 karakter olmalı ve birbiriyle eşleşmelidir." }
            [System.Windows.MessageBox]::Show($hint, 'Yeni Parola Gerekli', 'OK', 'Warning') | Out-Null
            return
        }
        $newPwd = $pw1
    }

    $ctrl.BtnStartResize.IsEnabled = $false
    $ctrl.TxtLog.Clear()
    $ctrl.PwdCurrent.Password = ''
    $ctrl.PwdNew1.Password = ''
    $ctrl.PwdNew2.Password = ''
    $ctrl.PrgBar.Visibility = 'Visible'

    $sync = [hashtable]::Synchronized(@{
        Status = 'Güvenli boyut büyütme başlatılıyor...'
        Logs   = New-Object System.Collections.Generic.List[string]
        Done   = $false
        Error  = $null
        Result = $null
    })

    $work = {
        param($sync, $p)
        function Add-Log([string]$msg) {
            $ts = (Get-Date).ToString('HH:mm:ss')
            $sync.Logs.Add("[$ts] $msg")
            $sync.Status = $msg
        }

        $dstDrive = $null
        $newHcPath = $null
        $swapped = $false
        $srcMountedByUs = $false
        $srcDrive = $p.MountedSrc

        try {
            $ErrorActionPreference = 'Stop'
            if (Get-Process -Name 'VirtualBoxVM' -ErrorAction SilentlyContinue) {
                throw "KasaVM hâlâ çalışıyor. Önce sanal Windows içinden Başlat -> Kapat diyerek kapatın."
            }

            $paths = Get-KasaVMPaths
            if (-not $paths.VeraCryptInstalled -or -not $paths.VirtualBoxInstalled) {
                throw 'VeraCrypt veya VirtualBox kurulu değil.'
            }
            $vbm = $paths.VBoxManageExe

            if (-not $srcDrive) {
                $avail = Get-AvailableDriveLetters
                $srcDrive = if ($avail -contains 'V') { 'V' } else { $avail | Select-Object -First 1 }
                if (-not $srcDrive) { throw 'Boş sürücü harfi bulunamadı.' }
                Add-Log "1/9 Mevcut kasa ($($srcDrive):\) bağlanıyor..."
                Mount-EncryptedContainer -ContainerPath $p.ContainerPath -DriveLetter $srcDrive -Password $p.CurPwd | Out-Null
                $srcMountedByUs = $true
            } else {
                Add-Log "1/9 Bağlı kasa kullanılıyor: $($srcDrive):\"
            }

            $srcVdi = "$($srcDrive):\Machines\KasaVM\KasaVM.vdi"
            if (-not (Test-Path $srcVdi)) {
                throw "Kaynak sanal disk bulunamadı: $srcVdi"
            }

            $env:VBOX_USER_HOME = "$($srcDrive):\vbox-home"
            $medInfo = (& $vbm showmediuminfo disk $srcVdi 2>&1) | Out-String
            $curCapMB = if ($medInfo -match 'Capacity:\s*(\d+)\s*MBytes') { [int64]$Matches[1] } else { 0 }
            $newVdiMB = [int64]$p.NewVdiGB * 1024
            if ($curCapMB -gt 0 -and $newVdiMB -lt $curCapMB) {
                throw "Seçilen VDI boyutu ($($p.NewVdiGB) GB), mevcut disk kapasitesinden ($([math]::Round($curCapMB/1024,1)) GB) küçük olamaz."
            }

            $srcVol = Get-Volume -DriveLetter $srcDrive
            $usedBytes = [int64]($srcVol.Size - $srcVol.SizeRemaining)
            $parentDir = Split-Path -Path $p.ContainerPath -Parent
            $hostRoot = [System.IO.Path]::GetPathRoot($parentDir).Substring(0, 1)
            $hostFreeBytes = [int64](Get-Volume -DriveLetter $hostRoot).SizeRemaining
            $needBytes = $usedBytes + (8GB)
            if ($hostFreeBytes -lt $needBytes) {
                throw "$($hostRoot): sürücüsünde güvenli aktarım için yeterli boş alan yok. Gereken: ~$([math]::Round($needBytes/1GB,1)) GB, Mevcut: $([math]::Round($hostFreeBytes/1GB,1)) GB"
            }

            $newHcPath = Join-Path $parentDir ("kasa_yeni_$($p.NewVaultGB)gb.hc")
            if (Test-Path $newHcPath) {
                Add-Log 'Önceki yarım kalmış geçici kasa temizleniyor...'
                Destroy-EncryptedContainer -ContainerPath $newHcPath | Out-Null
            }

            Add-Log "2/9 Yeni dinamik kasa ($($p.NewVaultGB) GB, AES-256) oluşturuluyor..."
            New-EncryptedContainer -ContainerPath $newHcPath -SizeGB $p.NewVaultGB -Password $p.NewPwd | Out-Null

            $freeLetters = Get-AvailableDriveLetters | Where-Object { $_ -ne $srcDrive }
            $dstDrive = $freeLetters | Select-Object -Last 1
            if (-not $dstDrive) { throw 'Hedef kasa için boş sürücü harfi bulunamadı.' }

            Add-Log "3/9 Yeni kasa ($($dstDrive):\) bağlanıyor..."
            Mount-EncryptedContainer -ContainerPath $newHcPath -DriveLetter $dstDrive -Password $p.NewPwd | Out-Null

            Add-Log "4/9 Tüm sanal makine ve dosyalar ($($srcDrive):\ -> $($dstDrive):\) birebir kopyalanıyor..."
            $rcLog = Join-Path $env:TEMP 'kasavm-buyutme-robocopy.log'
            $rcArgs = @(
                "$($srcDrive):\.", "$($dstDrive):\.",
                '/E', '/COPY:DAT', '/DCOPY:T', '/R:2', '/W:2', '/MT:8', '/XJ', '/NP', '/NFL', '/NDL',
                '/XD', "$($srcDrive):\`$RECYCLE.BIN", "$($srcDrive):\System Volume Information",
                '/XF', 'pagefile.sys', 'hiberfil.sys', 'swapfile.sys',
                "/UNILOG:$rcLog"
            )
            & robocopy.exe @rcArgs | Out-Null
            $rcCode = $LASTEXITCODE
            if ($rcCode -ge 8) {
                $errLines = ''
                if (Test-Path $rcLog) {
                    $errLines = ((Get-Content $rcLog -Encoding Unicode | Where-Object { $_ -match 'HATA|ERROR|Erişim|Access' } | Select-Object -First 6) -join "`n")
                }
                throw "Dosya aktarımı başarısız (Robocopy çıkış kodu: $rcCode). Orijinal kasa değiştirilmedi.`n$errLines`nAyrıntılı günlük: $rcLog"
            }

            $dstVdi = "$($dstDrive):\Machines\KasaVM\KasaVM.vdi"
            if (-not (Test-Path $dstVdi)) {
                throw 'Kopyalama sonrası hedef KasaVM.vdi bulunamadı.'
            }
            $srcLen = (Get-Item $srcVdi).Length
            $dstLen = (Get-Item $dstVdi).Length
            if ($srcLen -ne $dstLen) {
                throw "KasaVM.vdi boyut doğrulaması uyuşmadı ($srcLen != $dstLen). Aktarım durduruldu."
            }
            Add-Log "5/9 KasaVM.vdi doğrulandı ($([math]::Round($dstLen/1GB,2)) GB)."

            $expandBatDir = "$($dstDrive):\PaylasilanDosyalar"
            if (-not (Test-Path $expandBatDir)) { New-Item -ItemType Directory -Path $expandBatDir -Force | Out-Null }
            $expandBatPath = Join-Path $expandBatDir 'C-Diskini-Genislet.bat'
            $expandBat = @'
@echo off
chcp 65001 >nul
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Lutfen bu dosyaya sag tiklayip "Yonetici olarak calistir" secin.
    pause
    exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $c=Get-Partition -DriveLetter C; $parts=Get-Partition -DiskNumber $c.DiskNumber | Sort-Object PartitionNumber; $next=$parts | Where-Object { $_.PartitionNumber -eq ($c.PartitionNumber + 1) }; $sup=Get-PartitionSupportedSize -DriveLetter C; if ($next -and $next.Type -eq 'Recovery' -and $sup.SizeMax -le ($c.Size + 100MB)) { Write-Host 'Kurtarma bolumu C: genislemesini engelliyor, kaldiriliyor...'; try { reagentc /disable | Out-Null } catch {}; Remove-Partition -InputObject $next -Confirm:$false; $sup=Get-PartitionSupportedSize -DriveLetter C }; if ($sup.SizeMax -gt ($c.Size + 50MB)) { Resize-Partition -DriveLetter C -Size $sup.SizeMax; Write-Host 'C: diski basariyla genisletildi!' -ForegroundColor Green } else { Write-Host 'C: zaten maksimum boyutta.' -ForegroundColor Yellow }; Get-Volume -DriveLetter C | Select-Object DriveLetter, @{N='BosGB';E={[math]::Round($_.SizeRemaining/1GB,2)}}, @{N='ToplamGB';E={[math]::Round($_.Size/1GB,2)}} | Format-Table -AutoSize"
pause
'@
            [System.IO.File]::WriteAllText($expandBatPath, $expandBat, (New-Object System.Text.UTF8Encoding($false)))

            Add-Log '6/9 VirtualBox arka plan servisi durduruluyor ve diskler çözülüyor...'
            Get-Process -Name 'VBoxSVC', 'VBoxSDS' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
            Start-Sleep -Milliseconds 700

            foreach ($d in @($dstDrive, $srcDrive)) {
                $pD = Start-Process -FilePath $paths.VeraCryptExe -ArgumentList @('/d', $d, '/q', '/s', '/f') -Wait -PassThru -NoNewWindow
                Start-Sleep -Milliseconds 500
                if (Test-Path "$($d):\") {
                    throw "$($d):\ sürücüsü sökülemedi (Çıkış kodu: $($pD.ExitCode)). Açık klasör/pencere varsa kapatıp tekrar deneyin."
                }
            }

            Add-Log '7/9 Eski kasa yedekleniyor ve yeni kasa devreye alınıyor...'
            $backupPath = Join-Path $parentDir 'kasa_eski_yedek.hc'
            if (Test-Path $backupPath) {
                $stamp = (Get-Date).ToString('yyyyMMdd-HHmmss')
                $backupPath = Join-Path $parentDir "kasa_eski_yedek_$stamp.hc"
            }
            $origLeaf = Split-Path -Path $p.ContainerPath -Leaf
            $backupLeaf = Split-Path -Path $backupPath -Leaf
            Rename-Item -LiteralPath $p.ContainerPath -NewName $backupLeaf -Force
            try {
                Rename-Item -LiteralPath $newHcPath -NewName $origLeaf -Force
                $swapped = $true
            } catch {
                Rename-Item -LiteralPath $backupPath -NewName $origLeaf -Force -ErrorAction SilentlyContinue
                throw
            }

            Add-Log "8/9 Yeni kasa ($($srcDrive):\) bağlanıp C: VDI $($p.NewVdiGB) GB yapılıyor..."
            Mount-EncryptedContainer -ContainerPath $p.ContainerPath -DriveLetter $srcDrive -Password $p.NewPwd | Out-Null
            $env:VBOX_USER_HOME = "$($srcDrive):\vbox-home"
            $mountedVdi = "$($srcDrive):\Machines\KasaVM\KasaVM.vdi"

            $medAfter = (& $vbm showmediuminfo disk $mountedVdi 2>&1) | Out-String
            $capNowMB = if ($medAfter -match 'Capacity:\s*(\d+)\s*MBytes') { [int64]$Matches[1] } else { 0 }
            if ($capNowMB -lt $newVdiMB) {
                Invoke-VBoxManage -VBoxManageExe $vbm -Arguments @('modifymedium', 'disk', $mountedVdi, '--resize', "$newVdiMB") | Out-Null
                $medAfter = (& $vbm showmediuminfo disk $mountedVdi 2>&1) | Out-String
            }
            if ($medAfter -notmatch "Capacity:\s*$newVdiMB\s*MBytes") {
                throw "VDI boyut artışı doğrulanamadı.`n$medAfter"
            }

            Add-Log "9/9 Sanal disk $($p.NewVdiGB) GB doğrulandı! Kasa güvenli şekilde kilitleniyor..."
            Dismount-EncryptedContainer -DriveLetter $srcDrive | Out-Null

            $sync.Result = "TAMAMLANDI! Yeni kasa: $($p.ContainerPath) ($($p.NewVaultGB) GB dinamik), yeni VDI: $($p.NewVdiGB) GB. Eski kasa yedeği: $backupPath"
        } catch {
            if (-not $swapped) {
                try {
                    if ($dstDrive -and (Test-Path "$($dstDrive):\")) {
                        $vc = (Get-KasaVMPaths).VeraCryptExe
                        if ($vc) { Start-Process -FilePath $vc -ArgumentList @('/d', $dstDrive, '/q', '/s', '/f') -Wait -NoNewWindow }
                    }
                    if ($newHcPath -and (Test-Path $newHcPath)) {
                        Destroy-EncryptedContainer -ContainerPath $newHcPath | Out-Null
                    }
                } catch {}
                if ($srcMountedByUs -and $srcDrive -and (Test-Path "$($srcDrive):\")) {
                    try { Dismount-EncryptedContainer -DriveLetter $srcDrive | Out-Null } catch {}
                }
            }
            $sync.Error = $_.Exception.Message
        } finally {
            $sync.Done = $true
        }
    }

    $coreText = [System.IO.File]::ReadAllText($script:CoreScriptPath, [System.Text.Encoding]::UTF8)
    $rs = [runspacefactory]::CreateRunspace()
    $rs.ApartmentState = 'MTA'
    $rs.Open()
    $ps = [powershell]::Create()
    $ps.Runspace = $rs
    $ps.AddScript($coreText).AddStatement() | Out-Null
    $ps.AddScript($work.ToString()).AddArgument($sync).AddArgument(@{
        ContainerPath = $containerPath
        NewVaultGB    = $newVaultGB
        NewVdiGB      = $newVdiGB
        MountedSrc    = $mountedSrc
        CurPwd        = $curPwd
        NewPwd        = $newPwd
    }) | Out-Null
    $handle = $ps.BeginInvoke()

    $timer = New-Object System.Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromMilliseconds(200)
    $script:BgState = @{ Sync = $sync; Ps = $ps; Rs = $rs; Handle = $handle; Timer = $timer; LogIdx = 0 }
    $timer.Add_Tick({
        $st = $script:BgState
        if ($null -eq $st) { return }
        while ($st.LogIdx -lt $st.Sync.Logs.Count) {
            $ctrl.TxtLog.AppendText($st.Sync.Logs[$st.LogIdx] + "`r`n")
            $st.LogIdx++
            $ctrl.TxtLog.ScrollToEnd()
        }
        if ($st.Sync.Status) { $ctrl.TxtStatus.Text = $st.Sync.Status }
        if ($st.Handle.IsCompleted) {
            $st.Timer.Stop()
            try { $st.Ps.EndInvoke($st.Handle) | Out-Null } catch { if (-not $st.Sync.Error) { $st.Sync.Error = $_.Exception.Message } }
            $st.Ps.Dispose(); $st.Rs.Close(); $st.Rs.Dispose()
            $ctrl.PrgBar.Visibility = 'Collapsed'
            $ctrl.BtnStartResize.IsEnabled = $true
            Update-PwdState
            $res = $st.Sync.Result
            $err = $st.Sync.Error
            $script:BgState = $null
            if ($err) {
                $ctrl.TxtLog.AppendText("HATA: $err`r`n")
                $ctrl.TxtStatus.Text = "Hata: $err"
                [System.Windows.MessageBox]::Show($err, 'Büyütme Hatası', 'OK', 'Error') | Out-Null
            } else {
                $ctrl.TxtLog.AppendText("BAŞARILI: $res`r`n")
                $ctrl.TxtStatus.Text = 'Büyütme tamamlandı! KasaVM açılınca Z:\C-Diskini-Genislet.bat dosyasını yönetici çalıştırın.'
                [System.Windows.MessageBox]::Show("$res`n`nSon adım:`n1) KasaVM'i normal şekilde başlatın.`n2) Sanal Windows içinde Z:\ (PaylasilanDosyalar) sürücüsündeki C-Diskini-Genislet.bat dosyasına sağ tıklayıp 'Yönetici olarak çalıştır' deyin.", 'Büyütme Tamamlandı', 'OK', 'Information') | Out-Null
            }
        }
    })
    $timer.Start()
})

$window.ShowDialog() | Out-Null
