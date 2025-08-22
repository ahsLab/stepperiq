# StepperIQ - IQ Geliştirme Oyunu

StepperIQ, Candy Crush Saga tarzı ilerlemeli sudoku + IQ mini oyun uygulamasıdır. MVVM mimarisi, SOLID prensipleri, Firebase entegrasyonu ve çok dillilik desteği ile geliştirilmiştir.

## 🎯 Özellikler

- **MVVM Mimarisi**: Model-View-ViewModel pattern ile temiz kod yapısı
- **SOLID Prensipleri**: Dependency Injection ve Interface segregation
- **Firebase Entegrasyonu**: Authentication, Firestore, Storage
- **Çok Dillilik**: Türkçe ve İngilizce dil desteği
- **Google & Apple Sign-In**: Sosyal medya ile giriş
- **AI Destekli Analiz**: Oyun performans analizi
- **Challenge Sistemi**: Arkadaşlarla mücadele
- **Material 3 Tasarım**: Modern ve güzel UI

## 🏗️ Proje Yapısı

```
lib/
├── models/           # Veri sınıfları
├── viewmodels/       # İş mantığı ve state yönetimi
├── views/           # UI widget'ları
├── services/        # Dış servisler (Firebase, AI)
├── utils/           # Yardımcı fonksiyonlar
└── localization/    # Çok dillilik dosyaları

assets/
├── translations/    # Dil dosyaları
├── images/         # Görseller
└── animations/     # Animasyonlar
```

## 🚀 Kurulum

### Gereksinimler

- Flutter SDK (3.8.1+)
- Dart SDK
- Firebase hesabı
- Android Studio / VS Code

### Adımlar

1. **Projeyi klonlayın**
   ```bash
   git clone <repository-url>
   cd stepperiq
   ```

2. **Bağımlılıkları yükleyin**
   ```bash
   flutter pub get
   ```

3. **Firebase'i yapılandırın**
   ```bash
   flutterfire configure
   ```

4. **Firebase Console'da Authentication'ı etkinleştirin**
   - Google Sign-In
   - Apple Sign-In
   - Email/Password

5. **Firestore kurallarını ayarlayın**
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
       match /levels/{levelId} {
         allow read: if request.auth != null;
         allow write: if request.auth != null && request.auth.token.admin == true;
       }
       match /puzzles/{puzzleId} {
         allow read: if request.auth != null;
         allow write: if request.auth != null && request.auth.token.admin == true;
       }
     }
   }
   ```

6. **Uygulamayı çalıştırın**
   ```bash
   flutter run
   ```

## 📱 Kullanım

### Giriş Yapma
- Email/şifre ile kayıt olun
- Google veya Apple hesabınızla giriş yapın

### Oyun Oynama
1. Ana ekranda seviye haritasını görün
2. Kilitli olmayan seviyeleri seçin
3. Sudoku veya IQ mücadelesi oynayın
4. Yıldız kazanın ve sonraki seviyeyi açın

### Challenge Sistemi
- Arkadaşlarınızı bulun
- Mücadele gönderin
- Skorlarınızı karşılaştırın

### Analiz
- Oyun sonu performansınızı görün
- AI destekli öneriler alın
- Gelişim alanlarınızı keşfedin

## 🛠️ Teknik Detaylar

### Mimari
- **MVVM**: Model-View-ViewModel pattern
- **Provider**: State management
- **GetIt**: Dependency injection
- **SOLID**: Clean architecture principles

### Firebase Servisleri
- **Authentication**: Kullanıcı girişi
- **Firestore**: Veri saklama
- **Storage**: Dosya yükleme
- **Analytics**: Kullanım analizi

### Çok Dillilik
- **easy_localization**: Dil desteği
- **JSON dosyaları**: Çeviri metinleri
- **Dinamik dil değiştirme**: Runtime dil değişimi

## 🧪 Test

```bash
# Unit testler
flutter test

# Integration testler
flutter test integration_test/
```

## 📦 Build

```bash
# Android APK
flutter build apk

# iOS IPA
flutter build ios

# Web
flutter build web
```

## 🤝 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit yapın (`git commit -m 'Add amazing feature'`)
4. Push yapın (`git push origin feature/amazing-feature`)
5. Pull Request açın

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır.

## 📞 İletişim

- **Geliştirici**: [Adınız]
- **Email**: [email@example.com]
- **GitHub**: [github.com/username]

## 🙏 Teşekkürler

- Flutter ekibi
- Firebase ekibi
- Açık kaynak topluluğu
