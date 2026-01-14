import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models/note_model.dart';

class NoteViewScreen extends StatelessWidget {
  final Note note;
  const NoteViewScreen({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(note.title)),
      body: Column(
        children: [
          Expanded(
            child: Markdown(data: note.content),
          ),
          if ((note.imagePaths?.isNotEmpty ?? false) || (note.audioPaths?.isNotEmpty ?? false))
             Container(
               height: 60,
               color: Theme.of(context).colorScheme.surfaceContainerHighest,
               child: Row(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                    if (note.audioPaths?.isNotEmpty ?? false) const Icon(Icons.audiotrack),
                    const SizedBox(width: 8),
                    if (note.imagePaths?.isNotEmpty ?? false) Text("${note.imagePaths!.length} Images"),
                 ],
               ),
             )
        ],
      ),
    );
  }
}
