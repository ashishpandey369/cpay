import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/wallet_service.dart';
import 'package:fluttertoast/fluttertoast.dart';

class SendMoneyScreen extends StatefulWidget {
  const SendMoneyScreen({Key? key}) : super(key: key);

  @override
  _SendMoneyScreenState createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final _amtCtrl = TextEditingController();
  final _toCtrl = TextEditingController();
  final _upiPinCtrl = TextEditingController();

  @override
  void dispose() {
    _amtCtrl.dispose();
    _toCtrl.dispose();
    _upiPinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final svc = Provider.of<WalletService>(context, listen: false);

    // Prefill if arguments exist (from HomeScreen quick pay)
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final prefillId = args != null ? args['toId'] as String? : null;
    if (prefillId != null) {
      final user = svc.users[prefillId];
      if (user != null) _toCtrl.text = user['upi'] ?? '';
    }

    return Scaffold(
      appBar: AppBar(title: Text('Send Money')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _toCtrl,
              decoration: InputDecoration(labelText: 'Recipient UPI ID'),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _amtCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Amount (₹)'),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _upiPinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Your UPI PIN'),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              child: Text('Pay'),
              onPressed: () async {
                final upiId = _toCtrl.text.trim();
                final amt = double.tryParse(_amtCtrl.text.trim()) ?? 0.0;
                final pin = _upiPinCtrl.text.trim();

                if (upiId.isEmpty || amt <= 0 || pin.isEmpty) {
                  Fluttertoast.showToast(msg: 'Enter valid UPI, amount, and PIN');
                  return;
                }

                final success = await svc.sendMoney(
                  toUpiId: upiId,
                  amount: amt,
                  upiPin: pin,
                );

                if (success) {
                  Fluttertoast.showToast(msg: '₹${amt.toStringAsFixed(2)} sent to $upiId');
                  Navigator.pop(context); // go back to home
                } else {
                  Fluttertoast.showToast(msg: 'Failed: check balance or PIN');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
