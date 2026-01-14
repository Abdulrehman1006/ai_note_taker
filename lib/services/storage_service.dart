import 'package:hive_flutter/hive_flutter.dart';
import '../models/note_model.dart';

class StorageService {
  static const String _boxName = 'notes';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(NoteAdapter());
    await Hive.openBox<Note>(_boxName);
  }

  Box<Note> get box => Hive.box<Note>(_boxName);

  Future<void> saveNote(Note note) async {
    await box.put(note.id, note);
  }

  List<Note> getAllNotes() {
    return box.values.toList().cast<Note>()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> deleteNote(String id) async {
    await box.delete(id);
  }
}
