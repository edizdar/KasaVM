; KasaVM Kurulum Paketi (Inno Setup 6)
[Setup]
AppId={{7B2E4B51-9F6A-4E22-910C-3B0D18E42A11}
AppName=KasaVM — Şifreli Sanal Bilgisayar
AppVerName=KasaVM 1.0.0
AppVersion=1.0.0
AppPublisher=Erol Dizdar
AppPublisherURL=https://www.eroldizdar.tr
AppSupportURL=https://github.com/edizdar/KasaVM
DefaultDirName={autopf}\KasaVM
DefaultGroupName=KasaVM
AllowNoIcons=yes
PrivilegesRequired=admin
OutputDir=..\..
OutputBaseFilename=KasaVM-Kurulum
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
SetupIconFile=..\assets\kasavm.ico
UninstallDisplayIcon={app}\assets\kasavm.ico

[Languages]
Name: "turkish"; MessagesFile: "compiler:Languages\Turkish.isl"

[Tasks]
Name: "desktopicon"; Description: "Masaüstüne KasaVM kısayolu oluştur"; GroupDescription: "Ek Görevler:"
Name: "installengines"; Description: "Eksik motorları (VeraCrypt ve VirtualBox) otomatik kur"; GroupDescription: "Gerekli Bileşenler:"

[Files]
Source: "..\KasaVM-Baslat.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\Kasa-Boyut-Buyut.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\KasaVM-Gizli-Baslat.vbs"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\Motorlari-Kur.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\Masaustu-Kisayol-Olustur.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\KULLANIM-REHBERI.html"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\assets\kasavm.ico"; DestDir: "{app}\assets"; Flags: ignoreversion
Source: "..\src\KasaVM-Core.ps1"; DestDir: "{app}\src"; Flags: ignoreversion
Source: "..\src\KasaVM-UI.ps1"; DestDir: "{app}\src"; Flags: ignoreversion
Source: "..\src\Kasa-Boyut-Buyut.ps1"; DestDir: "{app}\src"; Flags: ignoreversion
Source: "Kurulum-Motorlar.ps1"; DestDir: "{app}\installer"; Flags: ignoreversion

[Icons]
Name: "{group}\KasaVM"; Filename: "wscript.exe"; Parameters: """{app}\KasaVM-Gizli-Baslat.vbs"""; WorkingDir: "{app}"; IconFilename: "{app}\assets\kasavm.ico"
Name: "{group}\KasaVM Kasa Boyutunu Büyüt"; Filename: "{app}\Kasa-Boyut-Buyut.bat"; WorkingDir: "{app}"; IconFilename: "{app}\assets\kasavm.ico"
Name: "{group}\KasaVM Kullanım Rehberi"; Filename: "{app}\KULLANIM-REHBERI.html"
Name: "{group}\KasaVM Kaldır"; Filename: "{uninstallexe}"
Name: "{autodesktop}\KasaVM"; Filename: "wscript.exe"; Parameters: """{app}\KasaVM-Gizli-Baslat.vbs"""; WorkingDir: "{app}"; IconFilename: "{app}\assets\kasavm.ico"; Tasks: desktopicon

[Run]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\installer\Kurulum-Motorlar.ps1"""; Tasks: installengines; StatusMsg: "VeraCrypt ve VirtualBox kontrol ediliyor / kuruluyor..."; Flags: waituntilterminated
Filename: "{app}\KULLANIM-REHBERI.html"; Description: "Kullanım rehberini aç"; Flags: shellexec nowait postinstall skipifsilent unchecked
Filename: "wscript.exe"; Parameters: """{app}\KasaVM-Gizli-Baslat.vbs"""; WorkingDir: "{app}"; Description: "KasaVM'i şimdi başlat"; Flags: nowait postinstall skipifsilent
