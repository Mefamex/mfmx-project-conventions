# STRUCTURE — mfmx-project-conventions

> **Amaç:** "Aradığım şey nerede?" ve "Baktığım şey ne işe yarıyor?" sorularını cevaplar. Projeyi kodlamaya veya devam ettirmeye başlayan kişi (insan ya da AI ajanı) önce buraya bakar.  
> **Zorunluluk:** Her projede bulunur; README yalnızca ana dizini anlatır ve buraya atıf yapar.

> **Yazım Kuralları (İkiye Bölme İlkesi — Çürümeyi Önleme):**  
> 1. **Klasörler ve Giriş Noktaları Elle Tutulur (Maks. 10–15 Satır):** Ana klasörlerin ve kritik giriş noktalarının ne işe yaradığı Bölüm 1'de elle yazılır. Üretilen veya `.gitignore`'daki klasörler de (`.git/`, `.venv/`, `node_modules/`, `dist/`) yazılır ve açıklamasında `(repoda yok)` / `(üretilir)` belirtilir; bunların **yalnızca adı** yazılır, içeriği asla listelenmez.  
> 2. **Dosya Listesi Minimal Tutulur veya Otomatik Üretilir:** Tek tek dosya adları sık değişir ama mimari sınırlar aylarca sabit kalır. Bölüm 2'de yalnızca kritik/giriş dosyaları listelenir ve uzun klasörlerin sonuna `- ...` konur; büyüyen projelerde tam dosya listesi manuel tutulmaz, gerektiğinde `git ls-files` ile anlık alınır.  
> 3. **Tek Satır Açıklama:** Her satırın açıklaması `#` ile başlar ve tek satırdır. "Nasıl çalışır" buraya değil [`NOTES.md`](./NOTES.md)'ye yazılır.  
> 4. **Link Yok:** Ağaçlarda link verilmez; yollar okunarak ve aranarak bulunur. (Linkler taşınmalarda kırılır; yol adı kırılmaz.)  
> 5. **Biçim:** Kutu çizim karakterleri (`├──`) yerine girintili liste (`- klasor/`) kullanılır; girinti 4 boşluktur. Ana dizin için ayrıca `- ./` satırı yazılmaz; kökteki dosya ve klasörler en sol seviyede, aynı girintide durur.  
> 6. **Güncelleme Tetikleyicisi:** Yalnızca klasör veya kritik giriş noktası eklenince, silinince veya adı değişince **aynı commit'te** güncellenir; sıradan dosya eklemelerinde bu dosyaya dokunmak gerekmez.

<!-- Şablon: https://github.com/Mefamex/mfmx-project-conventions — güncel sürümü ve diğer şablonları orada bulabilirsiniz. -->

---

## 1. Klasör Yapısı

```text
- .git/                  # (repoda yok, git tarafından üretilir) Sürüm geçmişi
- .githooks/             # Versiyonlanan Git hook'ları (pre-commit, pre-push); make install ile etkinleşir
- .github/               # GitHub ayarları
    - workflows/         # GitHub Actions: her PR'da scripts/check.sh çalışır
- scripts/               # Bu reponun kendi araçları (şablon değildir, kopyalanmaz)
- docs/                  # Tüm çalışma belgeleri: görevler, sorular, kararlar, notlar, yapı haritası
    - archive/           # (İsteğe bağlı, zamanla oluşur) Eski kayıtların ay bazlı arşivi (oturum başında okunmaz)
        - todo.done/     # TODO.DONE.md 15 kaydı geçince taşınan aylık dosyalar (YYYY-MM.md)
    - ASKED/             # Cevaplanmış soruların konu bazlı kalıcı karar kayıtları
    - features/          # (İsteğe bağlı) Özellik başına bugünkü hâl belgeleri ve dizini
    - standards/         # NASIL ÇALIŞILIR: kural belgeleri ve kontrol listeleri
```

---

## 2. Dosya Yapısı

```text
- README.md                        # Vitrin (İngilizce): ne olduğu, nasıl kurulur, nasıl kullanılır
- README.tr.md                     # README'nin Türkçe sürümü; iki dosya birlikte güncellenir
- SKILL.md                         # Global AI Agent Skill tanımı (offline-safe, /init korumalı tek komut kurulum)
- assets/
    - social-preview.png           # README görseli ve GitHub sosyal önizleme görseli (1280×640)
- CHANGELOG.md                     # Okuyucuya yönelik değişiklik özeti (en yeni üstte)
- config.example.yaml              # Yapılandırma şablonu; gerçek config.yaml bundan kopyalanır
- config.yaml                      # (repoda yok) Gerçek ayarlar; make/just install oluşturur
- .env.example                     # Ortam değişkeni şablonu; gerçek .env repoya girmez
- .env                             # (repoda yok) Gerçek ortam değişkenleri ve secret'lar; make/just install oluşturur
- justfile                         # Platform bağımsız görev çalıştırıcı (Windows WSL gerektirmez, macOS, Linux)
- Makefile                         # Unix görev çalıştırıcı: install, run, verify, clean... (projede sadece biri seçilir)
- .gitattributes                   # Çapraz platform satır sonu (EOL), binary koruması ve merge=union
- ...                              # LICENSE, .gitignore
- .githooks/
    - pre-commit                   # Gizli dosya / gitleaks / debug / hızlı lint kancası
    - pre-push                     # Korumalı dal engeli + make verify kancası
- .github/
    - workflows/
        - check.yml                # CI: PR ve main push'ta bütünlük testini çalıştırır
- scripts/
    - check.sh                     # Bütünlük testi: linkler, make install, hook'lar, özellik dizini, şablon notu, etiketler
- docs/
    - TODO.md                      # Giriş kapısı: Bağlam Çapası + Hızlı Giriş + aktif sprint
    - ASK.md                       # Açık sorular, onay bekleyen kararlar, sonda karar kapısı
    - NOTES.md                     # Teknik bellek: neden, elenen yollar, ölçülmüş sınırlar
    - NOTES.local.example.md       # Gizli notlar şablonu
    - NOTES.local.md               # (repoda yok) Gizli / yerel notlar; make install oluşturur
    - STRUCTURE.md                 # Bu dosya: sabit klasör sınırları ve kritik giriş dosyaları
    - TODO.DONE.md                 # Son tamamlanan işlerin kanıtlı haritası (kayan pencere: son ~10-15 iş; eskiler archive/todo.done/)
    - ASKED/
        - _SABLON.md               # Konu dosyası şablonu
        - <konu-adi>.md            # Her mikro konu: üstte geçerli karar, altta geçmiş
    - features/
        - README.md                # Kurallar ve özellik dizini (özellik, tek cümle, durum, gizli)
        - _SABLON.md               # Özellik dosyası şablonu
        - <ozellik-adi>.md         # Bir özelliğin bugünkü hâli: nasıl çalışır, ayarlar, tuzaklar, test
        - <ozellik-adi>.local.md   # (repoda yok) Yalnız gerekiyorsa: özelliğe özgü gizli maddeler
    - standards/
        - GIT_STANDARDS.md         # Commit formatı ve tipleri, sürümleme, push izne tabi
        - PRE_COMMIT_CHECKLIST.md  # Commit öncesi kontrol listesi + örnek hook
        - PRE_PUSH_CHECKLIST.md    # Push öncesi kontrol listesi + örnek hook
        - README.STANDARDS.md      # README nasıl yazılır: meta tablosu, başlık sırası
```
