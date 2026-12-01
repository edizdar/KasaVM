Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms

$scriptDir = Split-Path -Path $MyInvocation.MyCommand.Path -Parent
. (Join-Path $scriptDir 'KasaVM-Core.ps1')

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="KasaVM — Şifreli Sanal Bilgisayar Başlatıcısı"
        Width="860" Height="650" MinWidth="760" MinHeight="580"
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
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <!-- Header -->
    <Border Grid.Row="0" Background="#0F172A" BorderBrush="#1E293B" BorderThickness="1" CornerRadius="10" Padding="14" Margin="0,0,0,12">
      <Grid>
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="*"/>
          <ColumnDefinition Width="Auto"/>
        </Grid.ColumnDefinitions>
        <StackPanel Margin="0,0,12,0">
          <TextBlock Text="🔐 KasaVM — Şifreli Sanal Bilgisayar" FontSize="17" FontWeight="Bold" Foreground="#F8FAFC"/>
          <TextBlock Text="VeraCrypt AES-256 + VirtualBox • Yandex Disk ve uygulamalar tek şifreli dosyada" FontSize="12" Foreground="#94A3B8" Margin="0,3,0,0"/>
        </StackPanel>
        <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
          <TextBlock x:Name="TxtEnginesStatus" Text="Kontrol ediliyor..." FontSize="12" VerticalAlignment="Center" Margin="0,0,10,0"/>
          <Button x:Name="BtnInstallEngines" Content="⬇️ Eksik Motorları Kur" Background="#10B981" Foreground="#03150E" FontWeight="Bold" Visibility="Collapsed"/>
        </StackPanel>
      </Grid>
    </Border>

    <!-- Tabs -->
    <TabControl Grid.Row="2" Background="#0F172A" BorderBrush="#1E293B" Padding="14">
      <!-- Tab 1: Open & Launch -->
      <TabItem Header="🔓 KasaVM'i Aç &amp; Başlat">
        <ScrollViewer VerticalScrollBarVisibility="Auto">
        <StackPanel Margin="6" >
          <TextBlock Text="Şifreli Kasa Dosyası (.hc)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
          <Grid Margin="0,0,0,10">
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="*"/>
              <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <TextBox x:Name="TxtUnlockContainer" Text="E:\KasaVM\kasa.hc"/>
            <Button x:Name="BtnBrowseContainer" Grid.Column="1" Content="📁 Gözat" Margin="8,0,0,0"/>
          </Grid>

          <Grid Margin="0,0,0,10">
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="*"/>
              <ColumnDefinition Width="120"/>
            </Grid.ColumnDefinitions>
            <StackPanel Margin="0,0,10,0">
              <TextBlock Text="Ana Parola" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
              <PasswordBox x:Name="PwdUnlock"/>
            </StackPanel>
            <StackPanel Grid.Column="1">
              <TextBlock Text="Sürücü Harfi" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
              <ComboBox x:Name="CmbUnlockDrive"/>
            </StackPanel>
          </Grid>

          <Grid Margin="0,0,0,4">
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="*"/>
              <ColumnDefinition Width="10"/>
              <ColumnDefinition Width="*"/>
              <ColumnDefinition Width="10"/>
              <ColumnDefinition Width="1.4*"/>
            </Grid.ColumnDefinitions>
            <StackPanel Grid.Column="0">
              <TextBlock Text="Sanal Bellek (RAM)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
              <ComboBox x:Name="CmbLaunchRamGB">
                <ComboBoxItem Content="Mevcut Ayarı Koru" IsSelected="True"/>
                <ComboBoxItem Content="4 GB"/>
                <ComboBoxItem Content="8 GB"/>
                <ComboBoxItem Content="12 GB"/>
                <ComboBoxItem Content="16 GB"/>
              </ComboBox>
            </StackPanel>
            <StackPanel Grid.Column="2">
              <TextBlock Text="İşlemci (CPU)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
              <ComboBox x:Name="CmbLaunchCpu">
                <ComboBoxItem Content="Mevcut Ayarı Koru" IsSelected="True"/>
                <ComboBoxItem Content="2"/>
                <ComboBoxItem Content="4"/>
                <ComboBoxItem Content="6"/>
                <ComboBoxItem Content="8"/>
              </ComboBox>
            </StackPanel>
            <StackPanel Grid.Column="4">
              <TextBlock Text="Ağ Modu" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
              <ComboBox x:Name="CmbLaunchNetMode">
                <ComboBoxItem Content="Yerel Ağ &amp; TV Yayını (Köprü)" IsSelected="True"/>
                <ComboBoxItem Content="İzole Ağ (NAT)"/>
              </ComboBox>
            </StackPanel>
          </Grid>
          <TextBlock Text="Not: 'Mevcut Ayarı Koru' seçiliyse VM ayarları bozulmaz. Yeni seçim yalnızca sanal Windows tamamen kapatılıp açıldığında uygulanır." FontSize="11" Foreground="#64748B" Margin="0,0,0,10"/>

          <TextBlock Text="2FA Anahtar Dosyası (İsteğe Bağlı)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
          <Grid Margin="0,0,0,10">
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="*"/>
              <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <TextBox x:Name="TxtUnlockKeyfile" IsReadOnly="True"/>
            <Button x:Name="BtnBrowseUnlockKeyfile" Grid.Column="1" Content="🗝️ Seç" Margin="8,0,0,0"/>
          </Grid>

          <CheckBox x:Name="ChkGhostMode" Content="👻 Hayalet Mod (Kasa yolunu bu bilgisayara kaydetme)" Margin="0,2,0,14"/>

          <Button x:Name="BtnLaunchVM" Content="🚀 Şifreyi Çöz ve Sanal Bilgisayarı Başlat" Background="#10B981" Foreground="#03150E" FontWeight="Bold" FontSize="14" Padding="14,10" Margin="0,0,0,14"/>

          <!-- Live VM Controls -->
          <Border x:Name="PanelRunningVM" Background="#0B1324" BorderBrush="#10B981" BorderThickness="1" CornerRadius="8" Padding="12" Visibility="Collapsed">
            <StackPanel>
              <TextBlock x:Name="TxtRunningInfo" Text="🟢 KasaVM Çalışıyor" FontWeight="Bold" Foreground="#6EE7B7" Margin="0,0,0,8"/>
              <WrapPanel>
                <Button x:Name="BtnSaveAndLock" Content="💾 Durumu Kaydet &amp; Kilitle (Oturumlar Açık Kalsın)" Background="#0EA5E9" Foreground="#041522" FontWeight="Bold" Margin="0,0,8,6"/>
                <Button x:Name="BtnEjectIso" Content="💿 Kurulum ISO'sunu Çıkar" Margin="0,0,8,6"/>
                <Button x:Name="BtnInsertGA" Content="💿 Tam Ekran/Pano Sürücüsü Tak" Margin="0,0,8,6"/>
                <Button x:Name="BtnForceLock" Content="🔒 Zorla Kapat &amp; Diski Sök" Background="#7F1D1D" Foreground="#FCA5A5" Margin="0,0,0,6"/>
              </WrapPanel>
              <StackPanel Orientation="Horizontal" Margin="0,6,0,0">
                <TextBlock Text="Canlı Çözünürlük:" VerticalAlignment="Center" Foreground="#94A3B8" Margin="0,0,8,0"/>
                <ComboBox x:Name="CmbLiveRes" Width="150" Margin="0,0,8,0">
                  <ComboBoxItem Content="1600x920" IsSelected="True"/>
                  <ComboBoxItem Content="1400x920"/>
                  <ComboBoxItem Content="1152x864"/>
                  <ComboBoxItem Content="1536x864"/>
                  <ComboBoxItem Content="1920x920"/>
                  <ComboBoxItem Content="1536x920"/>
                  <ComboBoxItem Content="1280x864"/>
                  <ComboBoxItem Content="1366x768"/>
                  <ComboBoxItem Content="1368x768"/>
                  <ComboBoxItem Content="1400x864"/>
                  <ComboBoxItem Content="1400x900"/>
                  <ComboBoxItem Content="1440x864"/>
                  <ComboBoxItem Content="1440x900"/>
                  <ComboBoxItem Content="1440x920"/>
                  <ComboBoxItem Content="1536x900"/>
                  <ComboBoxItem Content="1600x864"/>
                  <ComboBoxItem Content="1600x900"/>
                  <ComboBoxItem Content="1680x920"/>
                  <ComboBoxItem Content="1920x1080"/>
                </ComboBox>
                <Button x:Name="BtnApplyLiveRes" Content="🖥️ Çözünürlüğü Uygula" Background="#334155" Foreground="#F8FAFC"/>
              </StackPanel>
            </StackPanel>
          </Border>
        </StackPanel>
        </ScrollViewer>
      </TabItem>

      <!-- Tab 2: Create New Encrypted VM -->
      <TabItem Header="✨ Yeni Şifreli KasaVM Oluştur">
        <ScrollViewer VerticalScrollBarVisibility="Auto">
          <StackPanel Margin="6">
            <TextBlock Text="Depolama Klasörü (Şifreli tek dosya burada tutulacak)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
            <Grid Margin="0,0,0,10">
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
              </Grid.ColumnDefinitions>
              <TextBox x:Name="TxtCreateDir" Text="E:\KasaVM"/>
              <Button x:Name="BtnBrowseCreateDir" Grid.Column="1" Content="📁 Klasör Seç" Margin="8,0,0,0"/>
            </Grid>

            <Grid Margin="0,0,0,10">
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="*"/>
              </Grid.ColumnDefinitions>
              <StackPanel Margin="0,0,8,0">
                <TextBlock Text="Maks. Dinamik Disk Boyutu" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
                <ComboBox x:Name="CmbSizeGB">
                  <ComboBoxItem Content="70 GB"/>
                  <ComboBoxItem Content="120 GB"/>
                  <ComboBoxItem Content="150 GB"/>
                  <ComboBoxItem Content="200 GB"/>
                  <ComboBoxItem Content="250 GB" IsSelected="True"/>
                  <ComboBoxItem Content="350 GB"/>
                  <ComboBoxItem Content="500 GB"/>
                </ComboBox>
              </StackPanel>
              <StackPanel Grid.Column="1" Margin="4,0,4,0">
                <TextBlock Text="Sanal Bellek (RAM)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
                <ComboBox x:Name="CmbRamGB">
                  <ComboBoxItem Content="4 GB"/>
                  <ComboBoxItem Content="8 GB" IsSelected="True"/>
                  <ComboBoxItem Content="12 GB"/>
                  <ComboBoxItem Content="16 GB"/>
                </ComboBox>
              </StackPanel>
              <StackPanel Grid.Column="2" Margin="8,0,0,0">
                <TextBlock Text="İşlemci Çekirdeği (CPU)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
                <ComboBox x:Name="CmbCpu">
                  <ComboBoxItem Content="2"/>
                  <ComboBoxItem Content="4" IsSelected="True"/>
                  <ComboBoxItem Content="6"/>
                  <ComboBoxItem Content="8"/>
                </ComboBox>
              </StackPanel>
            </Grid>
            <TextBlock Text="Not: Disk dinamiktir; ana diskinizde sadece dolduğu kadar yer kaplar. Ancak seçilen tavan sonradan otomatik artmaz (250 GB önerilir)." TextWrapping="Wrap" FontSize="11" Foreground="#64748B" Margin="0,0,0,10"/>

            <TextBlock Text="Windows 11 Kurulum ISO Dosyası" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
            <Grid Margin="0,0,0,10">
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
              </Grid.ColumnDefinitions>
              <ComboBox x:Name="CmbIsoPath" IsEditable="True"/>
              <Button x:Name="BtnBrowseIso" Grid.Column="1" Content="💿 ISO Seç" Margin="8,0,0,0"/>
            </Grid>

            <Grid Margin="0,0,0,10">
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="*"/>
              </Grid.ColumnDefinitions>
              <StackPanel Margin="0,0,8,0">
                <TextBlock Text="Ana Parola (En az 6 karakter)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
                <PasswordBox x:Name="PwdCreate1"/>
              </StackPanel>
              <StackPanel Grid.Column="1" Margin="8,0,0,0">
                <TextBlock Text="Ana Parola (Tekrar)" FontWeight="SemiBold" Foreground="#94A3B8" Margin="0,0,0,4"/>
                <PasswordBox x:Name="PwdCreate2"/>
              </StackPanel>
            </Grid>

            <Button x:Name="BtnCreateAll" Content="🔐 Şifreli Konteyner &amp; Windows 11 VM Oluştur" Background="#10B981" Foreground="#03150E" FontWeight="Bold" FontSize="14" Padding="14,10" Margin="0,6,0,0"/>
          </StackPanel>
        </ScrollViewer>
      </TabItem>

      <!-- Tab 3: Destroy & Security -->
      <TabItem Header="🔥 İmha &amp; İz Temizliği">
        <StackPanel Margin="6">
          <Border Background="#0B1324" BorderBrush="#334155" BorderThickness="1" CornerRadius="8" Padding="12" Margin="0,0,0,12">
            <StackPanel>
              <TextBlock Text="🧹 Başlatıcı Geçmişini Temizle" FontWeight="Bold" Margin="0,0,0,4"/>
              <TextBlock Text="%APPDATA%\KasaVM-Launcher içindeki son açılan kasa yolu kaydını güvenli şekilde parçalar." FontSize="12" Foreground="#94A3B8" TextWrapping="Wrap" Margin="0,0,0,8"/>
              <Button x:Name="BtnWipeConfig" Content="Başlatıcı İzlerini Şimdi Sil" HorizontalAlignment="Left"/>
            </StackPanel>
          </Border>

          <Border Background="#1F0B10" BorderBrush="#EF4444" BorderThickness="1" CornerRadius="8" Padding="14">
            <StackPanel>
              <TextBlock Text="🔥 Kasayı İz Bırakmadan Kalıcı Olarak İmha Et" FontWeight="Bold" FontSize="14" Foreground="#FCA5A5" Margin="0,0,0,6"/>
              <TextBlock Text="Hedef kasa dosyasının birincil ve yedek VeraCrypt şifre başlıklarını kriptografik rastgele veriyle üzerine yazar, dosyayı Geri Dönüşüm Kutusu'na atmadan siler ve başlatıcı izlerini yok eder. KasaVM başlatıcısı silinmez; isterseniz sonradan sıfırdan yeni kasa oluşturabilirsiniz." FontSize="12" Foreground="#CBD5E1" TextWrapping="Wrap" Margin="0,0,0,10"/>
              <TextBlock Text="İmha Edilecek Kasa Dosyası" FontWeight="SemiBold" Foreground="#FCA5A5" Margin="0,0,0,4"/>
              <TextBox x:Name="TxtDestroyPath" Text="E:\KasaVM\kasa.hc" Margin="0,0,0,10"/>
              <Button x:Name="BtnDestroyContainer" Content="🔥 Kasayı Kalıcı Olarak İmha Et" Background="#DC2626" Foreground="#FFFFFF" FontWeight="Bold" HorizontalAlignment="Left"/>
            </StackPanel>
          </Border>
        </StackPanel>
      </TabItem>

      <!-- Tab 4: About -->
      <TabItem Header="ℹ️ Hakkında">
        <StackPanel Margin="10">
          <Border Background="#0B1324" BorderBrush="#1E293B" BorderThickness="1" CornerRadius="10" Padding="18">
            <StackPanel>
              <TextBlock Text="🔐 KasaVM v1.0.0" FontSize="18" FontWeight="Bold" Foreground="#38BDF8" Margin="0,0,0,8"/>
              <TextBlock Text="Tek VeraCrypt (AES-256 + SHA-512) dinamik şifreli dosyası içinde çalışan, ana sistemde iz bırakmayan taşınabilir Windows 11 Sanal Bilgisayar başlatıcısı." TextWrapping="Wrap" FontSize="13" Foreground="#CBD5E1" Margin="0,0,0,14"/>
              <TextBlock Text="Geliştirici: Erol Dizdar" FontSize="13.5" FontWeight="SemiBold" Foreground="#F8FAFC" Margin="0,0,0,4"/>
              <TextBlock Text="Web: https://www.eroldizdar.tr" FontSize="13.5" Foreground="#6EE7B7" Margin="0,0,0,4"/>
              <TextBlock Text="GitHub: https://github.com/edizdar/KasaVM" FontSize="13" Foreground="#94A3B8" Margin="0,0,0,10"/>
              <TextBlock Text="Lisans: MIT License" FontSize="12" Foreground="#64748B"/>
            </StackPanel>
          </Border>
        </StackPanel>
      </TabItem>
    </TabControl>

    <!-- Status Bar -->
    <StackPanel Grid.Row="3" Margin="0,10,0,0">
      <ProgressBar x:Name="ProgBusy" Height="4" IsIndeterminate="True" Foreground="#10B981" Background="#1E293B" BorderThickness="0" Visibility="Collapsed" Margin="0,0,0,6"/>
      <Border Background="#0F172A" BorderBrush="#1E293B" BorderThickness="1" CornerRadius="8" Padding="10,7">
        <TextBlock x:Name="TxtStatus" Text="Hazır." FontSize="12" Foreground="#94A3B8"/>
      </Border>
    </StackPanel>
  </Grid>
