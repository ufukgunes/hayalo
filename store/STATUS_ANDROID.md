# Google Play durumu

Kaldığımız yeri tutan dosya. Her oturumda Play Console'da bir şey değişince
güncellenir (en yeni olay günlüğün en üstünde). Nasıl yapılır kısmı
`store/README.md`'de ("Google Play"); burada yalnız **durum** var.
Depo açık: adres, telefon, hesap kimliği, test kullanıcılarının e-postaları
buraya yazılmaz.

Son güncelleme: 2026-12-20

## Şu an

**Aşama:** 1.0.0 (6) dahili testte **yayında** (2026-12-19; test listesi "Hayalo gelistirici", hesap sahibi).
Kurulum görevlerinin hepsi tamam: erişim beyanı (inceleme kodu), hedef kitle 6–8 ve 9–12 + Öğretmen Onaylı,
veri güvenliği (veri yok, Aile Politikası taahhüdü gösteriliyor), mağaza sayfası 8 dilde kaydedildi (simge ve özellik
grafiği yapay zeka ürünü olarak etiketli). Üç ürün etkin: `family_monthly`, `family_yearly` (+7 gün deneme
`trial-7d`), `family_lifetime`.
**Kapalı test (Alpha) 2026-12-20'de Google incelemesine gönderildi:** sürüm 6 (1.0.0), Çin hariç tüm ülkeler,
listeler "GooglePlayTestListem" (5 kişi) + "Hayalo gelistirici"; mağaza sayfaları ve beyanlar da aynı gönderimde
(23 değişiklik, yönetilen yayınlama kapalı: onaylanınca kendiliğinden yayına girer). İnceleme genellikle 7 güne kadar.
**Sıradaki adım:** inceleme sonucunu bekle (Yayın özeti sayfası). Onaydan sonra test kullanıcıları
https://play.google.com/apps/testing/com.guneslabs.hayalo adresinden katılır. 12 kişi gerekli: kullanıcı listeye
7 adres daha ekleyecek (liste sonradan düzenlenebilir); 14 gün, 12 kişi katılmış olduğu günlerden sayılır.
**Kullanıcı:** telefonda dahili testi kur, satın almayı dene.
**İnceleme kodu:** ebeveyn ayarlarında "Access code" (yalnız Android), 30 gün tüm dersleri açar. Kod depoda yok
(yalnız SHA-256'sı, `access.dart` `kReviewCodeHash`); kendisi `%USERPROFILE%\.hayalo\play-review-code.txt` ve Play'in
erişim beyanında. Kod değişirse: yeni özet + yeni paket + beyanı güncelle.
Tarayıcı: Playwright, CDP portu 9333 (App Store ile aynı profil). Görseller sürükle-bırak olayıyla yükleniyor
(dosya girişi yok); 50 MB'ı aşan AAB CDP'nin `DOM.setFileInputFiles` komutuyla.
Play Console API için servis hesabı yok.

## Kontrol listesi

`[x]` bitti · `[ ]` yapılmadı · `[?]` durumu bilinmiyor, Play Console'da bakılacak

### Hesap ve kayıt
- [x] Kişisel geliştirici hesabı "GunesLabs"
- [x] Uygulama kaydı: "Hayalo: Draw & Animate", `com.guneslabs.hayalo`, varsayılan dil en-US, uygulama, ücretsiz
- [x] Ödeme profili var (ürünler oluşturulabildi); banka hesabı [?]
- [?] Geliştirici kimlik doğrulaması / D-U-N-S gerekmez (kişisel hesap); kimlik doğrulaması tamam mı?

### Paket (AAB)
- [x] Yükleme anahtarı üretildi (`tools/android_signing/upload_key.py`, `%USERPROFILE%\.hayalo\android\`; yedeği alındı mı? [?])
- [x] Play App Signing açık (ilk yüklemede, Google'ın ürettiği anahtarla)
- [x] AAB hazır: 1.0.0 (6), yalnız arm64-v8a (`libdartcv.so` var), yükleme anahtarıyla imzalı
- [x] İlk AAB yüklendi, dahili testte taslak sürüm (`flutter build appbundle --release --target-platform android-arm64 --build-number=N`)
- Son yüklenen: sürüm `1.0.0`, build `6`, kanal `dahili test (yayında)`; API 24+, hedef SDK 36

### Uygulama içeriği (App content)
- [x] Gizlilik politikası URL'si: https://ufukgunes.github.io/hayalo/en/privacy.html (yol `site/` ile aynı kalmalı)
- [x] Reklam: Yok; reklam kimliği: kullanılmıyor
- [x] Oturum açma bilgileri (eski "Uygulama erişimi"): kısıtlı bölüm var; inceleme kodu ve adımları girildi
- [x] İçerik derecelendirmesi (IARC): tüm yaşlar / PEGI 3; uygulama içi satın alma, eğitim ürünü
- [x] Hedef kitle: 6–8 ve 9–12 (Aile Politikası; COPPA/GDPR uyum beyanı kullanıcı onayıyla)
- [x] Veri güvenliği: veri toplanmıyor, paylaşılmıyor; Aile Politikası taahhüdü gösteriliyor
- [x] Resmi kurum değil, finans özelliği yok, sağlık özelliği yok; tacirlik durumu bu uygulama için geçerli
- [x] "Öğretmen Onaylı" programına dahil edildi (inceleme Google'da)

### Mağaza sayfası
- [x] Metinler 8 dilde (`store/android/<locale>/`) kaydedildi; simge + özellik grafiği yapay zeka etiketli, ekran görüntüleri değil
- [x] Uygulama simgesi 512 (`store/icon_512.png`)
- [x] Öne çıkan görsel 1024×500 (`apps/mobile/build/store/play/feature_graphic.png`)
- [x] Telefon ekran görüntüleri 5'er adet: en-US, (tr-TR, it-IT, pl-PL, id; `apps/mobile/build/store/play/<locale>/`, 2026-12-04 üretildi)
- [x] Kategori: Eğitim; iletişim e-postası ve web sitesi (etiket seçilmedi)

### Ürünler (ilk AAB'den sonra açılabilir)
- [x] Abonelik `family_yearly` (temel plan `yearly`; teklif `trial-7d`: uygulamada hiç aboneliği olmamışlara 7 gün)
- [x] Abonelik `family_monthly` (temel plan `monthly`)
- [x] Tek seferlik ürün `family_lifetime` (satın alma seçeneği `lifetime`)
- [x] Fiyatlar `tools/app_store/products.py` ile aynı (ABD 7,99 / 39,99 / 79,99; TR ₺139,99 / ₺699,99 / ₺999,99;
  BR, IN, ID, EG yerel; Play yuvarladı: BR x,99, IN 200 / 1000 / 2000). Fiyat penceresine vergisiz tutar yazılır
  (TR için ÷1,20) ve ondalık **virgülle** (7.99 yazınca 799 oluyor).
- [ ] Lisans test kullanıcıları (test satın alması için)

### Test ve yayın
- [x] Dahili test kanalı yayında (1.0.0 build 6)
- [ ] Kendi telefonunda kurulum ve satın alma denemesi
- [x] Kapalı test kanalı kuruldu (Alpha): ülkeler, listeler, sürüm 6 (1.0.0); incelemeye gönderildi 2026-12-20
- [ ] Kapalı test incelemesi onaylandı
- [ ] Kapalı test: en az 12 test kullanıcısı katıldı (sayı: `0/12`; listelerde şimdilik 5 + hesap sahibi)
- [ ] Kapalı test 14 gün kesintisiz sürdü (başlangıç: `—`, bitiş en erken: `—`)
- [ ] Üretim erişimi başvurusu (kapalı testten sonra Console'daki form)
- [ ] Üretim yayını, ülkeler: Çin hariç hepsi (App Store ile aynı karar)

## Açık sorular / engeller
- Play tarafında hangi adımların gerçekten tamamlandığı bu dosyaya hiç yazılmadı:
  `[?]` işaretlerini Play Console'a bakarak düzelt.
- Paket yalnız arm64: 32-bit cihazlar kuramaz (bilinçli karar, `store/README.md`).

## Günlük
- 2026-12-20: Kapalı test kanalı kuruldu (Çin hariç 177 satır ülke, iki e-posta listesi, geri bildirim adresi,
  sürüm 6 (1.0.0) kitaplıktan eklendi, sürüm notları 8 dilde) ve 23 değişiklik incelemeye gönderildi.
- 2026-12-19: İnceleme kodu eklendi, 1.0.0 (6) yüklendi ve dahili testte yayınlandı. Erişim beyanı, hedef kitle,
  veri güvenliği, mağaza sayfası kaydedildi; üç ürün oluşturulup etkinleştirildi. Mağaza sayfası adresi değişmiş:
  `store-listings/default/edit` (`main-store-listing` ana sayfaya atıyor). Arka plandaki sekmede Console donuyor:
  önce sekmeyi öne getir.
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
