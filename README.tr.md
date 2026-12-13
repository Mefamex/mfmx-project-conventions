# mfmx-project-conventions

**🇬🇧 [English](./README.md)** · **🇹🇷 Türkçe**

<p align="center"><img src="./assets/social-preview.png" alt="mfmx-project-conventions: Hafızayı sohbete değil, diske sabitle" width="100%"></p>

|              |                                                                |
| ------------ | -------------------------------------------------------------- |
| **Author**   | [Mefamex](https://github.com/Mefamex)                          |
| **Website**  | [https://mefamex.com](https://mefamex.com)                     |
| **License**  | MIT                                                            |
| **Created**  | 2026-11-07                                                     |
| **Updated**  | 2026-12-12                                                     |
| **Stack**    | Markdown, YAML, just / GNU Make, Bash (Git hook)               |
| **Platform** | Linux, macOS, Windows (`just` ile WSL'siz); her Git deposu     |
| **Status**   | Active Development                                             |

**Tek geliştirici ve küçük ekiplerin (1–3 kişi)** AI kodlama ajanlarıyla (Claude Code, OpenCode, Antigravity, Cursor vb.) haftalarca/aylarca yürüttüğü projeler için hafif, modüler disk-hafıza protokolü ve mühendislik şablonları.  
Temel ilke: **"Hafızayı sohbete değil, diske sabitle."** 5 dosyalık Çekirdek ile başlayın, opsiyonel modülleri yalnızca proje büyüdükçe açın ya da tüm repoyu doğrudan global Agent Skill ([`SKILL.md`](./SKILL.md)) olarak kurun.  
Bu README de [`docs/standards/README.STANDARDS.md`](./docs/standards/README.STANDARDS.md) kurallarına göre yazılmıştır; kendi README'nizi hazırlarken örnek olarak kullanabilirsiniz.

> **Ne zaman kullanılır / ne zaman KULLANILMAZ:** AI ajanlarıyla uzun soluklu geliştirme yapılan projelerde bağlam kaybını ve aynı çıkmaz sokaklara tekrar girmeyi kesmek için idealdir. İki günlük hackathon'larda, tek seferlik ufak betiklerde (yük > fayda) ya da halihazırda Jira/Linear + oturmuş CI/CD kullanan 15+ kişilik şirket ekiplerinde **kullanmayın**.

> **Çalışmaya başlarken (geliştirici ve AI ajanı):** Tüm çalışma belgeleri `docs/` altındadır. Her oturumda önce [`docs/TODO.md`](./docs/TODO.md) (Bağlam Çapası, Hızlı Giriş, aktif sprint), sonra [`docs/ASK.md`](./docs/ASK.md) (açık sorular ve Karara Bağlananlar kapısı), sonra [`docs/NOTES.md`](./docs/NOTES.md) okunur. Bir özellik üzerinde çalışılacaksa [`docs/features/README.md`](./docs/features/README.md) dizininden yalnızca o özelliğin dosyası açılır. Varsa gizli notlar için [`docs/NOTES.local.md`](./docs/NOTES.local.example.md) ve özelliğin `.local.md` dosyası da tam yoluyla okunur (repoya girmez, arama araçları göstermez; içeriği dışarı taşınmaz). Kurallar [`docs/standards/`](./docs/standards/) altındadır.

---

## 1. Mimari ve Akış

Dosyaların bir iş döngüsü içinde birbirine bağlanışı (iş bitince sıradaki görev için tekrar `docs/TODO.md`):

```text
[ docs/TODO.md ] ──> [ Kodlama ] ──┬──> Belirsizlik ──> [ docs/ASK.md ] ──cevap──> [ docs/ASKED/<konu>.md ]
                                   ├──> Öğrenilen kısıt / elenen yol ──> [ docs/NOTES.md ]
                                   ├──> Özelliğin bugünkü hâli ──> [ docs/features/<ozellik>.md ]
                                   ├──> Gizli bağlam ──> [ docs/NOTES.local.md ] (repoda yok)
                                   └──> [ make verify ] ──> [ docs/TODO.DONE.md ] ──> commit ──> onay ──> push
```

---

## 2. Temel Yetenekler

* **Bağlam kaybını önler (context drift):** Projenin amacı `docs/TODO.md` başındaki Bağlam Çapası'nda, kararların gerekçesi `docs/NOTES.md`'de durur; oturum sıfırlansa da kimse sıfırdan başlamaz.
* **Tahminle kodlamayı engeller:** Kritik ikilemler `docs/ASK.md`'ye seçenekleriyle yazılır; otonom alınan kararlar "Kendi Kararım" tablosuyla onaylanana kadar denetlenebilir kalır.
* **Verilen kararı unutturmaz:** Cevaplanan sorular `docs/ASKED/<konu>.md` dosyalarında silinmeden tutulur; `docs/ASK.md` sonundaki kapı listesi her oturumda okunduğu için karar gözden kaçmaz, değişen karar "Geçersiz" olarak işaretlenir.
* **Özelliği tek dosyada anlatır:** İsteğe bağlı `docs/features/` klasöründe her özelliğin bugünkü hâli (nasıl çalışır, ayarlar, tuzaklar, nasıl test edilir) tek dosyadadır; ajan yalnızca üzerinde çalıştığı özelliğin dosyasını okur.
* **Doğrulanmamış iddiayı kapatır:** Tekrarlanabilir doğrulama komutu ve kısa sonucu `docs/TODO.DONE.md`'ye yazılmadan iş bitmiş sayılmaz; bağlayıcı kanıt CI'dadır.
* **Sızıntıyı erken yakalar (iki katmanlı):** Repoda versiyonlanan `.githooks/pre-commit` eklenen satırları tarar (`gitleaks` yoksa açık uyarıyla regex fallback çalışır); CI aynı taramayı `--no-verify` ile atlanamaz biçimde aynalar.
* **Her yığında aynı komutlar:** `make install`, `make run`, `make verify` her projede aynı anlamı taşır.

---

## 3. Teknoloji Yığını ve Gereksinimler

- **Zorunlu:** Git.
- **Görev çalıştırıcı (BİRİNİ seçin):** [`just`](https://just.systems) (`justfile` — çapraz platform / Windows WSL'siz kullanım için önerilir), GNU Make (`Makefile` — Linux/macOS) veya projenizin kendi runner'ı (`package.json`, `pyproject.toml`).
- **İsteğe bağlı:** [gitleaks](https://github.com/gitleaks/gitleaks) (secret taraması), projenizin linter / formatter araçları.
- **Dayandığı standartlar:**
  - Conventional Commits v1.0.0 (`@commitlint/config-conventional` uyumlu)
  - Atomik commit ilkesi: refaktör ile özellik / düzeltme ayrı commitlenir
  - Keep a Changelog + tekrarlanabilir doğrulama komutları (bağlayıcı kanıt CI'dadır)
  - Self-documenting görev çalıştırıcı: tek başına `just` veya `make` hizalı yardım menüsü basar
  - 12-Factor App: yapılandırma ortam değişkeniyle ezilebilir

---

## 4. Kurulum ve Hızlı Başlangıç

### 4.1. Global Agent Skill Olarak Kurulum (Önerilen)

Bu repoyu ajanınızın global skills klasörüne klonladığınızda [`SKILL.md`](./SKILL.md) ve tüm şablonlar her projede otomatik görünür; kuralları her repoya kopyalamanız gerekmez ve `/init` çalıştırıldığında kurallarınız ezilmez.

Kanonik konum `~/.agents/skills/mfmx-project-conventions`; yalnızca kendi klasörünü okuyan ajanlar için symlink oluşturulur:

```bash
git clone https://github.com/Mefamex/mfmx-project-conventions.git ~/.agents/skills/mfmx-project-conventions
ln -sfn ~/.agents/skills/mfmx-project-conventions ~/.claude/skills/mfmx-project-conventions
# var olan klasörler için tekrarlayın: ~/.gemini/config/skills, ~/.codex/skills,
# ~/.copilot/skills, ~/.cline/skills, ~/.pi/agent/skills, ~/.qwen/skills,
# ~/.config/opencode/skills
```

Ya da yardımcı script halletsin (yalnızca zaten var olan ajan klasörlerini bağlar, üzerine yazmaz):

```bash
scripts/install-skill.sh --dry-run   # önce planı göster
scripts/install-skill.sh             # klonla + bağla
just skill-install                  # görev çalıştırıcısıyla aynısı
```

Yeni sürüm var mı, kurulum sırasında veya istediğinizde kontrol edin (salt okunur, asla pull yapmaz):

```bash
scripts/check-update.sh              # veya: just skill-check-update
```

Güncelleme varsa elle uygulayın ve yeni bir ajan oturumu başlatın (yüklü skill oturum ortasında yenilenmez):

```bash
git -C ~/.agents/skills/mfmx-project-conventions pull --ff-only
```

> **Windows:** `just skill-install` ve `just skill-check-update` yerel PowerShell recipe'leri çalıştırır (WSL veya Git Bash gerekmez) ve symlink yerine dizin junction kullanır.

### 4.2. Modüler Manuel Kurulum (Önce Çekirdek, Gerektikçe Opsiyoneller)

```bash
# 1. Repoyu klonlayın
git clone https://github.com/Mefamex/mfmx-project-conventions.git

# 2. Çekirdek (buradan başlayın — 5 dosya + .gitattributes)
mkdir -p ./projem/docs
cp mfmx-project-conventions/{.gitignore,.gitattributes} ./projem/
cp mfmx-project-conventions/docs/{TODO.md,TODO.DONE.md,NOTES.md,STRUCTURE.md} ./projem/docs/

# 3. Opsiyonel modüller — YALNIZCA projenizin gerçekten ihtiyaç duyduklarını alın:
#   a) Görev çalıştırıcı (BİRİNİ seçin: çapraz platform/Windows için justfile, Unix için Makefile)
cp mfmx-project-conventions/justfile ./projem/        # veya Makefile
#   b) Karar kuyruğu ve konu bazlı arşiv
mkdir -p ./projem/docs/ASKED
cp mfmx-project-conventions/docs/ASK.md ./projem/docs/
cp mfmx-project-conventions/docs/ASKED/_TEMPLATE.md ./projem/docs/ASKED/
#   c) Yapılandırma şablonları, gizli notlar, changelog ve versiyonlanan Git hook'ları
cp mfmx-project-conventions/{CHANGELOG.md,config.example.yaml,.env.example} ./projem/
cp mfmx-project-conventions/docs/NOTES.local.example.md ./projem/docs/
cp -r mfmx-project-conventions/.githooks ./projem/
#   d) Özellik belgeleri (proje 4+ özelliğe ulaşınca)
mkdir -p ./projem/docs/features
cp mfmx-project-conventions/docs/features/{README.md,_TEMPLATE.md} ./projem/docs/features/

# 4. Görev çalıştırıcıyı yığınınıza göre doldurup yerel dosyaları + Git hook'larını kurun
cd projem && just install    # veya make install
```

Sonra:

1. `docs/TODO.md` başındaki Bağlam ve Amaç kısmını doldurun, görevleri sıralayın. `docs/STRUCTURE.md`'yi ana klasörler ve kritik giriş noktalarıyla sınırlı tutun.
2. `justfile` / `Makefile` içindeki `# [...]` satırlarını gerçek komutlarla değiştirin.
3. Öğrenilen kısıtları ve elenen yolları `docs/NOTES.md`'ye kaydedin. `docs/ASK.md` veya `docs/features/` kullanıyorsanız içlerindeki kuralları izleyin.
4. Biten görevi `docs/TODO.DONE.md`'nin en üstüne taşıyın (kayan pencere: son 10–15 iş; eskiler `docs/archive/todo.done/YYYY-MM.md` altına).
5. `docs/standards/GIT_STANDARDS.md` kurallarıyla atomik commit atın; onay olmadan push etmeyin.

### 4.3. AI Ajanı ile Kurulum (Skill Kurmadan)

Projenizi AI ajanınızda açıp şu promptu verin. Skill kurulu olmadığı için 5. adım kuralları diske yazar; böylece sonraki oturumda da geçerli kalırlar:

```text
Bu projeye MFMX proje standartlarını kur.
Kaynak: https://github.com/Mefamex/mfmx-project-conventions

1. OKU: Kaynağı bu projenin dışında geçici bir klasöre klonla (klonlayamıyorsan ham dosyaları oku). Önce SKILL.md'yi, sonra docs/standards/GIT_STANDARDS.md'yi oku. Gerçek şablon dosyalarını kullan; ezberden yeniden yazma.

2. ANALİZ ET (henüz hiçbir şeyi değiştirme): Projenin boyutunu, yığınını, işletim sistemini, CI'ını, mevcut belgelerini, görev çalıştırıcısını ve Git hook'larını incele. Küçük bir betik veya kısa ömürlü bir projeyse bunu söyle ve kurulumu atlamayı öner.

3. ÖNER VE BEKLE: Dosya, işlem (oluştur / birleştir / atla) ve tek satırlık gerekçe içeren bir tablo göster, sonra onayımı bekle.
   - Çekirdek: .gitignore, .gitattributes, docs/TODO.md, docs/TODO.DONE.md, docs/NOTES.md, docs/STRUCTURE.md
   - Opsiyonel, YALNIZCA bu projenin ihtiyacı varsa: tek bir görev çalıştırıcı (justfile, Makefile veya yığının kendi aracı), .githooks/, docs/ASK.md + docs/ASKED/, config.example.yaml + .env.example, docs/NOTES.local.example.md, CHANGELOG.md, docs/features/ (4+ özellik)

4. UYGULA (yalnızca onayladıklarımı):
   - Mevcut dosyaların üzerine yazma, onları silme; içeriğimi koruyarak birleştir.
   - Şablonları bu projenin gerçek bilgileriyle doldur. Yer tutucuları ve örnek kayıtları kaldır, kaynak reponun kendi CHANGELOG geçmişini kopyalama. Emin olmadığında tahmin etme, bana sor.
   - Dosyaları benimle konuştuğun dilde yaz.

5. KALICI YAP: docs/standards/ içindeki GIT_STANDARDS.md, PRE_COMMIT_CHECKLIST.md ve PRE_PUSH_CHECKLIST.md dosyalarını bu projede aynı klasöre kopyala, atladığın dosyalara giden linkleri düzelt. Oturum başında yüklediğin talimat dosyasına (AGENTS.md, CLAUDE.md, GEMINI.md vb.) kısa bir "Proje standartları" bölümü ekle: oturum okuma sırası (docs/TODO.md, varsa docs/ASK.md, docs/NOTES.md, docs/STRUCTURE.md), docs/standards/GIT_STANDARDS.md linki ve "onayım olmadan push yapma" kuralı.

6. DOĞRULA: Görev çalıştırıcının yardım ve verify komutlarını (yoksa projenin kendi test/lint komutlarını) çalıştırıp gerçek çıktıyı göster. Ardından git status çıktısını göster; oluşturduğun, birleştirdiğin ve atladığın dosyaları listele, geçici klonu sil. Onayım olmadan commit atma; açık onayım olmadan asla push yapma.
```

---

## 5. Yapılandırma

- Repoda yalnızca şablon `config.example.yaml` izlenir. Gerçek ayarlar `config.yaml`'dadır, `.gitignore`'dadır ve `make install` dosya yoksa örnekten kopyalar.
- Öncelik sırası: **Ortam değişkeni (ENV) > `config.yaml` > kod içi varsayılan.**
- ENV adı: `<ÖNEK>_<BÖLÜM>_<ANAHTAR>` (örn. `system.timeout_sec` → `APP_SYSTEM_TIMEOUT_SEC`).
- Süre ve boyut alanlarında birim ada eklenir: `timeout_sec`, `delay_ms`, `max_size_mb`.
- API anahtarı, şifre ve token **asla** `config.yaml`'a yazılmaz; ortam değişkeninden veya repoya girmeyen `.env` dosyasından okunur.

---

## 6. Kullanım ve Komutlar

```bash
# Yardım menüsü (varsayılan hedef)
make

# Taze klonda kurulum / çalıştırma / commit ve push öncesi tam doğrulama
make install
make run
make verify

# Versiyonlanan Git hook'larını etkinleştirin (make install bunu otomatik yapar)
git config core.hooksPath .githooks

# Bu reponun kendi bütünlük testi (CI her PR'da da çalıştırır)
bash scripts/check.sh
```

---

## 7. Güvenlik ve Kırmızı Çizgiler

1. **Tahmin yasak:** Emin olunmayan yerde varsayımla koda girilmez; soru sorulur ya da `docs/ASK.md`'ye yazılır.
2. **Push izne tabi:** Lokal commit serbesttir; `git push` yalnızca açık kullanıcı onayıyla çalışır. `--force` yasaktır.
3. **Kanıt şartı:** Tekrarlanabilir `build`, `test` veya `lint` komutu (exit code 0) çalıştırılıp `docs/TODO.DONE.md`'ye komut + kısa sonuç (ham log dökümü değil) yazılmadan iş bitti sayılmaz. Bağlayıcı doğrulama kanıtı CI'dadır; boş şablon Makefile'ın `make verify` çıktısı kanıt değildir.
4. **Sıfır kalıntı:** İş bitiminde geçici dosyalar, process'ler ve log artıkları temizlenir (`make clean`).
5. **Sıfır sızıntı:** Secret ve kişisel veri (telefon, IP, SSID, şifre, token) çalışma dosyalarına da git geçmişine de girmez. Gizli bağlam repoya girmeyen `docs/NOTES.local.md`'ye, özelliğe özgü gizli maddeler `docs/features/<ozellik>.local.md`'ye yazılır; içeriği izlenen dosyalara, commit / PR metnine veya CHANGELOG'a taşınmaz.

---

## 8. Proje Yapısı (Ana Dizin)

Ana dizindeki dosya ve klasörler. Tüm klasörlerin ve önemli dosyaların haritası için: [`docs/STRUCTURE.md`](./docs/STRUCTURE.md).

- [`SKILL.md`](./SKILL.md) — Global AI Agent Skill tanımı (offline-safe, tek komutla kurulum).
- [`CHANGELOG.md`](./CHANGELOG.md) — Okuyucuya yönelik değişiklik özeti.
- [`config.example.yaml`](./config.example.yaml) — Yapılandırma şablonu; gerçek `config.yaml` bundan kopyalanır ve repoya girmez.
- [`.env.example`](./.env.example) — Ortam değişkeni şablonu; gerçek `.env` repoya girmez.
- [`justfile`](./justfile) — Çapraz platform görev çalıştırıcı (Windows WSL'siz, macOS, Linux); tek başına `just` komutları listeler.
- [`Makefile`](./Makefile) — Unix görev çalıştırıcı; tek başına `make` yardım menüsünü basar (`justfile` veya `Makefile`'dan biri seçilir).
- [`.gitignore`](./.gitignore) — Secret, yerel ayar, önbellek, derleme ve OS artıkları.
- [`.gitattributes`](./.gitattributes) — Çapraz platform satır sonu (`eol=lf` varsayılanı, Windows betikleri CRLF), binary koruması ve `merge=union`.
- [`.githooks/`](./.githooks/) — Versiyonlanan Git hook'ları (`pre-commit`, `pre-push`); `make install` ile `core.hooksPath` üzerinden etkinleşir.
- [`LICENSE`](./LICENSE) — MIT lisansı.
- [`scripts/`](./scripts/) — Bu reponun kendi araçları ve isteğe bağlı global skill yardımcıları; şablon değildir, hedef projelere kopyalanmaz.
    - [`check.sh`](./scripts/check.sh) — Bütünlük testi; `bash scripts/check.sh` ile çalışır.
    - [`install-skill.sh`](./scripts/install-skill.sh) / [`install-skill.ps1`](./scripts/install-skill.ps1) — Bu repoyu global ajan skill'i olarak klonlar ve var olan ajan klasörlerini bağlar.
    - [`check-update.sh`](./scripts/check-update.sh) / [`check-update.ps1`](./scripts/check-update.ps1) — Salt okunur sürüm kontrolü; asla pull yapmaz.
- [`.github/`](./.github/) — GitHub ayarları.
    - [`workflows/check.yml`](./.github/workflows/check.yml) — CI: Linux'ta `scripts/check.sh`, Windows'ta PowerShell smoke testleri; her PR'da ve `main`'e push'ta.
    - [`scripts/windows-smoke.ps1`](./.github/scripts/windows-smoke.ps1) — Skill yardımcı script'leri için Windows smoke testi (parser, junction, çevrimdışı güncelleme kontrolü).
- [`docs/`](./docs/) — Tüm çalışma belgeleri ve kurallar.
    - [`TODO.md`](./docs/TODO.md) — Giriş kapısı: Bağlam Çapası, Hızlı Giriş, aktif sprint ve backlog.
    - [`ASK.md`](./docs/ASK.md) — Açık sorular, onay bekleyen "Kendi Kararım" kayıtları ve sonda Karara Bağlananlar kapısı.
    - [`NOTES.md`](./docs/NOTES.md) — Teknik bellek: kararların nedeni, elenen yollar, ölçülmüş sınırlar.
    - [`NOTES.local.example.md`](./docs/NOTES.local.example.md) — Gizli notlar şablonu; gerçek `docs/NOTES.local.md` repoya girmez.
    - [`STRUCTURE.md`](./docs/STRUCTURE.md) — Ana klasör sınırları ve kritik giriş noktaları haritası (çürümemesi için kısa tutulur).
    - [`TODO.DONE.md`](./docs/TODO.DONE.md) — Son tamamlanan işlerin kanıtlı haritası (kayan pencere: son 10–15 iş; eskiler `docs/archive/todo.done/YYYY-MM.md` altında).
    - [`ASKED/`](./docs/ASKED/) — Cevaplanmış soruların konu bazlı kalıcı karar kayıtları; şablon: [`_TEMPLATE.md`](./docs/ASKED/_TEMPLATE.md).
    - [`features/`](./docs/features/) — (İsteğe bağlı) Özellik başına bugünkü hâl belgeleri; dizin: [`README.md`](./docs/features/README.md), şablon: [`_TEMPLATE.md`](./docs/features/_TEMPLATE.md).
    - [`standards/`](./docs/standards/) — Nasıl çalışılır: Git standartları, commit / push kontrol listeleri, README standardı.

---

## 9. Lisans

[MIT](./LICENSE) — [Mefamex](https://github.com/Mefamex)
