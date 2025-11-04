# PexelsClient

[](https://swift.org)
[](https://developer.apple.com/swift/)
[](https://www.google.com/search?q=LICENSE)

`PexelsClient`, Pexels API'si için tasarlanmış modern, `async/await` tabanlı bir Swift istemcisidir. Bu paket, Pexels API teknik analizine dayanarak, geliştirici deneyimini (DX) en üst düzeye çıkarmak, sağlam hata yönetimi sunmak ve API'nin tüm inceliklerini soyutlamak için tasarlanmıştır.

Bu istemci, teknik analizin kapsamı doğrultusunda **yalnızca Fotoğraf (Photo) API uç noktalarına** odaklanmaktadır.

## Özellikler

  * **Modern Swift:** `async/await` kullanılarak sıfırdan oluşturulmuştur.
  * **Tip Güvenliği (Type-Safe):** Tüm API yanıtları için güçlü `Codable` modelleri sağlar.
  * **Dayanıklı Hata Yönetimi:** API'nin belirsiz hata gövdelerine karşı "defansif" bir yaklaşım benimser. Bilinen tüm HTTP durum kodları (401, 403, 404, 429) için özel `PexelsApiError` hataları fırlatır.
  * **Geliştirici Odaklı (DX) Yardımcılar:**
      * `photo.getAttributionHtml()`: Yasal olarak zorunlu olan atıf (attribution) metnini otomatik olarak HTML formatında oluşturur.
      * `client.getRateLimitStatus()`: Başarılı yanıtlardan alınan `X-Ratelimit` başlıklarını okuyarak mevcut kota durumunuzu döndürür.
  * **Doğru Kimlik Doğrulama:** Pexels API'sinin gerektirdiği, `Bearer` ön eki *olmayan* `Authorization: YOUR_API_KEY` başlığını doğru bir şekilde uygular.
  * **Tam Uç Nokta Desteği:** `GET /v1/photos/:id` gibi zayıf belgelenmiş uç noktalar da dahil olmak üzere tüm Fotoğraf API'si metodlarını destekler.

## Gereksinimler

  * iOS 15.0+
  * macOS 12.0+
  * tvOS 15.0+
  * watchOS 8.0+
  * Swift 5.5+

## Kurulum

### Swift Package Manager

Paketi `Package.swift` dosyanıza `dependencies` dizini altına ekleyin:

```swift
dependencies: [
    .package(url: ("https://github.com/CanSagnak1/PexelsClient.git", from: "1.0.0")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: ["PexelsClient"]
    )
]
```

### Xcode Projeleri

1.  Xcode'da `File` \> `Add Packages...` seçeneğine gidin.
2.  Sağ üst köşedeki arama çubuğuna paketinizin Git URL'sini yapıştırın.
3.  `Add Package` butonuna tıklayın ve paketi hedefinize (target) ekleyin.

## Hızlı Başlangıç

### 1\. İstemciyi Başlatma

Önce paketi içe aktarın ve istemciyi API anahtarınızla başlatın.

```swift
import PexelsClient

// DİKKAT: API anahtarınızı kod içinde saklamayın.
// Güvenli bir yerden (örn. Info.plist veya sunucu) yükleyin.
let client = PexelsClient(apiKey: "YOUR_API_KEY")
```

### 2\. Örnek İstekler

Tüm istekler `async/await` kullanır ve `throws` anahtar kelimesiyle hata fırlatabilir.

#### Fotoğraf Arama (Search Photos)

```swift
import SwiftUI

struct MyView: View {
    @State private var photos: [Photo] = []
    
    var body: some View {
        // ... listenizi ve arayüzünüzü oluşturun ...
        .task {
            await searchPhotos()
        }
    }

    func searchPhotos() async {
        do {
            let response = try await client.photos.search(query: "Ocean", perPage: 10)
            self.photos = response.photos
            print("Toplam \(response.totalResults) sonuç bulundu.")
        } catch {
            print("Fotoğraf arama hatası: \(error.localizedDescription)")
        }
    }
}
```

#### Küratörlü Fotoğrafları Getirme (Curated Photos)

```swift
func getCurated() async {
    do {
        // 2. sayfadaki 20 fotoğrafı getir
        let response = try await client.photos.curated(page: 2, perPage: 20)
        let photos = response.photos
        print("\(photos.count) adet küratörlü fotoğraf alındı.")
    } catch {
        print("Küratörlü fotoğraf hatası: \(error)")
    }
}
```

#### Tek Bir Fotoğraf Getirme (Get Photo)

Bu, API dokümantasyonunda zayıf belgelenmiş olan `GET /v1/photos/:id` uç noktasını kullanır.

```swift
func getSinglePhoto(id: Int) async {
    do {
        let photo = try await client.photos.get(id: id)
        print("Fotoğraf bulundu: \(photo.alt)")
        print("Fotoğrafçı: \(photo.photographer)")
    } catch let error as PexelsApiError {
        // Hata tipini kontrol etme
        if case .notFound = error {
            print("Fotoğraf (ID: \(id)) bulunamadı.")
        }
    } catch {
        print("Tek fotoğraf getirme hatası: \(error)")
    }
}
```

## Gelişmiş Kullanım

### Zorunlu Atıf (Attribution)

Pexels API kullanımı, hem Pexels'e hem de içerik oluşturucusuna (fotoğrafçı) **zorunlu atıf** gerektirir. `PexelsClient`, bu süreci `getAttributionHtml()` yardımcısı ile basitleştirir.

Dönen `Photo` nesnesindeki bu metodu çağırmanız yeterlidir:

```swift
let photo: Photo = ... // API'den alınan bir fotoğraf nesnesi

// Önerilen HTML formatını otomatik olarak oluşturur
let htmlString = photo.getAttributionHtml()

/*
Çıktı:
"This <a href="[photo.url]">Photo</a> was taken by <a href="[photo.photographer_url]">[photo.photographer]</a> on Pexels."
*/

// Bu HTML dizesini bir WebView (WKWebView) veya
// iOS 15+ için AttributedString içinde kullanabilirsiniz.
```

### Hız Sınırı (Rate Limit) Kontrolü

Pexels API, varsayılan olarak saatte 200 istek ve ayda 20.000 istek sınırı uygular. `PexelsClient`, her başarılı yanıttan sonra bu bilgileri dahili olarak saklar. Mevcut durumunuzu `client.getRateLimitStatus()` metodunu çağırarak *eşzamansız* olarak alabilirsiniz.

```swift
func checkStatus() async {
    // Önce en az bir başarılı istek yapılmış olmalı
    _ = try? await client.photos.curated(perPage: 1)
    
    if let status = await client.getRateLimitStatus() {
        print("Aylık Limit: \(status.limit)")
        print("Kalan İstek Hakkı: \(status.remaining)")
        print("Kota Sıfırlanma Tarihi: \(status.resetDate)")
    } else {
        print("Henüz bir API isteği yapılmadı.")
    }
}
```

### Detaylı Hata Yönetimi

İstemci, API hatalarını `PexelsApiError` enum'ı olarak fırlatır. Bu, hataları `switch` veya `catch let` blokları ile detaylı bir şekilde yakalamanızı sağlar:

```swift
func robustRequest() async {
    do {
        _ = try await client.photos.get(id: 999999999) // Var olmayan bir ID
    } catch let error as PexelsApiError {
        switch error {
        case .invalidApiKey:
            print("API Anahtarınız geçersiz veya eksik.")
        case .rateLimitExceeded:
            print("Hız sınırını aştınız. Lütfen bekleyin.")
        case .notFound:
            print("İstenen kaynak bulunamadı (HTTP 404).")
        case .forbidden:
            print("Bu kaynağa erişim yetkiniz yok (HTTP 403).")
        case .decodingError(let underlyingError):
            print("Sunucudan gelen yanıt 'decode' edilemedi: \(underlyingError)")
        case .serverError(let statusCode):
            print("Pexels sunucusunda bir hata oluştu: HTTP \(statusCode)")
        case .unknownError(let statusCode, let data):
            print("Bilinmeyen bir hata oluştu: HTTP \(statusCode)")
        case .invalidRequest:
            print("İstek geçersiz (istemci hatası).")
        }
    } catch {
        // URLSession veya diğer ağ hataları
        print("Genel ağ hatası: \(error.localizedDescription)")
    }
}
```

## Veri Modelleri

Bu paket, API yanıtlarını karşılamak için aşağıdaki ana modelleri sağlar:

  * `Photo`: Ana fotoğraf kaynağı. `id`, `photographer`, `url`, `alt` ve `src` gibi tüm meta verileri içerir.
  * `PhotoSrc`: Bir `Photo` nesnesine bağlıdır ve `original`, `large`, `medium`, `portrait` gibi tüm farklı resim boyutu URL'lerini barındırır.
  * `PaginatedResponse`: `search` ve `curated` uç noktalarından dönen kapsayıcıdır. `photos` dizisini ve `page`, `perPage`, `totalResults`, `nextPage` gibi sayfalandırma bilgilerini içerir.
  * `RateLimitStatus`: `client.getRateLimitStatus()` metodundan dönen kota bilgilerini içerir (`limit`, `remaining`, `resetDate`).

## Uyumluluk ve API Kuralları

Pexels API'sini kullanmak, Pexels Kullanım Koşullarına uymayı gerektirir.

1.  **Zorunlu Atıf:** Bu paketin sağladığı `getAttributionHtml()` yardımcısını veya benzer bir yöntemi kullanarak Pexels'e ve fotoğrafçıya görünür bir bağlantı vermelisiniz.
2.  **Yasaklanmış Kullanım:** Bu istemciyi, Pexels'in temel işlevselliğini kopyalayan veya onunla rekabet eden (örneğin, bir klon site veya Pexels içeriğini birincil odak noktası yapan bir duvar kağıdı uygulaması) uygulamalar oluşturmak için kullanamazsınız.

## Lisans

Bu paket MIT Lisansı altında dağıtılmaktadır. Daha fazla bilgi için `LICENSE` dosyasına bakın.
