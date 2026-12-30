import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/wallet_service.dart';

class HomeScreen extends StatelessWidget {
  final cur = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

  @override
  Widget build(BuildContext context) {
    final svc = Provider.of<WalletService>(context);
    final user = svc.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text('Cpay Demo'),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/history'),
            icon: Icon(Icons.receipt_long),
          ),
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/balance'),
            icon: Icon(Icons.account_balance_wallet),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance card
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/balance'),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Available balance',
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                          SizedBox(height: 8),
                          Text(
                            cur.format(svc.myBalance()),
                            style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 4),
                          Text(
                            user?['upiId'] ?? '',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      Icon(Icons.account_balance_wallet, size: 40),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 12),
            // Quick actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pushNamed(context, '/send'),
                      icon: Icon(Icons.send),
                    ),
                    Text('Send'),
                  ],
                ),
                Column(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pushNamed(context, '/scan'),
                      icon: Icon(Icons.qr_code_scanner),
                    ),
                    Text('Scan'),
                  ],
                ),
                Column(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pushNamed(context, '/myqr'),
                      icon: Icon(Icons.qr_code),
                    ),
                    Text('My QR'),
                  ],
                ),
              ],
            ),
            SizedBox(height: 12),
            Text(
              'Other users',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            // List other users
            Expanded(
              child: ListView(
                children: svc.otherUsers().map(
                  (u) {
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(u['name']![0]),
                      ),
                      title: Text(u['name'] ?? ''),
                      subtitle: Text(u['upiId'] ?? ''),
                      trailing: ElevatedButton(
                        child: Text('Pay'),
                        onPressed: () {
                          Navigator.pushNamed(context, '/send',
                              arguments: {'toId': u['upiId']});
                        },
                      ),
                    );
                  },
                ).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
