import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/db_helper.dart';
import '../providers/auth_provider.dart';

class ChangeNamePage extends ConsumerStatefulWidget {
  const ChangeNamePage({super.key});

  @override
  ConsumerState<ChangeNamePage> createState() => _ChangeNamePageState();
}

class _ChangeNamePageState extends ConsumerState<ChangeNamePage> {
  final _nameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _saving = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final newName = _nameCtrl.text.trim();
    final password = _passwordCtrl.text.trim();

    if (newName.isEmpty || password.isEmpty) {
      setState(() => _error = 'All fields are required');
      return;
    }
    if (newName == user.name) {
      setState(() => _error = 'This is already your current name');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final result = await DbHelper.instance.changeName(
      userId: user.id!,
      newName: newName,
      password: password,
    );

    if (!mounted) return;

    switch (result) {
      case ChangeNameResult.wrongPassword:
        setState(() {
          _saving = false;
          _error = 'Wrong password';
        });
      case ChangeNameResult.nameTaken:
        setState(() {
          _saving = false;
          _error = 'Name is already used by another account';
        });
      case ChangeNameResult.success:
        ref.read(currentUserProvider.notifier).updateName(newName);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Name updated')));
        Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change name')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16, child: Text('New Name')),
              const SizedBox(height: 5),
              SizedBox(width: 32),
              TextField(
                controller: _nameCtrl,
                keyboardType: TextInputType.text,
                decoration: InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              const SizedBox(height: 16, child: Text('Your Password')),
              const SizedBox(height: 5),
              SizedBox(width: 32),
              TextField(
                controller: _passwordCtrl,
                obscureText: _hide,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(_hide ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