</Window>
"@

$ErrorActionPreference = 'Stop'
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

$vmIconPath = Join-Path (Split-Path -Parent $scriptDir) 'assets\kasavm.ico'
if (Test-Path $vmIconPath) {
    try {
        $window.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create([Uri]::new($vmIconPath))
    } catch {}
}

$ctrl = @{}
$nsMgr = New-Object System.Xml.XmlNamespaceManager($xaml.NameTable)
$nsMgr.AddNamespace('x', 'http://schemas.microsoft.com/winfx/2006/xaml')
$xaml.SelectNodes('//*[@x:Name]', $nsMgr) | ForEach-Object {
    $n = $_.GetAttribute('Name', 'http://schemas.microsoft.com/winfx/2006/xaml')
    if ($n) { $ctrl[$n] = $window.FindName($n) }
}

$script:ActiveDrive = $null
$script:VmMonitor = $null
$script:BgState = $null
$script:CorePath = Join-Path $scriptDir 'KasaVM-Core.ps1'

function Invoke-BgTask {
    param(
        [Parameter(Mandatory = $true)][scriptblock]$WorkScript,
        [Parameter(Mandatory = $true)][hashtable]$TaskParams,
        [Parameter(Mandatory = $true)][scriptblock]$OnComplete
    )
    $sync = [hashtable]::Synchronized(@{
        Status = 'İşlem başlatılıyor...'
        Done   = $false
        Error  = ''
        Result = $null
    })

    $coreText = [System.IO.File]::ReadAllText($script:CorePath, [System.Text.Encoding]::UTF8)
    $rs = [runspacefactory]::CreateRunspace()
    $rs.ApartmentState = 'MTA'
    $rs.Open()
    $ps = [powershell]::Create()
    $ps.Runspace = $rs
    $ps.AddScript($coreText).AddStatement() | Out-Null
    $ps.AddScript($WorkScript.ToString()).AddArgument($sync).AddArgument($TaskParams) | Out-Null
    $asyncHandle = $ps.BeginInvoke()

    $ctrl.ProgBusy.Visibility = 'Visible'
    $bgTimer = New-Object System.Windows.Threading.DispatcherTimer
    $bgTimer.Interval = [TimeSpan]::FromMilliseconds(180)
    $script:BgState = @{
        Sync       = $sync
        Ps         = $ps
        Rs         = $rs
        Handle     = $asyncHandle
        Timer      = $bgTimer
        OnComplete = $OnComplete
    }
    $bgTimer.Add_Tick({
        $st = $script:BgState
        if ($null -eq $st) { return }
        if ($st.Sync.Status) { $ctrl.TxtStatus.Text = $st.Sync.Status }
        if ($st.Handle.IsCompleted) {
            $st.Timer.Stop()
            try {
                $st.Ps.EndInvoke($st.Handle) | Out-Null
            } catch {
                if (-not $st.Sync.Error) {
                    $st.Sync.Error = $_.Exception.Message
                }
            }
            if (-not $st.Sync.Error -and $st.Ps.Streams.Error.Count -gt 0) {
                $st.Sync.Error = $st.Ps.Streams.Error[0].ToString()
            }
            $st.Ps.Dispose()
            $st.Rs.Close()
            $st.Rs.Dispose()
            $ctrl.ProgBusy.Visibility = 'Collapsed'
            $cb = $st.OnComplete
            $syncResult = $st.Sync
            $script:BgState = $null
            & $cb $syncResult
        }
    })
    $bgTimer.Start()
}

