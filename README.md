# FR | Family

Roblox için çok amaçlı menü. Siyah, gri ve kırmızı tema, yan sekmeler, telefonda da kullanılabilir.

## Kullanım

Executor'ına şunu yapıştır:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/KULLANICI_ADI/REPO_ADI/main/FRFamily.luau"))()
```

`KULLANICI_ADI` ve `REPO_ADI` kısımlarını kendi GitHub adınla değiştir.

PC'de sağ Shift menüyü gizler / gösterir (Ayarlar sekmesinden değiştirilebilir). Başlıktaki `-` düğmesi menüyü küçültür.

## Sekmeler

**Ana Sayfa**
- Canlı kartlar: FPS, ping, oyuncu sayısı, bellek
- Hızlı kutucuklar: uçma, hız, noclip, sonsuz zıplama, ESP, tam aydınlık (açıkken kırmızı yanar)
- Bakılan yere ışınlan, menüyü küçült
- Konum (koordinat) ve oyun bilgisi, PlaceId / JobId kopyalama

**Hareket**
- Uçma (telefonda ekrandaki Yukarı / Aşağı düğmeleriyle), hız ayarı
- Yürüme hızı, zıplama gücü, sonsuz zıplama
- Duvardan geçme (noclip)
- Yerçekimi ayarı, suda dibe yürüme
- Ctrl + tık ile ışınlanma (PC)
- Yerinde durma (sabitleme), ölünce aynı yerde doğma

**Görsel**
- Oyuncu çerçevesi ve isim / mesafe (ESP)
- Tam aydınlık, gölgeleri kapatma
- Görüş açısı (FOV) ayarı
- Gün saati, sis kaldırma, ekran efektlerini kapatma, renk filtresi (doygunluk, kontrast)
- Zoom sınırını kaldırma, diğer oyuncuları gizleme

**Yardımcı**
- AFK koruması (20 dakika boşta atmasını engeller)
- Bakılan yere ışınlanma, oyuncuya ışınlanma, oyuncuyu izleme
- Oyuncu bilgi kartı (listede adına dokun): kimlik, hesap yaşı, takım, mesafe, can, arkadaşlık
- Yeniden gir, sunucu değiştir, karakteri sıfırla
- Kayıtlı konumlar: bulunduğun yeri kaydet, listeden ışınlan, sil

**Tarama**
- Oyundaki tüm RemoteEvent/RemoteFunction'ları tarar, servise göre gruplar (ReplicatedStorage, Workspace vb.)
- Arama kutusu ve tür filtresi (Hepsi / Event / Function)
- Kopyalama: tek satır, grup, "Görünenleri kopyala" ve "Tümünü kopyala" (executor `setclipboard` destekliyorsa).
  Yollar `game:GetService("X").Klasor.Isim -- RemoteEvent` biçiminde, satır satır kopyalanır.

**Kayıt**
- SaveInstance ile oyun kaydı: canlı ilerleme, kalan süre, bellek, tahmini boyut
- Bitince otomatik diske yazma, önceki kaydı tekrar indirme, bitiş sesi

**Ayarlar**
- Vurgu rengi seçici (kırmızı, mavi, mor, yeşil, turuncu, pembe)
- Tuş atamaları (PC): uçma, hız, noclip, sonsuz zıplama, ESP, tam aydınlık, menü gizle
- Tema ve tuşlar `USSI_Saves/ayarlar.txt` dosyasına kaydedilir, sonraki açılışta geri yüklenir

## Animasyon ve küçültme

- Menü açılınca ve sekme değiştirince yumuşak bir animasyonla belirir.
- Başlıktaki `-` menüyü küçültür, `X` menüyü ekranın üst ortasında duran küçük,
  yuvarlak köşeli bir rozete küçültür (üzerinde "discord.gg/frfamily" yazar).
  Rozete basınca menü eski yerinde, aynı ayarlarla tekrar açılır.
- İşlem sonuçları (kayıt bitti, kopyalandı, ışınlandın gibi) sağ altta kısa
  bildirim kartları olarak görünür.
- `X` açık olan hileleri kapatmaz, sadece menüyü gizler; oyundan çıkınca
  Roblox zaten her şeyi sıfırlar.

## Notlar

- Sunucu tarafı scriptler (ServerScriptService, ServerStorage) kaydedilemez.
- Executor'a göre bazı özellikler çalışmayabilir. Sunucu değiştirme, Roblox'un sunucu listesine erişebilen bir executor ister.
- Birçok oyunda hile engelleme sistemi vardır. Hız, uçma gibi özellikler hesabın o oyundan atılmasına ya da banlanmasına yol açabilir. Roblox kullanım şartları da bu tür kullanımı yasaklar. Risk kullanıcıya aittir, ana hesabında kullanma.
- Başkasının oyununu kopyalamak da kullanım şartlarına ve telif haklarına aykırı olabilir.

## Krediler

Kayıt motoru: [UniversalSynSaveInstance](https://github.com/luau/UniversalSynSaveInstance)
`UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw`
