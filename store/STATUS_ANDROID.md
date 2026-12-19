# Google Play durumu

Kaldığımız yeri tutan dosya. Her oturumda Play Console'da bir şey değişince
güncellenir (en yeni olay günlüğün en üstünde). Nasıl yapılır kısmı
`store/README.md`'de ("Google Play"); burada yalnız **durum** var.
Depo açık: adres, telefon, hesap kimliği, test kullanıcılarının e-postaları
buraya yazılmaz.

Son güncelleme: 2026-12-19

## Şu an

**Aşama:** Uygulama kaydı YOK (2026-12-19'da yine görüldü; hesapta Yaratiko, Fokurdi, Treadfire, Enkido var).
`com.guneslabs.hayalo` kullanılabilir. Yüklemeye hazır AAB var (1.0.0, build 5, yalnız arm64, 2026-12-17 koduyla).
**Sıradaki adım:** Uygulamayı oluşturmak (form dolu; "Uygulama oluştur" tıklaması kullanıcı onayı bekliyor) → AAB'yi dahili teste yüklemek
(`apps/mobile/build/app/outputs/bundle/release/app-release.aab`, Play App Signing'i kabul et)
→ ürünleri açmak → 12 test kullanıcısıyla 14 günlük kapalı testi başlatmak.
Play Console API için servis hesabı yok: Console'daki işler ya kullanıcıda ya da
servis hesabı JSON'u `%USERPROFILE%\.hayalo\` altına konunca bende.

## Kontrol listesi

`[x]` bitti · `[ ]` yapılmadı · `[?]` durumu bilinmiyor, Play Console'da bakılacak

### Hesap ve kayıt
- [x] Kişisel geliştirici hesabı "GunesLabs"
- [ ] Uygulama kaydı: "Hayalo: Draw & Animate", `com.guneslabs.hayalo`, varsayılan dil en-US, ücretsiz
  (önceki dosya "açık" diyordu; yanlıştı)
- [?] Ödeme profili (Payments profile) ve banka hesabı: uygulama içi satış için gerekli
- [?] Geliştirici kimlik doğrulaması / D-U-N-S gerekmez (kişisel hesap); kimlik doğrulaması tamam mı?

### Paket (AAB)
- [x] Yükleme anahtarı üretildi (`tools/android_signing/upload_key.py`, `%USERPROFILE%\.hayalo\android\`; yedeği alındı mı? [?])
- [ ] Play App Signing açık (ilk yüklemede seçilir)
- [x] AAB hazır: 1.0.0 (5), yalnız arm64-v8a (`libdartcv.so` var), yükleme anahtarıyla imzalı
- [ ] İlk AAB yüklendi (`flutter build appbundle --release --target-platform android-arm64 --build-number=N`)
- Son yüklenen: sürüm `—`, build `—`, kanal `—`

### Uygulama içeriği (App content)
- [?] Gizlilik politikası URL'si: https://ufukgunes.github.io/hayalo/en/privacy.html (yol `site/` ile aynı kalmalı)
- [?] Reklam: Yok
- [?] Uygulama erişimi: Tüm işlevler kısıtlamasız (giriş yok)
- [?] İçerik derecelendirmesi (IARC anketi)
- [?] Hedef kitle: 6–8 ve 9–12 (Families politikası)
- [?] Veri güvenliği (Data safety): veri toplanmıyor, paylaşılmıyor
- [?] Haber uygulaması değil / COVID / finans / sağlık beyanları
- [?] Families politikası ve "Öğretmen onaylı" (isteğe bağlı) başvurusu

### Mağaza sayfası
- [?] Metinler 8 dilde (`store/android/<locale>/`) yüklendi
- [?] Uygulama simgesi 512 (`store/icon_512.png`)
- [?] Öne çıkan görsel 1024×500 (`apps/mobile/build/store/play/feature_graphic.png`)
- [?] Telefon ekran görüntüleri (en-US, tr-TR, it-IT, pl-PL, id; `apps/mobile/build/store/play/<locale>/`, 2026-12-04 üretildi)
- [?] Kategori: Eğitim; etiketler; iletişim e-postası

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
