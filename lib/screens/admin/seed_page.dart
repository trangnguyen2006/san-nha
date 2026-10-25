import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../services/seed_data.dart';

/// Màn TẠM THỜI để nạp dữ liệu mẫu. Nạp xong thì gỡ khỏi main.dart.
class SeedPage extends StatefulWidget {
  const SeedPage({super.key});

  @override
  State<SeedPage> createState() => _SeedPageState();
}

class _SeedPageState extends State<SeedPage> {
  final _email = TextEditingController(text: 'sannha102026@gmail.com');
  final _pass = TextEditingController();
  String _status = '';
  bool _busy = false;

  Future<void> _run() async {
    setState(() {
      _busy = true;
      _status = 'Đang đăng nhập...';
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _pass.text,
      );
      setState(() => _status = 'Đang nạp dữ liệu...');
      await seedDemoData();
      setState(() => _status = 'Xong: đã nạp 12 sân và 3 giải đấu.');
    } on FirebaseException catch (e) {
      setState(() => _status = 'Lỗi: ${e.code}\n${e.message ?? ''}');
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nạp dữ liệu mẫu')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'Email admin'),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pass,
            decoration: const InputDecoration(labelText: 'Mật khẩu admin'),
            obscureText: true,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _run,
            child: const Text('Đăng nhập admin và nạp dữ liệu'),
          ),
          const SizedBox(height: 20),
          Text(_status),
        ],
      ),
    );
  }
}
