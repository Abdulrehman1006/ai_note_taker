import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../services/ai_service.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../models/note_model.dart';
// ignore: unused_import
import 'package:permission_handler/permission_handler.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key});

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  final List<String> _imagePaths = [];
  bool _isRecording = false;
  bool _isGenerating = false;
  String? _recordedFilePath;
  final ImagePicker _picker = ImagePicker();

  Future<void> _toggleRecording() async {
    final audioService = context.read<AudioService>();
    try {
      if (_isRecording) {
        final path = await audioService.stopRecording();
        setState(() {
          _isRecording = false;
          _recordedFilePath = path;
        });
      } else {
        await audioService.startRecording();
        setState(() {
          _isRecording = true;
          _recordedFilePath = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _takePicture() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo != null) {
        setState(() {
          _imagePaths.add(photo.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
      }
    }
  }

  Future<void> _generateNotes() async {
    if (_recordedFilePath == null && _imagePaths.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Record audio or take pictures first.')));
        return;
    }

    setState(() => _isGenerating = true);
    
    try {
        final aiService = context.read<AIService>();
        final storageService = context.read<StorageService>();
        
        final noteContent = await aiService.generateNotes(
            audioPaths: _recordedFilePath != null ? [_recordedFilePath!] : null,
            imagePaths: _imagePaths.isNotEmpty ? _imagePaths : null,
        );

        if (noteContent == null) throw Exception("Failed to generate content");

        final note = Note(
            id: const Uuid().v4(),
            title: 'Lecture Note ${DateTime.now().toString().split('.')[0]}',
            content: noteContent,
            createdAt: DateTime.now(),
            audioPaths: _recordedFilePath != null ? [_recordedFilePath!] : null,
            imagePaths: _imagePaths.isNotEmpty ? List.from(_imagePaths) : null,
        );
        
        await storageService.saveNote(note);
        
        if (mounted) {
            Navigator.pop(context);
        }
    } catch (e) {
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
        if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Session')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
             if (_isRecording) 
                Card(
                    color: Colors.redAccent.withOpacity(0.8), 
                    child: const Padding(padding: EdgeInsets.all(16), child: Text("Recording in progress...", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))
                ),
             if (_recordedFilePath != null)
                const Card(child: Padding(padding: EdgeInsets.all(8), child: Text("Audio Recorded"))),
             
             const SizedBox(height: 16),
             
             Expanded(
                child: _imagePaths.isEmpty 
                    ? Center(child: Text("No photos taken", style: Theme.of(context).textTheme.bodyLarge)) 
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 4, mainAxisSpacing: 4),
                        itemCount: _imagePaths.length,
                        itemBuilder: (context, index) {
                            return Image.file(File(_imagePaths[index]), fit: BoxFit.cover);
                        },
                      ),
             ),
             
             const SizedBox(height: 16),
             
             if (_isGenerating)
                const Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text("Generating Notes with Gemini..."),
                  ],
                )
             else 
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                        FloatingActionButton(
                            heroTag: "mic",
                            onPressed: _toggleRecording,
                            backgroundColor: _isRecording ? Colors.red : null,
                            child: Icon(_isRecording ? Icons.stop : Icons.mic),
                        ),
                        FloatingActionButton(
                            heroTag: "cam",
                            onPressed: _takePicture,
                            child: const Icon(Icons.camera_alt),
                        ),
                        FloatingActionButton.extended(
                            heroTag: "gen",
                            onPressed: (_isRecording || (_recordedFilePath == null && _imagePaths.isEmpty)) ? null : _generateNotes,
                            icon: const Icon(Icons.auto_awesome),
                            label: const Text("Generate"),
                        )
                    ],
                )
          ],
        ),
      ),
    );
  }
}
