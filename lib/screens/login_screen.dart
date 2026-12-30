import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/wallet_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool showRegister = false;
  final _formKey = GlobalKey<FormState>();
  String phone = '';
  String password = '';
  String upi = '';
  String pin = '';

  @override
  Widget build(BuildContext context) {
    final wallet = Provider.of<WalletService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: Text(showRegister ? 'Register' : 'Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Phone Number'),
                keyboardType: TextInputType.phone,
                onChanged: (v) => phone = v,
                validator: (v) => v!.isEmpty ? 'Enter phone number' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                onChanged: (v) => password = v,
                validator: (v) => v!.isEmpty ? 'Enter password' : null,
              ),
              if (showRegister) ...[
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'UPI ID'),
                  onChanged: (v) => upi = v,
                  validator: (v) => v!.isEmpty ? 'Enter UPI ID' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'UPI PIN'),
                  obscureText: true,
                  onChanged: (v) => pin = v,
                  validator: (v) => v!.isEmpty ? 'Enter UPI PIN' : null,
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                child: Text(showRegister ? 'Register' : 'Login'),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    if (showRegister) {
                      // Register user
                      wallet.registerUser(phone, password, upi, pin);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('User registered successfully!')),
                      );
                      setState(() => showRegister = false);
                    } else {
                      // Login user
                      bool ok = await wallet.loginUser(phone, password);
                      if (ok) {
                        Navigator.pushReplacementNamed(context, '/home');
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Invalid credentials')),
                        );
                      }
                    }
                  }
                },
              ),
              TextButton(
                child: Text(showRegister ? 'Already have account? Login' : 'Create an account'),
                onPressed: () async{
                  setState(() {
                    showRegister = !showRegister;
                  });
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
