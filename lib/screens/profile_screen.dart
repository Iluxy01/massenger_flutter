import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  final User user;
  final VoidCallback onLogout;
  const ProfileScreen({super.key, required this.user, required this.onLogout});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  bool _loading = false;
  bool _editingName = false;
  bool _editingPassword = false;
  String? _error;
  String? _success;
  late String _displayName;

  @override
  void initState() {
    super.initState();
    _displayName = widget.user.displayName;
    _nameController.text = widget.user.displayName;
  }

  Future<void> _updateName() async {
    if (_nameController.text.trim().isEmpty) return;
    setState(() { _loading = true; _error = null; _success = null; });

    try {
      final response = await http.put(
        Uri.parse('${AppConstants.serverUrl}/api/users/me'),
        headers: {
          'Authorization': 'Bearer ${widget.user.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'display_name': _nameController.text.trim()}),
      );

      if (response.statusCode == 200) {
        setState(() {
          _displayName = _nameController.text.trim();
          _editingName = false;
          _success = 'Имя обновлено!';
        });
      } else {
        setState(() => _error = 'Ошибка обновления');
      }
    } catch (e) {
      setState(() => _error = 'Нет соединения');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _updatePassword() async {
    if (_newPasswordController.text.length < 6) {
      setState(() => _error = 'Пароль минимум 6 символов');
      return;
    }
    setState(() { _loading = true; _error = null; _success = null; });

    try {
      final response = await http.put(
        Uri.parse('${AppConstants.serverUrl}/api/users/me'),
        headers: {
          'Authorization': 'Bearer ${widget.user.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'password': _newPasswordController.text}),
      );

      if (response.statusCode == 200) {
        setState(() {
          _editingPassword = false;
          _newPasswordController.clear();
          _passwordController.clear();
          _success = 'Пароль обновлён!';
        });
      } else {
        setState(() => _error = 'Ошибка обновления');
      }
    } catch (e) {
      setState(() => _error = 'Нет соединения');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Выход'),
        content: const Text('Ты точно хочешь выйти?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Выйти',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await AuthService.logout();
      widget.onLogout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Профиль',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),

            // Аватар
            CircleAvatar(
              radius: 48,
              backgroundColor: const Color(0xFF378ADD),
              child: Text(
                _displayName.isNotEmpty
                    ? _displayName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                    fontSize: 40,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _displayName,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              '@${widget.user.username}',
              style: const TextStyle(fontSize: 15, color: Colors.grey),
            ),

            const SizedBox(height: 32),

            // Уведомления
            if (_error != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_error!,
                    style: const TextStyle(color: Color(0xFFCC0000))),
              ),
            if (_success != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_success!,
                    style: const TextStyle(color: Color(0xFF2E7D32))),
              ),

            // Секция — имя
            _SectionCard(
              title: 'Отображаемое имя',
              child: _editingName
                  ? Column(
                      children: [
                        TextField(
                          controller: _nameController,
                          decoration: _inputDecoration('Новое имя'),
                          autofocus: true,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => setState(
                                    () => _editingName = false),
                                child: const Text('Отмена'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _loading ? null : _updateName,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFF378ADD),
                                  foregroundColor: Colors.white,
                                ),
                                child: _loading
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white))
                                    : const Text('Сохранить'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Text(_displayName,
                              style: const TextStyle(fontSize: 16)),
                        ),
                        TextButton(
                          onPressed: () =>
                              setState(() => _editingName = true),
                          child: const Text('Изменить',
                              style:
                                  TextStyle(color: Color(0xFF378ADD))),
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 12),

            // Секция — пароль
            _SectionCard(
              title: 'Пароль',
              child: _editingPassword
                  ? Column(
                      children: [
                        TextField(
                          controller: _newPasswordController,
                          decoration:
                              _inputDecoration('Новый пароль'),
                          obscureText: true,
                          autofocus: true,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => setState(
                                    () => _editingPassword = false),
                                child: const Text('Отмена'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed:
                                    _loading ? null : _updatePassword,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFF378ADD),
                                  foregroundColor: Colors.white,
                                ),
                                child: _loading
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white))
                                    : const Text('Сохранить'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        const Expanded(
                          child: Text('••••••••',
                              style: TextStyle(fontSize: 16)),
                        ),
                        TextButton(
                          onPressed: () =>
                              setState(() => _editingPassword = true),
                          child: const Text('Изменить',
                              style:
                                  TextStyle(color: Color(0xFF378ADD))),
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 12),

            // Секция — инфо
            _SectionCard(
              title: 'Аккаунт',
              child: Column(
                children: [
                  _InfoRow(label: 'Логин', value: '@${widget.user.username}'),
                  const Divider(height: 24),
                  _InfoRow(label: 'ID', value: '${widget.user.id}'),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Кнопка выхода
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Выйти из аккаунта',
                    style: TextStyle(color: Colors.red, fontSize: 16)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: Color(0xFF378ADD), width: 2),
      ),
      filled: true,
      fillColor: const Color(0xFFF8F8F8),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(value,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }
}