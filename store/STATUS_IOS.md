# App Store durumu

Kaldığımız yeri tutan dosya. App Store Connect'te bir şey değişince güncellenir
(en yeni olay günlüğün en üstünde). Nasıl yapılır kısmı `store/README.md` ve
SPEC Faz 6 notlarında; burada yalnız **durum** var.
Gerçek durumu API'den okumak için: `python -I -u tools/app_store/status.py`
(birkaç dakika sürer; hiçbir şeyi değiştirmez). Depo açık: adres, telefon,
anahtar kimlikleri, test kullanıcılarının e-postaları buraya yazılmaz.

Son güncelleme: 2026-12-19 (API'den)

## Şu an

**Aşama:** 1.0.0 (build 5) + 4 ürün 2026-12-19'da gönderildi: `WAITING_FOR_REVIEW`
(build 4 gönderimi 9 Aralık'tan beri sıradaydı, incelenmeden geri çekildi; ilk gönderim Kids kategorisi
soruları yüzünden 2.1.0 ile reddedilmişti, cevap inceleme notunda).
**Sıradaki adım:** App Review sonucunu bekle. DSA kimlik belgesi (kullanıcı, pasaport) hâlâ bekliyor:
tamamlanmadan uygulama AB'de görünmez. Tarayıcı: Playwright, CDP portu 9333,
profil `%USERPROFILE%\.hayalo\browser` (giriş orada kalıcı).
Build 5'in build 4'e göre düzelttikleri: satın alma penceresi iptal edilince paywall kilitleniyordu; gizlilik
politikası ve kullanım koşulları bağlantısı yoktu. Açıklamalarda EULA satırı var (`listing.py`, 11 dil).
iPhone'da elle denenmedi: iOS simülatöründe `device-check.yml` üç testi de geçti (canlanma, klip, genel akış).
Yayına çıkınca `site/` gizlilik sayfalarına tek çizim silme eklenecek (Galeri → çizim → çöp kutusu).

## Kontrol listesi

`[x]` bitti · `[ ]` yapılmadı · `[?]` API göremiyor, App Store Connect'te bakılacak

### Hesap
- [x] Kişisel Apple geliştirici hesabı, API anahtarı "Hayalo CI" (`%USERPROFILE%\.hayalo\`)
- [x] Dağıtım sertifikası (30.11.2027'de biter) ve profil
- [x] Ücretli Uygulamalar sözleşmesi aktif (29.11.2026–28.11.2027); Ücretsiz Uygulamalar da
- [x] Vergi formları (W-8BEN) ve banka hesabı (TRY) aktif
- [ ] **AB tacir beyanı (DSA): "tacir" seçildi, iletişim bilgisi girildi, e-posta doğrulandı.**
  Kalan: kimlik belgesi yükleme (belge dili listede Türkçe yok: İngilizce/Almanca/Fransızca…).
  İletişim bilgileri AB'deki ürün sayfasında herkese görünür.

### Uygulama kaydı
- [x] "Hayalo: Draw & Animate", `com.guneslabs.hayalo`, ana dil en-US
- [x] İçerik hakları: üçüncü taraf içerik yok
- [x] Kategoriler: Eğitim + Eğlence
- [x] Yaş derecelendirmesi 4+
- [x] Çocuklar kategorisi yaş bandı 6–8 (yaş derecelendirmesinde; status.py yanlış yerden okuyordu, düzeltildi)
- [x] Ad/alt başlık 11 dilde (8 dil + en-GB/AU/CA)
- [x] Gizlilik beyanı "Veri toplanmıyor" (tarayıcıdan yayınlandı)
- [x] Fiyat: ücretsiz; 175 bölgenin 174'ünde (Çin anakarası hariç)

### Sürüm 1.0.0
- [x] Açıklama, anahtar kelimeler, tanıtım metni, destek URL'si: 11 dil
- [x] Telif: "2026 Ufuk Güneş"; yayın: onaydan sonra otomatik
- [x] Build seçili: 1.0.0 (5)
- [x] Ekran görüntüleri: en-US, tr, it, pl, id (5'er adet, iPhone 6.9"); ja/ko/ar ve en-GB/AU/CA İngilizceyi gösterir
- [x] İnceleme iletişim bilgisi ve notu girildi (telefon `REVIEW_PHONE`, repo dışındaki env dosyasında)
- [x] İncelemeye gönderildi (2026-12-19, build 5, 5 öğe birlikte; önceki gönderimler 7 ve 9 Aralık, build 4)
- [ ] İnceleme onaylandı

### Satın alma ürünleri (grup "Hayalo Aile", 11 dil)
- [x] `family_monthly`, `family_yearly` (7 gün deneme): eksik yok. Web'de "Prepare for Submission",
  API aynı durumu `MISSING_METADATA` diye veriyor. İlk abonelik yeni bir uygulama sürümüyle
  birlikte gönderilmeli. Yeni arayüzde sürüm sayfasında bölüm yok: önce sürümde "Add for Review",
  sonra her ürünün ve **abonelik grubunun** sayfasında "Add for Review" → mevcut taslak.
- Abonelik fiyatı satılmayan Çin (CHN) için de şart ("missing pricing for CHN"); 2026-12-07'de
  TUR fiyatının karşılığı API ile eklendi (aylık 15, yıllık 68 CNY). Kullanılabilirlik CHN'i hâlâ dışlıyor.
- Abonelikte "Multiseat purchases: Allowed", satış: App Store + Apple Business + Apple School Manager (varsayılan)
- [x] `family_lifetime` — `READY_TO_SUBMIT` (tek seferlik)
- Aile Paylaşımı kapalı (bilinçli; açılınca geri kapanmaz)
- İlk ürünler uygulamanın ilk sürümüyle birlikte incelemeye gönderilmeli

### TestFlight
- Buildler (hepsi VALID, beta testine hazır): 0.1.0 (1), 1.0.0 (2), (3), (4), (5)
- [x] İç test grubu "Ev": hesap sahibi test kullanıcısı olarak eklendi (davet e-postası Apple ID adresine)
- [ ] iPhone'da gerçek kurulum ve deneme (henüz yapılmadı)
- [ ] Sandbox hesabıyla satın alma, geri yükleme, iptal, teklif kodu denemesi

### Yayın sonrası
- [ ] Onay → yayın
- [ ] Siteye App Store düğmesi (`site_gen --app-store-url …`)
- [ ] 2027-01-15 Uzay paketi günü: tanıtım metni; açıklama bir sonraki sürümle
- [ ] Nisan 2027'den sonra iOS 27 SDK (Xcode 27) gerekecek: `ios.yml` runner'ı

## Açık sorular / engeller
- Mac yok: iOS'a özel kod (klip kanalı, StoreKit) CI'da derleniyor ve simülatörde deneniyor (`device-check.yml`);
  gerçek iPhone'da ve gerçek satın almayla denenmedi.
- Sürüm sayfasında yeni uyarılar: Çin anakarası için güvenlik değerlendirmesi ve AIGC beyanı (31.01.2027). Çin'de
  satılmadığı için işlem yapılmadı.

## Günlük
- 2026-12-19: Build 5 gönderildi → `WAITING_FOR_REVIEW`. Sıra: gönderim API ile iptal (`canceled: true`; ürünler
  "Developer Rejected" olur), `listing.py` (build 5'i seçer, EULA satırı), web'de sürümde "Add for Review", sonra
  iki abonelik, grup ve tek seferlik ürünün sayfasında "Add for Review" → "Draft iOS Submission", en son
  "Submit for Review". Abonelik grubu eklenmeden gönderim açılmıyor.
- 2026-12-19: iOS simülatör testi geçti (`device-check.yml`, koşu 50464432678): canlanma, klip (MP4), genel akış.
  İlk koşudaki iki hata testin kendisindeydi (MP4 okuyucu 64 bit kutu boyutu, ilk xcodebuild).
- 2026-12-19: Hâlâ `WAITING_FOR_REVIEW` (build 4, 5 öğe). Build 5 gönderilmedi: App Store Connect tarayıcı
  oturumu dolmuş (ürünleri gönderime eklemek için gerekli), iOS simülatör testi (`device-check.yml`) henüz geçmedi.
- 2026-12-17: 1.0.0 (5) yüklendi (`ios-1.0.0-polish`), VALID. İncelemedeki gönderim hâlâ build 4.
- 2026-12-17: Hâlâ `WAITING_FOR_REVIEW` (9 Aralık'tan beri). Kod gözden geçirildi, düzeltmeler sonraki build için hazır.
- 2026-12-09: Yeniden gönderildi → `WAITING_FOR_REVIEW`. "Resubmit" düğmesi sürüm düzenlenene kadar
  pasif: sürüm sayfasında "Update Review" ile açılıyor. İnceleme notunun Kids bölümü 1.3'ün dört
  sorusunu tek tek cevaplıyor (`store/ios/review_notes.txt`).
- 2026-12-09: Ret: Kids kategorisi otomatik soru listesi (Guideline 1.3). Cevap gönderildi.
- 2026-12-07: İncelemeye gönderildi (1.0.0 build 4, family_monthly, family_yearly, grup "Hayalo Aile",
  family_lifetime) → `WAITING_FOR_REVIEW`. DSA belgesi eksikken gönderim engellenmedi.
  Önce aboneliklere CHN fiyatı eklenmesi gerekti.
- 2026-12-07: Kontrol: değişiklik yok (1.0.0 hâlâ gönderilmedi, DSA belgesi bekliyor). API 401 veriyordu:
  Apple 20 dakikalık token'ı artık reddediyor, `asc.py` 19 dakikaya indirildi. Yaş derecelendirmesindeki
  yeni sorular (konum paylaşımı, flört) zaten "hayır" cevaplı.
- 2026-12-04: DSA: tacir, iletişim bilgisi girildi, e-posta doğrulandı; kimlik belgesi bekleniyor.
- 2026-12-04: Playwright ile App Store Connect'e bakıldı: abonelikler tam, sözleşme/vergi/banka
  aktif; eksik yalnız DSA beyanı.
- 2026-12-04: İnceleme iletişim bilgisi girildi (`listing.py`); abonelik ve İş sayfaları
  kullanıcının tarayıcısında açıldı (bu oturumda tarayıcı aracı yok).
- 2026-12-04: Ekran görüntüleri yüklendi (5 dil), hesap sahibi "Ev" grubuna eklendi,
  Kids bandının 6–8 olduğu doğrulandı; abonelikler API'de tam ama hâlâ MISSING_METADATA.
- 2026-12-04: Dosya açıldı, durum `status.py` ile okundu (yukarıdaki gibi).
- 2026-12-03: 1.0.0 (3) ve (4) yüklendi (`ios-1.0.0-dinos`, `ios-1.0.0-packs`).
- 2026-11-30: 0.1.0 (1) ve 1.0.0 (2) yüklendi; kayıt, ürünler, metinler API ile kuruldu.
