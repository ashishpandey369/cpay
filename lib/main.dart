import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/send_money_screen.dart';
import 'screens/scan_screen.dart';
import 'screens/my_qr_screen.dart';
import 'screens/transaction_history_screen.dart';
import 'screens/balance_screen.dart';
import 'screens/lock_screen.dart';
import 'services/wallet_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(GPayDemoApp());
}

class GPayDemoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WalletService(),
      child: MaterialApp(
        title: 'Cpay Demo',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: LockWrapper(), // Start with biometric lock
        routes: {
          '/login': (_) => LoginScreen(),
          '/home': (_) => HomeScreen(),
          '/send': (_) => SendMoneyScreen(),
          '/scan': (_) => ScanScreen(),
          '/myqr': (_) => MyQRScreen(),
          '/history': (_) => TransactionHistoryScreen(),
          '/balance': (_) => BalanceScreen(),
        },
      ),
    );
  }
}

// Wrapper that handles biometric authentication before login
class LockWrapper extends StatefulWidget {
  @override
  State<LockWrapper> createState() => _LockWrapperState();
}

class _LockWrapperState extends State<LockWrapper> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _authenticated = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    try {
      bool canCheck = await auth.canCheckBiometrics;
      bool authenticated = false;
      if (canCheck) {
        authenticated = await auth.authenticate(
          localizedReason: 'Please authenticate to access Cpay',
          options: const AuthenticationOptions(
            biometricOnly: true,
            stickyAuth: true,
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _authenticated = authenticated;
      });
    } catch (e) {
      setState(() {
        _authenticated = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _authenticated ? LoginScreen() : LockScreen();
  }
}
