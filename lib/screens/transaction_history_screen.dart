import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/wallet_service.dart';
import 'package:intl/intl.dart';

class TransactionHistoryScreen extends StatelessWidget {
  final df = DateFormat('dd MMM yyyy hh:mm a');

  @override
  Widget build(BuildContext context) {
    final svc = Provider.of<WalletService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: Text('Transactions')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: svc.myTransactions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final txs = snapshot.data ?? [];

          if (txs.isEmpty) {
            return Center(child: Text('No transactions yet.'));
          }

          return ListView.builder(
            itemCount: txs.length,
            itemBuilder: (context, index) {
              final t = txs[index];
              final isReceived = t['to'] == svc.currentUserId;
              final otherUserId = isReceived ? t['from'] : t['to'];
              final otherUser = svc.users[otherUserId] ?? {'name': 'Unknown'};

              return ListTile(
                leading: CircleAvatar(
                  child: Text(otherUser['name']![0]),
                ),
                title: Text(
                  isReceived
                      ? 'Received from ${otherUser['name']}'
                      : 'Paid to ${otherUser['name']}',
                ),
                subtitle: Text(
                  df.format((t['timestamp'] as DateTime)),
                ),
                trailing: Text(
                  (isReceived ? '+' : '-') + '₹${(t['amount'] ?? 0.0).toStringAsFixed(0)}',
                  style: TextStyle(
                    color: isReceived ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
