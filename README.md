# 🎮 Word Crush — Kelime Bulmaca Oyunu

<p align="center">
  <img src="assets/logo.png" alt="Word Crush Logo" width="200"/>
</p>

<p align="center">
  <strong>Türkçe kelime bulmaca oyunu</strong><br>
  Flutter ile geliştirilmiş, pastel temalı, eğlenceli bir mobil oyun.
</p>

---

## 📖 Hakkında

**Word Crush**, Flutter ile geliştirilmiş Türkçe bir kelime bulmaca oyunudur. Oyuncular harf gridinde komşu harfleri sürükleyerek anlamlı Türkçe kelimeler oluşturur. Doğru kelimeler puan kazandırır, uzun kelimeler özel güçler açar ve stratejik jokerler oyunu daha heyecanlı hale getirir. Sınırlı hamle hakkınızı akıllıca kullanarak en yüksek skoru yapmaya çalışın!

## ✨ Özellikler

- **Türkçe Sözlük** — 60.000+ kelimelik SQLite veritabanı, Trie ile hızlı doğrulama
- **Sürükle & Bırak** — Komşu harfleri sürükleyerek kelime oluşturma, geri alma desteği
- **Özel Güçler** — Uzun kelimeler bulduğunuzda hücreye özel güç yerleşir. Sonraki kelimede o hücreyi kullanarak güç tetiklenir:
  - ⚡ **Satır Temizleme** (4 harf) — Hücrenin bulunduğu satırdaki tüm harfleri patlatır
  - 💣 **Alan Patlatma** (5 harf) — Hücrenin etrafındaki 3×3 alandaki tüm harfleri patlatır
  - 🌊 **Sütun Temizleme** (6 harf) — Hücrenin bulunduğu sütundaki tüm harfleri patlatır
  - ☄️ **Mega Patlatma** (7+ harf) — Hem satır hem sütundaki tüm harfleri patlatır
- **6 Farklı Joker** — Marketten altınla satın alınır, oyun sırasında stratejik olarak kullanılır:
  - 🐟 **Balık** (100 💰) — Rastgele harfleri yok eder
  - 🎯 **Tekerlek** (200 💰) — Seçilen harfin satır ve sütunundaki tüm harfleri yok eder
  - 🍭 **Lolipop** (75 💰) — Seçilen tek bir harfi yok eder
  - ✋ **Serbest Değiştirme** (125 💰) — Komşu iki harfin yerini değiştirir
  - 🔀 **Karıştırma** (300 💰) — Griddeki tüm harfleri rastgele karıştırır
  - 🎉 **Parti Güçlendiricisi** (400 💰) — Tüm harfleri yok edip gridi sıfırdan oluşturur
- **Market Sistemi** — Altınla joker satın alma, her joker için animasyonlu tanıtım
- **Combo Sistemi** — Alt kelimeler bulunduğunda ekstra puan bonusu
- **İstatistikler** — Oyun geçmişi, en uzun kelime, toplam puan takibi
- **Pastel Tema** — Yumuşak renkler, modern ve eğlenceli arayüz
- **3 Grid Boyutu** — 6×6 (Zor), 8×8 (Orta), 10×10 (Kolay)
- **3 Hamle Seviyesi** — 15, 20, 25 hamle seçenekleri

## 📱 Ekran Görüntüleri

| Giriş Ekranı | Ana Ekran | Yeni Oyun |
|:------------:|:---------:|:---------:|
| <img src="screenshots/login_screen.png" width="200"/> | <img src="screenshots/home_screen.png" width="200"/> | <img src="screenshots/new_game_screen_1.png" width="200"/> |

| Oyun Ayarları | Oyun Ekranı | Özel Güçler  |
|:------------:|:-----------:|:-----------:|
| <img src="screenshots/new_game_screen_2.png" width="200"/> | <img src="screenshots/game_screen.png" width="200"/> | <img src="screenshots/special_power.png" width="200"/> |

| Skor Ekranı | Market | Joker Tanıtım |
|:------:|:-------------:|:-----------:|
|<img src="screenshots/score_screen.png" width="200"/> | <img src="screenshots/market_screen.png" width="200"/> | <img src="screenshots/market_animation.png" width="200"/> | 

## 🧠 Harf Üretim Algoritması

Grid üzerindeki harfler tamamen rastgele değil, **Türkçe dil frekanslarına göre ağırlıklı** olarak üretilir. Bu sayede anlamlı kelime oluşturma olasılığı artırılır.

