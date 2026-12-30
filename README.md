# Cpay (UPI / Wallet Demo App)

A Flutter demo wallet / UPI-style payment app built with **Firebase Firestore**, **Provider**, **QR code scanning/generation**, and **biometric authentication**.

## Features

- **Biometric App Lock** (`local_auth`) — requires biometric authentication on startup before accessing the app (`LockWrapper` / `LockScreen`).
- **Phone & Password Auth** — register and log in with a phone number, password, UPI ID, and UPI PIN (stored as SHA-256 hashes in Firestore; new accounts start with a demo balance of ₹1,000.00).
- **Home Dashboard** — shows available balance in INR (`₹`), UPI ID, quick actions (Send, Scan, My QR), and a list of other registered users to pay.
- **Send Money** — transfer funds to another user by UPI ID with UPI PIN verification using an atomic Firestore batch write.
- **QR Scan & My QR** — generate a personal QR code (`qr_flutter`) and scan QR codes to pay (`mobile_scanner`).
- **Transaction History & Balance** — real-time stream combining sent and received transactions sorted by timestamp.

## Project Structure

```text
lib/
├── main.dart                          # Entry point, routes, biometric LockWrapper
├── firebase_options.dart              # FlutterFire configuration
├── services/
│   └── wallet_service.dart            # ChangeNotifier + Firestore auth, transfers, tx streams
└── screens/
    ├── lock_screen.dart               # Biometric lock fallback screen
    ├── login_screen.dart              # Login with phone & password
    ├── register_screen.dart           # Register with phone, password, UPI ID & PIN
    ├── home_screen.dart               # Balance card, quick actions, user directory
    ├── balance_screen.dart            # Balance view
    ├── send_money_screen.dart         # Transfer money by UPI ID + PIN
    ├── scan_screen.dart               # Scan QR code to pay
    ├── my_qr_screen.dart              # Display user's payment QR code
    └── transaction_history_screen.dart # Sent & received transactions
```

## Tech Stack

- **Flutter** (Dart SDK `>=3.2.0 <4.0.0`)
- **Firebase**: `firebase_core`, `firebase_auth`, `cloud_firestore`
- **State Management**: `provider`
- **Biometrics**: `local_auth`
- **QR & Media**: `qr_flutter`, `mobile_scanner`, `image`
- **Utilities**: `fluttertoast`, `intl`

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/ashishpandey369/cpay.git
   cd cpay
   ```
2. **Restore Firebase configuration files** *(stored in the private `env-handler` repo)*
   Copy these two files from `env-handler/cpay/` into this project (or run `flutterfire configure` with your own Firebase project):
   - `android/app/google-services.json`
   - `lib/firebase_options.dart`
3. **Install dependencies**
   ```bash
   flutter pub get
   ```
4. **Run the app**
   ```bash
   flutter run
   ```

## Known Issues to Fix Before Building

- `pubspec.yaml` line 18 has a typo: `qr_flutter: ^4.0.0ower` (should be `qr_flutter: ^4.0.0`).
- `lib/services/wallet_service.dart` imports `package:crypto/crypto.dart` and `package:async/async.dart`, which should be added to `dependencies` in `pubspec.yaml` if not resolved transitively.
- This is a **demo** app: client-side SHA-256 hashing and direct Firestore `users` queries are for prototyping only. For production, use Firebase Auth + Cloud Functions and lock down Firestore Security Rules.
