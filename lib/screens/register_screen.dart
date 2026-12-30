import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController upiController = TextEditingController();
  final TextEditingController pinController = TextEditingController();

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  void _register() async {
    String phone = phoneController.text.trim();
    String password = passwordController.text.trim();
    String upi = upiController.text.trim();
    String pin = pinController.text.trim();

    if ([phone, password, upi, pin].any((e) => e.isEmpty)) return;

    final docRef = firestore.collection('users').doc(phone);
    final doc = await docRef.get();
    if (doc.exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User already exists')),
      );
      return;
    }

    await docRef.set({
      'password': password,
      'upi': upi,
      'pin': pin,
      'balance': 0.0,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('User created successfully')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
            ),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            TextField(
              controller: upiController,
              decoration: const InputDecoration(labelText: 'Create UPI ID'),
            ),
            TextField(
              controller: pinController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Create UPI PIN'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _register,
              child: const Text('Register'),
            ),
          ],
        ),
      ),
    );
  }
}
