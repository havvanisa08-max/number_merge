# Number Merge — Samsung Galaxy Store'a yükleme rehberi

Bu rehber adım adım ne yapacağını anlatır. Hesap açma, sözleşme kabul etme ve kimlik/banka
bilgisi girme adımlarını **sen** yaparsın; dosyalar ve metinler hazır.

Kaynaklar (Samsung'un resmi sayfaları, Aralık 2026'da okundu):
- Dağıtım rehberi: https://developer.samsung.com/galaxy-store/how-to-distribute.html
- SSS (ücret, AAB, API seviyesi): https://developer.samsung.com/galaxy-games/faq.html
- Kontrol listesi (reddedilme nedenleri): https://developer.samsung.com/galaxy-store/self-check-list-galaxy.html
- Seller Portal: https://seller.samsungapps.com
- AdMob'un desteklediği mağazalar: https://support.google.com/admob/answer/10037806

---

## Önce bilmen gerekenler

| Konu | Durum |
|---|---|
| Kayıt ücreti | **Yok.** Ne kayıt ne yıllık ücret var. |
| Testçi şartı | **Yok.** Google'daki 12 kişi / 14 gün kuralı Samsung'da yok. |
| Ticari satıcı (commercial seller) statüsü | **Ücretsiz uygulama için bile şart.** Başvurusu "birkaç gün" sürüyor; banka/kimlik doğrulaması 10 iş gününe kadar uzayabiliyor. |
| Bireysel mi, şirket mi? | Samsung "Private Seller" (bireysel) için de ticari statü başvurusu yolunu gösteriyor. **Ama** Seller Portal'daki 2026 başı bir duyuruda Android içerik için "kurumsal" statüye geçiş gerektiği yazıyor. Bu çelişkili; başvuruda Samsung ne derse o geçerli. Bireysel kabul etmezse Galaxy Store şimdilik kapanır, Google Play'e döneriz. |
| E-posta | Ticari statü başvurusunda Samsung gmail/yahoo gibi genel adres **istemiyor**; kullanırsan nedenini açıklaman isteniyor. (Bireysel geliştirici olduğunu, alan adın olmadığını yazabilirsin.) |
| Belgeler | İngilizce olmalı. Adın, Seller Portal profilindeki ve banka/PayPal hesabındaki adla **aynı** olmalı. Samsung en kolay yöntem olarak PayPal öneriyor. |
| Ülke | Samsung hesabındaki ülke (Türkiye) Seller Portal'a kayıttan sonra **değiştirilemez.** |
| Reklam geliri | Samsung'dan değil, **AdMob'dan** gelir. AdMob, Galaxy Store'u resmi olarak destekliyor. |
| İnceleme süresi | Samsung süre vermiyor. Birkaç günden birkaç haftaya kadar sürebilir. |

---

## 0. Göndermeden önce (bunlar olmadan yayınlama)

- [ ] **Gerçek AdMob kimlikleri.** Şu an uygulamada Google'ın **test** reklam kimlikleri var.
  Test kimlikleriyle yayınlarsan reklamlar çıkar ama **hiç para kazanmazsın.**
  1. https://admob.google.com adresinden kendi Google hesabınla AdMob hesabı aç (ücretsiz).
  2. "Uygulama ekle" → Android → "Uygulama henüz yayınlanmadı" seç → ad: Number Merge.
  3. Bir **Ödüllü (Rewarded)** reklam birimi oluştur.
  4. Bana iki kimliği gönder: **Uygulama kimliği** (`ca-app-pub-...~...`) ve
     **reklam birimi kimliği** (`ca-app-pub-.../...`). Ben koda koyup yeni APK üretirim.
     (Bunlar gizli değil ama depoya koymuyoruz; depo özel kalsın.)
- [ ] **Gizlilik politikası adresi (URL).** `store/privacy_policy.html` hazır; içinde
  `[GELİŞTİRİCİ ADI]` ve `[E-POSTA ADRESİN]` boşlukları var. Bana adını (ya da "NisGame" gibi
  bir geliştirici adı) ve destek e-postanı söyle, doldurup herkese açık bir adreste
  yayınlamanın yolunu hazırlayayım (örneğin ayrı, herkese açık küçük bir GitHub Pages deposu).
- [ ] **Destek e-postası.** Mağazada herkese görünür.

---

## 1. Samsung hesabı

- [ ] https://account.samsung.com adresinden Samsung hesabı aç (varsa onu kullan).
- [ ] Ülkenin **Türkiye** olduğunu kontrol et — sonra değişmez.

## 2. Seller Portal kaydı

