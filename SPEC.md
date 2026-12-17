# SPEC — Hayalo: Çocuk Çizim Uygulaması

> Bu dosya Claude Code için tek doğruluk kaynağıdır. Repo köküne `SPEC.md` olarak koy.
> `CLAUDE.md` içine şu satırı ekle: `Her oturumda önce SPEC.md'yi oku. Fazları sırayla uygula.`
> Hazırlanma tarihi: 2026-11-25 · Sahip: Ufuk Güneş (Güneş Labs)

---

## 0. Claude Code için çalışma kuralları

1. **Ücretli servis yok.** Backend, BaaS (Firebase vb.), RevenueCat, analytics, crash-reporting, reklam SDK'sı, bulut AI API'si **eklenmez**. Yeni bir bağımlılık ağ erişimi yapıyorsa önce sor.
2. **Uygulama tamamen offline çalışır.** Tek ağ trafiği: mağaza satın alma API'leri ve (Faz 7'de) statik içerik paketlerinin HTTPS GET ile indirilmesi. Hiçbir istekte kullanıcı/cihaz kimliği gönderilmez.
3. **Çocuk güvenliği kuralları (Apple Kids / Google Families) her kararda önceliklidir.** Bkz. §9.
4. Kod, yorumlar, commit mesajları İngilizce. Kullanıcıya görünen tüm metinler ARB/ders JSON'undan gelir (hard-coded string yok).
5. Her faz ayrı branch + PR. Bitti demeden önce: `flutter analyze` temiz, `flutter test` yeşil, ilgili kabul kriterleri tek tek işaretli.
6. Simply Draw'un ders, karakter, görsel veya metinleri **kopyalanmaz.** Akış ve psikoloji örnek alınabilir, içerik özgündür. Lisanslı karakter (Disney, Pokémon vb.) yok.
7. Belirsizlikte en basit, offline, bağımlılıksız çözümü seç ve PR açıklamasında belirt.

---

## 1. Ürün özeti

- **Ne:** 6–10 yaş çocuklara kâğıt-kalemle adım adım çizim öğreten mobil uygulama (iOS + Android). *(Yaş bandı varsayımdır; değişirse §13'e bak.)*
- **Ad:** Hayalo (kök: "hayal"; Arapçada *khayāl*, Endonezcede *khayalan* da "hayal" demek). Maskot da Hayalo adında, gülümseyen bir kalem karakteri. *(İlk ad Kalemo'ydu; 2026-11-28'de değiştirildi: §13.)*
- **Konum cümlesi:** "Çiz, canlansın." Çocuk kâğıda çizer, fotoğrafını çeker, çizimi ekranda canlanıp hareket eder.
- **Ödeme yapan:** Ebeveyn. Uygulama ekransız öğrenmeyi ve görünür gelişimi satar.
- **Farklılaştırıcılar:** (1) **her** çizimin canlanması — ders dışı ve boyalı çizimler dahil, (2) Benim Dünyam + gölge koleksiyonu (çizdikçe dolan dünya), (3) ebeveyn gelişim paneli ("o zaman / şimdi"), (4) yerel kültür içeriği + çok dil, (5) uygun fiyat. AR iz modu ve solak modu destekleyici özelliklerdir; pazarlamanın merkezi canlanma ve dünyadır.
- **İş modeli:** Abonelik + ömür boyu satın alma. Reklam yok. Reklam bütçesi yok; büyüme organik (§11).

---

## 2. Teknoloji yığını

| Alan | Seçim | Not |
|---|---|---|
| Framework | Flutter stable (≥ 3.38), Dart ≥ 3.10 | iOS + Android + (studio için) web |
| State | Riverpod | |
| Routing | go_router | |
| Yerel DB | drift (SQLite) | Tüm kullanıcı verisi cihazda |
| i18n | `flutter gen-l10n` (ARB) | Lansman: `tr`, `en` |
| Kamera | `camera` | Çekim + AR önizleme |
| Görüntü işleme | `opencv_dart` **v2.x** (Apache-2.0, FFI) | v1.x Flutter < 3.38 içindir; v2 kullan. Web'de çalışmaz (studio'da gerekmez) |
| Çizim/animasyon | `CustomPainter`, `Canvas.drawVertices` + `ImageShader` | Mesh deformasyonu |
| Satın alma | `in_app_purchase` (+ `_storekit`, `_android`) | StoreKit 2 doğrulaması cihazda. Üçüncü parti "local verify" paketleri **kullanılmaz** |
| Ses | `just_audio` | Adım seslendirmeleri |
| Bildirim | `flutter_local_notifications` | Günlük görev (v1.1) |
| PDF | `pdf` | Sanat kitabı, çalışma sayfası |
| Paylaşım | `share_plus` | Sadece ebeveyn kapısı arkasında |
| Video dışa aktarma | Platform channel: iOS `AVAssetWriter`, Android `MediaCodec`+`MediaMuxer` | ffmpeg_kit kullanma. MVP'de animasyonlu GIF yedeği (`image` paketi) |

---

## 3. Repo yapısı (monorepo)

```
/apps/mobile            Flutter iOS+Android uygulaması
/apps/studio            Flutter web — ders üretim aracı (authoring tool), sadece geliştirici kullanır
/packages/lesson_core   Paylaşılan: modeller, JSON şema, stroke renderer, mesh deform, animasyon presetleri
/packages/paper_pipeline  Kâğıt fotoğrafı → doku + maske + hizalama + kademe (§5), opencv_dart
/tools/photo_gen        Python — sentetik test fotoğrafı ve GIF üretici (sadece geliştirme)
/tools/site_gen         Dart CLI — dersten statik SEO sitesi üretir (Faz 7)
/content/lessons/<path>/<lesson_id>/   lesson.json, anim.json, audio/<lang>/*.m4a, thumb.png
/content/paths.json     Yolların sırası ve meta verisi
/site                   site_gen çıktısı (GitHub Pages)
/test_assets/photos     Pipeline testleri için örnek kâğıt fotoğrafları
SPEC.md, CLAUDE.md
```

---

## 4. Ders formatı (`lesson_core`)

Tüm koordinatlar **0–1000 normalize** kare tuvalde. Çizgiler nokta dizisi olarak saklanır (animasyonu kolay, boyutu küçük).

```jsonc
// content/lessons/sea/fish_01/lesson.json
{
  "schema": 1,
  "id": "sea.fish_01",
  "path": "sea",
  "order": 1,
  "difficulty": 1,              // 1–5
  "ageMin": 5,
  "free": true,                 // ilk ders ücretsiz
  "title": { "tr": "Balık", "en": "Fish" },
  "skills": ["oval", "triangle", "pattern"],
  "steps": [
    {
      "id": "s1",
      "instruction": { "tr": "Büyük bir yumurta şekli çiz.", "en": "Draw a big egg shape." },
      "audio": { "tr": "audio/tr/s1.m4a", "en": "audio/en/s1.m4a" },
      "strokes": [
        { "points": [[300,500],[320,420]], "width": 8, "tool": "pencil" }
      ],
      "durationMs": 2500
    }
  ],
  "template": {
    "silhouette": [[...]],      // final çizimin dış hattı (otomatik üretilir)
    "bbox": [180, 300, 820, 700]
  },
  "animation": "anim.json"
}
```

```jsonc
// anim.json — çizimin nasıl canlanacağı
{
  "schema": 1,
  "preset": "swim",             // swim | hop | walk | fly | wiggle | spin | sticker
  "regions": [                  // opsiyonel: preset'in parçalara uygulanması
    { "id": "tail", "polygon": [[...]], "motion": "flap", "pivot": [760, 500] }
  ],
  "params": { "amplitude": 0.08, "speed": 1.0 },
  "scene": "ocean"              // Benim Dünyam'da hangi sahneye gider
}
```

**Animasyon presetleri (kemik/rig gerekmez):**
- `swim`: x ekseni boyunca sinüs dalgası mesh deformasyonu + yatay süzülme
- `hop`: squash & stretch + zıplama eğrisi
- `walk`: bacak bölgeleri pivot etrafında salınım + gövde sallanması
- `fly`: kanat bölgeleri flap + yukarı-aşağı süzülme
- `wiggle`: genel jöle titreşimi (sevimli nesneler)
- `spin`: dönme + parıltı
- `sticker`: **yedek** — çizim sabit, hafif sallanma + parıltı efekti (hizalama başarısızsa)

Şema `lesson_core` içinde Dart modelleri + JSON doğrulama ile tanımlanır. Bilinmeyen `schema` versiyonu dersi gizler, uygulamayı çökertmez.

