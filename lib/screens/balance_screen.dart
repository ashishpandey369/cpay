import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/wallet_service.dart';


class BalanceScreen extends StatefulWidget {
@override
_BalanceScreenState createState() => _BalanceScreenState();
}


class _BalanceScreenState extends State<BalanceScreen> {
final _pinCtrl = TextEditingController();
bool unlocked = false;
final demoPin = '1234'; // fake UPI pin for demo


@override
Widget build(BuildContext context) {
final svc = Provider.of<WalletService>(context);
return Scaffold(
appBar: AppBar(title: Text('Account')),
body: Padding(
padding: EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('Bank', style: TextStyle(color: Colors.grey[600])),
SizedBox(height: 8),
Card(
child: ListTile(
title: Text('Indian Child Bank'),
subtitle: Text('Savings • 0123456789'),
),
),
SizedBox(height: 16),
if(!unlocked) ...[
Text('Enter UPI PIN to view balance', style: TextStyle(fontSize: 16)),
SizedBox(height: 8),
TextField(controller: _pinCtrl, obscureText: true, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'UPI PIN')),
SizedBox(height: 12),
ElevatedButton(onPressed: (){
if(_pinCtrl.text.trim() == demoPin){
setState(()=> unlocked = true);
} else {
ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Wrong PIN (demo pin is 1234)')));
}
}, child: Text('Unlock'))
] else ...[
Text('Available balance', style: TextStyle(color: Colors.grey[700])),
SizedBox(height: 8),
Text('₹${svc.myBalance().toStringAsFixed(0)}', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
SizedBox(height: 12),
ElevatedButton(onPressed: (){ Navigator.pop(context); }, child: Text('Done'))
]
],
),
),
);
}
}