# Google Play durumu

Kaldığımız yeri tutan dosya. Her oturumda Play Console'da bir şey değişince
güncellenir (en yeni olay günlüğün en üstünde). Nasıl yapılır kısmı
`store/README.md`'de ("Google Play"); burada yalnız **durum** var.
Depo açık: adres, telefon, hesap kimliği, test kullanıcılarının e-postaları
buraya yazılmaz.

Son güncelleme: 2026-12-19

## Şu an

**Aşama:** Uygulama kaydı var (taslak, 2026-12-19). Kurulum görevlerinin 8/12'si tamam; 1.0.0 (5) paketi dahili
test kanalında **taslak sürüm** olarak yüklü (yayınlanmadı, test kullanıcısı listesi yok).
**Sıradaki adım (kullanıcı kararı):** "Oturum açma bilgileri" beyanı. Google, incelemecilerin ücretli derslere de
girebilmesini istiyor (satın alma yapamazlar, deneme kullanamazlar) ve formdaki kutu "bu bilgiler ücretli içeriğe tam
erişim sağlar" diyor. Bugünkü pakette satın almadan kilit açmanın yolu yok: ya ebeveyn alanına bir inceleme kodu
eklenir (yeni paket), ya da başka bir yol bulunur. Bu beyan bitmeden "Hedef kitle" açılmıyor, "Veri güvenliği"
gönderilemiyor (taslağı kayıtlı: veri toplanmıyor/paylaşılmıyor), kapalı test de bu üçüne bağlı.
**Mağaza sayfası:** 8 dilde taslak kayıtlı. Son adımda ("Yorum") "öğeleri yapay zekayla oluşturulmuş veya
düzenlenmiş olarak etiketle" beyanı var: kullanıcı karar verecek (metinler ve çeviriler yapay zekayla yazıldı,
görseller uygulamadan), sonra "Kaydet".
**Sonra:** dahili test kullanıcıları (e-posta listesi gerekli) → ürünler →
12 test kullanıcısıyla 14 günlük kapalı test.
Tarayıcı: Playwright, CDP portu 9333 (App Store ile aynı profil). Görseller sürükle-bırak olayıyla yükleniyor
(dosya girişi yok); 50 MB'ı aşan AAB CDP'nin `DOM.setFileInputFiles` komutuyla.
Play Console API için servis hesabı yok.

## Kontrol listesi

`[x]` bitti · `[ ]` yapılmadı · `[?]` durumu bilinmiyor, Play Console'da bakılacak

### Hesap ve kayıt
- [x] Kişisel geliştirici hesabı "GunesLabs"
- [x] Uygulama kaydı: "Hayalo: Draw & Animate", `com.guneslabs.hayalo`, varsayılan dil en-US, uygulama, ücretsiz
- [?] Ödeme profili (Payments profile) ve banka hesabı: uygulama içi satış için gerekli
- [?] Geliştirici kimlik doğrulaması / D-U-N-S gerekmez (kişisel hesap); kimlik doğrulaması tamam mı?

