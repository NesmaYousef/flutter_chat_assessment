import 'package:hive_flutter/hive_flutter.dart';
import '../models/chat_message.dart';
import '../models/reaction.dart';
import 'chat_repository.dart';

class LocalChatRepository implements ChatRepository {
  static const String _messagesBoxName = 'messages';
  late Box<ChatMessage> _messagesBox;

  @override
  Future<void> initialize() async {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ChatMessageAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(MessageTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(SenderAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(MediaTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(MediaItemAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(LocationDataAdapter());
    }
    if (!Hive.isAdapterRegistered(6)) {
      Hive.registerAdapter(PollOptionAdapter());
    }
    if (!Hive.isAdapterRegistered(7)) {
      Hive.registerAdapter(PollDataAdapter());
    }
    if (!Hive.isAdapterRegistered(8)) {
      Hive.registerAdapter(VoiceNoteDataAdapter());
    }
    if (!Hive.isAdapterRegistered(9)) {
      Hive.registerAdapter(ReactionAdapter());
    }

    _messagesBox = await Hive.openBox<ChatMessage>(_messagesBoxName);
  }

  @override
  Future<void> saveMessage(ChatMessage message) async {
    await _messagesBox.put(message.id, message);
  }

  @override
  Future<void> saveMessages(List<ChatMessage> messages) async {
    final Map<String, ChatMessage> map = {
      for (var m in messages) m.id: m,
    };
    await _messagesBox.putAll(map);
  }

  @override
  Future<List<ChatMessage>> getMessages({
    int limit = 50,
    DateTime? beforeTimestamp,
  }) async {
    final messages = _messagesBox.values.toList();
    messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    if (beforeTimestamp != null) {
      return messages
          .where((m) => m.timestamp.isBefore(beforeTimestamp))
          .toList()
          .reversed
          .take(limit)
          .toList()
          .reversed
          .toList();
    }

    return messages.reversed.take(limit).toList().reversed.toList();
  }

  @override
  Future<int> getMessageCount() async {
    return _messagesBox.length;
  }

  @override
  Future<void> addReaction(Reaction reaction) async {
    final message = _messagesBox.get(reaction.messageId);
    if (message != null) {
      final updatedReactions = List<Reaction>.from(message.reactions)
        ..add(reaction);
      final updatedMessage = message.copyWith(reactions: updatedReactions);
      await _messagesBox.put(message.id, updatedMessage);
    }
  }

  @override
  Future<List<Reaction>> getReactionsForMessage(String messageId) async {
    final message = _messagesBox.get(messageId);
    return message?.reactions ?? [];
  }

  @override
  Future<Map<String, List<Reaction>>> getAllReactions() async {
    final result = <String, List<Reaction>>{};
    for (var message in _messagesBox.values) {
      if (message.reactions.isNotEmpty) {
        result[message.id] = message.reactions;
      }
    }
    return result;
  }

  @override
  Future<void> close() async {
    await _messagesBox.close();
  }
}
