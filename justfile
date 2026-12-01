# =============================================================================
# [Proje Adı] — justfile (Platform Bağımsız Görev Çalıştırıcı)
#
# Windows (WSL gerektirmez), macOS ve Linux'ta tek ikili ile çalışır: https://just.systems
# Terminalde sadece `just` yazıldığında tüm komutları açıklamalarıyla listeler.
#
# ZORUNLU YAŞAM DÖNGÜSÜ HEDEFLERİ (Makefile ile birebir aynı):
# [install, reinstall, update, run, clean, remove]
#
# KOPYALAYANLAR İÇİN NOTLAR:
# 1. Projede `justfile`, `Makefile` veya yığının kendi runner'ından (package.json vb.)
#    YALNIZCA BİRİNİ seçin; ikisini birden tutmak gerekmez.
# 2. Boş şablondaki `just verify` çıktısı bir KANIT DEĞİLDİR; her hedefi projenizin
#    gerçek komutuyla doldurun.
#
# Şablon: https://github.com/Mefamex/mfmx-project-conventions — güncel sürüm ve diğer şablonlar orada.
# =============================================================================

set windows-shell := ["powershell.exe", "-NoLogo", "-Command"]

# Mevcut komutları ve açıklamalarını listeler
default:
    @just --list

# --- 1. KURULUM VE YAŞAM DÖNGÜSÜ (Zorunlu Hedefler) ---

# Bağımlılıkları ilk kez kurar, şablon dosyaları kopyalar ve Git hook'larını etkinleştirir
[unix]
install:
    @test -f config.yaml || ! test -f config.example.yaml || { cp config.example.yaml config.yaml && echo "==> config.yaml oluşturuldu."; }
    @test -f .env || ! test -f .env.example || { cp .env.example .env && echo "==> .env oluşturuldu; gerçek değerleri yalnızca .env'e yazın."; }
    @test -f docs/NOTES.local.md || ! test -f docs/NOTES.local.example.md || { cp docs/NOTES.local.example.md docs/NOTES.local.md && echo "==> docs/NOTES.local.md oluşturuldu."; }
    @test ! -d .githooks || ! test -d .git || { git config core.hooksPath .githooks && echo "==> Git hook'ları etkinleştirildi (core.hooksPath = .githooks)."; }
    @echo "==> Bağımlılıklar yükleniyor..."
    # [Kurulum komutunu buraya yazın: uv sync / pnpm install / go mod download]

[windows]
install:
    @if (!(Test-Path config.yaml) -and (Test-Path config.example.yaml)) { Copy-Item config.example.yaml config.yaml; Write-Host "==> config.yaml oluşturuldu." }
    @if (!(Test-Path .env) -and (Test-Path .env.example)) { Copy-Item .env.example .env; Write-Host "==> .env oluşturuldu; gerçek değerleri yalnızca .env'e yazın." }
    @if (!(Test-Path docs/NOTES.local.md) -and (Test-Path docs/NOTES.local.example.md)) { Copy-Item docs/NOTES.local.example.md docs/NOTES.local.md; Write-Host "==> docs/NOTES.local.md oluşturuldu." }
    @if ((Test-Path .githooks) -and (Test-Path .git)) { git config core.hooksPath .githooks; Write-Host "==> Git hook'ları etkinleştirildi (core.hooksPath = .githooks)." }
    @Write-Host "==> Bağımlılıklar yükleniyor..."
    # [Kurulum komutunu buraya yazın: uv sync / pnpm install / go mod download]

# Kurulu ortamı kaldırıp sıfırdan tertemiz yeniden kurar
reinstall: remove install
    @echo "==> Temiz yeniden kurulum tamamlandı."

# Bağımlılıkları ve kütüphaneleri en son kararlı sürüme günceller
update:
    @echo "==> Bağımlılıklar güncelleniyor..."
    # [uv lock --upgrade / pnpm update / go get -u ./...]

# Kurulu bağımlılıkları, sanal ortamı ve çıktıları tamamen kaldırır
[unix]
remove:
    @echo "==> Ortam ve bağımlılıklar kaldırılıyor..."
    rm -rf node_modules .venv venv dist build
    @echo "Kaldırma işlemi tamamlandı."

[windows]
remove:
    @Write-Host "==> Ortam ve bağımlılıklar kaldırılıyor..."
    @foreach ($p in @('node_modules','.venv','venv','dist','build')) { if (Test-Path $p) { Remove-Item -Recurse -Force $p } }
    @Write-Host "Kaldırma işlemi tamamlandı."

# --- 2. ÇALIŞTIRMA VE GELİŞTİRME ---

# Uygulamayı / ana betiği doğrudan çalıştırır
run:
    @echo "==> Program çalıştırılıyor..."
    # [uv run python main.py / node index.js / go run .]

# Yerel geliştirme ortamını / sunucuyu izleme modunda başlatır
dev:
    @echo "==> Geliştirme modu başlatılıyor..."
    # [Geliştirme sunucusu komutunu buraya yazın]

# --- 3. DENETİM VE DOĞRULAMA ---

# Kod stili, sözdizimi ve tip denetimlerini çalıştırır
lint:
    @echo "==> Statik kod analizi yapılıyor..."
    # [ruff check . / pnpm run lint / cargo clippy]

# Birim ve entegrasyon testlerini koşturur
test:
    @echo "==> Testler çalıştırılıyor..."
    # [pytest -v / pnpm test / go test ./...]

# Commit/Push öncesi tam doğrulama zincirini çalıştırır (lint + test)
verify: lint test
    @echo "==> Tüm kontroller başarıyla tamamlandı (ALL_OK)."

# --- 4. DERLEME VE TEMİZLİK ---

# Üretim derlemesini alır (dist / build / binary)
build:
    @echo "==> Üretim derlemesi alınıyor..."
    # [pnpm run build / uv build / go build]

# Geçici dosyaları, derleme çıktılarını ve önbellekleri temizler
[unix]
clean:
    @echo "==> Kalıntılar temizleniyor..."
    find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
    rm -rf dist build .pytest_cache .ruff_cache logs/*.log
    @echo "Temizlik tamamlandı."

[windows]
clean:
    @Write-Host "==> Kalıntılar temizleniyor..."
    @foreach ($p in @('dist','build','.pytest_cache','.ruff_cache')) { if (Test-Path $p) { Remove-Item -Recurse -Force $p } }
    @Write-Host "Temizlik tamamlandı."
