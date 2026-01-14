import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../services/storage_service.dart';
import '../models/note_model.dart';
import 'session_screen.dart';
import 'note_view_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Lecture Notes')),
      body: ValueListenableBuilder(
        valueListenable: storage.box.listenable(),
        builder: (context, Box<Note> box, _) {
          final notes = storage.getAllNotes();
          if (notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.note_alt_outlined, size: 64, color: Theme.of(context).colorScheme.secondary),
                  const SizedBox(height: 16),
                  const Text('No notes yet. Start a session!', style: TextStyle(fontSize: 18)),
                ],
              ),
            );
          }
          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(DateFormat.yMMMd().add_jm().format(note.createdAt)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      storage.deleteNote(note.id);
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => NoteViewScreen(note: note)),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SessionScreen()),
          );
        },
        label: const Text('New Session'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