- [ ] https://seller.samsungapps.com → **Sign Up** → Samsung hesabınla gir.
- [ ] Satıcı türü: **Private Seller** (bireysel). Sözleşmeyi oku ve kabul et (bu adım senin).

## 3. Ticari satıcı statüsü başvurusu

- [ ] Seller Portal → profil / **Commercial Seller** başvurusu.
- [ ] Adın kimliğindekiyle ve banka/PayPal hesabındakiyle aynı olsun.
- [ ] Belgeler İngilizce olsun.
- [ ] E-posta gmail ise açıklama kutusuna örneğin şunu yaz:
  *"I am an individual developer without a company domain; this is my personal support address."*
- [ ] Onay gelene kadar bekle (birkaç gün – 2 hafta).
- [ ] Samsung "bireysel Android satıcısı kabul edilmiyor, kurumsal olmalı" derse dur ve bana haber ver.

## 4. Uygulamayı oluştur

- [ ] **Add New Application** → **Android**.
- [ ] Varsayılan dil: **English** (küresel), sonra **Türkçe**'yi ek dil olarak ekle.
- [ ] Uygulama adı: `store/galaxy/listing.md` dosyasındaki adlar.

## 5. Dosya (Binary) yükleme

- [ ] **Binary** sekmesi → **Add Binary** → şu dosyayı yükle:
  `build\app\outputs\flutter-apk\app-release.apk`
  - Paket: `com.nisgame.numbermerge`, sürüm 1.0.0 (kod 2), hedef API 36,
    64-bit dahil (arm64-v8a, armeabi-v7a, x86_64). Samsung'un "hedef API ≥ 33 ve en az bir
    64-bit" şartını karşılıyor.
  - **APK** yüklüyoruz, AAB değil: AAB yüklersen imzalama anahtarını Samsung yönetir.
    APK, Google Play'dekiyle aynı anahtarla imzalı kalır; ileride güncellemeler kolay olur.
  - ⚠️ Gerçek AdMob kimlikleri girildikten sonra **yeni APK** üretilecek; onu yükle.

## 6. Mağaza bilgileri

- [ ] **Açıklama** ve **etiketler**: `store/galaxy/listing.md` (Türkçe ve İngilizce).
- [ ] **İkon**: `store/icon_512.png` (512x512 PNG).
- [ ] **Ekran görüntüleri** (4–8 adet, 1080x1920 — kurallara uyuyor):
  - English: `store/screenshots/en/01_menu.png`, `02_game.png`, `03_how_to_play.png`, `04_game_over.png`
  - Türkçe: `store/screenshots/01_menu.png`, `02_oyun.png`, `03_zincir.png`, `04_oyun_sonu.png`
- [ ] **Kategori**: Games → Puzzle (Bulmaca).
- [ ] **Destek e-postası** ve **gizlilik politikası URL'si** (0. adımdan).
- [ ] **Fiyat**: Free (Ücretsiz). Uygulama içi satın alma: **yok**.
- [ ] **Reklam içeriyor mu**: **Evet** (ödüllü reklam, isteğe bağlı).

## 7. Yaş derecelendirmesi

- [ ] Ankette dürüst cevap ver; oyunda olanlar ve olmayanlar:
  - Şiddet, kan, korku, cinsellik, küfür, kumar, uyuşturucu/alkol: **yok**
  - Kullanıcıların birbiriyle konuşması / içerik paylaşması: **yok**
  - Konum, kişisel veri isteme, hesap açma: **yok**
  - Uygulama içi satın alma: **yok**
  - Reklam: **var** (yalnızca oyuncu isteyince gösterilen ödüllü reklam)
- [ ] Anketin verdiği en düşük yaş sınıfını kabul et (beklenen: her yaş / 3+ benzeri).

## 8. Dağıtım ülkeleri

- [ ] Tüm ülkeler (oyun Türkçe ve İngilizce; diğer dillerde İngilizce açılır).

## 9. Gönder

- [ ] **Submit** → durum "Under review" olur. Sonuç e-postayla gelir.
- [ ] Reddedilirse e-postadaki nedeni bana gönder, düzeltelim.
  Sık nedenler (Samsung kontrol listesi): ad/ikon/ekran görüntüsü uygulamadakiyle uyuşmaz,
  uygulama açılışta çöker, gizlilik politikası eksik.

## 10. Yayına girince

- [ ] AdMob → Uygulamalar → Number Merge → **Mağazaya bağla** → Samsung Galaxy Store.
  (AdMob, Galaxy Store'daki uygulamaları resmi olarak destekliyor; yalnızca 3. parti
  mağazadaki uygulamalar için `app-ads.txt` şu an istenmiyor.)
- [ ] İlk gelirler küçük olur; AdMob ödeme eşiğine ulaşınca ödeme yapar.
