# CHANGELOG — mfmx-project-conventions

> **Recording Rules:**  
> 1. **Written for Readers:** Answers *"what changed and how does it affect me?"* Not a raw git log dump—group related commits into concise bullets.  
> 2. **Reverse Chronological:** Always prepend the latest entry at the **top**.  
> 3. **Heading Format:** `## YYYY-MM-DD | summary title` (or `## YYYY-MM-DD | v1.2.0 | summary title` for releases).  
> 4. **Bullet Format:** `- **short label :** description` (no tables; indent sub-bullets by one level if needed).  
> 5. **Call Out Key Impacts:** Clearly label `Removed`, `Renamed`, `Security`, or `Breaking Change` in the bullet label.  
> 6. **Difference from `TODO.DONE.md`:** [`docs/TODO.DONE.md`](./docs/TODO.DONE.md) is the engineering log (task + root cause + verification command); CHANGELOG summarizes only user-facing outcomes.  
> 7. **Unreleased (optional):** Keep an `## Unreleased` heading at the top and rename it with date + version on release.

<!-- Template: https://github.com/Mefamex/mfmx-project-conventions — latest version and other templates live there. -->

---

## 2026-12-13 | v3.1.1 | Windows PowerShell junction fix and windows-latest CI

- **Windows CI (`windows-latest`) :** `.github/workflows/check.yml` now has a `windows-scripts` job that runs the PowerShell smoke test under both Windows PowerShell 5.1 and PowerShell 7. The existing Linux job is unchanged.
- **Windows smoke test :** `.github/scripts/windows-smoke.ps1` parses `scripts/*.ps1`, tests `install-skill.ps1` (dry run, local clone, NTFS junction, idempotent second run), and tests `check-update.ps1` offline against a non-git folder and a local bare remote with annotated tags (`Up to date` and `UPDATE AVAILABLE`).
- **Fix (Windows PowerShell 5.1) :** `install-skill.ps1` compared junction targets with `Resolve-Path`, which does not dereference junctions in 5.1, so a second run reported a false "wrong target". It now compares normalized junction targets, and the smoke test verifies the junction with a probe file.
- **Testability :** `install-skill.ps1` accepts `-AgentHome` (default `$HOME`), and `check-update.ps1` passes `-WorkingDirectory` to `Start-Process`.
- **How to update :** `git -C ~/.agents/skills/mfmx-project-conventions pull --ff-only`, then start a new agent session.

## 2026-12-13 | v3.1.0 | Global skill install/update helpers and portable SKILL.md