function Update-EngineStatus {
    $p = Get-KasaVMPaths
    if ($p.VeraCryptInstalled -and $p.VirtualBoxInstalled) {
        $ctrl.TxtEnginesStatus.Text = '✅ VeraCrypt + VirtualBox Hazır'
        $ctrl.TxtEnginesStatus.Foreground = '#6EE7B7'
        $ctrl.BtnInstallEngines.Visibility = 'Collapsed'
    } else {
        $missing = @()
        if (-not $p.VeraCryptInstalled) { $missing += 'VeraCrypt' }
        if (-not $p.VirtualBoxInstalled) { $missing += 'VirtualBox' }
        $ctrl.TxtEnginesStatus.Text = "⚠️ Eksik: $($missing -join ', ')"
        $ctrl.TxtEnginesStatus.Foreground = '#FBBF24'
        $ctrl.BtnInstallEngines.Visibility = 'Visible'
    }
}

function Refresh-DriveLetters {
    $ctrl.CmbUnlockDrive.Items.Clear()
    foreach ($l in (Get-AvailableDriveLetters)) {
        $ctrl.CmbUnlockDrive.Items.Add("$($l):") | Out-Null
    }
    if ($ctrl.CmbUnlockDrive.Items.Count -gt 0) {
        $ctrl.CmbUnlockDrive.SelectedIndex = 0
    }
}