### Paket (AAB)
- [x] Yükleme anahtarı üretildi (`tools/android_signing/upload_key.py`, `%USERPROFILE%\.hayalo\android\`; yedeği alındı mı? [?])
- [x] Play App Signing açık (ilk yüklemede, Google'ın ürettiği anahtarla)
- [x] AAB hazır: 1.0.0 (5), yalnız arm64-v8a (`libdartcv.so` var), yükleme anahtarıyla imzalı
- [x] İlk AAB yüklendi, dahili testte taslak sürüm (`flutter build appbundle --release --target-platform android-arm64 --build-number=N`)
- Son yüklenen: sürüm `1.0.0`, build `5`, kanal `dahili test (taslak)`; API 24+, hedef SDK 36

### Uygulama içeriği (App content)
- [x] Gizlilik politikası URL'si: https://ufukgunes.github.io/hayalo/en/privacy.html (yol `site/` ile aynı kalmalı)
- [x] Reklam: Yok; reklam kimliği: kullanılmıyor
- [ ] Oturum açma bilgileri (eski "Uygulama erişimi"): ücretli bölüm var, incelemeci erişimi çözülmeli (yukarıda)
- [x] İçerik derecelendirmesi (IARC): tüm yaşlar / PEGI 3; uygulama içi satın alma, eğitim ürünü
- [ ] Hedef kitle: 6–8 ve 9–12 (Families politikası); erişim beyanından sonra açılıyor
- [ ] Veri güvenliği: veri toplanmıyor, paylaşılmıyor (taslak kayıtlı; hedef kitleden sonra gönderilebilir)
- [x] Resmi kurum değil, finans özelliği yok, sağlık özelliği yok; tacirlik durumu bu uygulama için geçerli
- [?] Families politikası ve "Öğretmen onaylı" (isteğe bağlı) başvurusu

### Mağaza sayfası
- [x] Metinler 8 dilde (`store/android/<locale>/`) taslakta; son "Kaydet" yapay zeka beyanını bekliyor
- [x] Uygulama simgesi 512 (`store/icon_512.png`)
- [x] Öne çıkan görsel 1024×500 (`apps/mobile/build/store/play/feature_graphic.png`)
- [x] Telefon ekran görüntüleri 5'er adet: en-US, (tr-TR, it-IT, pl-PL, id; `apps/mobile/build/store/play/<locale>/`, 2026-12-04 üretildi)
- [x] Kategori: Eğitim; iletişim e-postası ve web sitesi (etiket seçilmedi)

### Ürünler (ilk AAB'den sonra açılabilir)
- [ ] Abonelik `family_yearly` (temel plan + yeni abonelere 7 gün ücretsiz deneme)
- [ ] Abonelik `family_monthly`
- [ ] Tek seferlik ürün `family_lifetime`
- [ ] Fiyatlar `tools/app_store/products.py` ile aynı (TR ₺139,99 / ₺699,99 / ₺999,99)
- [ ] Lisans test kullanıcıları (test satın alması için)

### Test ve yayın
- [ ] Dahili test (internal testing) kanalı, kendi telefonunda satın alma denemesi
- [ ] Kapalı test: en az 12 test kullanıcısı katıldı (sayı: `0/12`)
- [ ] Kapalı test 14 gün kesintisiz sürdü (başlangıç: `—`, bitiş en erken: `—`)
- [ ] Üretim erişimi başvurusu (kapalı testten sonra Console'daki form)
- [ ] Üretim yayını, ülkeler: Çin hariç hepsi (App Store ile aynı karar)

## Açık sorular / engeller
- Play tarafında hangi adımların gerçekten tamamlandığı bu dosyaya hiç yazılmadı:
  `[?]` işaretlerini Play Console'a bakarak düzelt.
- Paket yalnız arm64: 32-bit cihazlar kuramaz (bilinçli karar, `store/README.md`).

## Günlük
- 2026-12-19: 1.0.0 (5) dahili teste taslak sürüm olarak yüklendi; beyanlar (gizlilik, reklam, reklam kimliği,
  derecelendirme, resmi kurum, finans, sağlık, tacirlik), kategori, iletişim ve en-US mağaza sayfası kaydedildi.
  CI'da Android emülatöründe üç cihaz testi de geçti (`device-check.yml`: canlanma, klip, gerçek servislerle duman testi).
- 2026-12-19: Uygulama kaydı oluşturuldu (kullanıcı onayıyla).
- 2026-12-19: Kayıt hâlâ yok. Oluşturma formu dolduruldu (ad, paket adı kullanılabilir, en-US, uygulama, ücretsiz,
  iki beyan); gönderilmedi. Yeni AAB: 1.0.0 (5). CI'da Android emülatöründe `come_alive` ve `clip` geçti
  (`device-check.yml`).
- 2026-12-10: Play Console'a tarayıcıdan bakıldı (Playwright, aynı CDP tarayıcısı): Hayalo kaydı yok.
- 2026-12-04: Yüklemeye hazır AAB üretildi. Önceki paket armeabi-v7a/x86_64 eklenti
  kütüphanelerini de taşıyordu (`abiFilters` yetmiyordu): release paketlemesinden
  çıkarıldı (`build.gradle.kts`), artık yalnız arm64. Play ekran görüntüleri ve
  öne çıkan görsel üretildi.
- 2026-12-04: Dosya açıldı. Bilinen: kayıt açık, yükleme anahtarı üretildi,
  metinler 8 dilde depoda, ekran görüntüsü aracı hazır. Paket ve ürün yok.
