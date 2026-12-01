# KasaVM — Şifreli Gerçek Sanal Bilgisayar / Encrypted Portable Windows 11 VM

<p align="center">
  <a href="#-türkçe">🇹🇷 Türkçe</a> •
  <a href="#-english">🇬🇧 English</a>
</p>

---

## 🇹🇷 Türkçe

**KasaVM**, bilgisayarınızda seçtiğiniz bir klasörde (ör. `E:\KasaVM\kasa.hc`) tek bir **VeraCrypt (AES-256 + SHA-512)** dinamik şifreli dosya oluşturan ve içine gerçek bir **Windows 11 Sanal Makinesi (Oracle VirtualBox)** yerleştiren PowerShell + WPF masaüstü başlatıcısıdır.

> **KasaVM mi, KasaOS mu?**
> - **KasaVM** (bu depo): İçine gerçek Windows 11 uygulamaları (Chrome, Office, Telegram, bulut sürücüleri, geliştirme araçları vb.) kurabileceğiniz tam yalıtımlı, tek dosyada taşınabilir şifreli sanal bilgisayardır.
> - **KasaOS**: VirtualBox / ISO kurulumu olmadan hafif, dahili tarayıcı ve şifreli dosya ortamı istiyorsanız kardeş proje **[KasaOS](https://github.com/edizdar/KasaOS)**'a göz atın.

### Ne İşe Yarar & Öne Çıkan Özellikler
- **Tek Şifreli Dosyada Tam Windows 11:** İşletim sistemi, sanal disk (`KasaVM.vdi`), VirtualBox yapılandırması (`VBOX_USER_HOME`) ve paylaşımlı klasör (`PaylasilanDosyalar`) tamamen şifreli `kasa.hc` içindedir. Ana Windows'ta VM kaydı bırakmaz.
- **Dinamik Disk (Varsayılan `250 GB` Tavan):** İlk kurulumda varsayılan `250 GB` dinamik kasa (`200 GB` sanal `C:` + `50 GB` paylaşımlı alan) oluşturulur; `350 GB` ve `500 GB` seçenekleri mevcuttur. Fiziksel diskinizde başlangıçta sadece birkaç MB yer kaplar, kullandıkça büyür.
- **Veri Kaybı Olmadan Kasa Büyütme Aracı (`Kasa-Boyut-Buyut.bat`):** Mevcut bir kasayı ayarlarınızı ve dosyalarınızı bozmadan daha büyük dinamik tavana aktarır, eski kasayı `kasa_eski_yedek.hc` olarak korur ve iç `C:` genişletme betiğini (`Z:\C-Diskini-Genislet.bat`) otomatik ekler.
- **Esnek Açılış Ayarları:** Her açılışta `Mevcut Ayarı Koru` veya `4–16 GB RAM`, `2–8 CPU` ve ağ modu (**Yerel Ağ & TV Yayını (Köprü)** veya **İzole Ağ (NAT)**) seçimi.
- **Performans İyileştirmeleri:** `VT-x` / `Nested Paging` / `Large Pages` / `VPID`, `Hyper-V Paravirt`, `PAE`, `HPET`, `USB Tablet`, `SATA Host I/O Cache` ve `SSD/TRIM` (`nonrotational` + `discard`) ayarları otomatik uygulanır.
- **Otomatik Kilitleme & Güvenli İmha:** Sanal makine kapandığında şifreli sürücü (`V:\`) otomatik ayrılır. İstenirse **İmha & İz Temizliği** sekmesinden VeraCrypt başlıkları kriptografik rastgele veriyle üzerine yazılarak kalıcı olarak yok edilebilir.

### Hızlı Kurulum (Önerilen)
1. **[Releases](https://github.com/edizdar/KasaVM/releases/latest)** sayfasından `KasaVM-Kurulum.exe` dosyasını indirin ve çalıştırın.
2. Kurulum sihirbazındaki **"Eksik motorları (VeraCrypt ve VirtualBox) otomatik kur"** seçeneği ile gerekli motorlar otomatik yüklenir.
3. Masaüstündeki **KasaVM** kısayolundan açın:
   - **İlk kullanım:** `✨ Yeni Şifreli KasaVM Oluştur` sekmesinden klasör, tavan boyut (`250 GB` önerilir), RAM/CPU, Windows 11 `.iso` dosyanızı ve parolanızı belirleyin.
   - **Günlük kullanım:** `🔓 KasaVM'i Aç & Başlat` sekmesinden parolanızı girerek başlatın.

### Yüksek Hız Notu (Windows 11 Ana Sistem)
Windows 11'de Hyper-V / Bellek Bütünlüğü (HVCI) açıksa VirtualBox yavaş `NEM` moduna düşebilir. Tam donanım `VT-x` hızı için yönetici PowerShell'de `bcdedit /set hypervisorlaunchtype off` uygulayıp bilgisayarı bir kez yeniden başlatmanız önerilir (geri açmak için `auto`). Ayrıca `kasa.hc` dosyasını mümkünse SSD/NVMe diskte tutmak uygulama açılışlarını ciddi oranda hızlandırır.

### Kaynak Koddan Çalıştırma & Test
Gereksinimler: **Windows 10/11**, **PowerShell 5.1**, **VeraCrypt**, **Oracle VirtualBox**

```powershell
git clone https://github.com/edizdar/KasaVM.git
cd KasaVM
.\KasaVM-Baslat.bat
```

- **Testleri çalıştırma:** `powershell -NoProfile -ExecutionPolicy Bypass -STA -File .\test\kasavm.test.ps1`
- **Mevcut kasayı büyütme:** `.\Kasa-Boyut-Buyut.bat`
- **Kurulum paketi (`.exe`) derleme:** [Inno Setup 6](https://jrsoftware.org/isinfo.php) ile `installer\KasaVM-Setup.iss` dosyasını derleyin.

Detaylı Türkçe rehber için [KULLANIM-REHBERI.html](KULLANIM-REHBERI.html) dosyasını tarayıcıda açabilirsiniz.

---

## 🇬🇧 English

**KasaVM** is a Windows PowerShell + WPF launcher that creates a single dynamic **VeraCrypt (AES-256 + SHA-512)** encrypted container (`kasa.hc`) and runs a complete, portable **Windows 11 Virtual Machine (Oracle VirtualBox)** entirely inside it — leaving zero VM registrations or plaintext files on the host system.

> **KasaVM vs. KasaOS**
> - **KasaVM** (this repo): Full isolated Windows 11 VM inside a single encrypted `.hc` file, able to run any native desktop Windows application.
> - **KasaOS**: If you want a lightweight encrypted desktop environment without VirtualBox or a Windows ISO, check out the sibling **[KasaOS](https://github.com/edizdar/KasaOS)** project.

### Key Features
- **Zero Host Footprint:** The virtual disk (`KasaVM.vdi`), `VBOX_USER_HOME`, and shared folder (`PaylasilanDosyalar`) all live inside the mounted encrypted drive (`V:\`), which is automatically dismounted when the VM stops.
- **Dynamic Storage (`250 GB` Default Ceiling):** Defaults to a `250 GB` dynamic vault (`200 GB` virtual `C:` + `50 GB` shared headroom), with presets up to `500 GB`. Only consumes actual written data on the host disk.
- **Non-Destructive Vault Resizer (`Kasa-Boyut-Buyut.bat`):** Safely migrates an existing vault to a larger dynamic container while keeping the original as a backup (`kasa_eski_yedek.hc`), resizes `KasaVM.vdi`, and places a one-click guest partition expander (`Z:\C-Diskini-Genislet.bat`).
- **Per-Launch Tuning:** Choose `Keep Current` or adjust RAM (`4–16 GB`), CPU (`2–8 cores`), and network mode (**Bridged / Local LAN & Casting** or **Isolated NAT**).
- **VirtualBox Performance Tuning:** Automatically configures `VT-x`, `Nested Paging`, `Large Pages`, `VPID`, `Hyper-V Paravirt`, `PAE`, `HPET`, `USB Tablet`, `SATA Host I/O Cache`, and `SSD/TRIM` (`nonrotational` + `discard`).
- **Secure Header Wipe:** Cryptographically overwrites primary and backup VeraCrypt headers when permanently destroying a vault.

### Quick Install (Recommended)
1. Download and run `KasaVM-Kurulum.exe` from the **[Releases](https://github.com/edizdar/KasaVM/releases/latest)** page.
2. Keep **"Install missing engines (VeraCrypt & VirtualBox)"** checked during setup.
3. Open **KasaVM** from the Desktop shortcut, create a vault with your Windows 11 `.iso`, and boot securely.

### Run from Source & Tests
Requirements: **Windows 10/11**, **PowerShell 5.1**, **VeraCrypt**, **Oracle VirtualBox**

```powershell
git clone https://github.com/edizdar/KasaVM.git
cd KasaVM
.\KasaVM-Baslat.bat
```

- **Run automated checks:** `powershell -NoProfile -ExecutionPolicy Bypass -STA -File .\test\kasavm.test.ps1`
- **Resize existing vault:** `.\Kasa-Boyut-Buyut.bat`
- **Build Windows installer:** Compile `installer\KasaVM-Setup.iss` with Inno Setup 6.

## Hakkında / About
- **Geliştirici / Developer:** Erol Dizdar
- **Web:** [https://www.eroldizdar.tr](https://www.eroldizdar.tr)
- **GitHub:** [https://github.com/edizdar/KasaVM](https://github.com/edizdar/KasaVM)

## License
Distributed under the [MIT License](LICENSE).