function Refresh-ISOs {
    $ctrl.CmbIsoPath.Items.Clear()
    foreach ($iso in (Find-WindowsISOs)) {
        $ctrl.CmbIsoPath.Items.Add($iso) | Out-Null
    }
    if ($ctrl.CmbIsoPath.Items.Count -gt 0) {
        $ctrl.CmbIsoPath.SelectedIndex = 0
    }
}

$cfg = Load-KasaVMConfig
$ctrl.ChkGhostMode.IsChecked = $cfg.GhostMode
if ($cfg.ContainerPath) {
    $ctrl.TxtUnlockContainer.Text = $cfg.ContainerPath
    $ctrl.TxtDestroyPath.Text = $cfg.ContainerPath
}

function Select-ComboByTagText {
    param($Combo, [string]$MatchText)
    for ($i = 0; $i -lt $Combo.Items.Count; $i++) {
        if ([string]$Combo.Items[$i].Content -eq $MatchText) {
            $Combo.SelectedIndex = $i
            return
        }
    }
}
if ($cfg.LaunchRam -and $cfg.LaunchRam -ne 'keep') {
    Select-ComboByTagText -Combo $ctrl.CmbLaunchRamGB -MatchText $cfg.LaunchRam
}
if ($cfg.LaunchCpu -and $cfg.LaunchCpu -ne 'keep') {
    Select-ComboByTagText -Combo $ctrl.CmbLaunchCpu -MatchText $cfg.LaunchCpu
}
if ($cfg.LaunchNetMode -eq 'nat') {
    Select-ComboByTagText -Combo $ctrl.CmbLaunchNetMode -MatchText 'İzole Ağ (NAT)'
} else {
    Select-ComboByTagText -Combo $ctrl.CmbLaunchNetMode -MatchText 'Yerel Ağ & TV Yayını (Köprü)'
}