| Kategori | Harfler | Frekans |
|----------|---------|---------|
| **Yüksek** | A, E, İ, L, R, N | 8–12 |
| **Orta** | K, M, T, S, Y, D, I, U, O, B | 4–7 |
| **Düşük** | Ş, Ç, H, Ü, P, G, Z, C, Ö, F, V, J, Ğ | 1–3 |

Her harf frekansına göre ağırlıklı havuza eklenir ve `Random` ile seçilir. Grid oluşturulduktan sonra **Trie tabanlı DFS** ile en az bir geçerli kelime olduğu doğrulanır; yoksa grid yeniden üretilir.

Her harfin puan değeri farklıdır (nadir harfler daha değerli):
- **1 puan**: A, E, İ, K, L, N, R, T
- **2–3 puan**: I, M, O, S, U, Ü, Y, B, D
- **4–5 puan**: C, Ç, Ş, Z, G, H, P
- **7–10 puan**: F, Ö, V, Ğ, J

Kelime puanı = harflerin puanlarının toplamı. Uzun ve nadir harfli kelimeler daha yüksek puan kazandırır.

## 🏗️ Proje Yapısı

```
lib/
├── main.dart                    # Uygulama giriş noktası
├── constants/
│   └── game_constants.dart      # Harf puanları, frekanslar, grid/hamle/joker tanımları
├── models/
│   └── game_models.dart         # LetterCell, GameState, GameHistory, PlayerStats
├── services/
│   ├── dictionary_service.dart  # SQLite sözlük veritabanı, Trie ile kelime doğrulama
│   ├── grid_engine.dart         # Grid oluşturma, yerçekimi, patlama, joker işlemleri
│   └── storage_service.dart     # SQLite + SharedPreferences (kullanıcı, altın, jokerler)
├── screens/
│   ├── welcome_screen.dart      # İlk açılış — kullanıcı adı girişi
│   ├── home_screen.dart         # Ana menü
│   ├── new_game_screen.dart     # Grid boyutu & hamle sayısı seçimi
│   ├── game_screen.dart         # Oyun ekranı (sürükleme, animasyonlar, jokerler)
│   ├── score_screen.dart        # İstatistikler & oyun geçmişi
│   └── market_screen.dart       # Joker mağazası & animasyonlu eğitimler
└── theme/
    └── app_theme.dart           # Pastel tema tanımları, renkler, gradientler
```

## 🛠️ Teknolojiler

| Teknoloji | Kullanım |
|-----------|----------|
| **Flutter** | Cross-platform UI framework |
| **Dart** | Programlama dili |
| **SQLite** (sqflite) | Sözlük veritabanı & oyun geçmişi |
| **SharedPreferences** | Kullanıcı ayarları, altın, joker envanteri |
| **Google Fonts** | Quicksand font ailesi |
| **Flutter Animate** | UI animasyonları |
| **StatefulWidget + setState** | State management |
| **UUID** | Benzersiz oyun ID'leri |

## 🚀 Kurulum

### Gereksinimler

- Flutter SDK >= 3.3.0
- Dart SDK >= 3.3.0
- Android SDK (Android için)
- Xcode (iOS için)

### Adımlar

```bash
# 1. Repo'yu klonlayın
git clone https://github.com/rabiabasak/wordcrush.git
cd wordcrush

# 2. Bağımlılıkları yükleyin
flutter pub get

# 3. Uygulama ikonunu oluşturun
dart run flutter_launcher_icons

# 4. Splash ekranını oluşturun
dart run flutter_native_splash:create

# 5. Uygulamayı çalıştırın
flutter run
```

## 🎯 Nasıl Oynanır

1. **Grid ve hamle sayısı seçin** — Küçük grid daha zor, büyük grid daha kolay
2. **Komşu harfleri sürükleyin** — En az 3 harfli Türkçe kelimeler oluşturun
3. **Kelimeler patlasın** — Doğru kelime bulduğunuzda harfler patlar ve puan kazanırsınız
4. **Özel güçler kazanın** — 4+ harfli kelimelerden güçlü özel güçler elde edin
5. **Jokerlerinizi kullanın** — Stratejik anlarda jokerler ile avantaj sağlayın
6. **Skoru maksimize edin** — Hamle haklarınız bitmeden en yüksek skoru yapmaya çalışın

## 👩‍💻 Geliştiriciler

| | İsim | GitHub |
|:-:|---|---|
| 👩‍💻 | **Rabia Başak** | [@rabiabasak](https://github.com/rabiabasak) |
| 👩‍💻 | **Zeynep İrem Onur** | [@zeyneponur](https://github.com/zeyneponur) |

