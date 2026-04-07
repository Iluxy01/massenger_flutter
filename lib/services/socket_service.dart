import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../utils/constants.dart';
import '../models/message.dart';
import '../database/local_db.dart';

class SocketService {
  static IO.Socket? _socket;
  static Function(Message)? onNewMessage;
  static Function()? onChatsUpdated;

  static void connect(String token) {
    _socket = IO.io(
      AppConstants.socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .disableAutoConnect()
          .build(),
    );

    _socket!.connect();

    _socket!.onConnect((_) => print('Socket подключён'));

    _socket!.on('new_message', (data) async {
      final message = Message.fromJson(data);
      await LocalDb.saveMessage(message);
      await LocalDb.updateChatLastMessage(
          message.chatId, message.text, message.createdAt);
      onNewMessage?.call(message);
      onChatsUpdated?.call();
    });

    _socket!.onDisconnect((_) {
      print('Socket отключён — переподключаемся...');
      Future.delayed(const Duration(seconds: 3), () {
        _socket?.connect();
      });
    });

    _socket!.onError((e) => print('Socket ошибка: $e'));
  }

  static void sendMessage(int chatId, String text) {
    _socket?.emit('send_message', {'chat_id': chatId, 'text': text});
  }

  static void joinChat(int chatId) {
    _socket?.emit('join_chat', chatId);
  }

  static void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }
}