Update-EngineStatus
Refresh-DriveLetters
Refresh-ISOs

$ctrl.BtnInstallEngines.Add_Click({
    $ctrl.TxtStatus.Text = 'VeraCrypt ve VirtualBox kurulumu başlatılıyor...'
    try {
        Install-KasaVMEngines | Out-Null
        Update-EngineStatus
        $ctrl.TxtStatus.Text = 'Motor kurulumu tamamlandı.'
    } catch {
        [System.Windows.MessageBox]::Show($_.Exception.Message, 'Kurulum Hatası', 'OK', 'Error') | Out-Null
    }
})

$ctrl.BtnBrowseContainer.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Filter = 'VeraCrypt Kasa (*.hc)|*.hc|Tüm Dosyalar (*.*)|*.*'
    if ($dlg.ShowDialog() -eq 'OK') {
        $ctrl.TxtUnlockContainer.Text = $dlg.FileName
        $ctrl.TxtDestroyPath.Text = $dlg.FileName
    }
})

$ctrl.BtnBrowseUnlockKeyfile.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Filter = 'Tüm Dosyalar (*.*)|*.*'
    if ($dlg.ShowDialog() -eq 'OK') { $ctrl.TxtUnlockKeyfile.Text = $dlg.FileName }
})

$ctrl.BtnBrowseCreateDir.Add_Click({
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    if ($dlg.ShowDialog() -eq 'OK') { $ctrl.TxtCreateDir.Text = $dlg.SelectedPath }
})

$ctrl.BtnBrowseIso.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Filter = 'ISO Kalıpları (*.iso)|*.iso'
    if ($dlg.ShowDialog() -eq 'OK') { $ctrl.CmbIsoPath.Text = $dlg.FileName }
})

$ctrl.ChkGhostMode.Add_Checked({ Save-KasaVMConfig -GhostMode $true })
$ctrl.ChkGhostMode.Add_Unchecked({
    Save-KasaVMConfig -GhostMode $false -ContainerPath $ctrl.TxtUnlockContainer.Text -DriveLetter (($ctrl.CmbUnlockDrive.SelectedItem -as [string]) -replace ':', '')
})

