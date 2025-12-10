import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:just_audio/just_audio.dart' as ja;
import 'package:http/http.dart' as http;
import 'package:sabhasaar/player/audio_player_controller.dart';
import 'package:sabhasaar/player/audio_player_view.dart';
import 'package:sabhasaar/recording_list/edit_translation_screen.dart';
import 'package:sabhasaar/recording_list/translated_summary_view.dart';
import 'package:sabhasaar/utils/alert_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioListController extends GetxController {
  final audioFiles = <FileSystemEntity>[].obs;
  final isLoading = false.obs;
  final audioDurations = <String, Duration?>{}.obs;
  final audioTexts = <String, String>{}.obs;
  final uploadProgress = <String, double>{}.obs;
  final uploadStatus = <String, String>{}.obs;
  final expandedCards = <String, bool>{}.obs;

  final transcriptionProgress = <String, double>{}.obs;
  final transcriptionStatus = <String, String>{}.obs;
  final fileS3Keys = <String, String>{}.obs;
  final fileTaskIds = <String, String>{}.obs;

  final _pollingTimers = <String, Timer>{};
  final isProcessing = false.obs;

  var transcriptionDone = false.obs;
  var transliterationDone = false.obs;
  var translationDone = false.obs;
  var summaryGenerationDone = false.obs;
  var summaryToSourceDone = false.obs;
  var currentProcessingStep = ''.obs;
  var currentFile = ''.obs;
  var currentStepProgress = 0.0.obs;

  final processedFiles = <String, bool>{}.obs;

  RxBool get isAllCompleted =>
      (transcriptionDone.value &&
              transliterationDone.value &&
              translationDone.value &&
              summaryGenerationDone.value &&
              summaryToSourceDone.value)
          .obs;

  static const _supportedFormats = {'.aac', '.m4a', '.mp3', '.wav'};
  static const _apiBaseUrl =
      'http://ec2-43-204-184-65.ap-south-1.compute.amazonaws.com/api';

  final _authData = {
    "state_code": 9,
    "state_name_english": "UTTAR PRADESH",
    "zpcode": 110,
    "zpname": "Aligarh",
    "bpcode": 1405,
    "bpname": "Dhanipur",
    "gpcode": 43631,
    "gpname": "Bhartua",
    "entity_level": 3,
  };

  // Add this method for auto-refresh after processing
  void autoRefreshAfterProcessing() {
    // Delay to ensure backend processing is complete
    Future.delayed(const Duration(seconds: 2), () {
      loadAudioFiles();
      Get.snackbar(
        'Processing Complete',
        'Audio list has been refreshed',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    });
  }

  @override
  void onInit() {
    super.onInit();
    loadAudioFiles();
  }

  @override
  void onClose() {
    _pollingTimers.forEach((key, timer) => timer.cancel());
    _pollingTimers.clear();
    super.onClose();
  }

  bool isFileProcessed(String filePath) {
    return processedFiles[filePath] ?? false;
  }

  void markFileAsProcessed(String filePath) {
    processedFiles[filePath] = true;
  }

  void toggleExpansion(String filePath) {
    final currentState = expandedCards[filePath] ?? false;
    expandedCards[filePath] = !currentState;
    _saveExpandedState(filePath, !currentState);
    update();
  }

  void expandCard(String filePath) {
    expandedCards[filePath] = true;
    _saveExpandedState(filePath, true);
  }

  void collapseCard(String filePath) {
    expandedCards[filePath] = false;
    _saveExpandedState(filePath, false);
  }

  bool isCardExpanded(String filePath) {
    return expandedCards[filePath] ?? false;
  }

  Future<void> loadAudioFiles() async {
    isLoading.value = true;

    try {
      final directory = await getApplicationDocumentsDirectory();
      final files = await directory.list().toList();

      final filtered = files.where((file) {
        final extension = '.${file.path.split('.').last.toLowerCase()}';
        return _supportedFormats.contains(extension);
      }).toList();

      filtered.sort(
        (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
      );
      audioFiles.value = filtered;

      _initializeUploadStates(filtered);
      await _restorePreviousStates();
      await _preloadDurations();

      _checkProcessedFiles();
      update(); // Force UI update
    } catch (e) {
      _showErrorAlert(
        'Load Error',
        'Failed to load audio files: ${e.toString()}',
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _checkProcessedFiles() {
    for (final file in audioFiles) {
      final filePath = file.path;
      if (transcriptionStatus[filePath] == 'COMPLETED' ||
          (audioTexts[filePath]?.isNotEmpty == true)) {
        processedFiles[filePath] = true;
      }
    }
  }

  void _initializeUploadStates(List<FileSystemEntity> files) {
    for (final file in files) {
      final filePath = file.path;
      uploadProgress[filePath] = 0.0;
      uploadStatus[filePath] = 'idle';
      transcriptionProgress[filePath] = 0.0;
      transcriptionStatus[filePath] = 'idle';
    }
  }

  Future<void> _restorePreviousStates() async {
    final prefs = await SharedPreferences.getInstance();

    for (final file in audioFiles) {
      final filePath = file.path;
      final fileId = _getFileIdentifier(filePath);

      final savedS3Key = prefs.getString('s3_key_$fileId');
      if (savedS3Key != null) {
        fileS3Keys[filePath] = savedS3Key;
        uploadStatus[filePath] = 'done';
        uploadProgress[filePath] = 1.0;
      }

      final savedTaskId = prefs.getString('task_id_$fileId');
      if (savedTaskId != null) {
        fileTaskIds[filePath] = savedTaskId;

        final savedStatus = prefs.getString('transcription_status_$fileId');
        final savedProgress = prefs.getDouble('transcription_progress_$fileId');

        if (savedStatus != null) {
          transcriptionStatus[filePath] = savedStatus;
          transcriptionProgress[filePath] = savedProgress ?? 0.0;

          if (savedStatus == 'processing' || savedStatus == 'TRANSCRIBING') {
            _startPolling(filePath, savedTaskId);
          }
        }
      }

      final savedText = prefs.getString('transcription_text_$fileId');
      if (savedText != null) {
        audioTexts[filePath] = savedText;
      }

      if (savedText != null && savedText.isNotEmpty) {
        expandedCards[filePath] = prefs.getBool('expanded_$fileId') ?? false;
      }
    }
  }

  Future<void> _preloadDurations() async {
    await Future.wait(
      audioFiles.map((file) => _loadSingleDuration(file)),
      eagerError: false,
    );
  }

  Future<void> _loadSingleDuration(FileSystemEntity file) async {
    try {
      final duration = await _getAudioDuration(file.path);
      audioDurations[file.path] = duration;
    } catch (e) {
      debugPrint('Duration error for ${file.path}: $e');
    }
  }

  Future<Duration?> _getAudioDuration(String path) async {
    try {
      final player = ja.AudioPlayer();
      await player.setFilePath(path);
      final duration = player.duration;
      await player.dispose();
      return duration;
    } catch (e) {
      debugPrint('Error getting duration for $path: $e');
      return null;
    }
  }

  String getFileSize(File file) {
    try {
      final bytes = file.lengthSync();
      const kb = 1024;
      const mb = 1048576;

      if (bytes < kb) return '$bytes B';
      if (bytes < mb) return '${(bytes / kb).toStringAsFixed(2)} KB';
      return '${(bytes / mb).toStringAsFixed(2)} MB';
    } catch (e) {
      return 'Unknown';
    }
  }

  void openAudioPlayer(String path) {
    final file = File(path);
    final fileName = file.path.split('/').last;
    final duration = audioDurations[path];
    final transcriptionText = audioTexts[path] ?? '';
    Map<String, dynamic>? transcriptionData;

    // Try to parse transcription text as JSON
    if (transcriptionText.isNotEmpty) {
      try {
        transcriptionData = jsonDecode(transcriptionText);
      } catch (e) {
        debugPrint('Error parsing transcription for $path: $e');
        transcriptionData = null;
      }
    }

    Get.to(
      () => AudioPlayerView(),
      arguments: {
        'audioPath': path,
        'fileName': fileName,
        'duration': duration,
        'transcription': transcriptionData ?? transcriptionText,
      },
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AudioPlayerController());
      }),
    );
  }

  Future<void> deleteAudio(File file, int index) async {
    final confirmed = await AlertService.showIOSConfirmation(
      context: Get.context!,
      title: 'Delete Recording?',
      message:
          'Are you sure you want to delete this recording? This action cannot be undone.',
      confirmText: 'Delete',
      cancelText: 'Cancel',
      isDestructive: true,
    );

    if (!confirmed) return;

    try {
      final filePath = file.path;
      _stopPolling(filePath);
      await _clearFileState(filePath);
      await file.delete();
      _removeFileFromState(filePath, index);
      _showSuccessAlert(
        'Recording Deleted',
        'Recording has been deleted successfully.',
      );
    } catch (e) {
      _showErrorAlert(
        'Delete Error',
        'Failed to delete recording: ${e.toString()}',
      );
    }
  }

  void _removeFileFromState(String path, int index) {
    audioFiles.removeAt(index);
    audioDurations.remove(path);
    audioTexts.remove(path);
    uploadProgress.remove(path);
    uploadStatus.remove(path);
    transcriptionProgress.remove(path);
    transcriptionStatus.remove(path);
    fileS3Keys.remove(path);
    fileTaskIds.remove(path);
    expandedCards.remove(path);
    processedFiles.remove(path);
  }

  String formatDuration(Duration? duration) {
    if (duration == null) return '--:--';

    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));

    if (duration.inHours > 0) {
      final hours = twoDigits(duration.inHours);
      return "$hours:$minutes:$seconds";
    }
    return "$minutes:$seconds";
  }

  // ========== AUTOMATIC PROCESSING METHODS ==========

  Future<void> startAutomaticProcessing(
    File file, {
    String? targetLanguage,
  }) async {
    final path = file.path;

    if (isFileProcessed(path)) {
      _showInfoAlert(
        "Already Processed",
        "This file has already been processed.",
      );
      return;
    }

    currentFile.value = path;
    resetProcessingUI();

    try {
      isProcessing.value = true;

      // Step 1: Upload file
      await _uploadFileStep(file);

      // Step 2: Start transcription processing
      await _transcriptionStep(file);

      // Step 3: Wait for transcription completion
      await _waitForTranscriptionCompletion(path);

      // Step 4: Get final transcription
      await _getFinalTranscriptionStep(path);

      // Step 5: Automatically translate summary if target language is provided
      if (targetLanguage != null && targetLanguage.isNotEmpty) {
        await _translateSummaryStep(path, targetLanguage);
      }

      // Step 6: Mark as processed and show completion
      markFileAsProcessed(path);
      autoRefreshAfterProcessing();
      // _showCompletionSuccess();
    } catch (e) {
      _showErrorAlert("Processing Failed", e.toString());
    } finally {
      isProcessing.value = false;
      currentStepProgress.value = 0.0;
    }
  }

  Future<void> _translateSummaryStep(
    String filePath,
    String targetLanguage,
  ) async {
    currentProcessingStep.value = 'Translating Summary to Local Language';
    currentStepProgress.value = 0.0;

    try {
      // Get the current transcription data
      final transcriptionData = getTranscriptionData(filePath);
      final englishSummary = transcriptionData?['summary_en']?.toString() ?? '';

      if (englishSummary.isEmpty) {
        print('No English summary found for translation');
        summaryTranslationDone.value = true; // Mark as done even if no summary
        currentStepProgress.value = 1.0;
        return;
      }

      // Get the stored taskId for this file
      final taskId = fileTaskIds[filePath];

      if (taskId == null || taskId.isEmpty) {
        print('No Task ID found for translation');
        summaryTranslationDone.value = true; // Mark as done
        currentStepProgress.value = 1.0;
        return;
      }

      print('📦 Translating summary using taskId: $taskId');
      print('🌐 Target language: $targetLanguage');

      // Call the translation API
      final url = Uri.parse('$_apiBaseUrl/translate-summary');
      final body = {
        "task_id": taskId,
        "en_summary": englishSummary,
        "target_language": targetLanguage,
      };

      print('📤 Translation request body: $body');

      final response = await http.post(
        url,
        headers: _jsonHeaders,
        body: jsonEncode(body),
      );

      print('📥 Translation response: ${response.statusCode}');
      print('📥 Translation response body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(response.body);
        final msgCode = jsonResp['msg_code'];

        if (msgCode == 200) {
          final translatedSummary = jsonResp['translated_summary'] ?? '';

          // Update the stored transcription data with translated summary
          if (transcriptionData != null) {
            transcriptionData['summary_translated'] = translatedSummary;
            audioTexts[filePath] = jsonEncode(transcriptionData);
            await _saveTranscriptionText(filePath, audioTexts[filePath]!);

            // Update processing state
            summaryTranslationDone.value = true;
            currentStepProgress.value = 1.0;

            print('✅ Summary translated successfully!');
          }
        } else {
          print('❌ Translation failed: ${jsonResp['msg']}');
          // Still mark as done to continue flow
          summaryTranslationDone.value = true;
          currentStepProgress.value = 1.0;
        }
      } else {
        print('❌ Translation API error: ${response.statusCode}');
        // Still mark as done to continue flow
        summaryTranslationDone.value = true;
        currentStepProgress.value = 1.0;
      }
    } catch (e) {
      print('❌ Error in summary translation: $e');
      // Still mark as done to continue flow (don't block the process)
      summaryTranslationDone.value = true;
      currentStepProgress.value = 1.0;
    }
  }

  Future<void> _getFinalTranscriptionStep(String filePath) async {
    currentProcessingStep.value = 'Finalizing Transcription';
    currentStepProgress.value = 0.0;

    final taskId = fileTaskIds[filePath];
    if (taskId == null) {
      throw Exception("No task ID found for final transcription");
    }

    try {
      final resultUrl = Uri.parse('$_apiBaseUrl/result/$taskId');
      final resultResponse = await http.get(resultUrl);

      if (resultResponse.statusCode == 200) {
        final resultJson = jsonDecode(resultResponse.body);
        final msgCode = resultJson['msg_code'];

        if (msgCode == 200) {
          final completeResult = jsonEncode(resultJson);
          audioTexts[filePath] = completeResult;
          await _saveTranscriptionText(filePath, completeResult);

          expandedCards[filePath] = true;
          await _saveExpandedState(filePath, true);

          transcriptionProgress[filePath] = 1.0;
          transcriptionStatus[filePath] = "COMPLETED";
          await _saveTranscriptionState(filePath, "COMPLETED", 1.0);

          summaryGenerationDone.value = true;
          // Don't set summaryToSourceDone here - it will be set in translation step
          currentStepProgress.value =
              0.5; // Half done, translation will complete

          // _showStepSuccess('Final transcription received!');
        } else {
          throw Exception("Result API returned error: ${resultJson['msg']}");
        }
      } else {
        throw Exception(
          "Result API failed with status: ${resultResponse.statusCode}",
        );
      }
    } catch (e) {
      throw Exception('Final transcription failed: $e');
    }
  }

  // Update resetProcessingUI to include summary translation
  void resetProcessingUI() {
    transcriptionDone.value = false;
    transliterationDone.value = false;
    translationDone.value = false;
    summaryGenerationDone.value = false;
    summaryTranslationDone.value = false;
    currentProcessingStep.value = '';
    currentStepProgress.value = 0.0;
  }

  Future<void> _uploadFileStep(File file) async {
    final path = file.path;
    currentProcessingStep.value = 'Uploading File';
    currentStepProgress.value = 0.0;

    try {
      final s3Key = await _getPresignedUrlAndUpload(file);
      fileS3Keys[path] = s3Key;
      await _saveFileS3Key(path, s3Key);
      uploadStatus[path] = 'done';
      uploadProgress[path] = 1.0;
      transcriptionDone.value = true;
      currentStepProgress.value = 1.0;

      // _showStepSuccess('File uploaded successfully!');
    } catch (e) {
      throw Exception('File upload failed: $e');
    }
  }

  Future<void> _transcriptionStep(File file) async {
    final path = file.path;
    currentProcessingStep.value = 'Starting Transcription';
    currentStepProgress.value = 0.0;

    try {
      final s3Key = fileS3Keys[path];
      if (s3Key == null || s3Key.isEmpty) {
        throw Exception("No S3 key found for this file.");
      }

      final body = {
        "s3_key": s3Key,
        "meeting_date": "2025-09-10",
        "source_language": "hi",
        ..._authData,
        "meeting_type_id": "7",
        "duration": (audioDurations[path] ?? Duration.zero).inSeconds,
        "meeting_title": "Automatic Processing Meeting",
      };

      final url = Uri.parse('$_apiBaseUrl/start-processing');
      final response = await http.post(
        url,
        headers: _jsonHeaders,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(response.body);
        final msgCode = jsonResp['msg_code'];
        final taskId = jsonResp['task_id'];

        if (msgCode == 200 && taskId != null) {
          fileTaskIds[path] = taskId;
          await _saveFileTaskId(path, taskId);

          transcriptionProgress[path] = 0.0;
          transcriptionStatus[path] = "TRANSCRIBING";
          await _saveTranscriptionState(path, "TRANSCRIBING", 0.0);

          transliterationDone.value = true;
          currentStepProgress.value = 1.0;
          // _showStepSuccess('Transcription started successfully!');
        } else {
          throw Exception("Unexpected response: $jsonResp");
        }
      } else {
        throw Exception(
          "Processing failed: ${response.statusCode} - ${response.body}",
        );
      }
    } catch (e) {
      throw Exception('Transcription start failed: $e');
    }
  }

  Future<void> _waitForTranscriptionCompletion(String filePath) async {
    currentProcessingStep.value = 'Transcribing Audio';
    currentStepProgress.value = 0.0;

    final taskId = fileTaskIds[filePath];
    if (taskId == null) {
      throw Exception("No task ID found for transcription");
    }

    bool isCompleted = false;
    const int maxAttempts = 60; // 5 minutes maximum (5 seconds * 60)
    int attempts = 0;

    while (!isCompleted && attempts < maxAttempts) {
      await Future.delayed(const Duration(seconds: 5));
      isCompleted = await getTranscribeStatus(taskId, filePath);
      attempts++;

      final progress = (attempts / maxAttempts) * 0.8;
      currentStepProgress.value = progress;
      transcriptionProgress[filePath] = progress;

      if (isCompleted) {
        translationDone.value = true;
        currentStepProgress.value = 1.0;
        // _showStepSuccess('Transcription completed!');
        break;
      }
    }

    if (!isCompleted) {
      throw Exception("Transcription timeout after 5 minutes");
    }
  }

  void resetAllStatus() {
    transcriptionDone.value = false;
    transliterationDone.value = false;
    translationDone.value = false;
    summaryGenerationDone.value = false;
    summaryToSourceDone.value = false;
    currentProcessingStep.value = '';
    currentStepProgress.value = 0.0;
  }

  void _showStepSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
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

  Future<void> uploadAudio(File file) async {
    final path = file.path;
    _setUploadState(path, 'uploading', 0.0);

    try {
      final s3Key = await _getPresignedUrlAndUpload(file);
      fileS3Keys[path] = s3Key;
      await _saveFileS3Key(path, s3Key);
      _setUploadState(path, 'done', 1.0);
      _showSuccessAlert("Upload Complete", "File uploaded successfully.");
    } catch (e) {
      _setUploadState(path, 'error', 0.0);
      _showErrorAlert("Upload Failed", e.toString());
    }
  }

  Future<String> _getPresignedUrlAndUpload(File file) async {
    final presignUrl = Uri.parse('$_apiBaseUrl/generate-presigned-url');
    final fileName = file.path.split('/').last;

    final presignResponse = await http.post(
      presignUrl,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"file_name": fileName, ..._authData}),
    );

    if (presignResponse.statusCode != 200) {
      throw Exception("Failed to get presigned URL: ${presignResponse.body}");
    }

    final jsonResponse = jsonDecode(presignResponse.body);
    final msgCode = jsonResponse['msg_code'];
    final presignedUrl = jsonResponse['presigned_url'];
    final s3Key = jsonResponse['s3_key'];

    if (msgCode != 200 || presignedUrl == null) {
      throw Exception(
        jsonResponse['msg'] ?? "Failed to generate presigned URL",
      );
    }

    await _uploadToPresignedUrl(file, presignedUrl);
    return s3Key;
  }

  Future<void> _uploadToPresignedUrl(File file, String presignedUrl) async {
    final path = file.path;
    final fileLength = await file.length();
    int bytesSent = 0;

    final request = http.Request('PUT', Uri.parse(presignedUrl))
      ..headers['Content-Type'] = _getMimeType(file.path);

    final stream = file.openRead().transform(
      StreamTransformer.fromHandlers(
        handleData: (chunk, sink) {
          bytesSent += chunk.length;
          final progress = bytesSent / fileLength;
          uploadProgress[path] = progress;
          currentStepProgress.value = progress;
          sink.add(chunk);
        },
      ),
    );

    final allBytes = await stream
        .cast<List<int>>()
        .expand((chunk) => chunk)
        .toList();
    request.bodyBytes = allBytes;

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        "Upload failed: ${response.statusCode} - ${response.body}",
      );
    }
  }

  void _startPolling(String filePath, String taskId) {
    _stopPolling(filePath);

    final timer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      final isDone = await getTranscribeStatus(taskId, filePath);
      if (isDone) {
        timer.cancel();
        _pollingTimers.remove(filePath);
      }
    });

    _pollingTimers[filePath] = timer;
  }

  void _stopPolling(String filePath) {
    final timer = _pollingTimers[filePath];
    if (timer != null) {
      timer.cancel();
      _pollingTimers.remove(filePath);
    }
  }

  Future<bool> getTranscribeStatus(String taskId, String filePath) async {
    try {
      final url = Uri.parse('$_apiBaseUrl/status/$taskId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(response.body);
        final msgCode = jsonResp['msg_code'];
        final status = jsonResp['status']?.toString() ?? "unknown";
        final progress = (jsonResp['progress'] ?? 0).toDouble();

        if (msgCode == 200) {
          final progressDecimal = progress / 100.0;
          transcriptionProgress[filePath] = progressDecimal;
          transcriptionStatus[filePath] = status;

          currentStepProgress.value = progressDecimal;

          await _saveTranscriptionState(filePath, status, progressDecimal);

          if (status == "COMPLETED") {
            return true;
          } else if (status == "FAILED") {
            final errorMessage =
                jsonResp['error_message']?.toString() ?? 'Unknown error';
            throw Exception("Transcription Failed: $errorMessage");
          } else if (status == "cancelled") {
            transcriptionProgress[filePath] = 0.0;
            transcriptionStatus[filePath] = "idle";
            await _saveTranscriptionState(filePath, "idle", 0.0);
            return true;
          }
        } else {
          throw Exception("Status Check Failed: ${jsonResp['msg']}");
        }
      } else {
        throw Exception("Status API failed: ${response.statusCode}");
      }
    } catch (e) {
      print('Error in getTranscribeStatus: $e');
      throw e;
    }
    return false;
  }

  Future<void> _saveFileS3Key(String filePath, String s3Key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('s3_key_${_getFileIdentifier(filePath)}', s3Key);
  }

  Future<void> _saveFileTaskId(String filePath, String taskId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('task_id_${_getFileIdentifier(filePath)}', taskId);
  }

  Future<void> _saveTranscriptionState(
    String filePath,
    String status,
    double progress,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final fileId = _getFileIdentifier(filePath);
    await prefs.setString('transcription_status_$fileId', status);
    await prefs.setDouble('transcription_progress_$fileId', progress);
  }

  Future<void> _saveTranscriptionText(String filePath, String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'transcription_text_${_getFileIdentifier(filePath)}',
      text,
    );
  }

  Future<void> _saveExpandedState(String filePath, bool isExpanded) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('expanded_${_getFileIdentifier(filePath)}', isExpanded);
  }

  Future<void> _clearFileState(String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final fileId = _getFileIdentifier(filePath);

    await prefs.remove('s3_key_$fileId');
    await prefs.remove('task_id_$fileId');
    await prefs.remove('transcription_status_$fileId');
    await prefs.remove('transcription_progress_$fileId');
    await prefs.remove('transcription_text_$fileId');
    await prefs.remove('expanded_$fileId');
  }

  String _getFileIdentifier(String filePath) {
    final file = File(filePath);
    final stat = file.statSync();
    return '${file.path.split('/').last}_${stat.size}';
  }

  void _setUploadState(String path, String status, double progress) {
    uploadStatus[path] = status;
    uploadProgress[path] = progress;
  }

  String _getMimeType(String path) {
    final extension = path.split('.').last.toLowerCase();
    final mimeTypes = {
      'mp3': 'audio/mpeg',
      'm4a': 'audio/mp4',
      'wav': 'audio/wav',
      'mp4': 'video/mp4',
      'pdf': 'application/pdf',
    };
    return mimeTypes[extension] ?? 'application/octet-stream';
  }

  Map<String, String> get _jsonHeaders => {'Content-Type': 'application/json'};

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
      onConfirm: () => update(),
    );
  }

  Future<void> retryUpload(File file) => uploadAudio(file);

  Map<String, dynamic>? getTranscriptionData(String filePath) {
    final transcriptionData = audioTexts[filePath];
    if (transcriptionData == null || transcriptionData.isEmpty) {
      return null;
    }

    try {
      return jsonDecode(transcriptionData);
    } catch (e) {
      print('Error parsing transcription data for $filePath: $e');
      return null;
    }
  }

  bool hasCompleteTranscription(String filePath) {
    final data = getTranscriptionData(filePath);
    if (data == null) return false;

    final hasOriginal =
        data['original_transcript'] != null &&
        data['original_transcript'].toString().isNotEmpty;
    final hasTranslated =
        data['translated_transcript_en'] != null &&
        data['translated_transcript_en'].toString().isNotEmpty;
    final hasSummary =
        data['summary_en'] != null && data['summary_en'].toString().isNotEmpty;

    return hasOriginal || hasTranslated || hasSummary;
  }

  // Add this method for editing English translation
  void navigateToEditTranslation(String filePath, String englishTranslation) {
    Get.to(
      () => EditTranslationScreen(
        filePath: filePath,
        englishTranslation: englishTranslation,
        taskId: fileTaskIds[filePath] ?? '',
      ),
    );
  }

  RxBool summaryTranslationDone = false.obs;

  // Reset it when starting new processing
  void resetProcessingStates() {
    transcriptionDone.value = false;
    transliterationDone.value = false;
    translationDone.value = false;
    summaryGenerationDone.value = false;
    summaryTranslationDone.value = false; // Add this line
    isAllCompleted.value = false;
  }

  Future<void> translateMeetingSummary({
    required String filePath,
    required String englishSummary,
    required String targetLanguage,
  }) async {
    final url = Uri.parse('$_apiBaseUrl/translate-summary');

    try {
      isProcessing.value = true;
      currentProcessingStep.value = 'Translating Summary to Local Language';
      currentStepProgress.value = 0.0;

      // Get the stored taskId for this file
      final taskId = fileTaskIds[filePath];

      if (taskId == null || taskId.isEmpty) {
        _showErrorAlert("Error", "No Task ID found for this file.");
        return;
      }

      print('📦 Using stored taskId: $taskId');

      final body = {
        "task_id": taskId,
        "en_summary": englishSummary,
        "target_language": targetLanguage,
      };
      log("Translating summary body: $targetLanguage :: $body");

      final response = await http.post(
        url,
        headers: _jsonHeaders,
        body: jsonEncode(body),
      );

      log("Translate Summary Response: ${response.statusCode}");
      log("Translate Summary Body: ${response.body}");

      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(response.body);
        final msgCode = jsonResp['msg_code'];

        if (msgCode == 200) {
          final translatedSummary = jsonResp['translated_summary'] ?? '';

          // Update the stored transcription data with translated summary
          final currentData = getTranscriptionData(filePath) ?? {};
          currentData['summary_translated'] = translatedSummary;
          audioTexts[filePath] = jsonEncode(currentData);
          await _saveTranscriptionText(filePath, audioTexts[filePath]!);

          // Update processing state
          summaryTranslationDone.value = true;
          currentStepProgress.value = 1.0;

          // Show success message
          // _showStepSuccess('Summary translated successfully!');

          // Refresh UI
          update();
          Get.to(
            () => TranslatedSummaryView(
              englishSummary: englishSummary,
              translatedSummary: translatedSummary,
              targetLanguage: targetLanguage,
            ),
          );
        } else {
          throw Exception(jsonResp['msg'] ?? "Translation failed.");
        }
      } else {
        throw Exception(
          "API Error: ${response.statusCode} - ${response.reasonPhrase}",
        );
      }
    } catch (e) {
      log("Error in translateMeetingSummary: $e");
      _showErrorAlert("Translation Error", e.toString());
    } finally {
      isProcessing.value = false;
      currentProcessingStep.value = '';
      currentStepProgress.value = 0.0;
    }
  }
}
