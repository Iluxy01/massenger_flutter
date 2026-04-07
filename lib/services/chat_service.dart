import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat.dart';
import '../models/message.dart';
import '../utils/constants.dart';
import '../database/local_db.dart';

class ChatService {
  static Future<List<Chat>> getChats(String token) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.serverUrl}/api/chats'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final chats = data.map((e) => Chat.fromJson(e)).toList();
        for (final chat in chats) {
          await LocalDb.saveChat(chat);
        }
        return chats;
      }
    } catch (e) {
      // Если нет интернета — берём из локальной БД
    }
    return LocalDb.getChats();
  }

  static Future<List<Message>> getMessages(int chatId, String token) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.serverUrl}/api/chats/$chatId/messages'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final messages = data.map((e) => Message.fromJson(e)).toList();
        for (final msg in messages) {
          await LocalDb.saveMessage(msg);
        }
        return messages;
      }
    } catch (e) {
      // Офлайн — берём локальные
    }
    return LocalDb.getMessages(chatId);
  }

  static Future<int?> createDirectChat(int targetUserId, String token) async {
    final response = await http.post(
      Uri.parse('${AppConstants.serverUrl}/api/chats/direct'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'target_user_id': targetUserId}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['id'];
    }
    return null;
  }

  static Future<int?> createGroupChat(
      String name, List<int> memberIds, String token) async {
    final response = await http.post(
      Uri.parse('${AppConstants.serverUrl}/api/chats/group'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'name': name, 'member_ids': memberIds}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['id'];
    }
    return null;
  }

  static Future<List<dynamic>> searchUsers(String query, String token) async {
    final response = await http.get(
      Uri.parse('${AppConstants.serverUrl}/api/users/search?q=$query'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return [];
  }
}