function Start-VMMonitoring {
    param([string]$Letter, [System.Diagnostics.Process]$VmProc)
    $script:ActiveDrive = $Letter
    $ctrl.PanelRunningVM.Visibility = 'Visible'
    $ctrl.BtnLaunchVM.IsEnabled = $false
    $ctrl.TxtRunningInfo.Text = "🟢 KasaVM Çalışıyor — $($Letter):\ Şifreli Diski Aktif (Kapatılınca otomatik kilitlenir)"

    $timer = New-Object System.Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromSeconds(2)
    $script:VmMonitor = @{
        Timer = $timer
        Proc  = $VmProc
    }
    $timer.Add_Tick({
        $mon = $script:VmMonitor
        if ($null -eq $mon -or $null -eq $mon.Proc) { return }
        if ($mon.Proc.HasExited) {
            $mon.Timer.Stop()
            $script:VmMonitor = $null
            $ctrl.TxtStatus.Text = 'Sanal makine kapandı. Şifreli disk otomatik kilitleniyor...'
            Dismount-EncryptedContainer -DriveLetter $script:ActiveDrive | Out-Null
            $script:ActiveDrive = $null
            $ctrl.PanelRunningVM.Visibility = 'Collapsed'
            $ctrl.BtnLaunchVM.IsEnabled = $true
            Refresh-DriveLetters
            $ctrl.TxtStatus.Text = '🔒 Sanal disk kilitlendi ve Windows''tan kaldırıldı. Sıfır açık veri.'
        }
    })
    $timer.Start()
}

$ctrl.BtnLaunchVM.Add_Click({
    $paths = Get-KasaVMPaths
    if (-not $paths.VeraCryptInstalled -or -not $paths.VirtualBoxInstalled) {
        [System.Windows.MessageBox]::Show('Lütfen önce üstteki butonla VeraCrypt ve VirtualBox kurun.', 'Motor Eksik', 'OK', 'Warning') | Out-Null
        return
    }
    $cPath = $ctrl.TxtUnlockContainer.Text.Trim()
    $pw = $ctrl.PwdUnlock.Password
    $kf = $ctrl.TxtUnlockKeyfile.Text.Trim()
    $letter = (($ctrl.CmbUnlockDrive.SelectedItem -as [string]) -replace ':', '').Trim()
    if (-not $letter) { $letter = 'V' }

    if (-not $cPath -or -not $pw) {
        [System.Windows.MessageBox]::Show('Kasa dosyası ve ana parola gereklidir.', 'Eksik Bilgi', 'OK', 'Warning') | Out-Null
        return
    }

    $ctrl.BtnLaunchVM.IsEnabled = $false
    $ctrl.BtnCreateAll.IsEnabled = $false
    $ctrl.PwdUnlock.Password = ''
    $ghost = [bool]$ctrl.ChkGhostMode.IsChecked
    $ramText = if ($ctrl.CmbLaunchRamGB.SelectedItem) { [string]$ctrl.CmbLaunchRamGB.SelectedItem.Content } else { 'Mevcut Ayarı Koru' }
    $cpuText = if ($ctrl.CmbLaunchCpu.SelectedItem) { [string]$ctrl.CmbLaunchCpu.SelectedItem.Content } else { 'Mevcut Ayarı Koru' }
    $launchRamMB = if ($ramText -match '\d+') { [int]($ramText -replace '[^0-9]', '') * 1024 } else { 0 }
    $launchCpu = if ($cpuText -match '^\d+$') { [int]$cpuText } else { 0 }
    $saveRamVal = if ($launchRamMB -gt 0) { $ramText } else { 'keep' }
    $saveCpuVal = if ($launchCpu -gt 0) { $cpuText } else { 'keep' }
    $launchNetMode = if ($ctrl.CmbLaunchNetMode.SelectedItem -and ([string]$ctrl.CmbLaunchNetMode.SelectedItem.Content) -like '*NAT*') { 'nat' } else { 'bridged' }

    $work = {
        param($sync, $p)
        try {
            $ErrorActionPreference = 'Stop'
            $sync.Status = "VeraCrypt ile $($p.ContainerPath) çözülüyor ($($p.Letter):\)..."
            Mount-EncryptedContainer -ContainerPath $p.ContainerPath -DriveLetter $p.Letter -Password $p.Password -KeyfilePath $p.Keyfile | Out-Null
            if (-not $p.Ghost) {
                Save-KasaVMConfig -GhostMode $false -ContainerPath $p.ContainerPath -DriveLetter $p.Letter -LaunchRam $p.SaveRam -LaunchCpu $p.SaveCpu -LaunchNetMode $p.NetMode
            }
            if (-not (Test-Path "$($p.Letter):\vbox-home")) {
                throw "Bu konteynerde henüz KasaVM bulunamadı. 'Yeni Şifreli KasaVM Oluştur' sekmesini kullanın."
            }
            Optimize-KasaVMSettings -DriveLetter $p.Letter -RamMB $p.RamMB -CpuCount $p.Cpu -NetworkMode $p.NetMode
            $sync.Result = $p.Letter
        } catch {
            try { Dismount-EncryptedContainer -DriveLetter $p.Letter | Out-Null } catch {}
            $sync.Error = $_.Exception.Message
        } finally {
            $sync.Done = $true
        }
    }

    Invoke-BgTask -WorkScript $work -TaskParams @{
        ContainerPath = $cPath; Password = $pw; Keyfile = $kf; Letter = $letter; Ghost = $ghost; RamMB = $launchRamMB; Cpu = $launchCpu; NetMode = $launchNetMode; SaveRam = $saveRamVal; SaveCpu = $saveCpuVal
    } -OnComplete {
        param($sync)
        $ctrl.BtnCreateAll.IsEnabled = $true
        if ($sync.Error) {
            $ctrl.BtnLaunchVM.IsEnabled = $true
            $ctrl.TxtStatus.Text = "Hata: $($sync.Error)"
            [System.Windows.MessageBox]::Show($sync.Error, 'Başlatma Hatası', 'OK', 'Error') | Out-Null
            return
        }
        $mountedLetter = $sync.Result
        $pInfo = Get-KasaVMPaths
        $env:VBOX_USER_HOME = "$($mountedLetter):\vbox-home"
        $vmProc = Start-Process -FilePath $pInfo.VirtualBoxVMExe -ArgumentList @('--startvm', 'KasaVM') -PassThru
        $ctrl.TxtStatus.Text = "KasaVM başlatıldı ($($mountedLetter):\)."
        Start-VMMonitoring -Letter $mountedLetter -VmProc $vmProc
    }
})

