import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/chat.dart';
import '../services/chat_service.dart';
import '../services/socket_service.dart';
import '../models/message.dart';
import 'chat_screen.dart';
import 'new_chat_screen.dart';
import 'profile_screen.dart';
import 'package:intl/intl.dart';

class ChatsScreen extends StatefulWidget {
  final User user;
  final VoidCallback onLogout;
  const ChatsScreen({super.key, required this.user, required this.onLogout});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  List<Chat> _chats = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadChats();
    SocketService.connect(widget.user.token);
    SocketService.onNewMessage = _onNewMessage;
    SocketService.onChatsUpdated = _loadChats;
  }

  void _onNewMessage(Message msg) {
    _loadChats();
  }

  Future<void> _loadChats() async {
    final chats = await ChatService.getChats(widget.user.token);
    if (mounted) {
      setState(() {
        _chats = chats;
        _loading = false;
      });
    }
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final now = DateTime.now();
    if (now.difference(time).inDays == 0) {
      return DateFormat('HH:mm').format(time);
    }
    return DateFormat('dd.MM').format(time);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Сообщения',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProfileScreen(
                  user: widget.user,
                  onLogout: widget.onLogout,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF378ADD)))
          : _chats.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.chat_bubble_outline,
                          size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text('Нет чатов',
                          style: TextStyle(fontSize: 18, color: Colors.grey)),
                      const SizedBox(height: 8),
                      const Text('Нажми + чтобы начать переписку',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadChats,
                  child: ListView.separated(
                    itemCount: _chats.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final chat = _chats[index];
                      return ListTile(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                user: widget.user,
                                chat: chat,
                              ),
                            ),
                          );
                          _loadChats();
                        },
                        leading: CircleAvatar(
                          backgroundColor: chat.isGroup
                              ? const Color(0xFF9C27B0)
                              : const Color(0xFF378ADD),
                          child: Text(
                            chat.name.isNotEmpty
                                ? chat.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          chat.name,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        subtitle: Text(
                          chat.lastMessage ?? 'Нет сообщений',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.grey),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _formatTime(chat.lastMessageTime),
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                            ),
                            if (chat.unreadCount > 0) ...[
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF378ADD),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${chat.unreadCount}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NewChatScreen(user: widget.user),
            ),
          );
          _loadChats();
        },
        backgroundColor: const Color(0xFF378ADD),
        child: const Icon(Icons.edit, color: Colors.white),
      ),
    );
  }

  @override
  void dispose() {
    SocketService.onNewMessage = null;
    SocketService.onChatsUpdated = null;
    super.dispose();
  }
}