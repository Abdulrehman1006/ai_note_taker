import 'package:hive/hive.dart';

part 'note_model.g.dart';

@HiveType(typeId: 0)
class Note extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String content;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  List<String>? audioPaths;

  @HiveField(5)
  List<String>? imagePaths;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.audioPaths,
    this.imagePaths,
  });
}