**Yardımcı çizgiler ve adım modları (schema 1):**
- Çizgi `kind`: `line` (varsayılan) | `guide`. Yardımcı çizgiler (orta hat, oran çizgisi) soluk çizilir; final çizime, şablona, silüete ve bbox'a dahil edilmez.
- Adım `mode`: `draw` (varsayılan, ≥1 çizgi) | `eraseGuides` (çizgisiz; önceki yardımcı çizgiler oynatıcıda solarak silinir) | `freeform` (çizgisiz; "kendi desenini ekle" — her çocuğun çizimi farklı olur).
- Doğrulayıcı uyarır: silinmeyen yardımcı çizgi, yardımcısı olmayan silme adımı.
- Her dersin son adımı tercihen `freeform` olur.

**Solak modu:** renderer `mirrored` stili ile dersi yatay aynalar (oynatıcı + AR). Ayar profil başınadır.

---

## 5. Kâğıttan animasyona pipeline (en kritik özellik)

Tamamı cihazda, `opencv_dart` ile. Hedef süre: orta seviye bir telefonda < 2 sn.

1. **Çekim:** Kamera ekranında kâğıt çerçevesi rehberi. Odak + flaş kapalı.
2. **Kâğıt tespiti:** gri tonlama, blur, Canny, en büyük 4 köşeli kontur. Bulunamazsa kullanıcıya rehberli manuel köşe ayarı.
3. **Perspektif düzeltme:** `warpPerspective`; kâğıdın en-boy oranı korunur, uzun kenar 1000 px.
4. **Mürekkep çıkarma:** adaptive threshold, morfolojik temizlik → çizgi maskesi. Ardından **dış kontur doldurulur** (iç boşluklar dahil): boyanmış çizimler renkleriyle birlikte canlanır, sadece çizgi değil.
5. **Şablona hizalama:** mürekkep bbox ile `template.bbox` arasında benzerlik dönüşümü (ölçek + öteleme). Hizalama skoru = maske ile şablon silüeti IoU.
6. **Doku:** düzeltilmiş fotoğraf, dolu maske ile kesilir. Arka plan şeffaf PNG olarak kaydedilir.
7. **Mesh:** **çocuğun kendi dolu maskesi** içinde üçgenlenmiş grid (≈ 20×20) — şablon silüeti değil. Bölgeler `anim.json`'dan, hizalama dönüşümüyle çocuğun çizimine taşınır.
8. **Oynatma:** preset her karede vertex'leri deforme eder. `Canvas.drawVertices` + `ImageShader(texture)`.
9. **Kademeli yedek (çocuğa asla hata gösterilmez):**
   - IoU ≥ eşik (0.65; başlangıçtaki 0.35 tahmini neden yetmedi: Faz 3 notları) → preset + bölgeler (ör. kuyruk ayrıca çırpar).
   - IoU < eşik ama maske sağlıklı → **aynı preset, bölgesiz** (tüm gövdeye uygulanır; hizalama gerektirmez).
   - Maske yok/çok küçük → `sticker` (kâğıdın tamamı doku olur).
   - İşleme hiç sonuç vermezse fotoğrafın kendisi `sticker` olarak sallanır.
