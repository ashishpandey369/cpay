import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../services/wallet_service.dart';

class MyQRScreen extends StatelessWidget {
  const MyQRScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final svc = Provider.of<WalletService>(context);
    final my = svc.currentUser ?? {};

    if (my.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('My QR / Pay Demo')),
        body: Center(child: Text('No user logged in')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('My QR / Pay Demo')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Your demo QR (shows UPI below)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  children: [
                    // Wrap in SizedBox for size control
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: QrImageView(
                        data: my['upiId'] ?? '', // required positional argument
                        errorStateBuilder: (c, err) => Center(
                          child: Text('Uh oh! Something went wrong'),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'UPI: ${my['upiId'] ?? 'Not set'}',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Simulate scanning someone else — pick a user to pay',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 12),
            ...svc.users.entries
                .where((e) => e.key != svc.currentUserId)
                .map(
                  (e) => ListTile(
                    leading: CircleAvatar(
                      child: Text(e.value['name']?[0] ?? '?'),
                    ),
                    title: Text(e.value['name'] ?? 'Unknown'),
                    subtitle: Text(e.value['upiId'] ?? ''),
                    trailing: ElevatedButton(
                      child: Text('Pay'),
                      onPressed: () async {
                        // Ask for amount
                        final amt = await showDialog<double>(
                          context: context,
                          builder: (c) {
                            final ctrl = TextEditingController();
                            return AlertDialog(
                              title: Text('Enter amount to ${e.value['name']}'),
                              content: TextField(
                                controller: ctrl,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(hintText: 'Amount'),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(c),
                                  child: Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(
                                      c, double.tryParse(ctrl.text)),
                                  child: Text('OK'),
                                ),
                              ],
                            );
                          },
                        );

                        if (amt != null && amt > 0) {
                          final ok = await svc.sendMoney(
                            toUpiId: e.value['upiId'] ?? '',
                            amount: amt,
                            upiPin: '1234', // Replace with actual PIN input
                          );

                          if (ok) {
                            Fluttertoast.showToast(
                              msg:
                                  'Paid ₹${amt.toStringAsFixed(0)} to ${e.value['name']}',
                            );
                          } else {
                            Fluttertoast.showToast(
                              msg: 'Failed — insufficient balance',
                            );
                          }
                        }
                      },
                    ),
                  ),
                )
                .toList(),
          ],
        ),
      ),
    );
  }
}
