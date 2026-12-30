import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../services/wallet_service.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ScanScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final svc = Provider.of<WalletService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: Text("Scan QR")),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              for (final barcode in capture.barcodes) {
                final code = barcode.rawValue ?? "";
                print("Scanned QR: $code");

                final toId = svc.findUserByUpiOrPhone(code);
                if (toId == null) {
                  Fluttertoast.showToast(msg: "User not found for UPI: $code");
                  return;
                }

                showDialog<double>(
                  context: context,
                  builder: (c) {
                    final ctrl = TextEditingController();
                    return AlertDialog(
                      title: Text("Enter amount to pay"),
                      content: TextField(
                        controller: ctrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(hintText: "Amount"),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c),
                          child: Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(c, double.tryParse(ctrl.text)),
                          child: Text("OK"),
                        ),
                      ],
                    );
                  },
                ).then((amt) async {
                  if (amt != null && amt > 0) {
                    final user = svc.users[toId];
                    final success = await svc.sendMoney(
                        toUpiId: user!['upiId'],
                        amount: amt,
                        upiPin: '1234'); // demo pin
                    Fluttertoast.showToast(
                        msg: success
                            ? "Paid ₹${amt.toStringAsFixed(0)} to ${user['name']}"
                            : "Failed — insufficient balance or wrong PIN");
                  }
                });

                break; // handle only first scan
              }
            },
          ),
          // scanning box overlay
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
