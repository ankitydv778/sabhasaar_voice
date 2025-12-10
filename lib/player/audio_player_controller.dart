import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart' as ja;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:sabhasaar/utils/alert_utils.dart';

class AudioPlayerController extends GetxController {
  final ja.AudioPlayer audioPlayer = ja.AudioPlayer();

  var isPlaying = false.obs;
  var isLoading = true.obs;
  var position = Duration.zero.obs;
  var totalDuration = Duration.zero.obs;
  var playbackSpeed = 1.0.obs;
  var isEditingText = false.obs;

  // Text data
  var originalTranscript = ''.obs;
  var translatedTranscript = ''.obs;
  var summary = ''.obs;

  // Display mode
  var displayMode = 0.obs; // 0: Original, 1: Translated, 2: Summary

  late String audioPath;
  late String fileName;
  late Map<String, dynamic>? transcriptionData;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    audioPath = arguments['audioPath'];
    fileName = arguments['fileName'];

    // Handle both string and map transcription data
    if (arguments['transcription'] is Map<String, dynamic>) {
      transcriptionData = arguments['transcription'];
      _parseTranscriptionData(transcriptionData!);
    } else if (arguments['transcription'] is String) {
      try {
        final jsonData = jsonDecode(arguments['transcription']);
        transcriptionData = jsonData;
        _parseTranscriptionData(jsonData);
      } catch (e) {
        print('Error parsing transcription: $e');
        originalTranscript.value = arguments['transcription'] ?? '';
      }
    }

    totalDuration.value = arguments['duration'] ?? Duration.zero;

