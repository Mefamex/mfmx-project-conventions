# TODO.DONE — [Proje Adı]

> **Kayıt Kuralları:**  
> 1. **Ters Kronolojik:** En son tamamlanan iş daima **en yukarıya** eklenir.  
> 2. **Tekrarlanabilir Doğrulama (Log Dökümü Değil):** Her kayıtta çalıştırılan **tekrarlanabilir komut + kısa sonuç** (`make verify → 23 passed, exit 0`) yer alır; uzun terminal logları buraya yapıştırılmaz. Bağlayıcı doğrulama kanıtı **CI/CD pipeline'ıdır**; buradaki satır hızlı iz ve özet içindir.  
> 3. **TODO.md Eşzamanlılığı:** Buraya eklenen iş, [`TODO.md`](./TODO.md) listesinden **kaldırılır** (işaretlenip bırakılmaz).  
> 4. **Zaman Damgası:** `YYYY-MM-DD HH:MM` biçiminde yerel saat kullanılır; farklı saat dilimlerinde çalışılıyorsa ofset eklenir (örn. `2026-11-10 14:30 +03:00`).  
> 5. **Kayan Pencere (Rolling Window):** Oturum başı okuma maliyetini (token/dikkat) sabit tutmak için bu dosya yalnızca son **10–15 tamamlanan işi** tutar. 15 kaydı geçtiğinde (veya yeni aya geçildiğinde) en eski kayıtlar zaman damgasına göre `docs/archive/todo.done/YYYY-MM.md` dosyasına (örn. `2026-11.md`) taşınır; arşiv dosyası içinde de en yeni kayıt en üsttedir.  
> 6. **Arşiv Okuma Kuralı:** Ajan oturum başında `docs/archive/` klasörünü **okumaz**; yalnızca eski bir değişikliğe takıldığında `grep` ile ilgili ay dosyasına bakar.

<!-- Şablon: https://github.com/Mefamex/mfmx-project-conventions — güncel sürümü ve diğer şablonları orada bulabilirsiniz. -->

---

### [YYYY-MM-DD HH:MM] — [Görev başlığı: TODO.md'deki maddenin adıyla aynı]
- **Değişiklikler:** [Ne değişti: dokunulan dosyaların yolları ve her birinde yapılan iş, kısa ve somut]
- **Kök Neden / Problem:** [Bu iş neden yapıldı: çözülen hata, karşılanan ihtiyaç veya giderilen eksik]
- **Doğrulama Kanıtı:** [Çalıştırılan komut → sonucu (geçen test sayısı, exit code); canlı denendiyse ne gözlendiği]
- **Özellik:** [Proje `docs/features/` kullanıyorsa ilgili özellik dosyasının adı (`gorsel-hatti`); kullanmıyorsa bu satırı silin]

*Yeni kayıt bu kaydın üstüne, aynı biçimde eklenir.*
