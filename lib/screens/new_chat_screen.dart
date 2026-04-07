import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/chat_service.dart';
import '../models/chat.dart';
import 'chat_screen.dart';

class NewChatScreen extends StatefulWidget {
  final User user;
  const NewChatScreen({super.key, required this.user});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  final _searchController = TextEditingController();
  final _groupNameController = TextEditingController();
  List<dynamic> _users = [];
  List<dynamic> _selectedUsers = [];
  bool _searching = false;
  bool _groupMode = false;

  Future<void> _search(String q) async {
    if (q.trim().isEmpty) {
      setState(() => _users = []);
      return;
    }
    setState(() => _searching = true);
    final results = await ChatService.searchUsers(q, widget.user.token);
    setState(() {
      _users = results;
      _searching = false;
    });
  }

  Future<void> _openDirectChat(dynamic targetUser) async {
    final chatId =
        await ChatService.createDirectChat(targetUser['id'], widget.user.token);
    if (chatId == null || !mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          user: widget.user,
          chat: Chat(
            id: chatId,
            name: targetUser['display_name'],
            isGroup: false,
            memberIds: [widget.user.id, targetUser['id']],
          ),
        ),
      ),
    );
  }

  Future<void> _createGroup() async {
    if (_groupNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введи название группы')),
      );
      return;
    }
    if (_selectedUsers.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Добавь минимум 2 участников')),
      );
      return;
    }

    final memberIds =
        _selectedUsers.map<int>((u) => u['id'] as int).toList();
    final chatId = await ChatService.createGroupChat(
      _groupNameController.text.trim(),
      memberIds,
      widget.user.token,
    );

    if (chatId == null || !mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          user: widget.user,
          chat: Chat(
            id: chatId,
            name: _groupNameController.text.trim(),
            isGroup: true,
            memberIds: [widget.user.id, ...memberIds],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Новый чат',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() {
              _groupMode = !_groupMode;
              _selectedUsers = [];
            }),
            icon: Icon(_groupMode ? Icons.person : Icons.group,
                color: const Color(0xFF378ADD)),
            label: Text(
              _groupMode ? 'Личный' : 'Группа',
              style: const TextStyle(color: Color(0xFF378ADD)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_groupMode) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: _groupNameController,
                decoration: InputDecoration(
                  labelText: 'Название группы',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: Color(0xFF378ADD), width: 2),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8F8F8),
                ),
              ),
            ),
            if (_selectedUsers.isNotEmpty)
              Container(
                height: 50,
                margin: const EdgeInsets.only(top: 8),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _selectedUsers.length,
                  itemBuilder: (context, index) {
                    final u = _selectedUsers[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Chip(
                        label: Text(u['display_name']),
                        onDeleted: () => setState(
                            () => _selectedUsers.removeAt(index)),
                        backgroundColor: const Color(0xFFE3F2FD),
                        deleteIconColor: const Color(0xFF378ADD),
                      ),
                    );
                  },
                ),
              ),
          ],
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _search,
              decoration: InputDecoration(
                hintText: 'Поиск по логину или имени...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: Color(0xFF378ADD), width: 2),
                ),
                filled: true,
                fillColor: const Color(0xFFF8F8F8),
              ),
            ),
          ),
          if (_searching)
            const CircularProgressIndicator(color: Color(0xFF378ADD)),
          Expanded(
            child: ListView.builder(
              itemCount: _users.length,
              itemBuilder: (context, index) {
                final u = _users[index];
                final isSelected =
                    _selectedUsers.any((s) => s['id'] == u['id']);
                return ListTile(
                  onTap: () {
                    if (_groupMode) {
                      setState(() {
                        if (isSelected) {
                          _selectedUsers
                              .removeWhere((s) => s['id'] == u['id']);
                        } else {
                          _selectedUsers.add(u);
                        }
                      });
                    } else {
                      _openDirectChat(u);
                    }
                  },
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF378ADD),
                    child: Text(
                      u['display_name'][0].toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(u['display_name']),
                  subtitle: Text('@${u['username']}',
                      style: const TextStyle(color: Colors.grey)),
                  trailing: _groupMode
                      ? Icon(
                          isSelected
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: isSelected
                              ? const Color(0xFF378ADD)
                              : Colors.grey,
                        )
                      : null,
                );
              },
            ),
          ),
          if (_groupMode && _selectedUsers.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: _createGroup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF378ADD),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                    'Создать группу (${_selectedUsers.length} участников)'),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _groupNameController.dispose();
    super.dispose();
  }
}