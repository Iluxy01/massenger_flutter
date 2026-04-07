import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/message.dart';
import '../models/chat.dart';

class LocalDb {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await _init();
    return _db!;
  }

  static Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'massanger.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE messages (
            id INTEGER PRIMARY KEY,
            chat_id INTEGER NOT NULL,
            sender_id INTEGER NOT NULL,
            sender_name TEXT NOT NULL,
            text TEXT NOT NULL,
            created_at TEXT NOT NULL,
            is_read INTEGER DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE chats (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            is_group INTEGER DEFAULT 0,
            last_message TEXT,
            last_message_time TEXT,
            unread_count INTEGER DEFAULT 0,
            member_ids TEXT DEFAULT ''
          )
        ''');
      },
    );
  }

  // Сохранить сообщение
  static Future<void> saveMessage(Message msg) async {
    final database = await db;
    await database.insert(
      'messages',
      msg.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Получить сообщения чата
  static Future<List<Message>> getMessages(int chatId) async {
    final database = await db;
    final rows = await database.query(
      'messages',
      where: 'chat_id = ?',
      whereArgs: [chatId],
      orderBy: 'created_at ASC',
    );
    return rows.map((r) => Message.fromJson({...r, 'is_read': r['is_read'] == 1})).toList();
  }

  // Сохранить/обновить чат
  static Future<void> saveChat(Chat chat) async {
    final database = await db;
    await database.insert(
      'chats',
      {
        'id': chat.id,
        'name': chat.name,
        'is_group': chat.isGroup ? 1 : 0,
        'last_message': chat.lastMessage,
        'last_message_time': chat.lastMessageTime?.toIso8601String(),
        'unread_count': chat.unreadCount,
        'member_ids': chat.memberIds.join(','),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Получить все чаты
  static Future<List<Chat>> getChats() async {
    final database = await db;
    final rows = await database.query('chats', orderBy: 'last_message_time DESC');
    return rows.map((r) => Chat.fromJson({
      ...r,
      'is_group': r['is_group'] == 1,
      'member_ids': r['member_ids'].toString().isEmpty
          ? []
          : r['member_ids'].toString().split(',').map(int.parse).toList(),
    })).toList();
  }

  // Обновить последнее сообщение в чате
  static Future<void> updateChatLastMessage(
      int chatId, String text, DateTime time) async {
    final database = await db;
    await database.update(
      'chats',
      {'last_message': text, 'last_message_time': time.toIso8601String()},
      where: 'id = ?',
      whereArgs: [chatId],
    );
  }
}