- **Global skill install (PR #13) :** New `scripts/install-skill.sh` / `install-skill.ps1` clone this repo into `~/.agents/skills/mfmx-project-conventions` and link only agent skill folders that already exist (`~/.claude`, `~/.gemini`, `~/.codex`, `~/.copilot`, `~/.cline`, `~/.pi`, `~/.qwen`, `~/.config/opencode`). Idempotent, `--dry-run` supported, and it never overwrites an existing clone, plain copy, or foreign link. Windows uses native PowerShell and directory junctions (no WSL or Git Bash).
- **Read-only update check (PR #13) :** New `scripts/check-update.sh` / `check-update.ps1` compare the local tag/HEAD (`git describe --tags --dirty`) with the latest remote release tag. They never pull, exit cleanly when offline, on timeout, or when the target is not a Git clone, and print the version, CHANGELOG link, manual `git pull --ff-only` command, and the new-session note when an update exists.
- **Task runner shortcuts :** `make skill-install`, `make skill-check-update`, and the matching `just` recipes (Unix bash, Windows PowerShell).
- **Offline-safe flow kept :** `SKILL.md` still forbids automatic network checks at session start. The update check runs only at bootstrap or on request, and an update always needs approval plus a new session to take effect.
- **Portable `SKILL.md` source note (PR #12) :** Version information now points to `CHANGELOG.md` instead of a pinned version, and the template location is explained for both a full clone and a copied `SKILL.md`.
- **Docs and CI :** README section 4.1 (both languages) documents the canonical path, symlink pattern, helper scripts, Windows note, and update flow; `docs/STRUCTURE.md` maps the new files. `scripts/check.sh` now checks executable bits, `bash -n`, optional `shellcheck`, an isolated-HOME `--dry-run`, and a non-git update check.
- **How to update :** `git -C ~/.agents/skills/mfmx-project-conventions pull --ff-only` (or `git pull --ff-only` in your manual clone), then start a new agent session.

## 2026-12-12 | v3.0.1 | Better AI setup prompt and SKILL.md fixes

- **AI setup prompt (README 4.3) :** Rewritten as six steps: read, analyze, propose and wait, apply, make it permanent, verify. The agent now saves the conventions to the project's own instruction file (`AGENTS.md`, `CLAUDE.md`, etc.), so they still apply in later sessions without the skill installed. It also merges into existing files instead of overwriting them, uses the real templates, removes sample content, and does not commit or push without approval. `README.tr.md` has the same prompt in Turkish.
- **`SKILL.md` fixes :** Corrected the leftover Turkish keyword `Revizyon:` to `Revision:` to match `docs/NOTES.md`, added the missing `docs/NOTES.md` archive rule (~250-300 lines → `docs/archive/notes/YYYY.md`), and added a "Use when..." trigger to the description so agents know when to load the skill.
- **How to update :** If you installed the skill with `git clone`, run `git pull --ff-only` in its folder. No template files changed.

## 2026-12-02 | v3.0.0 | Modular protocol, English templates, global SKILL.md, justfile, and versioned hooks

- **Breaking Change — Canonical English templates :** All templates, rulebooks (`docs/standards/`), Git hooks, task runners, and `scripts/check.sh` are now standardized in English for LLM token efficiency and global adoption (`README.tr.md` remains as the Turkish showcase). `docs/ASKED/_SABLON.md` and `docs/features/_SABLON.md` were **Renamed** to `_TEMPLATE.md`, and the template header marker changed from `Şablon: https` to `Template: https`.
- **Breaking Change — Strict Conventional Commits v1.0.0 :** Removed non-standard `add` and `update` commit types and aligned `docs/standards/GIT_STANDARDS.md` and `PRE_COMMIT_CHECKLIST.md` with the 11 standard `@commitlint/config-conventional` types (`feat`, `fix`, `perf`, `revert`, `docs`, `style`, `refactor`, `test`, `build`, `ci`, `chore`) and accurate SemVer mappings.
- **Global Agent Skill (`SKILL.md`) :** Added an offline-safe, `/init`-safe root `SKILL.md` so the repository can be installed directly into `~/.claude/skills/`, `~/.gemini/config/skills/`, or `~/.config/opencode/skills/` with a single `git clone` and updated via `git pull --ff-only`.
- **Modular adoption & positioning :** Split setup into a 5-file **Core** (`TODO.md`, `TODO.DONE.md`, `NOTES.md`, `STRUCTURE.md`, `.gitignore` + `.gitattributes`) plus optional modules enabled as the project grows, with explicit guidance on when to use and when to skip.
- **Cross-platform task runner (`justfile`) :** Added a Windows-native (no WSL required), macOS, and Linux `justfile` template alongside `Makefile`, with the same 6 mandatory lifecycle targets.
- **Security — Versioned `.githooks/` + CI `gitleaks` :** Replaced copy-paste `.git/hooks/` snippets with versioned `.githooks/pre-commit` and `.githooks/pre-push` activated automatically via `git config core.hooksPath .githooks` in `install`. Added an explicit fallback warning when `gitleaks` is missing locally and added a `gitleaks` secret-scanning step to `.github/workflows/check.yml`.
- **Anti-bloat & anti-rot rules :** Added rolling-window archiving for `docs/TODO.DONE.md` (last 10–15 items; older entries in `docs/archive/todo.done/YYYY-MM.md`) and `docs/NOTES.md` (~250–300 line threshold → `docs/archive/notes/YYYY.md`), plus the two-part anti-rot rule for `docs/STRUCTURE.md`.
- **Cross-platform `.gitattributes` & CI-first verification :** Added `.gitattributes` (`* text=auto eol=lf`, CRLF for Windows scripts, binary protection, and `docs/TODO.DONE.md merge=union` with documented caveats) and clarified that `TODO.DONE.md` records repeatable commands + short results while CI is the authoritative proof.

## 2026-11-26 | İngilizce README

- **README İngilizce oldu :** Ana `README.md` artık İngilizce; Türkçe sürüm `README.tr.md` dosyasına taşındı. İki dosyanın başında dil geçiş linki var. İngilizce README'ye "Why?" bölümü ve şablonların şimdilik Türkçe olduğunu belirten bir dil notu eklendi; AI ajanı istemi, dosyaları kullanıcının dilinde üretmesini söylüyor.
- **Görsel :** `assets/social-preview.png` eklendi; README'nin başında ve GitHub sosyal önizlemesinde kullanılır.

## 2026-11-23 | v2.2.0 | Özellik belgeleri ve otomatik test

- **docs/features/ — özellik belgeleri :** Yeni, isteğe bağlı klasör. Her özelliğin bugünkü hâli (nasıl çalışır, ayarlar / ENV, sınırlar ve tuzaklar, nasıl test edilir, ilgili dosyalar) tek bir `docs/features/<ozellik>.md` dosyasında durur. Dosyalar `_SABLON.md`'den açılır ve `docs/features/README.md` dizininde birer satırla listelenir. Ajan yalnızca üzerinde çalıştığı özelliğin dosyasını okur. Proje 4 veya daha fazla özelliğe ulaşınca ya da bir özelliğin bilgisi 3 veya daha fazla belgeye dağılınca kullanılır.
- **Sınırlar :** Tarihçe `docs/TODO.DONE.md`'de (yeni isteğe bağlı `Özellik:` satırıyla), kararlar `docs/ASKED/`'de, açık işler `docs/TODO.md`'de kalır; özellik dosyası bunlara yalnızca link verir. `docs/NOTES.md` birden çok özelliği kesen bilgiyi tutar. Özelliğin davranışını değiştiren commit, dosyasını da aynı commit'te günceller; kontrol listelerine bu madde eklendi.
- **Özelliğe özgü gizli notlar :** Gerekirse `docs/features/<ozellik>.local.md` açılır; `docs/NOTES.local.md` ile aynı kurallar ve aynı `.gitignore` / pre-commit korumasıyla repoya girmez. Dizindeki "Gizli" sütunu bu dosyanın varlığını gösterir, çünkü arama araçları onu bulamaz.
- **Otomatik test (CI) :** Repoya `scripts/check.sh` bütünlük testi ve onu her PR'da ve `main`'e her push'ta çalıştıran GitHub Actions iş akışı (`.github/workflows/check.yml`) eklendi. Test; kırık linkleri, `make install` davranışını, pre-commit / pre-push hook'larını, şablon notunu, geçmişte gizli dosya olup olmadığını ve etiketlerin annotated olduğunu denetler. Bu araçlar reponun kendisi içindir, şablon olarak kopyalanmaz.
- **Özellik şablonu (`_SABLON.md`) :** Başta Ne Yapar, Durum, Gizli kısım, Son doğrulama (tarih + commit) ve ajanın dosyaya güvenmeden önce çalıştırdığı Doğrulama komutu bulunur. Bölümler: Değişmez Kurallar (YAPMA), Nasıl Çalışır, Ayarlar ve ENV (yalnızca adlar; değerlerin tek kaynağı `config.example.yaml`), Sınırlar ve Tuzaklar, Nasıl Test Edilir, İlgili Dosyalar (depo dışı yollar ve repoya girmeyen artefaktlar dahil), Bağlantılar. Dosyanın yaklaşık 100 satırı geçmemesi önerilir. Veri / makine öğrenmesi projelerinde hattın aşamaları (veri, eğitim, demo) da özellik sayılır.

## 2026-11-22 | v2.1.0 | Gizli notlar, PR akışı ve düzeltmeler

- **docs/NOTES.local.md :** Repoya girmemesi gereken notlar için yeni dosya: yerel yollar, iç adresler, kişi / müşteri adları, gizli bağlam ve bir secret'ın nerede durduğu. Secret'ın kendisi buraya da yazılmaz. Repoda şablonu `docs/NOTES.local.example.md` izlenir; `make install` gerçek dosyayı yoksa oluşturur.
- **Güvenlik — üç katmanlı koruma :** `.gitignore` `*.local` / `*.local.*` dosyalarını dışlar (`*.example.*` şablonları hariç); pre-commit hook `git add -f` ile zorlansa bile bu dosyaları commit'ten durdurur; pre-push kontrol listesi geçmişte sızıntı olup olmadığına bakar.
- **Ajan kuralları :** Dosya arama araçlarında görünmediği için README yönlendirmesine ve `docs/TODO.md` kurallarına tam yoluyla eklendi. İçeriği izlenen dosyalara, commit / PR metnine ve CHANGELOG'a taşınmaz; `git clean -x/-X` onaysız çalıştırılmaz; worktree'lerde dosyanın bulunmadığı belirtildi.
- **Düzeltmeler :** `make install` artık şablon dosyası (`config.example.yaml`, `docs/NOTES.local.example.md`) olmayan projelerde çökmüyor, yalnızca var olanı kopyalıyor; README'deki AI kurulum promptu gizli not şablonunu da listeliyor; README mimari şeması yeni yerleşime göre yeniden çizildi.
- **Dal ve PR akışı :** `docs/standards/GIT_STANDARDS.md`'ye 9. bölüm eklendi: `<type>/<kısa-açıklama>` dal adları, bir dal = bir konu, Ne değişti / Neden / Doğrulama bölümlü PR açıklaması, varsayılan merge commit (atomik commitler ve co-author bilgisi korunur) ve birleşince dalın silinmesi.
- **make install — .env :** `.env` de artık `config.yaml` ve `docs/NOTES.local.md` gibi, yoksa şablonundan (`.env.example`) oluşturuluyor.

## 2026-11-12 | v2.0.0 | Tüm çalışma belgeleri docs/ altında, config şablonu ve Hızlı Giriş

- **Kırıcı Değişiklik — yeni yerleşim :** `TODO.md`, `ASK.md` ve `NOTES.md` kökten `docs/` altına; `standards/` klasörü `docs/standards/` altına taşındı. Kökte yalnızca README, CHANGELOG, LICENSE, Makefile ve yapılandırma şablonları kaldı. Eski yollara verilen linkler çalışmaz.
- **Kırıcı Değişiklik — config.yaml → config.example.yaml :** Repoda artık yalnızca şablon izlenir. Gerçek `config.yaml` `.gitignore`'dadır; `make install` dosya yoksa şablondan oluşturur.
- **README yönlendirmesi :** README'nin başına, çalışma belgelerinin `docs/` altında olduğunu ve okuma sırasını (`docs/TODO.md` → `docs/ASK.md` → `docs/NOTES.md`) veren zorunlu bir blok eklendi; README standardına da kural olarak girdi.
- **docs/TODO.md — Geliştirici Hızlı Girişi :** Aktif Sprint'ten önce 1. bölüm olarak eklendi. Aniden gelen veya nereye yazılacağı belli olmayan fikirler Aciliyet ve Önem alanlarıyla buraya yazılır; ajan oturum başında bunları değerlendirip doğru bölüme ya da dosyaya taşır. Bölüm normalde boş durur.

## 2026-11-11 | v1.0.0 | Yeni yerleşim, kalıcı karar kaydı ve STRUCTURE.md

- **Yeni yerleşim :** Kural belgeleri `standards/` klasörüne (`GIT_STANDARDS.md`, `PRE_COMMIT_CHECKLIST.md`, `PRE_PUSH_CHECKLIST.md`, `README.STANDARDS.md`), proje hakkındaki kayıtlar `docs/` klasörüne (`STRUCTURE.md`, `TODO.DONE.md`, `ASKED/`) taşındı. Kökte yalnızca günlük çalışma dosyaları kaldı.
- **Yeniden adlandırıldı :** `pre_commit_checklist.md`, `pre_push_checklist.md`, `README.standarts.md` ve kökteki `TODO.DONE.md` yeni yerlerine taşındı; eski yollara verilen linkler çalışmaz.
- **docs/ASKED/ :** Cevaplanan her soru konu bazlı dosyaya işlenir; en üstte yürürlükteki karar, altında silinmeyen tarihli geçmiş durur. `ASK.md`'ye 6 adımlı cevap işleme akışı ve sonda "Karara Bağlananlar" kapısı eklendi.
- **docs/STRUCTURE.md :** Her projede zorunlu klasör ve dosya haritası. README artık yalnızca ana dizini anlatır ve bu dosyaya atıf yapar.
- **Güvenlik — pre-commit hook :** Türkçe locale'de secret taraması "API" gibi büyük harfli anahtarları kaçırıyordu; düzeltildi. Hook artık yalnızca eklenen satırları tarar.
- **Commit tipleri :** `add` ve `update` resmi commit tipi oldu.
- **Sürümleme :** `vMAJOR.MINOR.PATCH` etiketleri ve GitHub release kuralı eklendi (`standards/GIT_STANDARDS.md`, bölüm 8); release notu CHANGELOG kaydından alınır.
- **config.yaml :** ENV adı kuralı `<ÖNEK>_<BÖLÜM>_<ANAHTAR>` olarak sabitlendi.
- **Yeni dosyalar :** `LICENSE` (MIT), `.gitignore`, `.env.example`, `CHANGELOG.md`.
- **Şablon kaynağı notu :** Şablon dosyalarına repo linkini veren görünmez bir not eklendi (md dosyalarında giriş bloğundan sonra HTML yorumu, diğerlerinde başlık kutusunun sonunda; dosyanın en başında değil). README meta tablosuna isteğe bağlı **Template** satırı eklendi.

## 2026-11-09 | Commit ve push kontrol listeleri

- **Pre-commit kontrol listesi :** Sıfır sızıntı, staging hijyeni, AI ajanı tuzakları, hızlı lint ve örnek hook.
- **Pre-push kontrol listesi :** Kullanıcı onayı, dal senkronu, tam test/build, geçmiş hijyeni, force push emniyeti, repo standartlarına uyum ve örnek hook.

## 2026-11-08 | NOTES, config, Makefile ve README standardı

- **NOTES.md :** Mimari kararlar, elenen yollar, ölçülmüş sınırlar ve platform tuzakları için teknik bellek şablonu.
- **config.yaml :** ENV > config.yaml > varsayılan kaskad modeli, birimli isimlendirme, secret yasağı.
- **Makefile :** Self-documenting yardım menüsü ve 6 zorunlu hedef (`install`, `reinstall`, `update`, `run`, `clean`, `remove`).
- **README standardı :** Meta tablosu, başlık hiyerarşisi ve içerik kuralları; AI ajanıyla kurulum promptu eklendi.

## 2026-11-07 | İlk sürüm

- **Çekirdek şablonlar :** `TODO.md` (Bağlam Çapası), `TODO.DONE.md` (kanıtlı arşiv), `ASK.md` (karar kuyruğu ve "Kendi Kararım").
- **Git standartları :** Conventional Commits, atomik commit, push izne tabi.
