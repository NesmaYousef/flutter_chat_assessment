import 'package:chat_assessment/screens/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data/chat_repository.dart';
import 'data/local_chat_repository.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final chatRepository = await AppInitializer.initialize();
  runApp(ChatAssessmentApp(chatRepository: chatRepository));
}

class AppInitializer {
  static Future<ChatRepository> initialize() async {
    await Hive.initFlutter();
    final repository = LocalChatRepository();
    await repository.initialize();
    return repository;
  }
}

class ChatAssessmentApp extends StatelessWidget {
  final ChatRepository chatRepository;

  const ChatAssessmentApp({super.key, required this.chatRepository});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: chatRepository,
      child: MaterialApp(
        title: 'Chat Assessment',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const ChatScreen(),
      ),
    );
  }
}
