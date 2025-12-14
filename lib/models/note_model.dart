import 'package:hive/hive.dart';

part 'note_model.g.dart';

@HiveType(typeId: 3)
class NoteModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String content;

  @HiveField(3)
  DateTime? reminderDate;

  @HiveField(4)
  bool isCompleted;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  int? notificationId;

  NoteModel({
    required this.id,
    required this.title,
    this.content = '',
    this.reminderDate,
    this.isCompleted = false,
    required this.createdAt,
    this.notificationId,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'reminderDate': reminderDate?.toIso8601String(),
    'isCompleted': isCompleted,
    'createdAt': createdAt.toIso8601String(),
    'notificationId': notificationId,
  };

  factory NoteModel.fromJson(Map<String, dynamic> json) => NoteModel(
    id: json['id'],
    title: json['title'],
    content: json['content'] ?? '',
    reminderDate: json['reminderDate'] != null
        ? DateTime.parse(json['reminderDate'])
        : null,
    isCompleted: json['isCompleted'] ?? false,
    createdAt: DateTime.parse(json['createdAt']),
    notificationId: json['notificationId'],
  );
}
