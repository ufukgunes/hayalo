# App Store durumu

Kaldığımız yeri tutan dosya. App Store Connect'te bir şey değişince güncellenir
(en yeni olay günlüğün en üstünde). Nasıl yapılır kısmı `store/README.md` ve
SPEC Faz 6 notlarında; burada yalnız **durum** var.
Gerçek durumu API'den okumak için: `python -I -u tools/app_store/status.py`
(birkaç dakika sürer; hiçbir şeyi değiştirmez). Depo açık: adres, telefon,
anahtar kimlikleri, test kullanıcılarının e-postaları buraya yazılmaz.

Son güncelleme: 2026-12-04 (status.py çıktısıyla)

## Şu an

**Aşama:** 1.0.0 `PREPARE_FOR_SUBMISSION`, build 4 seçili, incelemeye hiç gönderilmedi.
**Sıradaki adım:** Kullanıcı App Store Connect'te abonelik sayfasındaki uyarıyı ve
İş bölümünü (sözleşme/vergi/banka, DSA) söyleyecek; abonelikler tamamlanınca
`status.py` → incelemeye gönderme.

## Kontrol listesi

`[x]` bitti · `[ ]` yapılmadı · `[?]` API göremiyor, App Store Connect'te bakılacak

### Hesap
- [x] Kişisel Apple geliştirici hesabı, API anahtarı "Hayalo CI" (`%USERPROFILE%\.hayalo\`)
- [x] Dağıtım sertifikası (30.11.2027'de biter) ve profil
- [?] Ücretli Uygulamalar sözleşmesi (Business → Agreements)
- [?] Vergi formları ve banka hesabı
- [?] AB tacir bilgisi (DSA) — girilmeden AB'de görünmez; kullanıcı kendisi girer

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
- [x] Build seçili: 1.0.0 (4)
- [x] Ekran görüntüleri: en-US, tr, it, pl, id (5'er adet, iPhone 6.9"); ja/ko/ar ve en-GB/AU/CA İngilizceyi gösterir
- [x] İnceleme iletişim bilgisi ve notu girildi (telefon `REVIEW_PHONE`, repo dışındaki env dosyasında)
- [ ] İncelemeye gönderildi

### Satın alma ürünleri (grup "Hayalo Aile", 11 dil)
- [ ] `family_monthly` — `MISSING_METADATA`
- [ ] `family_yearly` — `MISSING_METADATA` (7 gün deneme var)
  API'ye göre ikisinde de her şey tam: 11 dilde ad+açıklama, inceleme görüntüsü (COMPLETE),
  inceleme notu, 174 bölgede fiyat ve satış. En olası neden Ücretli Uygulamalar sözleşmesi/vergi/banka;
  App Store Connect'te ürün sayfasının üstündeki uyarı kesin cevabı verir.
- [x] `family_lifetime` — `READY_TO_SUBMIT` (tek seferlik)
- Aile Paylaşımı kapalı (bilinçli; açılınca geri kapanmaz)
- İlk ürünler uygulamanın ilk sürümüyle birlikte incelemeye gönderilmeli

### TestFlight
- Buildler (hepsi VALID, beta testine hazır): 0.1.0 (1), 1.0.0 (2), (3), (4)
- [x] İç test grubu "Ev": hesap sahibi test kullanıcısı olarak eklendi (davet e-postası Apple ID adresine)
- [ ] iPhone'da gerçek kurulum ve deneme (henüz yapılmadı)
- [ ] Sandbox hesabıyla satın alma, geri yükleme, iptal, teklif kodu denemesi

### Yayın sonrası
- [ ] Onay → yayın
- [ ] Siteye App Store düğmesi (`site_gen --app-store-url …`)
- [ ] 2027-01-15 Uzay paketi günü: tanıtım metni; açıklama bir sonraki sürümle
- [ ] Nisan 2027'den sonra iOS 27 SDK (Xcode 27) gerekecek: `ios.yml` runner'ı

## Açık sorular / engeller
- Abonelikler neden `MISSING_METADATA`? Fiyat, satış bölgesi ve yerelleştirme tam (API);
  App Store Connect ürün sayfası ne diyorsa buraya yaz.
- Mac yok: iOS'a özel kod (klip kanalı, StoreKit) yalnız CI'da derleniyor, cihazda denenmedi.

## Günlük
- 2026-12-04: İnceleme iletişim bilgisi girildi (`listing.py`); abonelik ve İş sayfaları
  kullanıcının tarayıcısında açıldı (bu oturumda tarayıcı aracı yok).
- 2026-12-04: Ekran görüntüleri yüklendi (5 dil), hesap sahibi "Ev" grubuna eklendi,
  Kids bandının 6–8 olduğu doğrulandı; abonelikler API'de tam ama hâlâ MISSING_METADATA.
- 2026-12-04: Dosya açıldı, durum `status.py` ile okundu (yukarıdaki gibi).
- 2026-12-03: 1.0.0 (3) ve (4) yüklendi (`ios-1.0.0-dinos`, `ios-1.0.0-packs`).
- 2026-11-30: 0.1.0 (1) ve 1.0.0 (2) yüklendi; kayıt, ürünler, metinler API ile kuruldu.