    initAudioPlayer();
  }

  void _parseTranscriptionData(Map<String, dynamic> data) {
    originalTranscript.value = data['original_transcript']?.toString() ?? '';
    translatedTranscript.value =
        data['translated_transcript_en']?.toString() ?? '';
    summary.value = data['summary_en']?.toString() ?? '';

    // If no translated transcript, use original as default
    if (translatedTranscript.value.isEmpty &&
        originalTranscript.value.isNotEmpty) {
      translatedTranscript.value = originalTranscript.value;
    }
  }

  String get displayText {
    switch (displayMode.value) {
      case 1:
        return translatedTranscript.value;
      case 2:
        return summary.value;
      case 0:
      default:
        return originalTranscript.value;
    }
  }

  String get displayModeName {
    switch (displayMode.value) {
      case 0:
        return 'Original';
      case 1:
        return 'Translated';
      case 2:
        return 'Summary';
      default:
        return 'Original';
    }
  }

  void toggleDisplayMode() {
    displayMode.value = (displayMode.value + 1) % 3;
  }

  Future<void> initAudioPlayer() async {
    try {
      await audioPlayer.setFilePath(audioPath);
      if (totalDuration.value == Duration.zero) {
        totalDuration.value = audioPlayer.duration ?? Duration.zero;
      }

      audioPlayer.playerStateStream.listen((state) {
        isPlaying.value = state.playing;
        if (state.processingState == ja.ProcessingState.completed) {
          isPlaying.value = false;
          position.value = Duration.zero;
        }
      });

      audioPlayer.durationStream.listen((d) {
        if (d != null) totalDuration.value = d;
      });

      audioPlayer.positionStream.listen((p) {
        position.value = p;
      });

      isLoading.value = false;
    } catch (e) {
      print('Error initializing audio player: $e');
      _showErrorAlert('Load Error', 'Failed to load audio file: $e');
    }
  }

  Future<void> exportToPDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(level: 0, text: 'Audio Transcription Report'),
              pw.SizedBox(height: 10),
              pw.Text(
                'File Name: $fileName',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Text('Duration: ${formatDuration(totalDuration.value)}'),
              pw.Text(
                'Export Date: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
              ),

              if (transcriptionData != null) ...[
                pw.SizedBox(height: 10),
                pw.Container(
                  padding: pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.blue50,
                    border: pw.Border.all(color: PdfColors.blue),
                  ),
                  child: pw.Text(
                    '✓ This report includes AI-enhanced transcription and summary',
                    style: pw.TextStyle(color: PdfColors.blue700, fontSize: 10),
                  ),
                ),
              ],

              pw.SizedBox(height: 20),
              pw.Text(
                'Original Transcript:',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Container(
                width: double.infinity,
                padding: pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey),
                ),
                child: pw.Text(
                  originalTranscript.value.isEmpty
                      ? 'No original transcript available.'
                      : originalTranscript.value,
                ),
              ),

              if (translatedTranscript.value.isNotEmpty) ...[
                pw.SizedBox(height: 20),
                pw.Text(
                  'English Translation:',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Container(
                  width: double.infinity,
                  padding: pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    color: PdfColors.grey50,
                  ),
                  child: pw.Text(translatedTranscript.value),
                ),
              ],

              if (summary.value.isNotEmpty) ...[
                pw.SizedBox(height: 20),
                pw.Text(
                  'Meeting Summary:',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Container(
                  width: double.infinity,
                  padding: pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    color: PdfColors.grey100,
                  ),
                  child: pw.Text(_cleanHtmlTags(summary.value)),
                ),
              ],

              if (transcriptionData != null &&
                  transcriptionData!['task_id'] != null) ...[
                pw.SizedBox(height: 20),
                pw.Text(
                  'Metadata:',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'Task ID: ${transcriptionData!['task_id']}',
                  style: pw.TextStyle(fontSize: 10),
                ),
              ],

              pw.SizedBox(height: 24),
              pw.Text(
                'Generated by Professional Audio Recorder App',
                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
              ),
            ],
          );
        },
      ),
    );

    try {
      await Printing.layoutPdf(
        name:
            'Transcription_${fileName.split('.').first}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf',
        onLayout: (format) => pdf.save(),
      );
      _showSuccessAlert(
        'PDF Exported',
        'Transcription has been exported to PDF successfully.',
      );
    } catch (e) {
      _showErrorAlert('Export Error', 'Failed to export PDF: $e');
    }
  }

  String _cleanHtmlTags(String htmlText) {
    return htmlText
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('**', '')
        .replaceAll(RegExp(r'\n+'), '\n')
        .trim();
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String mins = twoDigits(duration.inMinutes.remainder(60));
    String secs = twoDigits(duration.inSeconds.remainder(60));
    if (duration.inHours > 0) {
      return '${twoDigits(duration.inHours)}:$mins:$secs';
    }
    return '$mins:$secs';
  }

  void seekAudio(double value) {
    if (totalDuration.value.inMilliseconds == 0) return;
    final newPosition = Duration(
      milliseconds: (value * totalDuration.value.inMilliseconds).toInt(),
    );
    audioPlayer.seek(newPosition);
  }

  void seekForward() {
    final newPosition = position.value + Duration(seconds: 10);
    if (newPosition > totalDuration.value) {
      audioPlayer.seek(totalDuration.value);
    } else {
      audioPlayer.seek(newPosition);
    }
  }

  void seekBackward() {
    final newPosition = position.value - Duration(seconds: 10);
    if (newPosition < Duration.zero) {
      audioPlayer.seek(Duration.zero);
    } else {
      audioPlayer.seek(newPosition);
    }
  }

  void changePlaybackSpeed() {
    final speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
    final currentIndex = speeds.indexOf(playbackSpeed.value);
    final nextIndex = (currentIndex + 1) % speeds.length;
    playbackSpeed.value = speeds[nextIndex];
    audioPlayer.setSpeed(playbackSpeed.value);
  }

  Future<void> playPauseAudio() async {
    try {
      if (isPlaying.value) {
        await audioPlayer.pause();
      } else {
        await audioPlayer.play();
      }
    } catch (e) {
      print('Play/pause error: $e');
      _showErrorAlert('Playback Error', 'Failed to play/pause audio: $e');
    }
  }

  double get sliderValue {
    if (totalDuration.value.inMilliseconds == 0) return 0.0;
    double value =
        position.value.inMilliseconds / totalDuration.value.inMilliseconds;
    return value.clamp(0.0, 1.0);
  }

  void toggleTextEditing() {
    isEditingText.value = !isEditingText.value;
  }

  void _showErrorAlert(String title, String message) {
    AlertService.showIOSAlert(
      context: Get.context!,
      title: title,
      message: message,
      confirmText: 'OK',
    );
  }

  void _showSuccessAlert(String title, String message) {
    AlertService.showIOSAlert(
      context: Get.context!,
      title: title,
      message: message,
      confirmText: 'OK',
    );
  }

  void _showInfoAlert(String title, String message) {
    AlertService.showIOSAlert(
      context: Get.context!,
      title: title,
      message: message,
      confirmText: 'OK',
    );
  }

  @override
  void onClose() {
    audioPlayer.dispose();
    super.onClose();
  }
}
