import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/user.dart';
import '../../../providers/admin_providers.dart';

class UserFormScreen extends ConsumerStatefulWidget {
  final User? user;
  final String? defaultRole;

  const UserFormScreen({super.key, this.user, this.defaultRole});

  @override
  ConsumerState<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends ConsumerState<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _email;
  String? _phone;
  String? _password;
  late String _role;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _name = widget.user?.name ?? '';
    _email = widget.user?.email ?? '';
    _phone = widget.user?.phone;
    _role = widget.user?.role ?? widget.defaultRole ?? 'User';
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    try {
      final Map<String, dynamic> data = {
        'name': _name,
        'email': _email,
        'phone': _phone,
        'role': _role,
      };

      if (_password != null && _password!.isNotEmpty) {
        data['password'] = _password;
      }

      if (widget.user == null) {
        if (_password == null || _password!.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password is required for new users')));
          setState(() => _isLoading = false);
          return;
        }
        await ref.read(adminUserRepositoryProvider).createUser(data);
      } else {
        await ref.read(adminUserRepositoryProvider).updateUser(widget.user!.id, data);
      }

      ref.invalidate(usersProvider(_role));
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved successfully!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user == null ? 'Add $_role' : 'Edit $_role'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      initialValue: _name,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (value) => value!.isEmpty ? 'Please enter name' : null,
                      onSaved: (value) => _name = value!,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: _email,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (value) => value!.isEmpty || !value.contains('@') ? 'Please enter a valid email' : null,
                      onSaved: (value) => _email = value!,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: _phone,
                      decoration: const InputDecoration(labelText: 'Phone'),
                      onSaved: (value) => _phone = value,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: widget.user == null ? 'Password *' : 'Password (leave blank to keep current)',
                      ),
                      obscureText: true,
                      validator: (value) {
                        if (widget.user == null && (value == null || value.isEmpty)) {
                          return 'Password is required';
                        }
                        if (value != null && value.isNotEmpty && value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                      onSaved: (value) => _password = value,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _role,
                      decoration: const InputDecoration(labelText: 'Role'),
                      items: ['Admin', 'User', 'Staff'].map((s) {
                        return DropdownMenuItem(value: s, child: Text(s));
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _role = val!;
                        });
                      },
                      onSaved: (value) => _role = value!,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
