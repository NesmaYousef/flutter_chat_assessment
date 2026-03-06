import 'dart:convert';
import 'package:hive/hive.dart';
import 'reaction.dart';

part 'chat_message.g.dart';

@HiveType(typeId: 1)
enum MessageType {
  @HiveField(0)
  text,
  @HiveField(1)
  image,
  @HiveField(2)
  video,
  @HiveField(3)
  multiImage,
  @HiveField(4)
  mixedMedia,
  @HiveField(5)
  voiceNote,
  @HiveField(6)
  location,
  @HiveField(7)
  poll,
}

@HiveType(typeId: 2)
class Sender {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String avatarUrl;

  const Sender({
    required this.id,
    required this.name,
    required this.avatarUrl,
  });
}

@HiveType(typeId: 3)
enum MediaType {
  @HiveField(0)
  image,
  @HiveField(1)
  video
}

@HiveType(typeId: 4)
class MediaItem {
  @HiveField(0)
  final String url;
  @HiveField(1)
  final MediaType type;
  @HiveField(2)
  final int? durationMs;
  @HiveField(3)
  final int? width;
  @HiveField(4)
  final int? height;
  @HiveField(5)
  final String? thumbnailUrl;

  const MediaItem({
    required this.url,
    required this.type,
    this.durationMs,
    this.width,
    this.height,
    this.thumbnailUrl,
  });
}

@HiveType(typeId: 5)
class LocationData {
  @HiveField(0)
  final double latitude;
  @HiveField(1)
  final double longitude;
  @HiveField(2)
  final String? address;

  const LocationData({
    required this.latitude,
    required this.longitude,
    this.address,
  });
}

@HiveType(typeId: 6)
class PollOption {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String text;
  @HiveField(2)
  final int votes;

  const PollOption({
    required this.id,
    required this.text,
    this.votes = 0,
  });
}

@HiveType(typeId: 7)
class PollData {
  @HiveField(0)
  final String question;
  @HiveField(1)
  final List<PollOption> options;
  @HiveField(2)
  final bool isMultiChoice;

  const PollData({
    required this.question,
    required this.options,
    this.isMultiChoice = false,
  });
}

@HiveType(typeId: 8)
class VoiceNoteData {
  @HiveField(0)
  final String url;
  @HiveField(1)
  final int durationMs;
  @HiveField(2)
  final List<double> waveform;

  const VoiceNoteData({
    required this.url,
    required this.durationMs,
    required this.waveform,
  });
}

@HiveType(typeId: 0)
class ChatMessage {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final MessageType type;
  @HiveField(2)
  final Sender sender;
  @HiveField(3)
  final DateTime timestamp;
  @HiveField(4)
  final String? text;
  @HiveField(5)
  final List<MediaItem>? mediaItems;
  @HiveField(6)
  final VoiceNoteData? voiceNote;
  @HiveField(7)
  final LocationData? location;
  @HiveField(8)
  final PollData? poll;
  @HiveField(9)
  final List<Reaction> reactions;

  const ChatMessage({
    required this.id,
    required this.type,
    required this.sender,
    required this.timestamp,
    this.text,
    this.mediaItems,
    this.voiceNote,
    this.location,
    this.poll,
    this.reactions = const [],
  });

  ChatMessage copyWith({
    List<Reaction>? reactions,
  }) {
    return ChatMessage(
      id: id,
      type: type,
      sender: sender,
      timestamp: timestamp,
      text: text,
      mediaItems: mediaItems,
      voiceNote: voiceNote,
      location: location,
      poll: poll,
      reactions: reactions ?? this.reactions,
    );
  }
}
