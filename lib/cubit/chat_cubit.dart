import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/chat_message.dart';
import '../models/reaction.dart';
import '../data/chat_repository.dart';
import '../simulator/message_producer.dart';
import 'chat_state.dart';
export 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository _repository;
  final MessageProducer _producer;

  StreamSubscription<ChatMessage>? _messageSub;
  StreamSubscription<Reaction>? _reactionSub;

  ChatCubit({
    required ChatRepository repository,
    required MessageProducer producer,
  })  : _repository = repository,
        _producer = producer,
        super(const ChatState.initial());

  List<Sender> _extractParticipants(List<ChatMessage> messages) {
    final seen = <String>{};
    final participants = <Sender>[];
    for (final msg in messages) {
      if (seen.add(msg.sender.id)) {
        participants.add(msg.sender);
      }
    }
    return participants;
  }

  Future<void> initChat() async {
    emit(const ChatState.loading());
    try {
      final initialMessages = await _repository.getMessages(limit: 100);
      emit(ChatState.loaded(
        messages: initialMessages,
        participants: _extractParticipants(initialMessages),
      ));

      _messageSub = _producer.messageStream.listen(_handleNewMessage);
      _reactionSub = _producer.reactionStream.listen(_handleNewReaction);

      _producer.start();
    } catch (e) {
      emit(ChatState.error(e.toString()));
    }
  }

  void _handleNewMessage(ChatMessage message) async {
    final currentState = state;
    if (currentState is ChatLoaded) {
      final updatedMessages = List<ChatMessage>.from(currentState.messages)
        ..add(message);
      final newUnreadCount =
          currentState.isAtBottom ? 0 : currentState.unreadCount + 1;

      // Update participants if this is a new sender
      var participants = currentState.participants;
      if (!participants.any((s) => s.id == message.sender.id)) {
        participants = [...participants, message.sender];
      }

      emit(currentState.copyWith(
        messages: updatedMessages,
        participants: participants,
        unreadCount: newUnreadCount,
      ));

      // Persist to local storage
      await _repository.saveMessage(message);
    }
  }

  void _handleNewReaction(Reaction reaction) async {
    final currentState = state;
    if (currentState is ChatLoaded) {
      final idx =
          currentState.messages.indexWhere((m) => m.id == reaction.messageId);
      if (idx != -1) {
        final messages = List<ChatMessage>.from(currentState.messages);
        final msg = messages[idx];

        // Avoid duplicate reactions if necessary
        messages[idx] = msg.copyWith(
          reactions: [...msg.reactions, reaction],
        );

        emit(currentState.copyWith(messages: messages));

        // Persist to local storage
        await _repository.addReaction(reaction);
      }
    }
  }

  void updateScrollPosition(bool isAtBottom) {
    final currentState = state;
    if (currentState is ChatLoaded) {
      emit(currentState.copyWith(
        isAtBottom: isAtBottom,
        unreadCount: isAtBottom ? 0 : currentState.unreadCount,
      ));
    }
  }

  @override
  Future<void> close() {
    _messageSub?.cancel();
    _reactionSub?.cancel();
    _producer.stop();
    return super.close();
  }
}