$ctrl.BtnSaveAndLock.Add_Click({
    if (-not $script:ActiveDrive) { return }
    try {
        $ctrl.TxtStatus.Text = 'Açık oturumlar dondurulup kaydediliyor (savestate)...'
        Invoke-KasaVMCommand -DriveLetter $script:ActiveDrive -Action 'savestate'
    } catch {
        [System.Windows.MessageBox]::Show($_.Exception.Message, 'Hata', 'OK', 'Error') | Out-Null
    }
})

$ctrl.BtnForceLock.Add_Click({
    if (-not $script:ActiveDrive) { return }
    try {
        Invoke-KasaVMCommand -DriveLetter $script:ActiveDrive -Action 'poweroff'
    } catch {}
})

$ctrl.BtnEjectIso.Add_Click({
    if (-not $script:ActiveDrive) { return }
    try {
        Invoke-KasaVMCommand -DriveLetter $script:ActiveDrive -Action 'ejectiso'
        $ctrl.TxtStatus.Text = 'Kurulum ISO''su çıkarıldı.'
    } catch {
        [System.Windows.MessageBox]::Show($_.Exception.Message, 'Hata', 'OK', 'Error') | Out-Null
    }
})

$ctrl.BtnInsertGA.Add_Click({
    if (-not $script:ActiveDrive) { return }
    try {
        Invoke-KasaVMCommand -DriveLetter $script:ActiveDrive -Action 'guestadditions'
        $ctrl.TxtStatus.Text = 'Guest Additions CD''si takıldı. Sanal Windows içindeki CD sürücüsünden VBoxWindowsAdditions.exe''yi çalıştırın.'
    } catch {
        [System.Windows.MessageBox]::Show($_.Exception.Message, 'Hata', 'OK', 'Error') | Out-Null
    }
})

$ctrl.BtnApplyLiveRes.Add_Click({
    if (-not $script:ActiveDrive) { return }
    $sel = ($ctrl.CmbLiveRes.SelectedItem.Content -as [string])
    if ($sel -match '^(\d+)x(\d+)$') {
        $w = [int]$Matches[1]; $h = [int]$Matches[2]
        try {
            Set-KasaVMLiveResolution -DriveLetter $script:ActiveDrive -Width $w -Height $h | Out-Null
            $ctrl.TxtStatus.Text = "Ekran çözünürlüğü canlı olarak ${w}x${h} yapıldı."
        } catch {
            [System.Windows.MessageBox]::Show($_.Exception.Message, 'Çözünürlük Hatası', 'OK', 'Error') | Out-Null
        }
    }
})

