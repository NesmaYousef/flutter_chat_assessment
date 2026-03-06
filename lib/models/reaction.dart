import 'package:hive/hive.dart';

part 'reaction.g.dart';

@HiveType(typeId: 9)
class Reaction {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String messageId;
  @HiveField(2)
  final String emoji;
  @HiveField(3)
  final String userId;
  @HiveField(4)
  final String userName;
  @HiveField(5)
  final DateTime timestamp;

  const Reaction({
    required this.id,
    required this.messageId,
    required this.emoji,
    required this.userId,
    required this.userName,
    required this.timestamp,
  });
}