10. **Serbest çizim:** ders dışı çizimlerde 2–4, 6–8 aynen çalışır; şablon yoktur, varsayılan preset `wiggle` (Benim Dünyam'da `room`). Ders içeriği olmadan da her çizim canlanır.

Kabul kriteri: `test_assets/photos` içindeki en az 20 örnek fotoğrafta (farklı ışık, açı, kalem, boyalı/boyasız) pipeline çökmez; ≥ %70'inde bölgeli preset, ≥ %90'ında en az bölgesiz preset çalışır.

---

## 6. Ekranlar

**Çocuk alanı**
1. **Profil seç:** avatar ızgarası (en fazla 5 profil).
2. **Ana ekran / yol haritası:** yollar ve dersler adacık haritası olarak. Kilitli dersler kilit ikonuyla.
3. **Ders oynatıcı:** mevcut adımın çizgi animasyonu (önceki adımlar gri, yeni çizgiler renkli). İleri/geri, tekrar oynat, hız (0.5×/1×/1.5×), ses aç/kapa, "AR modu" butonu, "Bitirdim" butonu.
4. **AR iz modu:** kamera önizleme + ders çizgileri yarı saydam katman. Opaklık kaydırıcısı, kilitle, adım ileri/geri. Kullanım ipucu: "telefonu bir bardağa yasla".
5. **Çekim:** §5 adım 1–2.
6. **Canlanma ekranı (wow anı):** konfeti, çizim canlanıyor, maskot övgüsü. Butonlar: "Dünyama ekle", "Tekrar çiz", (ebeveyn kapısı) "Paylaş".
7. **Benim Dünyam:** sahneler (okyanus, orman, gökyüzü, oda). Çizilen karakterler preset'leriyle dolaşır. Dokununca zıplar. **Gölge koleksiyonu:** sahnede henüz çizilmemiş ders karakterleri soluk gölge olarak durur; gölgeye dokunmak o dersi açar (kilitliyse kilit gösterir). Tamamlanma hissi = tutma.
8. **Galeri (Journal):** tüm çizimler, tarih sırası. Ders dışı çizimler de kameradan eklenebilir ve canlanır (§5 adım 10).

**Ebeveyn alanı (her girişte ebeveyn kapısı)**
9. **Ebeveyn paneli:** profil başına tamamlanan ders, öğrenilen beceriler (`skills`), haftalık süre, son çizimler. **"O zaman / şimdi":** aynı ders ≥ 30 gün arayla tekrar çizildiyse ilk ve son çizim yan yana (görünür gelişimin kanıtı). Ders tekrarına uygun dersler haritada "tekrar dene" rozeti alır.
10. **Abonelik / paywall:** §8.
11. **Ayarlar:** profiller (solak modu dahil), dil, ses, bildirimler, satın almaları geri yükle, gizlilik politikası linki, değerlendirme.
12. **Onboarding (ilk açılış, ebeveynle):** dil → "bu uygulama kâğıt ve kalemle kullanılır" → çocuk profili (ad, avatar, yaş bandı) → ilgi alanı seçimi (3 kart) → ilk ders.

**Ebeveyn kapısı:** rastgele iki basamaklı çarpma veya "3 basamaklı sayıyı yazıyla verilen haliyle gir". Satın alma, dış link, paylaşım, ayarlar, değerlendirme isteği ve izin istekleri hep kapının arkasında.

---

## 7. Veri modeli (drift)

```
ChildProfile(id, name, avatarId, ageBand, interests[], leftHanded, createdAt)
LessonProgress(profileId, lessonId, status[locked|available|in_progress|done], stepsDone, completedAt)
Artwork(id, profileId, lessonId?, photoPath, texturePath, maskPath, alignScore, preset, createdAt)
WorldItem(artworkId, sceneId, x, y, scale)
ParentStats(profileId, date, minutes, lessonsDone)          // panel için günlük özet
Entitlement(productId, state, expiresAt?, lastVerifiedAt)   // mağazadan doğrulanmış önbellek
FreeLessonGrant(weekKey, lessonId)                          // haftalık ücretsiz ders
AppSettings(locale, soundOn, notificationsOn, onboardingDone)
```

Fotoğraflar uygulama belgeler dizininde. Yedekleme: iOS'ta iCloud cihaz yedeği, Android'de Auto Backup. Ayrı sunucu yok.

---

## 8. Satın alma ve paywall

**Ürünler (aile, 5 profil)**

| Product ID | Tür | ABD fiyatı |
|---|---|---|
| `family_yearly` | Otomatik yenilenen abonelik, 7 gün deneme | 39,99 $ |
| `family_monthly` | Otomatik yenilenen abonelik | 7,99 $ |
| `family_lifetime` | Non-consumable | 79,99 $ |

- Fiyatlar mağaza panelinden yönetilir. TR, BR, IN, ID, EG için elle düşük bölgesel fiyat (kod değişikliği gerekmez).
- **Deneme:** 7 gün, yalnız yıllıkta (rakiplerin hepsi 7 gün veriyor; deneme uzadıkça dönüşüm artıyor). Süre mağazadan okunmuyor: mağaza panelindeki ayar, ARB `paywallTrial`, `ios/Runner/Hayalo.storekit` (`P1W`) ve `store/` açıklamaları birlikte değişir.
- **Ücretsiz içerik:** her yolun ilk dersi + haftada 1 dönen ücretsiz ders (`weekKey` = ISO hafta).
- **Hiçbir zaman ücretli olmayanlar:** çizimi canlandırma (ders dışı kendi çizimleri dahil), video paylaşımı, galeri, Benim Dünyam, ebeveyn paneli. Ücretli olan yalnızca derslerin kilidi (`needsPurchase`). Büyüme organik (§11): paylaşılan her video reklamdır, canlanma kilitlenmez.
- **Fiyat stratejisi:** lansman yukarıdaki fiyatlarla. Fiyatlar rakiplerin çok altında (Simply Draw aile ~144 $/yıl, Sago Mini 59,99 $/yıl); "uygun fiyat" farklılaştırıcı (§1) ama gereğinden ucuz kalınmaz. Lansmandan 6–8 hafta sonra yıllık 49,99 $ denenir (Faz 7): mevcut aboneler eski fiyatta kalır, 4 hafta önce/sonra indirme→ödeme ve deneme→ödeme oranları karşılaştırılır, gelir düşerse geri alınır. Aylık 7,99 $ kalır: yıllık 49,99 $ olsa da 12 ay aylık ödemenin (95,88 $) yaklaşık yarısı, yani yıllık açıkça cazip kalır. Ömür boyu korunur: abonelikten çekinen aileler (özellikle TR) için.
- **Rakip özeti** (araştırma 2026-11-28, ABD App Store): Simply Draw (en yakın ve en başarılı rakip: tek ücretsiz ders → paywall, aile planı 5 profil, 7 gün deneme yalnız yıllıkta, 4,7 puan / 854 bin değerlendirme). Toca Boca World (ücretsiz çekirdek + tek seferlik 0,99–3,99 $ paketler, her cuma hediye, abonelik yok). Sago Mini World (yalnız abonelik). Art for Kids Hub (5,99 $/ay, 64,99 $/yıl, 7 gün deneme). Quiver (kâğıttaki boyama 3B canlanıyor; parça parça paketler, seyrek içerik: 3,6 puan / 258 değerlendirme, tutmadı). Başarılıların hepsi reklamsız ve bunu mağaza metninde öne çıkarıyor.
- **Paywall zamanı:** ilk dersin canlanma ekranından sonra, ebeveyn kapısıyla, ebeveyne yönelik metinle ("Çocuğunuz ilk çizimini bitirdi"). Kapatılabilir; çocuk ücretsiz içerikle devam eder.
- **Doğrulama:** iOS'ta StoreKit 2'nin yerleşik doğrulaması (`unverified` = geçersiz). Android'de Play Billing purchase state + acknowledge. Sunucu yok. Korsanlık riski bilinçli olarak kabul edilir.
- **Geri yükleme** ayarlarda. Offer code desteği (StoreKit 2, `in_app_purchase_storekit` ≥ 0.4.9).
- Test: Xcode StoreKit Configuration dosyası + Play internal testing.

---

## 9. Uyum ve gizlilik (zorunlu)

- Apple **Kids kategorisi** (yaş bandı §1). Üçüncü parti analitik/reklam yok, üçüncü taraflara veri yok. Dış link, satın alma ve izinler ebeveyn kapısı arkasında.
- Google Play **Families** politikası: doğru hedef yaş, gizlilik politikası, çocuklara uygun olmayan API yok.
- Kamera izni istenmeden önce ebeveyn kapısı ve açıklama ekranı.
- Mağaza gizlilik etiketleri: "Veri toplanmıyor".
- Gizlilik politikası ve destek sayfası `/site` altında statik sayfa.
- Mağaza metninde "ücretsiz" değil, "ilk ders ücretsiz" ifadesi.

---

## 10. Studio (ders üretim aracı) — `apps/studio`

Sadece geliştirici kullanır, Flutter web, lokal çalışır (`flutter run -d chrome`). Hedef: **bir ders 1–2 saatte** hazır olmalı.

- Tuval: fare/kalem ile çizim, basınçtan kalınlık. Çizgiler kaydedilir, geri al/yinele.
- Çizgileri adımlara grupla, sürükle-bırak sırala, adım başına süre.
- Adım talimatları: her dil için metin alanı. "Eksik çeviriler" uyarısı.
- Önizleme: `lesson_core` renderer ile birebir aynı oynatma.
- Silüet ve bbox otomatik üretimi (son adımın birleşik hattı).
- `anim.json` editörü: preset seç, bölge poligonu çiz, pivot koy, canlı önizleme (örnek bir "çocuk çizimi" dokusuyla).
- SVG içe aktarma (Inkscape'te çizilen katmanlardan adım üretme).
- Dışa aktar: `content/lessons/...` klasörüne JSON + thumbnail PNG.
- Seslendirme: dosya yükleme alanı. Kayıt dışarıda yapılır.

---

## 11. Büyüme özellikleri (koda dökülenler)

- **Paylaşılabilir video:** canlanan çizim, 5 sn dikey MP4 (yedek: GIF), köşede küçük logo + "çiz, canlansın". Ebeveyn kapısı arkasında.
- **Değerlendirme isteği:** 3. başarılı canlanmadan sonra, ebeveyn kapısıyla, sistemin kendi penceresi (`in_app_review`).
- **In-App Events içerikleri:** sezonluk ders paketleri JSON'da `season` alanıyla (23 Nisan, yaz kampı, yılbaşı).
- **Portföy kartı:** ebeveyn panelinde Güneş Labs'in diğer çocuk uygulamaları (statik liste, mağaza linki, kapı arkasında).
- **SEO sitesi (Faz 7):** `tools/site_gen` her ders × her dil için statik HTML üretir: adım SVG'leri, yazdırılabilir PDF, mağaza butonları, `hreflang`, sitemap. GitHub Pages'e deploy.

---

## 12. Fazlar ve kabul kriterleri

**Faz 0 — İskelet (hafta 1)**
- [x] Monorepo, melos veya basit workspace, ortak lint, GitHub Actions (analyze + test).
- [x] `lesson_core`: modeller, JSON parse/validate, stroke renderer, golden testler.
- [x] 1 örnek ders (`sea.fish_01`) elle yazılmış JSON.
- [x] Yardımcı çizgi / adım modları / ayna (§4).

**Faz 0.5 — Pipeline denemesi (spike, 2–3 gün)** — Studio'dan önce en büyük riski ölç.
- [x] 20 **sentetik** test fotoğrafı (`tools/photo_gen`; boyalı/boyasız, loş, gölge, perspektif, çizgili/kareli defter, minik/dev, şablona benzemeyen). Gerçek değerler `manifest.json`'da.
- [ ] **Açık:** ≥ 10 gerçek çocuk çizimi fotoğrafıyla tekrar ölçüm. Sentetik sonuçlar gerçek çizimler için kanıt değildir.
- [x] `packages/paper_pipeline`: `opencv_dart` ile §5 adım 2–6, Windows'ta `flutter test` altında. Çıktı: düzeltilmiş görüntü, dolu maske, doku, IoU, kademe.
- [x] `lesson_core`: mesh (çocuğun maskesinden) + `swim` + bölge bağlama + `DrawingPainter`. Önizleme: kare dizisi → GIF (`build/swim/`).
- **Sonuç (sentetik set):** 20/20 bölgeli preset, kâğıt köşe hatası < %0,7, masaüstünde 35–75 ms/fotoğraf (telefonda ölçülmedi).

**Denemeden çıkan kararlar (§5'e uygulanır):**
- Kâğıt 1000×1000 kareye zorlanmaz; **kâğıdın kendi en-boy oranı** korunur (uzun kenar 1000). Kare, çizimi ezer.
- Kâğıt = en büyük dörtgen değil; **büyük + parlak + düz renkli** dörtgen (desenli masa örtüsünde en büyük dörtgen yanlış çıkıyor). Kenar (Canny) ve parlaklık adayları birlikte puanlanır.
- Mürekkep = koyu çizgi (adaptive threshold) **veya** kâğıttan belirgin doygun renk. Defter çizgileri yalnızca *ince* çizgilerden ayıklanır (boyalı alanlar uzun düz çizgi sanılmasın).
- Dolgu kademeli: 9/21/41 px kapama; kontur hâlâ açıksa dış bükey zarf (`hull`).
- Hizalama üç adaydan en iyi IoU: `similarity` (SPEC'teki), `stretch` (x/y ayrı ölçek: yanlış oranlı çizimler), `rotated` (ana eksen dönmesi: eğik çizilmiş balık). Dalga, hizalamadan gelen gövde ekseni boyunca ilerler.
- Işık normalizasyonu: çıplak kâğıttan aydınlatma tahmini bölünür; loş/gölgeli fotoğrafta bile çizimin içi beyaz kalır.
- Animasyon frekansları 0,5 Hz'in katları: 2 sn'de kusursuz döngü (video/GIF dışa aktarma için).
- Bilinen kusurlar: kareli defterde kuyruk ucunda küçük diş artıkları; açık konturlu çizimde zarf içinde boş kâğıt üçgenleri.

**Faz 1 — Studio MVP (hafta 2–3)**
- [x] Çiz → adımlara böl → talimat (tr/en) → önizle → dışa aktar akışı uçtan uca çalışıyor (widget testi + web derlemesi; **klasöre yazma gerçek tarayıcıda elle denenmedi**).
- [x] Silüet/bbox otomatik (`lesson_core` `buildTemplate`, saf Dart). `anim.json` preset + bölge editörü, pivot, canlı önizleme (şimdilik yalnız `swim` hareket eder).
- [x] SVG içe aktarma (katman = adım, `guide…` katmanı = yardımcı çizgi), geri al/yinele, seslendirme dosyası seçme, eksik çeviri uyarısı.

Studio notları:
- Çalıştırma: `cd apps/studio && flutter run -d chrome` (veya Edge). Dışa aktarma File System Access API kullanır: ilk seferde `content/lessons` klasörü seçilir, sonra `<path>/<name>/` altına yazılır. Bu API yoksa dosyalar tek tek indirilir.
- State: `ChangeNotifier` (Riverpod değil): tek ekranlı geliştirici aracı için en basit çözüm; geri alma, değişmez belge kopyalarının yığınıdır.
- Arayüz metinleri İngilizce ve koda gömülü (yalnız geliştirici kullanır; kural 4 mobil uygulama içindir).
- Elle düzenlenen derslerde şablonu yenilemek için: `dart run packages/lesson_core/tool/rebuild_templates.dart`.

**Faz 2 — Mobil çekirdek (hafta 3–5)**
- [x] Onboarding, profiller, yol haritası, ders oynatıcı (ses, hız, adım kontrolü).
- [x] Galeri: düz fotoğraf ekleme.
- [x] tr/en ARB, tüm stringler yerelleştirilmiş.

Faz 2 notları:
- Doğrulama: widget testleri (bellek içi veritabanı, sahte kamera/ses) + Android emülatöründe (API 35) elle uçtan uca: onboarding → ders → Bitirdim → açıklama → ebeveyn kapısı → sistem kamera izni → çekim → galeri → yeniden açılışta ilerleme duruyor. **Gerçek telefonda ve iOS'ta denenmedi; ses çalma denenmedi** (içerikte henüz ses dosyası yok).
- Oynatıcı her adımı bir kez oynatır ve çocuğun çizmesini bekler (otomatik ilerlemez). Yarıda bırakılan ders kaldığı adımdan devam eder.
- Kilit = sıra kilidi: her yolun ilk dersi açık, sonraki bir önceki bitince açılır. Ücretli içerik kilidi (§8) Faz 5'te eklenir.
- Ebeveyn kapısı (iki basamaklı çarpma) öne çekildi: kamera izni ve profil ekleme/düzenleme şimdiden kapının arkasında (§9). Kapının "sayıyı yazıyla gir" çeşidi ve ayarlar ekranı Faz 5'te.
- Kamera ilk kullanımda: açıklama → ebeveyn kapısı → sistem izni. Fotoğraflar belgeler dizininde, veritabanında göreli yol saklanır.
- İlgi alanları sabit üç kart (`sea`, `animals`, `cute`): planlanan yolların kimlikleri. Seçilen yollar haritada üstte gelir; ilk ders seçilen ilk yoldan açılır.
- "Bitirdim" tebrik + fotoğraf çekme ekranına gider; fotoğraftan sonra canlanma ekranı açılır (Faz 3). "AR modu" butonu Faz 4'te eklenir.
- Tablolar: §7'den yalnızca bu fazda kullanılanlar (`ChildProfile`, `LessonProgress`, `Artwork`, `AppSettings` + `cameraExplained`). Diğerleri kendi fazlarında, drift migration ile.
- İçerik `content/` klasöründen Flutter asset paketi (`hayalo_content`) olarak gömülür; kopya yok. Her ders klasörü `content/pubspec.yaml`'a eklenir (test denetler).
- Avatarlar ve ilgi kartları emoji, maskot kodla çizilmiş yer tutucu (§13).
- Dil seçimi onboarding'de; sonradan değiştirme Faz 5 ayarlarında.

**Faz 3 — Canlanma pipeline'ı (hafta 5–8)**
- [x] §5 adım 1–9. `swim`, `hop`, `wiggle`, `sticker` presetleri.
- [x] §5 kabul kriteri (20 fotoğraf): sentetik sette 20/20 bölgeli preset (IoU 0,70–0,95). **Gerçek çocuk çizimleriyle ölçüm hâlâ açık** (Faz 0.5).
- [x] Canlanma ekranı (wow anı): konfeti, hareket eden çizim, maskot övgüsü, "Tekrar çiz", "Devam".

Faz 3 notları:
- Doğrulama: birim/widget testleri (Windows'ta gerçek OpenCV ile) + Android emülatöründe cihaz üstü test (`integration_test/come_alive_test.dart`): yerel kütüphane yükleniyor, işleme arka plan isolate'inde çalışıyor, çizim ekranda gerçekten hareket ediyor (piksel farkıyla ölçülür). **Gerçek telefonda ve iOS'ta denenmedi.**
- Süre (emülatör, masaüstü işlemci, 1600×1200 foto): ilk işleme 688 ms (kütüphane yükleme dahil), sonrakiler ~230 ms. < 2 sn hedefi orta seviye telefonda ölçülmedi.
- Hizalama eşiği 0.35 → 0.65: kâğıttaki herhangi bir şekil şablon kutusuna gerilince zaten ~0,6 IoU alıyor (ters hizalanmış balık bile 0,57–0,60). 0,35 ile her çizim "bölgeli" sayılıyor ve ör. bir roketin ucunda kuyruk çırpıyordu. Yanlış "bölgeli", yanlış "bölgesiz"den kötü: bölgesiz çizim yine aynı preset ile hareket eder. Sentetik setteki en düşük doğru hizalama 0,70; pay dar, gerçek fotoğraflarla yeniden ayarlanmalı.
- `stretch`/`rotated` hizalama adayları en fazla 2 kat en-boy esnetebilir (aksi halde uzun ince her şekil balığa "uyuyordu").
- `walk`, `fly`, `spin` Faz 5'e kadar `wiggle` olarak oynar (bilinmeyen preset çökertmez). Studio önizlemesi artık bütün presetleri oynatır (mobil ile aynı `buildDeformer`).
- Her preset 2 sn'de kusursuz döner (`kAnimLoopSeconds`): video/GIF dışa aktarma için.
- İşleme `Isolate.run` ile arka planda; bu sürede "çizimin canlanıyor" ekranı. Kâğıt bulunamazsa çocuk/ebeveyn dört köşeyi sürükler ("Böyle kalsın" ile atlanabilir). Telefonun EXIF yönü uygulanıyor (test var).
- Veritabanı: `Artwork`'e `animTier` ve `toTemplate` eklendi (şema 2, migration ile; Faz 2 kurulumu emülatörde sorunsuz yükseldi). Doku PNG olarak fotoğrafın yanında saklanır.
- Canlanma ekranındaki "Dünyama ekle" Benim Dünyam ile (Faz 5), ebeveyn kapılı "Paylaş" GIF/video dışa aktarmayla gelecek. Ücretli içerik ve paywall Faz 5.
- Android: `opencv_dart` OpenCV'yi her ABI için kaynaktan derliyor (x86_64 için ~26 dk). Fazın ilk APK'sı bu kütüphane olmadan derlendi ve işleme sessizce boş döndü; çocuk hata görmediği için uygulama çalışıyor gibi görünüyordu. Cihaz üstü test artık bunu yakalıyor. Hata ayıklama derlemesinde işleme hatası loga yazılıyor.
- Yayın derlemesi için açık: arm64/armeabi-v7a derlemeleri (ilk sefer uzun sürecek), `treeshake` ile `libdartcv.so` boyutunun küçültülmesi (şu an ABI başına 13,8 MB).

**Faz 4 — AR iz modu (hafta 8–9)**
- [x] Kamera + katman + opaklık + adım kontrolü. 60 fps hedefi: emülatörde sınırda (aşağıda); **telefonda ölçülmedi.**

Faz 4 notları:
- Oynatıcıdaki kamera düğmesi iz modunu açar: tam ekran arka kamera, üstünde dersin çizgileri (önceki adımlar gri-mavi, yeni adım pembe, yardımcı çizgiler mavi). Adım ileri/geri, tekrar oynat, opaklık kaydırıcısı, "Bitirdim". İz modunda değiştirilen adım oynatıcıya geri taşınır; orada bitirilen ders tamamlanmış sayılır.
- Çizgiler parmakla kaydırılıp iki parmakla büyütülür (kâğıda oturtmak için). Kilit: düğmeler gizlenir, çizgiler kıpırdamaz; yalnızca "Açmak için basılı tut" uzun basışa yanıt verir.
- Solak profilde çizgiler aynalanır. İz modunda ekran kararmaz (Android `FLAG_KEEP_SCREEN_ON`, iOS `isIdleTimerDisabled`; birkaç satır platform kodu). `wakelock_plus` reddedildi: ağ paketi (`http`) getiriyor (kural 1).
- Kamera izni ilk kullanımda yine açıklama → ebeveyn kapısı → sistem izni (fotoğraf çekimiyle ortak).
- Opaklık renklere işlenir (Opacity katmanı her karede ekran dışı çizim yapardı).
- Ölçüm (`integration_test/trace_perf_test.dart`, emülatör, **hata ayıklama modu**, sanal kamera, 661 kare): ortalama raster 11,3 ms, %90 17,0 ms, en kötü 20,0 ms; karelerin %27'si 16,7 ms bütçesini aştı. Kare sayısı ~58 fps'e denk. Profil modu emülatörde OpenCV'nin baştan derlenmesini istiyor (AOT ayrı yapılandırma, ~26 dk + ~3 GB) — disk yetmediği için yapılmadı. Gerçek ölçüm telefonda, profil modunda yapılmalı.
- iOS tarafı (AppDelegate kanalı) derlenmedi; Mac yok.

**Faz 5 — Dünya, ebeveyn, para (hafta 9–11)**
- [x] Benim Dünyam (okyanus + orman sahneleri; gökyüzü ve oda da var), gölge koleksiyonu.
- [x] Ebeveyn paneli "o zaman / şimdi".
- [x] Ebeveyn kapısı (iki çeşit), ebeveyn paneli, ayarlar.
- [x] IAP (§8), paywall, ücretsiz içerik kuralları, geri yükleme. **StoreKit config dosyası yazıldı ama Mac olmadığı için Xcode'da açılmadı ve satın alma hiç denenmedi** (Play tarafı da: mağaza kaydı yok).
- [x] `walk`, `fly` presetleri.

Faz 5 notları:
- Doğrulama: widget testleri (sahte mağaza ile satın alma, paywall, dünya, panel, ayarlar) + birim testleri (ISO hafta, ücretsiz ders seçimi, abonelik süresi, istatistik, kapı sayıları). Cihazda (emülatör): Faz 4 sürümü (şema 2) kurulup profil ve yarım ders oluşturuldu, Faz 5 sürümü üstüne kuruldu; veri korundu, yeni düğmeler ve Benim Dünyam çalıştı. Satın alma, panel ve kapı cihazda elle denenmedi.
- Benim Dünyam: canlanma ekranındaki "Dünyama ekle" çizimi kendi sahnesine koyar (`anim.json` `scene`; serbest çizim → oda). Çizimler preset'leriyle hareket eder; `swim`/`walk`/`fly` olanlar sahnede gezinir (dersle hizalanmışsa dönerken yüzü döner), dokununca zıplar, sürüklenerek yeri değişir (kalıcı). Sahne arka planları kodla çizilmiş yer tutucu.
- Gölge koleksiyonu: o sahneye ait, çocuğun henüz çizmediği dersler siluet olarak sahnenin altında durur; dokununca ders açılır, sırası gelmemişse uyarı, ücretliyse kapı + paywall.
- Ücretsiz içerik: her yolun ilk dersi + JSON'da `free: true` olan dersler + her ISO haftasında bir ücretli ders (yol sırasında dönen, haftanın anahtarına göre sabit seçim; seçildiği an `FreeLessonGrant`'a yazılır, içerik güncellemesi hafta ortasında geri almaz). Haftanın hediye dersi sıra kilidine takılmaz.
- Haritada rozetler: kilit (sıra), yıldız (ücretli), hediye (haftanın dersi), tik (bitti), "tekrar dene" (≥ 30 gün önce bitti, §6.9).
- Paywall: ebeveyne yönelik metin; yalnızca kapıdan geçilerek açılır, her zaman kapatılabilir. İlk dersin canlanma ekranından çıkarken bir kez sunulur (`paywallShown`); çocuk kapıyı geçemezse oyuna devam eder. Ürünler mağazadan yerelleştirilmiş fiyatla gelir; yıllık (7 gün deneme; ilk sürümde 3 gündü) üstte. Mağazaya ulaşılamazsa bunu söyler, ücretsiz dersler açık kalır.
- Satın alma doğrulaması cihazda: iOS'ta StoreKit 2 `currentEntitlements` (doğrulanmamış işlemler zaten düşer), Android'de Play `purchased` durumu + acknowledge. Açılışta ve geri yüklemede mağazanın güncel durumu sorulur; süresi biten/iade edilen abonelik kilidi geri getirir. Mağazaya ulaşılamazsa önbellek (`Entitlement`) korunur. Korsanlık riski §8'deki gibi kabul.
- `in_app_purchase` (+ `_android`, `_storekit`) eklendi: §2'de seçili, ağ trafiği yalnız mağaza (kural 2). Arkasından başka ağ paketi gelmiyor. Uygulama içi değerlendirme (`in_app_review`) ve dış linkler (gizlilik sayfası) Faz 6'ya kaldı; ayarlarda gizlilik özeti uygulama içinde gösteriliyor.
- Ebeveyn paneli: profil seçimi, bu haftaki çizim dakikası (oynatıcıda geçen süre; tek seferde en fazla 1 saat sayılır), öğrenilen ders sayısı, beceriler (ders `skills`), "o zaman / şimdi" (aynı ders ≥ 30 gün arayla çizildiyse ilk ve son çizim yan yana), son çizimler. Portföy kartı (§11) diğer uygulamalar olmadığı için yok.
- Ayarlar: dil, ses, günlük hatırlatma anahtarı (şimdilik yalnız saklanıyor, bildirim v1.1), çocuklar (düzenle/ekle), satın almaları geri yükle, gizlilik.
- Ebeveyn kapısı: çarpma ya da yazıyla verilen 3 basamaklı sayı, rastgele. Sayı kelimeleri ARB'de (tr/en); dili kelime listesi olmayan bir yerel ayar çarpmaya düşer.
- `walk`: bacak bölgeleri pivot etrafında salınır, gövde ayaktan ayağa sallanıp her adımda hafifçe kalkar. `fly`: kanat bölgeleri çırpar, gövde süzülüp eğilir; bölgesiz çizimde gövde kanat gibi atar. `spin` hâlâ `wiggle`.
- Şema 3 (migration ile): `WorldItem`, `ParentStats`, `Entitlement`, `FreeLessonGrant`, `AppSettings.paywallShown`.

**Faz 6 — İçerik ve yumuşak lansman (hafta 11–12)**
- [x] Deniz yolu: 15 ders, tr+en, seslendirmeli. **15 ders tr+en hazır (14'ü kodla üretilmiş taslak). Seslendirme: bütün yolların tr+en adımları Azure TTS ile (aşağıda).**
- [ ] Mağaza ekran görüntüleri ve metinleri (tr/en), gizlilik politikası sayfası. **Metinler, gizlilik ve destek sayfaları hazır; ekran görüntüleri yok; iletişim e-postası ve URL'ler yer tutucu.**
- [ ] Mağaza ürünleri: App Store Connect ve Play Console'da `family_yearly` (7 gün deneme), `family_monthly`, `family_lifetime`; tek abonelik grubu; TR ve diğer bölgesel fiyatlar (§8). Test hesabıyla gerçek satın alma, geri yükleme, iptal/süre bitimi ve teklif kodu denenir (şimdiye kadar hiç denenmedi).
- [ ] TestFlight + Play internal → TR yumuşak lansman. **iOS önce (Play'in yeni kişisel hesaplara 12 test kullanıcısı × 14 gün kuralı yüzünden): 0.1.0 (1) TestFlight'ta, iPhone'da henüz denenmedi. Play bekliyor. Karar (2026-11-30, kullanıcı): yumuşak lansman yok, App Store'da ilk sürümden Çin dışı bütün ülkeler (AB dahil).**
- **Kapı:** 7. gün tutma ≥ %10 ve indirme→ödeme ≥ %3 (mağaza panellerinden). ~~Geçmezse global lansman bekler.~~ Artık yayın sonrası ölçü: geçmezse önce paywall, ilk dersler ve fiyat gözden geçirilir.

Faz 6 notları:
- Dersler: `packages/lesson_core/tool/gen_sea_path.dart` 14 dersi basit parçalardan (elips, yay, yumuşak eğri) üretir. Bunlar Studio'da açılıp düzeltilecek taslaklar. Araç var olan ders klasörlerine dokunmaz (`--force` hariç): Studio'da düzenlenmiş bir dersi yeniden üretme. Sıra ve zorluk: denizyıldızı, kabuk (1); denizanası, balon balığı, yengeç (2); ahtapot, kaplumbağa, balina, yelkenli (3); fok, yunus, denizatı (4); vatoz, köpekbalığı (5). Her derste yardımcı çizgi, silme adımı ve serbest süsleme adımı var.
- Hareketler: `swim` (balon balığı, kaplumbağa, balina, yunus, köpekbalığı), `walk` (yengeç), `fly` (denizanası, denizatı, vatoz), `hop` (fok), `wiggle` (denizyıldızı, kabuk, ahtapot, yelkenli). Bölgeler: kuyruk, yüzgeç, bacak, kanat, dokunaç. Hepsi okyanus sahnesinde.
- `apps/mobile/test/content_alignment_test.dart`: her dersin temiz çizimi, gerçek pipeline'da kendi şablonuyla hizalanır (IoU > 0,75, bölge pivotları çizimin üstünde). Gerçek çocuk çizimleri için yine kanıt değildir.
- Profil silme: ebeveyn alanı → ayarlar → çocuk → "Profili sil" (onaylı). İlerleme, çizimler (dosyalar dahil), Benim Dünyam ve istatistikler silinir. Son profil silinirse uygulama yeni profil ister. Gizlilik politikası veri silme yolu olarak bunu gösterir.
- `site/`: tr/en ana sayfa, gizlilik politikası, destek (SSS). Script, web fontu ve üçüncü taraf istek yok. `CONTACT_EMAIL` yer tutucu.
- `store/`: fastlane düzeninde mağaza metinleri (tr/en), uzunluk sınırları içinde. Form cevapları tablosu: Kids yaş bandı önerisi 6–8 (Apple'da 6–10 bandı yok), "Data Not Collected", Families 6–8 + 9–12. `PRIVACY_URL`/`SUPPORT_URL` yer tutucu. Ekran görüntüleri yok: test ekran görüntülerinde emoji kutu çıkıyor, sahne ve maskot çizimleri yer tutucu.
- Değerlendirme isteği (§11): 3 çizim canlandıktan sonra (çıkartma sayılmaz), canlanma ekranından çıkarken bir kez, kapı arkasında. Önce ebeveyne yönelik bir soru, "Değerlendir" ile mağazanın kendi penceresi (`in_app_review`; yanında `url_launcher` geliyor, ağ paketi yok). İlk dersten sonraki paywall teklifi önceliklidir.
- Şema 4: `AppSettings.reviewAsked` (migration ve şema 3 dosyasını yükselten test). Emülatörde Faz 5 sürümünün üstüne kuruldu; profil ve yarım ders korundu.
- Kamera açıklaması artık "Hayalo onları hiçbir yere göndermez" diyor: telefonun kendi yedeği (iCloud/Google, §7) uygulama verisini içerebilir. Gizlilik politikası bunu açıklıyor.
- Flutter 3.50 Android'de `adb shell am start` ile açılışta "Intent verification failed … IGNORED in release builds" uyarısı çıkar. Bu yalnızca intent ekstralarını etkiler; Hayalo ekstra ve deep link kullanmıyor.
- Teklif kodu (§8): iOS'ta ayarlarda "Teklif kodu kullan" (StoreKit'in kendi sayfası, `presentCodeRedemptionSheet`); kullanılan kod satın alma akışından gelir. Android'de Play kodları Play Store'da kullanılır, bu yüzden satır orada görünmez. Gerçek mağazada denenmedi.
- Seslendirme hazırlığı: `dart run packages/lesson_core/tool/narration.dart script` her dil için okunacak metni ve dosya adını yazar (`content/narration/tr.md`, `en.md`; dil başına 124 adım). Kayıtlar `lessons/<yol>/<ders>/audio/<dil>/<adım>.m4a` olarak konup `narration.dart link` çalıştırılınca `lesson.json` ve `content/pubspec.yaml` güncellenir.
- İkon: `apps/mobile/tool/render_icons.dart` (`flutter test tool/render_icons.dart`) kodla çizilen maskottan yer tutucu ikonları üretir: Android eski ve adaptive ikon, iOS seti (alfa kanalsız), `store/icon_512.png`, `store/icon_1024.png`. Gerçek çizim gelince değiştirilecek.
- Gerçek telefon (Xiaomi 15 Ultra, Snapdragon 8 Elite; orta seviye değil, üst seviye): arm64 profil derlemesi OpenCV dahil 18 dk sürdü ve önbellekte. Telefon kurulumdan önce bağlantıdan çıktığı için **ölçüm yapılamadı**. Telefonda iş profili var: `flutter drive` için `--device-user 0` gerekir.
- **Seslendirme:** Azure TTS, ses Ava (çok dilli; kullanıcının kızı seçti), Türkçe için `xml:lang="tr-TR"`. 851 mp3 (tr+en, her yol), `tools/narration_tts/narrate.py` üretir, `narration.dart link` bağlar. Kızın kulağıyla yanlış okunan kelime listesi bekleniyor (SSML ile düzeltilir). Diğer 6 dil için seslendirme yok; ses düğmesi sesi olmayan derste görünmez.
- **Telefonda gezinti düzeltmeleri:** oynatıcıda çizim dersin çizgilerine sığdırılıyor (küçük kalıyordu), hatırlatma anahtarı kaldırıldı (bildirim yokken iş yapmıyordu), görev o gün bitmiş dersi seçmiyor, kapının sayıları zorlaştı, dünya düğmesi ilk yolun sahnesini açıyor. Test derlemesi için `--dart-define=HAYALO_UNLOCK_ALL=true` bütün dersleri açar (mağazaya giden derlemede yok).
- **iOS (Mac yok):** `.github/workflows/ios.yml` GitHub'ın `macos-26` makinesinde (Xcode 26.6) derler, elle imzalar, TestFlight'a yükler; `ios-*` etiketiyle başlar. İlk derleme 18 dk (OpenCV dahil; önbellek sonrası daha kısa). Sertifika, profil ve gizli anahtarlar `tools/ios_signing/asc.py` ile (App Store Connect API, Admin anahtarı "Hayalo CI"); sertifika 30.11.2027'de biter. Uygulama kaydı "Hayalo: Çiz, Canlansın", birincil dil Türkçe. İç test grubu "Ev" her derlemeyi alır. Apple uyarısı: Nisan 2027'den sonra iOS 27 SDK (Xcode 27) gerekecek. Depo açık (github.com/ufukgunes/hayalo; ücretsiz Mac dakikası ve Pages için), LICENSE tüm hakları saklı tutar.
- **App Store kaydı (API ile, `tools/app_store/`):** `products.py` abonelik grubu "Hayalo Aile", fiyatlar ABD temel (aylık 7,99 $, yıllık 39,99 $ + 7 gün ücretsiz deneme, ömür boyu 79,99 $; Apple diğer ülkelere çevirir), elle: Türkiye ₺139,99 / ₺699,99 / ₺999,99 (kullanıcının seçimi), Brezilya, Hindistan, Endonezya, Mısır yaklaşık %40; Çin dışı bütün ülkeler, Aile Paylaşımı kapalı (açılınca geri kapanmaz), her üründe ödeme ekranı inceleme görüntüsü (testteki sahte fiyatlarla; gerçek ekranla değiştirilebilir). `listing.py` `store/ios` metinleri, Eğitim + Eğlence, Çocuklar 6–8, yaş derecelendirmesi (hiçbiri), içerik hakları, ücretsiz, Çin dışı bütün ülkeler (Çin anakarası ICP kaydı, güvenlik değerlendirmesi ve AIGC beyanı istiyor). İngilizce ad "Hayalo: Draw & Animate", alt başlık "Learn to draw on real paper". Mağaza metni uygulamanın 8 dilinde (+ en-GB/AU/CA kopyaları), ürün adları da; **ana dil İngilizce** (kayıt Türkçe açılmıştı; kendi dilinde metni olmayan ülke ana dili görür, yoksa Almanya'da sayfa Türkçe çıkardı). "Veri toplanmıyor" gizlilik beyanı tarayıcıdan yayınlandı. İlk sürüm 1.0.0 ve yalnız iPhone (iPad sonra eklenebilir, eklenince kaldırılamaz). Site: https://ufukgunes.github.io/hayalo/ (gizlilik/destek sayfaları mağazada bağlı).
- **Apple hesabı kişisel:** satıcı adı kişinin kendi adı. AB'de satış yapan kişisel hesabın adresi, telefonu ve e-postası mağazada görünür (DSA); kullanıcı AB'yi dahil etmeyi seçti, tacir bilgisi App Store Connect → İş → Uyumluluk'ta kendisi girer (doğrulama kodları ona gelir). Girilmeden uygulama AB'de görünmez.

**Faz 7 — Büyüme (lansman sonrası)**
- [x] MP4 dışa aktarma (platform channel). **Android'de telefonda ölçüldü; iOS kodu yazıldı, derlenmedi (Mac yok).**
- [x] `site_gen` SEO sitesi. **Yayın için GitHub Pages'in açılması ve adres gerekiyor.**
- [x] Yıl sonu sanat kitabı PDF, günlük görev + rozetler, tamamlama kontrolü.
- [x] Hayvanlar + Sevimli Nesneler yolları (toplam 45 ders), yeni diller: ar, it, pl, id, ja, ko. **30 ders kodla üretilmiş taslak; çeviriler benim, ana dili konuşan biri okumadı.**
- [ ] Yerel kültür paketleri: her dil için o kültüre özgü bir yol (TR: Van kedisi, lale, simit, 23 Nisan…). Global rakiplerin üretmediği içerik. **TR yolu (7 ders) hazır; diğer diller o kültürü bilen birinin seçimini bekliyor.**
- [ ] Yazdırılabilir çalışma sayfaları, sınıf modu (v2). **Çalışma sayfaları site_gen ile hazır (her ders × dil için PDF); sınıf modu v2'ye kaldı.**
- [ ] İçerik takvimi: ayda en az bir yeni ders paketi (indirilebilir paket ya da güncelleme). Abonelik bununla haklı çıkar (Simply Draw "her hafta yeni ders" vaat ediyor; Quiver'da içerik seyrek kaldı ve uygulama tutmadı). En az 3 aylık hazır ders stoğu olunca mağaza metnine ve paywall'a "Her ay yeni çizimler" eklenir. Daha önce eklenmez: tutulmayan vaat kötü yorum ve iade getirir. Kültür paketleri aboneliğe dahildir. **Üç paket hazır: Dinozorlar (lansmanla), Uzay (15 Ocak 2027), Masallar (15 Şubat 2027); aşağıda. Üç aylık stok koşulu tuttu: "Her ay yeni çizimler" mağaza metnine ve paywall'a eklenebilir (kullanıcının kararı). Mart 2027 için yeni paket gerekiyor.**
- [ ] Fiyat denemesi: yıllık 49,99 $ (§8 fiyat stratejisi). Yalnız mağaza paneli; kod değişmez.
- [ ] (Deney, v2) Aboneliği olmayan aileye tek seferlik kültür paketi (~2,99 $, non-consumable, Toca Boca modeli). Ancak abonelik verileri oturduktan sonra ve paywall'da "abonelik mi, paket mi" karışıklığı yaratmayacak bir akışla. Toca modeli çok büyük bir kitleyle işliyor; tek kişilik yayıncıda iki modeli birden yönetmek karmaşık.

Faz 7 notları:
- **Paylaşım videosu:** canlanma ekranında "Paylaş" (her seferinde ebeveyn kapısı) → ilerleme penceresi → sistemin paylaşım menüsü. 720×1280, 30 fps: çizim kendi sahnesinin renklerinde hareket eder, köşede maskotlu küçük rozet ve "Çiz, canlansın." yazısı. Süre hareket döngüsünün tam katı, yaklaşık 6 sn. SPEC 5 sn diyor, ama döngü 2 sn olduğundan 6 sn tekrar oynatılınca dikişsiz kalır. Kareler Dart'ta ekran dışında çizilir; Android'de MediaCodec + MediaMuxer (`ClipWriter.kt`), iOS'ta AVAssetWriter (`AppDelegate.swift`, Mac olmadığı için derlenmedi). Dart bir kareyi çizerken platform öncekini kodlar. Cihaz video yazamazsa GIF paylaşılır (bir döngü, 360×640, 15 fps). `share_plus` ve `image` ağ paketi getirmiyor. Xiaomi 15 Ultra'da (profil) 6 sn'lik video 4,7 sn'de hazırlanıyor, 620 KB. Gizlilik politikası ve uygulamadaki özet paylaşmayı anlatıyor.
- **SEO sitesi (`tools/site_gen`):** `site/` elle yazılmış sayfaları tutar; site_gen bunları kopyalayıp her ders ve dil için bir sayfa ekler. Her sayfada son çizim ve her adım SVG olarak (uygulamanın eğrisiyle) ve yazdırılabilir bir PDF çalışma sayfası var: adımlar, üstünden geçilecek soluk çizim, boş çizim alanı (~20 KB, Roboto gömülü). Ayrıca dil başına ders dizini, canonical/hreflang, sitemap ve robots üretilir. Çıktı `build/site/`'a yazılır ve depoya girmez (her ders ve dil için PDF depoyu şişirirdi). `.github/workflows/pages.yml` her `main` push'unda yayınlar. Mağaza düğmeleri `--app-store-url`/`--play-url` verilince çıkar; yoksa "yakında" yazar. **Site 8 dilde** (375 sayfa, 367 PDF): it/pl/id/ja/ko/ar'nin elle yazılmış sayfası yok, ders dizini ana sayfa yerine geçer, destek ve gizlilik İngilizce sayfaya gider; dil bağlantıları altbilgide. Ders adı Latin harfli değilse adres ders kimliğinden (`ja/draw/fish/`). Başlıklar dilin ekine/artikeline göre değişmeyecek kalıpta ("Ryba: jak narysować…", "Pesce: come si disegna…"). Bu dillerde seslendirme olmadığı için sayfa onu vaat etmiyor. Japonca, Korece ve Arapça PDF'ler için Noto Sans, sitenin kullandığı karakterlere indirilmiş olarak depoda (~800 KB, `fonts/make_fonts.py`). Arapça PDF'te satırlar ve adım sırası sağdan sola, çizimler aynalanmaz.
- **Günlük görev:** harita açılınca seçilir ve gün boyu sabit kalır (şema 5: `DailyQuests`). Çoğu gün sıradaki ders, bazı günler bitmiş bir dersi tekrar, yaklaşık üç günde bir de çocuğun kendi hayalinden bir çizim. Her zaman çocuğun açabileceği bir derstir. **Tamamlama kontrolü** (benim yorumum): görev ancak o gün çekilen, o derse (ya da kendi çizimine) ait ve boru hattının gerçek bir çizim bulduğu (bölgeli ya da bölgesiz kademe) bir fotoğrafla tamamlanır. "Bitirdim"e basmak ya da çıkartma kademesinde kalan bir fotoğraf saymaz. Haritadaki görev kartı üst üste gün sayısını gösterir.
- **Rozetler** (`EarnedBadges`): ilk çizim, 5 ve 20 çizim, kendi hayalinden 3 çizim, 3 ve 10 görev, Benim Dünyam'da 10 çizim, bitirilen her yol. Rozeti kazandıran çizimin canlanma ekranında kutlanır (görev de). Haritadan açılan rozet rafında kazanılmayanlar gri durur ve nasıl kazanılacağını söyler.
- **Sanat kitabı:** ebeveyn panelinde çizim olan her yıl için "… sanat kitabı (PDF)". Kapakta maskot, çocuğun adı ve yıl var. Sonra sayfa başına iki çizim gelir (kesilmiş doku, yoksa 1000 px'e küçültülmüş fotoğraf), altında ders adı ya da "Kendi çizimim" ve tarih. Son sayfa çizimleri sayar. `pdf` paketiyle cihazda üretilir, paylaşım menüsüne verilir. Gizlilik politikası kitabı anlatıyor.
- **Yeni yollar:** `gen_animals_path.dart` (orman; kelebek ve kuş gökyüzünde) ve `gen_cute_path.dart` (oda; balon, güneş, gökkuşağı, roket gökyüzünde; mantar ormanda) 15'er taslak üretir. Ortak parçalar `tool/src/draft_kit.dart`'ta. 45 dersin hepsi kendi şablonuyla hizalanıyor. Ders yazarken iki ders çıktı: tek ince çizgiyle bağlanan parçalar ve dar eklemler fotoğraf boyutunda maskeyi böler, o zaman hizalama yalnız en büyük parçaya oturur. Tilki, zürafa, çaydanlık, lale ve martı bu yüzden düzeltildi: çift çizgili sap, geniş kanat dibi, kapalı hatlar.
- `spin` preseti artık gerçek: her döngüde tam bir tur, boyda hafif bir parıltı. Dönen çizime zıplama kadar pay ve çıkartma gibi yıldızlar verilir.
- **Beceri sözlüğü:** `lesson_core` `kSkills`. Doğrulayıcı başka beceri adını uyarır, ebeveyn panelinde her beceri her dilde adıyla görünür. Deniz taslaklarındaki bilinmeyen beceriler düzeltildi.
- **Diller:** 8 dil (tr, en, it, pl, id, ja, ko, ar). Ders çevirileri `content/i18n/<dil>.json` dosyalarında, İngilizce metne göre anahtarlı: ortak cümle bir kez çevrilir, Studio'da değişen cümle "eksik" görünür. `tool/translations.dart apply | export <dil> | missing`. Bir ders yeniden üretilince `apply` tekrar çalıştırılmalı. Arapçada düzen sağdan sola; çizimler aynalanmaz. Sayı-kelime kapısı yeni dillerde yok, kapı orada hep çarpma sorar. Ayarlarda dil seçimi menü oldu. **Çeviriler benim; yayından önce her dili ana dili konuşan biri okumalı** (özellikle ar, ja, ko).
- **Kültür yolu:** `paths.json`'da `locales` alanı, yolu yalnızca o dillerde gösterir: harita, gölge koleksiyonu, günlük görev, rozet rafı, panel ve site. Haftanın hediye dersi yalnız her dile açık yollardan seçilir (her cihazda aynı kalsın diye). İlk yol "Türkiye'den" (`gen_turkiye_path.dart`): lale, simit (döner), çay bardağı, Van kedisi ("bir gözü mavi, biri sarı"), 23 Nisan uçurtması (`season: apr23`), Kapadokya balonu, martı.
- **Dinozorlar yolu** (`gen_dinosaurs_path.dart`, sıra 5, her dilde): dinozor yumurtası (yavru kafası sallanır), bebek dinozor (zıplar), stegozor, brakiyozor, pteranodon (kanat çırpar), triseratops, ankilozor (topuzlu kuyruk), pleziyozor (yüzer, okyanusta), T-Rex, spinozor. Zorluk 1–5, ilki ücretsiz. Yeni "Dinozor Vadisi" sahnesi (`valley`: yanardağ, palmiye; 8 dilde ad), kayıtta "Dinozorlar" ilgi alanı. 8 dil çevirisi benim; tr/en seslendirme Azure ile (190 kayıt). 10 dersin hepsi kendi şablonuyla hizalanıyor. Ders çizimlerinde gövdeye bağlanan bacaklar gövdenin kenarından başlar (`legUnder`), yoksa maske açık kalırdı. Japonca yeni metinler PDF fontuna 5 kanji ekletti (site_gen bunu kendisi yakaladı). Mağaza metinleri 55 ders / dört yol oldu.
- **Aylık paketler, tarihli yollar:** `paths.json`'da bir yolun `from` günü (`"2027-01-15"`) varsa uygulama onu taşır ama o güne kadar göstermez (cihazın tarihiyle; `ContentCatalog` yolu ve derslerini tümden dışarıda bırakır, böylece harita, görev, hediye ders, rozet, gölge koleksiyonu, kayıttaki ilgi alanları ve Benim Dünyam sahne seçimi tutarlı kalır). Site de o güne kadar sayfasını yazmaz; Pages iş akışı her gün çalışır. Tarihler `gen_*_path.dart`'ta, değiştirmek için `paths.json` yeterli. Cihaz saatini ileri alan çocuk paketi erken görür; ücretli dersler yine abonelik ister, kabul edilebilir. Mağaza açıklaması yalnız yayındaki içeriği sayar (55 ders); paket çıkınca tanıtım metni (sürümsüz değişir) ve bir sonraki sürümde açıklama güncellenir.
- **Uzay yolu** (`gen_space_path.dart`, sıra 6, 15 Ocak 2027): yıldız (döner), ay, Dünya (döner), uzaylı (zıplar), uçan daire, kuyruklu yıldız, halkalı gezegen (halkanın gezegen arkasındaki kısmı hesapla gizlenir), uydu (döner), ay aracı, astronot (kolları sallanır). Yeni "Uzay" sahnesi: gece gökyüzü, yıldızlar, halkalı gezegen, ay yüzeyi; canlanma ekranı ve video için açık lila (koyu yazı okunsun diye).
- **Masallar yolu** (`gen_fairy_path.dart`, sıra 7, 15 Şubat 2027): sihirli değnek, taç, sevimli hayalet (süzülür), iksir şişesi, hazine sandığı, uçan halı (dalgalanır), sihirli lamba, şato, tek boynuzlu at, ejderha (kanat çırpar). Yeni "Masal Diyarı" sahnesi: gökkuşağı, tepeler, küçük şato. Taç ilk hâlinde hizalama sınırının altındaydı (IoU 0,70): sivri uçlar arası çentikler sığlaştı, toplar uçlara bindi.
- Paket çizimleri: uygulama çizgiyi noktaların orta noktalarından geçen eğrilerle çizer, düz kenarlar bu yüzden araya nokta ister (`figure_kit.dart` `straight`); yoksa yıldız ve dikdörtgenler yuvarlak çıkıyordu. Kollar ve kuyruklar `band` ile kalın şerit. 20 dersin hepsi kendi şablonuyla hizalanıyor; çeviriler benim (6 dil), tr/en seslendirme Azure (320 kayıt). Benim Dünyam sahne seçimi artık tek satır, yana kayıyor (7 sahne iki satıra sığmıyordu).
- **Telefon ölçümleri** (Xiaomi 15 Ultra, Snapdragon 8 Elite, profil derlemesi): canlanma işlemesi ilk seferde 129 ms (kütüphane yükleme dahil), sonra 95 ms. İz modunda 676 karede kaçan kare yok (ortalama raster 1,5 ms, en kötü 3,5 ms). Bu üst seviye bir telefon; "orta seviye telefonda < 2 sn" hedefi için yalnız alt sınır.
- Cihaz testi `come_alive_test` artık kayıt ekranlarını ve kamera açıklamasını atlıyor; profil veritabanına doğrudan yazılıyor. Telefonda testten metin alanına yazı girilemiyordu, kayıt ekranları ve kapı widget testlerinde zaten sınanıyor.
- **Gözden geçirme (2026-12-17, 1.0.0 build 4'ten sonra):** iptal edilen satın alma paywall'u kilitlemiyor, bekleyen/başarısız olan söyleniyor; paywall ve ayarlarda gizlilik politikası ve (iOS) kullanım koşulları bağlantısı; ders boyunca ekran açık (10 dk dokunulmazsa bırakılır); yalnız dikey ekran; kamera arka plandan dönünce yeniden açılır; gün değişince görev ve hediye ders yenilenir; arka planda süre ve ses durur; ayarlardan profil düzenlemek çizen çocuğu değiştirmez; galeriden açılan bir çizim ebeveyn kapısıyla silinebilir (kazandırdığı görev ve rozet kalır).
- **Yapılmadı:** günlük hatırlatma bildirimi (`flutter_local_notifications`, v1.1; ayardaki anahtar hâlâ yalnız saklanıyor), sınıf modu (v2), diğer dillerin kültür yolları, yeni diller için elle yazılmış site sayfaları (ana sayfa, gizlilik, destek).

---

## 13. Açık kararlar (varsayılanlarla ilerlenir)

| Karar | Varsayılan | Değişirse etkisi |
|---|---|---|
| Hedef yaş | 6–10 | Ders zorluğu, Kids yaş bandı, UI metin yoğunluğu |
| Uygulama adı | **Hayalo** (karar verildi 2026-11-28). Bundle `com.guneslabs.hayalo`. Mağaza: "Hayalo: Çiz, Canlansın" / "Hayalo: Draw & Animate". İlk ad Kalemo'ydu; App Store ve Google Play'de aynı adla, aynı alanda bir çocuk boyama uygulaması (Kasım 2026, Türk geliştirici) çıktığı için değiştirildi. Hayalo iki mağazada da boş; `hayalo.app` boş, `hayalo.com` bir kiralama sitesinde. **Açık:** TÜRKPATENT'te "HAYAL"/"HAYALO" (9, 16, 28, 41. sınıflar) kontrolü ve marka başvurusu | Sadece config + mağaza |
| Yayıncı | Güneş Labs | — |
| Dersleri kim çizer | Ufuk, studio ile | İllüstratör gelirse SVG import öncelik kazanır |
| Maskot | Hayalo — gülümseyen kalem karakteri, Faz 2'de placeholder çizim | Ses ve onboarding görselleri |
| Haftalık zaman | Bilinmiyor | Faz süreleri buna göre esner |

---

## 14. Yapılmayacaklar (kapsam dışı)

Sohbet, sosyal akış, başkalarının çizimlerini görme, hesap/giriş sistemi, bulut senkronizasyonu, reklam, analitik SDK'sı, AI görsel üretimi, ekranda serbest dijital boyama (Faz 7'den önce).
