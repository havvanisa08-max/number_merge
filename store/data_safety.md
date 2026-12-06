# Number Merge — Play Console "Veri güvenliği" formu için önerilen yanıtlar

Bu yanıtlar uygulamanın **şu anki** haline göredir: kendi sunucumuz yok, hesap yok,
analitik yok; tek üçüncü taraf SDK reklam için **Google Mobile Ads (AdMob) + UMP**.
Formu doldurmadan önce Google'ın güncel AdMob rehberine bir göz at:
https://developers.google.com/admob/android/privacy/play-data-disclosure
(Rehberde farklı bir şey yazıyorsa rehberi esas al.)

Uygulamanın release manifestinde çıkan izinler (hepsi reklam SDK'sından gelir):
`INTERNET`, `ACCESS_NETWORK_STATE`, `com.google.android.gms.permission.AD_ID`,
`ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`,
`WAKE_LOCK`, `FOREGROUND_SERVICE`.

---

## 1. Veri toplama ve güvenlik

| Soru | Yanıt |
|---|---|
| Uygulamanız gerekli kullanıcı veri türlerinden herhangi birini topluyor veya paylaşıyor mu? | **Evet** (AdMob SDK'sı nedeniyle) |
| Toplanan tüm kullanıcı verileri aktarım sırasında şifreleniyor mu? | **Evet** (AdMob HTTPS kullanır) |
| Kullanıcıların verilerinin silinmesini istemesi için bir yol sunuyor musunuz? | **Hayır** — geliştirici veri saklamıyor; oyun verisi yalnızca cihazda durur, uygulama silinince gider. Reklam Kimliği Android ayarlarından sıfırlanabilir/silinebilir. (Play bu soruda "Hayır" yanıtına izin verir; istersen gizlilik politikasındaki e-posta adresini iletişim yolu olarak gösterebilirsin.) |

## 2. Veri türleri

Aşağıdakileri işaretle; listede olmayan her şey (ad, e-posta, kişiler, fotoğraflar,
kesin konum, finansal bilgi, sağlık, mesajlar, dosyalar, takvim, ses vb.) **işaretlenmez**.

| Kategori → Veri türü | Toplanıyor | Paylaşılıyor | İsteğe bağlı mı? | Amaç |
|---|---|---|---|---|
| Konum → **Yaklaşık konum** | Evet | Evet | Hayır (zorunlu) | Reklamcılık veya pazarlama; Dolandırıcılığı önleme, güvenlik ve uyumluluk |
| Uygulama etkinliği → **Uygulama etkileşimleri** | Evet | Evet | Hayır | Reklamcılık veya pazarlama; Analiz |
| Uygulama bilgileri ve performansı → **Kilitlenme günlükleri** | Evet | Hayır | Hayır | Analiz |
| Uygulama bilgileri ve performansı → **Teşhis** | Evet | Hayır | Hayır | Analiz |
| Uygulama bilgileri ve performansı → **Diğer uygulama performansı verileri** | Evet | Hayır | Hayır | Analiz |
| Cihaz veya diğer kimlikler → **Cihaz veya diğer kimlikler** | Evet | Evet | Hayır | Reklamcılık veya pazarlama; Dolandırıcılığı önleme, güvenlik ve uyumluluk |

Notlar:
- "Toplanıyor" = veri cihazdan çıkıp AdMob'a gidiyor. "Paylaşılıyor" = reklam
  ağları/üçüncü taraflarla reklam amacıyla aktarılabiliyor. Emin değilsen bu tabloyu
  (daha temkinli olan) olduğu gibi kullan.
- Veriler **geçici olarak işlenmiyor** (ephemeral değil) diye işaretle.
- En iyi skor, ayarlar ve kayıtlı oyun **cihazdan hiç çıkmadığı** için Play'in tanımına
  göre "toplanan veri" sayılmaz; forma eklenmez.

## 3. Play Console'daki diğer beyanlar (öneri)

| Bölüm | Yanıt |
|---|---|
| Reklamlar | **Evet, uygulamam reklam içeriyor** |
| Uygulama erişimi | Tüm işlevler özel erişim olmadan kullanılabilir (giriş yok) |
| Reklam kimliği beyanı | **Evet**, AD_ID kullanılıyor → amaç: **Reklamcılık veya pazarlama** |
| Hedef kitle ve içerik | **13 yaş ve üzeri** gruplarını seç (13–15, 16–17, 18+). 13 yaş altını seçersen "Aileler" politikası ve aile sertifikalı reklam ayarları gerekir. "Uygulama çocukların ilgisini çekebilir mi?" sorusuna dürüst yanıt ver. |
| İçerik derecelendirmesi (IARC) | Kategori: **Oyun**. Şiddet/korku/kumar/kullanıcı etkileşimi/konum paylaşımı **yok**. Beklenen sonuç: PEGI 3 / Herkes. |
| Haber uygulaması | Hayır |
| Sağlık / finans / devlet uygulaması | Hayır |
| Gizlilik politikası URL'si | `store/privacy_policy.html` dosyasını herkese açık bir adreste yayınla (ör. Google Sites ya da ayrı, herkese açık bir GitHub deposunda GitHub Pages; ana depo gizli olduğu için ücretsiz Pages orada çalışmaz) ve o adresi gir |
