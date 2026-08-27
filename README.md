# smartInterestX

**Smart Loan & Interest Management for Flutter**

A modern, cross-platform Flutter application for managing personal and business loans with intelligent interest calculations, payment tracking, and insightful analytics.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-blue)

---

## ✨ Features

- **Loan Management**
  - Create, edit, and archive loans (personal, business, peer-to-peer)
  - Support for multiple loan types (simple interest, compound interest, reducing balance, flat rate)
  - Flexible tenure and repayment frequency (daily / weekly / monthly / custom)

- **Smart Interest Engine**
  - Accurate interest calculation with day-count conventions
  - Amortization schedule generation
  - Early repayment / prepayment impact analysis
  - Interest rate comparison tools

- **Payment Tracking**
  - Record payments with partial / full settlement
  - Automatic outstanding balance updates
  - Payment history & receipts

- **Reminders & Notifications**
  - Due-date reminders
  - Overdue alerts
  - Custom notification preferences

- **Dashboard & Analytics**
  - Overview of total outstanding, interest paid, and upcoming dues
  - Charts for principal vs interest over time
  - Monthly / yearly reports

- **Multi-currency & Localization**
  - Support for multiple currencies
  - Ready for internationalization (i18n)

- **Security & Privacy**
  - Local data encryption
  - Optional biometric lock
  - Cloud backup (optional – Firebase / custom backend)

- **Offline-first**
  - Works fully offline with local database (Hive / Isar / SQLite)
  - Sync when online

---

## 📱 Screenshots

| Dashboard | Loan Details | Amortization | Add Payment |
|-----------|--------------|--------------|-------------|
| ![Dashboard](screenshots/dashboard.png) | ![Loan Details](screenshots/loan_details.png) | ![Schedule](screenshots/amortization.png) | ![Payment](screenshots/add_payment.png) |

> Replace the placeholder images in the `screenshots/` folder with actual app screenshots.

---

## 🛠️ Tech Stack

| Layer              | Technology                          |
|--------------------|-------------------------------------|
| Framework          | Flutter 3.x                         |
| Language           | Dart 3.x                            |
| State Management   | Riverpod / Bloc / Provider          |
| Local Database     | Hive / Isar / Drift                 |
| Charts             | fl_chart / syncfusion_flutter_charts|
| Notifications      | flutter_local_notifications         |
| Auth (optional)    | Firebase Auth / Local Biometrics    |
| Backend (optional) | Firebase / Supabase / Custom REST   |
| Architecture       | Clean Architecture + Feature-first  |

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (≥ 3.16)
- Dart SDK (≥ 3.2)
- Android Studio / Xcode / VS Code
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/smartInterestX.git
   cd smartInterestX
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code (if using freezed / json_serializable / riverpod_generator)**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Platform-specific setup

- **Android**: Ensure `minSdkVersion` ≥ 21 in `android/app/build.gradle`
- **iOS**: Run `pod install` inside the `ios/` folder
- **Web**: Enable web support if needed (`flutter config --enable-web`)

---

## 📁 Project Structure

```
lib/
├── core/                   # Shared utilities, theme, constants, errors
│   ├── theme/
│   ├── utils/
│   └── widgets/
├── features/
│   ├── auth/
│   ├── loans/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── payments/
│   ├── dashboard/
│   └── settings/
├── services/               # Interest calculator, notification service, etc.
└── main.dart
```

---

## 🧮 Interest Calculation Examples

The app supports multiple interest models:

- **Simple Interest**  
  \( I = P \times R \times T \)

- **Compound Interest**  
  \( A = P (1 + \frac{r}{n})^{nt} \)

- **Reducing Balance (EMI)**  
  Standard amortization formula with monthly reducing principal.

All calculations are unit-tested for accuracy.

---

## 🧪 Testing

```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/
```

---

## 🤝 Contributing

Contributions are welcome!

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

Please follow the existing code style and add tests for new features.

---

## 📄 License

This project is licensed under the **MIT License** – see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgements

- Flutter team
- All open-source package authors
- Community feedback & contributors

---

## 📬 Contact

- **Author**: Your Name
- **Email**: your.email@example.com
- **GitHub**: [@your-username](https://github.com/your-username)

---

**Made with ❤️ using Flutter**
