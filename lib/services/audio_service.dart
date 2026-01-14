import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as p;
class AudioService {
  final AudioRecorder _audioRecorder = AudioRecorder();
  String? _currentPath;

  Future<bool> hasPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<void> startRecording() async {
    if (!await hasPermission()) {
      throw Exception("Microphone permission denied");
    }

    final dir = await getApplicationDocumentsDirectory();
    // Ensure directory exists
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final filename = 'rec_${DateTime.now().millisecondsSinceEpoch}.m4a';
    _currentPath = p.join(dir.path, filename);

    // Config: AAC LC, 128k bit rate. m4a container (mp4).
    const config = RecordConfig(
      encoder: AudioEncoder.aacLc,
      bitRate: 128000,
      
    );
    
    // Start recording to file
    await _audioRecorder.start(config, path: _currentPath!);
  }

  Future<String?> stopRecording() async {
    final path = await _audioRecorder.stop();
    _currentPath = null;
    return path;
  }
  
  Future<void> dispose() async {
      _audioRecorder.dispose();
  }
  
  bool isRecording() {
    // This is a simple check, better to track state reactively in UI
    // But record package also has isRecording() method in some versions.
    // We will rely on UI state for now or implementation.
    return _currentPath != null;
  }
}