$ctrl.BtnCreateAll.Add_Click({
    $paths = Get-KasaVMPaths
    if (-not $paths.VeraCryptInstalled -or -not $paths.VirtualBoxInstalled) {
        [System.Windows.MessageBox]::Show('Lütfen önce üstteki butonla VeraCrypt ve VirtualBox kurun.', 'Motor Eksik', 'OK', 'Warning') | Out-Null
        return
    }
    $dir = $ctrl.TxtCreateDir.Text.Trim()
    $pw1 = $ctrl.PwdCreate1.Password
    $pw2 = $ctrl.PwdCreate2.Password
    if ($pw1.Length -lt 6 -or $pw1 -ne $pw2) {
        [System.Windows.MessageBox]::Show('Parolalar en az 6 karakter olmalı ve birbiriyle eşleşmelidir.', 'Parola Hatası', 'OK', 'Warning') | Out-Null
        return
    }

    $sizeGB = [int](($ctrl.CmbSizeGB.SelectedItem.Content -as [string]) -replace '[^0-9]', '')
    $ramMB = [int](($ctrl.CmbRamGB.SelectedItem.Content -as [string]) -replace '[^0-9]', '') * 1024
    $cpu = [int](($ctrl.CmbCpu.SelectedItem.Content -as [string]) -replace '[^0-9]', '')
    $iso = $ctrl.CmbIsoPath.Text.Trim()
    $containerPath = Join-Path $dir 'kasa.hc'
    $letter = (Get-AvailableDriveLetters | Select-Object -First 1)
    if (-not $letter) { $letter = 'V' }
    $ghost = [bool]$ctrl.ChkGhostMode.IsChecked

    $ctrl.BtnCreateAll.IsEnabled = $false
    $ctrl.BtnLaunchVM.IsEnabled = $false
    $ctrl.PwdCreate1.Password = ''
    $ctrl.PwdCreate2.Password = ''

    $work = {
        param($sync, $p)
        try {
            $ErrorActionPreference = 'Stop'
            $sync.Status = "1/3 Hızlı şifreli konteyner ($($p.SizeGB) GB, AES-256) oluşturuluyor..."
            New-EncryptedContainer -ContainerPath $p.ContainerPath -SizeGB $p.SizeGB -Password $p.Password | Out-Null

            $sync.Status = "2/3 Şifreli disk ($($p.Letter):\) bağlanıyor..."
            Mount-EncryptedContainer -ContainerPath $p.ContainerPath -DriveLetter $p.Letter -Password $p.Password | Out-Null

            $diskGB = if ($p.SizeGB -ge 200) { $p.SizeGB - 50 } else { [Math]::Max(25, $p.SizeGB - 10) }
            $sync.Status = '3/3 Windows 11 Sanal Makinesi (KasaVM) yapılandırılıyor...'
            Initialize-VirtualMachine -DriveLetter $p.Letter -RamMB $p.RamMB -CpuCount $p.Cpu -DiskGB $diskGB -IsoPath $p.Iso | Out-Null

            if (-not $p.Ghost) {
                Save-KasaVMConfig -GhostMode $false -ContainerPath $p.ContainerPath -DriveLetter $p.Letter
            }
            Dismount-EncryptedContainer -DriveLetter $p.Letter | Out-Null
            $sync.Result = $p.ContainerPath
        } catch {
            try { Dismount-EncryptedContainer -DriveLetter $p.Letter | Out-Null } catch {}
            $sync.Error = $_.Exception.Message
        } finally {
            $sync.Done = $true
        }
    }

    Invoke-BgTask -WorkScript $work -TaskParams @{
        ContainerPath = $containerPath; SizeGB = $sizeGB; Password = $pw1; Letter = $letter; RamMB = $ramMB; Cpu = $cpu; Iso = $iso; Ghost = $ghost
    } -OnComplete {
        param($sync)
        $ctrl.BtnCreateAll.IsEnabled = $true
        $ctrl.BtnLaunchVM.IsEnabled = $true
        Refresh-DriveLetters
        if ($sync.Error) {
            $ctrl.TxtStatus.Text = "Hata: $($sync.Error)"
            [System.Windows.MessageBox]::Show($sync.Error, 'Oluşturma Hatası', 'OK', 'Error') | Out-Null
            return
        }
        $ctrl.TxtUnlockContainer.Text = $sync.Result
        $ctrl.TxtDestroyPath.Text = $sync.Result
        $ctrl.TxtStatus.Text = "✅ KasaVM oluşturuldu! İlk sekmeden şifrenizi girip 'Başlat' diyerek Windows kurulumunu tamamlayın."
        [System.Windows.MessageBox]::Show("Şifreli KasaVM başarıyla oluşturuldu!`nKonum: $($sync.Result)`n`nŞimdi ilk sekmeden şifrenizle başlatıp Windows kurulumunu yapabilirsiniz.", 'Hazır', 'OK', 'Information') | Out-Null
    }
})

$ctrl.BtnWipeConfig.Add_Click({
    Wipe-KasaVMConfig
    $ctrl.TxtStatus.Text = 'Başlatıcı izleri (%APPDATA%\KasaVM-Launcher) parçalanarak silindi.'
})

$ctrl.BtnDestroyContainer.Add_Click({
    $target = $ctrl.TxtDestroyPath.Text.Trim()
    if (-not $target) { return }
    $ans = [System.Windows.MessageBox]::Show(
        "DİKKAT! '$target' dosyasının şifre başlıkları parçalanacak ve içindeki tüm sanal bilgisayar kalıcı olarak yok edilecek.`nDevam edilsin mi?",
        'Kalıcı İmha Onayı',
        'YesNo',
        'Warning'
    )
    if ($ans -ne 'Yes') { return }
    try {
        $drv = if ($script:ActiveDrive) { $script:ActiveDrive } else { '' }
        Destroy-EncryptedContainer -ContainerPath $target -DriveLetter $drv | Out-Null
        $ctrl.TxtStatus.Text = "🔥 '$target' ve tüm başlatıcı izleri kalıcı olarak imha edildi."
    } catch {
        [System.Windows.MessageBox]::Show($_.Exception.Message, 'İmha Hatası', 'OK', 'Error') | Out-Null
    }
})

$window.Add_Closing({
    if ($script:ActiveDrive) {
        $ctrl.TxtStatus.Text = 'Kapatılmadan önce sanal makine durduruluyor ve disk kilitleniyor...'
        try { Invoke-KasaVMCommand -DriveLetter $script:ActiveDrive -Action 'savestate' } catch {}
        Dismount-EncryptedContainer -DriveLetter $script:ActiveDrive | Out-Null
    }
})

$window.Dispatcher.Add_UnhandledException({
    param($s, $e)
    $ctrl.ProgBusy.Visibility = 'Collapsed'
    $ctrl.BtnCreateAll.IsEnabled = $true
    $ctrl.BtnLaunchVM.IsEnabled = $true
    $ctrl.TxtStatus.Text = "Beklenmeyen Hata: $($e.Exception.Message)"
    [System.Windows.MessageBox]::Show($e.Exception.Message, 'Beklenmeyen Hata', 'OK', 'Error') | Out-Null
    $e.Handled = $true
})

$window.ShowDialog() | Out-Null
