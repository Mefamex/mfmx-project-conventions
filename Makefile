# =============================================================================
# [Proje Adı] — Makefile
#
# Kendi kendini belgeleyen (Self-documenting) görev yöneticisi.
# Terminalde sadece 'make' yazıldığında kullanılabilir komutları renkli listeler.
#
# ZORUNLU YAŞAM DÖNGÜSÜ HEDEFLERİ:
# Her projenin Makefile'ında şu 6 hedef KESİNLİKLE bulunmalıdır:
# [install, reinstall, update, run, clean, remove]
#
# KOPYALAYANLAR İÇİN NOTLAR:
# 1. Bu bir şablondur. Hedefler doldurulana kadar yalnızca mesaj basar ve başarılı
#    (exit 0) döner; boş şablonda "make verify" da "ALL_OK" der. Bu bir KANIT DEĞİLDİR.
# 2. Her "# [...]" satırını projenizin gerçek komutuyla değiştirin. Tarif içindeki
#    "#" satırları make tarafından ekrana basılır; doldurduktan sonra silin.
# 3. Projede karşılığı olmayan hedefi silmeyin; "@echo 'Bu projede yok'" bırakın ki
#    6 zorunlu hedef her projede aynı kalsın.
# 4. "remove" ve "clean" hedefleri rm -rf kullanır. Dizin listesini projenize göre
#    daraltın; log dizini kanıt içeriyorsa clean'den çıkarın.
# 5. Tarif satırları TAB ile başlamalıdır (boşluk değil).
#
# Şablon: https://github.com/Mefamex/mfmx-project-conventions — güncel sürüm ve diğer şablonlar orada.
# =============================================================================

.DEFAULT_GOAL := help
.PHONY: help install reinstall update run dev lint test verify build clean remove

help: ## Mevcut komutları ve açıklamalarını listeler
	@echo "Kullanım: make [komut]"
	@echo ""
	@echo "Kullanılabilir Komutlar:"
	@LC_ALL=C grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

# --- 1. KURULUM VE YAŞAM DÖNGÜSÜ (Zorunlu Hedefler) ---

install: ## Bağımlılıkları ilk kez kurar (pnpm install / uv sync / go mod download)
	@test -f config.yaml || ! test -f config.example.yaml || { cp config.example.yaml config.yaml && echo "==> config.yaml, config.example.yaml'dan oluşturuldu."; }
	@test -f .env || ! test -f .env.example || { cp .env.example .env && echo "==> .env, .env.example'dan oluşturuldu; gerçek değerleri yalnızca .env'e yazın."; }
	@test -f docs/NOTES.local.md || ! test -f docs/NOTES.local.example.md || { cp docs/NOTES.local.example.md docs/NOTES.local.md && echo "==> docs/NOTES.local.md (gizli notlar, repoya girmez) oluşturuldu."; }
	@test ! -d .githooks || ! test -d .git || { git config core.hooksPath .githooks && echo "==> Git hook'ları etkinleştirildi (core.hooksPath = .githooks)."; }
	@echo "==> Bağımlılıklar yükleniyor..."
	# [Kurulum komutunu buraya yazın]

reinstall: remove install ## Kurulu ortamı kaldırıp sıfırdan tertemiz yeniden kurar
	@echo "==> Temiz yeniden kurulum tamamlandı."

update: ## Bağımlılıkları ve kütüphaneleri en son kararlı sürüme günceller
	@echo "==> Bağımlılıklar güncelleniyor..."
	# [pnpm update / uv lock --upgrade / go get -u ./...]

remove: ## Kurulu bağımlılıkları, sanal ortamı ve çıktıları tamamen kazır
	@echo "==> Ortam ve bağımlılıklar kaldırılıyor..."
	rm -rf node_modules .venv venv dist build
	@echo "Kaldırma işlemi tamamlandı."

# --- 2. ÇALIŞTIRMA VE GELİŞTİRME ---

run: ## Uygulamayı / ana betiği doğrudan çalıştırır
	@echo "==> Program çalıştırılıyor..."
	# [python main.py / node index.js / go run .]

dev: ## Yerel geliştirme ortamını / sunucuyu izleme modunda başlatır
	@echo "==> Geliştirme modu başlatılıyor..."
	# [Geliştirme sunucusu komutunu buraya yazın]

# --- 3. DENETİM VE DOĞRULAMA ---

lint: ## Kod stili, sözdizimi ve tip denetimlerini çalıştırır
	@echo "==> Statik kod analizi yapılıyor..."
	# [ruff check . / pnpm run lint / astro check / shellcheck]

test: ## Birim ve entegrasyon testlerini koşturur
	@echo "==> Testler çalıştırılıyor..."
	# [pytest -v / pnpm test / go test ./...]

verify: lint test ## Commit/Push öncesi tam doğrulama zincirini çalıştırır (lint + test)
	@echo "==> Tüm kontroller başarıyla tamamlandı (ALL_OK)."

# --- 4. DERLEME VE TEMİZLİK ---

build: ## Üretim derlemesini alır (dist / build / binary)
	@echo "==> Üretim derlemesi alınıyor..."
	# [pnpm run build / uv build / go build]

clean: ## Geçici dosyaları, derleme çıktılarını ve önbellekleri temizler
	@echo "==> Kalıntılar temizleniyor..."
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	rm -rf dist build .pytest_cache .ruff_cache logs/*.log
	@echo "Temizlik tamamlandı."

# =============================================================================
# NE ZAMAN HANGİ KOMUT? (Ajan ve Geliştirici Kılavuzu)
#
# 1. Projeyi taze klonlayınca  : make install
# 2. Çalıştırmak için          : make run (veya geliştirme için: make dev)
# 3. Paket güncellemesinde     : make update
# 4. Sorun giderme / sıfırlama : make reinstall (ortamı tertemiz baştan kurar)
# 5. Kod değiştikten sonra     : make lint
# 6. Commit ve push öncesi     : make verify (lint + test geçmek ZORUNDADIR)
# 7. Dağıtım öncesi derleme    : make build
# 8. Ortamı temizleme          : make clean (veya tamamen kaldırmak için: make remove)
# =============================================================================
