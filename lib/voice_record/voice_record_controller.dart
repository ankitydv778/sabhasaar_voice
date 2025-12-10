import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../utils/alert_utils.dart';
import '../recording_list/recording_list_controller.dart';
import '../home/home_controller.dart';

class VoiceRecordController extends GetxController {
  final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();

  var isRecording = false.obs;
  var isRecorderReady = false.obs;
  var isPaused = false.obs;
  var currentPath = ''.obs;
  var recordingDuration = Duration.zero.obs;
  var audioLevels = <double>[].obs;

  DateTime? _recordingStartTime;
  Timer? _timer;
  Timer? _audioWaveTimer;
  final Random _random = Random();

  @override
  void onInit() {
    super.onInit();
    _initRecorder();
  }

  Future<void> _initRecorder() async {
    try {
      await _requestPermissions();
      await _audioRecorder.openRecorder();
      if (Platform.isAndroid) {
        await _audioRecorder.setSubscriptionDuration(
          Duration(milliseconds: 200),
        );
      }
      isRecorderReady.value = true;
    } catch (e) {
      print('Error initializing recorder: $e');
      _showErrorAlert(
        'Initialization Error',
        'Failed to initialize recorder: $e',
      );
    }
  }

  Future<void> _requestPermissions() async {
    await Permission.microphone.request();
    if (Platform.isAndroid) {
      await Permission.storage.request();
      try {
        await Permission.manageExternalStorage.request();
      } catch (_) {}
    } else {
      await Permission.photos.request();
    }
  }

  Future<void> startRecording() async {
    try {
      if (!isRecorderReady.value) {
        _showInfoAlert(
          'Recorder Not Ready',
          'Recorder not ready yet. Please wait for initialization.',
        );
        return;
      }

      final hasPermission = await Permission.microphone.isGranted;
      if (!hasPermission) {
        _showErrorAlert(
          'Permission Required',
          'Microphone permission is required to record audio.',
        );
        return;
      }

      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final path = '${directory.path}/recording_$timestamp.m4a';

      await _audioRecorder.startRecorder(toFile: path, codec: Codec.aacMP4);

      isRecording.value = true;
      isPaused.value = false;
      currentPath.value = path;
      _recordingStartTime = DateTime.now();
      recordingDuration.value = Duration.zero;
      audioLevels.value = List.generate(50, (index) => 0.0);

      _startTimer();
      _startAudioWaveAnimation();
    } catch (e) {
      print('Error starting recording: $e');
      _showErrorAlert('Recording Error', 'Failed to start recording: $e');
    }
  }

  Future<void> pauseRecording() async {
    try {
      if (!isRecording.value || isPaused.value) return;
      await _audioRecorder.pauseRecorder();
      isPaused.value = true;
      _stopTimer();
      _stopAudioWaveAnimation();
      _showInfoAlert('Recording Paused', 'Recording has been paused.');
    } catch (e) {
      print('Error pausing: $e');
      _showErrorAlert('Pause Error', 'Failed to pause recording: $e');
    }
  }

  Future<void> resumeRecording() async {
    try {
      if (!isRecording.value || !isPaused.value) return;
      await _audioRecorder.resumeRecorder();
      isPaused.value = false;
      _recordingStartTime = DateTime.now().subtract(recordingDuration.value);
      _startTimer();
      _startAudioWaveAnimation();
      _showSuccessAlert('Recording Resumed', 'Recording has been resumed.');
    } catch (e) {
      print('Error resuming: $e');
      _showErrorAlert('Resume Error', 'Failed to resume recording: $e');
    }
  }

  Future<void> stopRecording({bool navigateToList = true}) async {
    try {
      final path = await _audioRecorder.stopRecorder();
      _stopTimer();
      _stopAudioWaveAnimation();
      isRecording.value = false;
      isPaused.value = false;
      recordingDuration.value = Duration.zero;
      audioLevels.value = [];

      if (path != null) {
        // Refresh the audio list
        await Get.find<AudioListController>().loadAudioFiles();
        currentPath.value = '';

        if (navigateToList) {
          // Navigate to recordings tab
          Get.find<HomeController>().changeTab(1);
          Get.snackbar(
            'Recording Saved',
            'Recording has been saved successfully.',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
          );
        } else {
          _showSuccessAlert(
            'Recording Saved',
            'Recording has been saved successfully.',
          );
        }
      }
    } catch (e) {
      print('Error stopping: $e');
      _showErrorAlert('Stop Error', 'Failed to stop recording: $e');
    }
  }

  void _startTimer() {
    _stopTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isRecording.value && !isPaused.value) {
        if (_recordingStartTime != null) {
          recordingDuration.value = DateTime.now().difference(
            _recordingStartTime!,
          );
        }
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _startAudioWaveAnimation() {
    _stopAudioWaveAnimation();
    _audioWaveTimer = Timer.periodic(const Duration(milliseconds: 100), (
      timer,
    ) {
      if (isRecording.value && !isPaused.value) {
        final newLevels = <double>[];
        for (int i = 0; i < audioLevels.length; i++) {
          double baseLevel = _random.nextDouble() * 0.8 + 0.2;
          double variation =
              sin(i * 0.3 + DateTime.now().millisecondsSinceEpoch * 0.01) * 0.3;
          newLevels.add((baseLevel + variation).clamp(0.1, 1.0));
        }
        audioLevels.value = newLevels;
      }
    });
  }

  void _stopAudioWaveAnimation() {
    _audioWaveTimer?.cancel();
    _audioWaveTimer = null;
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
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
    _stopTimer();
    _stopAudioWaveAnimation();
    try {
      _audioRecorder.closeRecorder();
    } catch (_) {}
    super.onClose();
  }
}
// import 'dart:async';
// import 'dart:io';
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:flutter_sound/flutter_sound.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:intl/intl.dart';
// import '../utils/alert_utils.dart';
// import '../recording_list/recording_list_controller.dart';

// class VoiceRecordController extends GetxController {
//   final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();

//   var isRecording = false.obs;
//   var isRecorderReady = false.obs;
//   var isPaused = false.obs;
//   var currentPath = ''.obs;
//   var recordingDuration = Duration.zero.obs;
//   var audioLevels = <double>[].obs;

//   DateTime? _recordingStartTime;
//   Timer? _timer;
//   Timer? _audioWaveTimer;
//   final Random _random = Random();

//   @override
//   void onInit() {
//     super.onInit();
//     _initRecorder();
//   }

//   Future<void> _initRecorder() async {
//     try {
//       await _requestPermissions();
//       await _audioRecorder.openRecorder();
//       if (Platform.isAndroid) {
//         await _audioRecorder.setSubscriptionDuration(
//           Duration(milliseconds: 200),
//         );
//       }
//       isRecorderReady.value = true;
//     } catch (e) {
//       print('Error initializing recorder: $e');
//       _showErrorAlert(
//         'Initialization Error',
//         'Failed to initialize recorder: $e',
//       );
//     }
//   }

//   Future<void> _requestPermissions() async {
//     await Permission.microphone.request();
//     if (Platform.isAndroid) {
//       await Permission.storage.request();
//       try {
//         await Permission.manageExternalStorage.request();
//       } catch (_) {}
//     } else {
//       await Permission.photos.request();
//     }
//   }

//   Future<void> startRecording() async {
//     try {
//       if (!isRecorderReady.value) {
//         _showInfoAlert(
//           'Recorder Not Ready',
//           'Recorder not ready yet. Please wait for initialization.',
//         );
//         return;
//       }

//       final hasPermission = await Permission.microphone.isGranted;
//       if (!hasPermission) {
//         _showErrorAlert(
//           'Permission Required',
//           'Microphone permission is required to record audio.',
//         );
//         return;
//       }

//       final directory = await getApplicationDocumentsDirectory();
//       final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
//       final path = '${directory.path}/recording_$timestamp.m4a';

//       await _audioRecorder.startRecorder(toFile: path, codec: Codec.aacMP4);

//       isRecording.value = true;
//       isPaused.value = false;
//       currentPath.value = path;
//       _recordingStartTime = DateTime.now();
//       recordingDuration.value = Duration.zero;
//       audioLevels.value = List.generate(50, (index) => 0.0);

//       _startTimer();
//       _startAudioWaveAnimation();
//     } catch (e) {
//       print('Error starting recording: $e');
//       _showErrorAlert('Recording Error', 'Failed to start recording: $e');
//     }
//   }

//   Future<void> pauseRecording() async {
//     try {
//       if (!isRecording.value || isPaused.value) return;
//       await _audioRecorder.pauseRecorder();
//       isPaused.value = true;
//       _stopTimer();
//       _stopAudioWaveAnimation();
//       _showInfoAlert('Recording Paused', 'Recording has been paused.');
//     } catch (e) {
//       print('Error pausing: $e');
//       _showErrorAlert('Pause Error', 'Failed to pause recording: $e');
//     }
//   }

//   Future<void> resumeRecording() async {
//     try {
//       if (!isRecording.value || !isPaused.value) return;
//       await _audioRecorder.resumeRecorder();
//       isPaused.value = false;
//       _recordingStartTime = DateTime.now().subtract(recordingDuration.value);
//       _startTimer();
//       _startAudioWaveAnimation();
//       _showSuccessAlert('Recording Resumed', 'Recording has been resumed.');
//     } catch (e) {
//       print('Error resuming: $e');
//       _showErrorAlert('Resume Error', 'Failed to resume recording: $e');
//     }
//   }

//   Future<void> stopRecording({bool navigateToList = true}) async {
//     try {
//       final path = await _audioRecorder.stopRecorder();
//       _stopTimer();
//       _stopAudioWaveAnimation();
//       isRecording.value = false;
//       isPaused.value = false;
//       recordingDuration.value = Duration.zero;
//       audioLevels.value = [];

//       if (path != null) {
//         // Refresh the audio list
//         Get.find<AudioListController>().loadAudioFiles();
//         currentPath.value = '';

//         if (navigateToList) {
//           // Navigate back to previous screen (which should be the list)
//           Get.back();
//         } else {
//           _showSuccessAlertWithCallback(
//             'Recording Saved',
//             'Recording has been saved successfully.',
//           );
//         }
//       }
//     } catch (e) {
//       print('Error stopping: $e');
//       _showErrorAlert('Stop Error', 'Failed to stop recording: $e');
//     }
//   }

//   void _startTimer() {
//     _stopTimer();
//     _timer = Timer.periodic(Duration(seconds: 1), (timer) {
//       if (isRecording.value && !isPaused.value) {
//         if (_recordingStartTime != null) {
//           recordingDuration.value = DateTime.now().difference(
//             _recordingStartTime!,
//           );
//         }
//       }
//     });
//   }

//   void _stopTimer() {
//     _timer?.cancel();
//     _timer = null;
//   }

//   void _startAudioWaveAnimation() {
//     _stopAudioWaveAnimation();
//     _audioWaveTimer = Timer.periodic(Duration(milliseconds: 100), (timer) {
//       if (isRecording.value && !isPaused.value) {
//         final newLevels = <double>[];
//         for (int i = 0; i < audioLevels.length; i++) {
//           double baseLevel = _random.nextDouble() * 0.8 + 0.2;
//           double variation =
//               sin(i * 0.3 + DateTime.now().millisecondsSinceEpoch * 0.01) * 0.3;
//           newLevels.add((baseLevel + variation).clamp(0.1, 1.0));
//         }
//         audioLevels.value = newLevels;
//       }
//     });
//   }

//   void _stopAudioWaveAnimation() {
//     _audioWaveTimer?.cancel();
//     _audioWaveTimer = null;
//   }

//   String formatDuration(Duration duration) {
//     String twoDigits(int n) => n.toString().padLeft(2, "0");
//     String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
//     String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
//     return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
//   }

//   // Alert helper methods
//   void _showErrorAlert(String title, String message) {
//     AlertService.showIOSAlert(
//       context: Get.context!,
//       title: title,
//       message: message,
//       confirmText: 'OK',
//     );
//   }

//   void _showSuccessAlert(String title, String message) {
//     AlertService.showIOSAlert(
//       context: Get.context!,
//       title: title,
//       message: message,
//       confirmText: 'OK',
//     );
//   }

//   void _showSuccessAlertWithCallback(String title, String message) {
//     AlertService.showIOSAlert(
//       context: Get.context!,
//       title: title,
//       message: message,
//       confirmText: 'OK',
//       onConfirm: () {
//         // Optional: Any action after success
//       },
//     );
//   }

//   void _showInfoAlert(String title, String message) {
//     AlertService.showIOSAlert(
//       context: Get.context!,
//       title: title,
//       message: message,
//       confirmText: 'OK',
//     );
//   }

//   @override
//   void onClose() {
//     _stopTimer();
//     _stopAudioWaveAnimation();
//     try {
//       _audioRecorder.closeRecorder();
//     } catch (_) {}
//     super.onClose();
//   }
// }

// // import 'dart:async';
// // import 'dart:io';
// // import 'dart:math';
// // import 'package:flutter/material.dart';
// // import 'package:get/get.dart';
// // import 'package:flutter_sound/flutter_sound.dart';
// // import 'package:permission_handler/permission_handler.dart';
// // import 'package:path_provider/path_provider.dart';
// // import 'package:intl/intl.dart';
// // import '../utils/alert_utils.dart';

// //   class VoiceRecordController extends GetxController {
// //   final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();

// //   var isRecording = false.obs;
// //   var isRecorderReady = false.obs;
// //   var isPaused = false.obs;
// //   var currentPath = ''.obs;
// //   var recordingDuration = Duration.zero.obs;
// //   var audioLevels = <double>[].obs;

// //   DateTime? _recordingStartTime;
// //   Timer? _timer;
// //   Timer? _audioWaveTimer;
// //   final Random _random = Random();

// //   @override
// //   void onInit() {
// //     super.onInit();
// //     _initRecorder();
// //   }

// //   Future<void> _initRecorder() async {
// //     try {
// //       await _requestPermissions();
// //       await _audioRecorder.openRecorder();
// //       if (Platform.isAndroid) {
// //         await _audioRecorder.setSubscriptionDuration(
// //           Duration(milliseconds: 200),
// //         );
// //       }
// //       isRecorderReady.value = true;
// //     } catch (e) {
// //       print('Error initializing recorder: $e');
// //       _showErrorAlert(
// //         'Initialization Error',
// //         'Failed to initialize recorder: $e',
// //       );
// //     }
// //   }

// //   Future<void> _requestPermissions() async {
// //     await Permission.microphone.request();
// //     if (Platform.isAndroid) {
// //       await Permission.storage.request();
// //       try {
// //         await Permission.manageExternalStorage.request();
// //       } catch (_) {}
// //     } else {
// //       await Permission.photos.request();
// //     }
// //   }

// //   Future<void> startRecording() async {
// //     try {
// //       if (!isRecorderReady.value) {
// //         _showInfoAlert(
// //           'Recorder Not Ready',
// //           'Recorder not ready yet. Please wait for initialization.',
// //         );
// //         return;
// //       }

// //       final hasPermission = await Permission.microphone.isGranted;
// //       if (!hasPermission) {
// //         _showErrorAlert(
// //           'Permission Required',
// //           'Microphone permission is required to record audio.',
// //         );
// //         return;
// //       }

// //       // final directory = await getApplicationDocumentsDirectory();
// //       // final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
// //       // final path = '${directory.path}/recording_$timestamp.aac';

// //       final directory = await getApplicationDocumentsDirectory();
// //       final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
// //       final path = '${directory.path}/recording_$timestamp.m4a';

// //       await _audioRecorder.startRecorder(
// //         toFile: path,
// //         codec: Codec.aacMP4, // Use Codec.mp3 for mp3 format
// //       );

// //       // await _audioRecorder.startRecorder(toFile: path, codec: Codec.aacADTS);

// //       isRecording.value = true;
// //       isPaused.value = false;
// //       currentPath.value = path;
// //       _recordingStartTime = DateTime.now();
// //       recordingDuration.value = Duration.zero;
// //       audioLevels.value = List.generate(50, (index) => 0.0);

// //       _startTimer();
// //       _startAudioWaveAnimation();
// //     } catch (e) {
// //       print('Error starting recording: $e');
// //       _showErrorAlert('Recording Error', 'Failed to start recording: $e');
// //     }
// //   }

// //   Future<void> pauseRecording() async {
// //     try {
// //       if (!isRecording.value || isPaused.value) return;
// //       await _audioRecorder.pauseRecorder();
// //       isPaused.value = true;
// //       _stopTimer();
// //       _stopAudioWaveAnimation();
// //       _showInfoAlert('Recording Paused', 'Recording has been paused.');
// //     } catch (e) {
// //       print('Error pausing: $e');
// //       _showErrorAlert('Pause Error', 'Failed to pause recording: $e');
// //     }
// //   }

// //   Future<void> resumeRecording() async {
// //     try {
// //       if (!isRecording.value || !isPaused.value) return;
// //       await _audioRecorder.resumeRecorder();
// //       isPaused.value = false;
// //       _recordingStartTime = DateTime.now().subtract(recordingDuration.value);
// //       _startTimer();
// //       _startAudioWaveAnimation();
// //       _showSuccessAlert('Recording Resumed', 'Recording has been resumed.');
// //     } catch (e) {
// //       print('Error resuming: $e');
// //       _showErrorAlert('Resume Error', 'Failed to resume recording: $e');
// //     }
// //   }

// //   Future<void> stopRecording() async {
// //     try {
// //       final path = await _audioRecorder.stopRecorder();
// //       _stopTimer();
// //       _stopAudioWaveAnimation();
// //       isRecording.value = false;
// //       isPaused.value = false;
// //       currentPath.value = '';
// //       recordingDuration.value = Duration.zero;
// //       audioLevels.value = [];

// //       if (path != null) {
// //         // Navigate to AudioListView after successful recording
// //        // Get.find<HomeController>().changeTab(1); // Switch to recordings tab
// //         _showSuccessAlertWithCallback(
// //           'Recording Saved',
// //           'Recording has been saved successfully.',
// //         );
// //       }
// //     } catch (e) {
// //       print('Error stopping: $e');
// //       _showErrorAlert('Stop Error', 'Failed to stop recording: $e');
// //     }
// //   }

// //   void _startTimer() {
// //     _stopTimer();
// //     _timer = Timer.periodic(Duration(seconds: 1), (timer) {
// //       if (isRecording.value && !isPaused.value) {
// //         if (_recordingStartTime != null) {
// //           recordingDuration.value = DateTime.now().difference(
// //             _recordingStartTime!,
// //           );
// //         }
// //       }
// //     });
// //   }

// //   void _stopTimer() {
// //     _timer?.cancel();
// //     _timer = null;
// //   }

// //   void _startAudioWaveAnimation() {
// //     _stopAudioWaveAnimation();
// //     _audioWaveTimer = Timer.periodic(Duration(milliseconds: 100), (timer) {
// //       if (isRecording.value && !isPaused.value) {
// //         final newLevels = <double>[];
// //         for (int i = 0; i < audioLevels.length; i++) {
// //           double baseLevel = _random.nextDouble() * 0.8 + 0.2;
// //           double variation =
// //               sin(i * 0.3 + DateTime.now().millisecondsSinceEpoch * 0.01) * 0.3;
// //           newLevels.add((baseLevel + variation).clamp(0.1, 1.0));
// //         }
// //         audioLevels.value = newLevels;
// //       }
// //     });
// //   }

// //   void _stopAudioWaveAnimation() {
// //     _audioWaveTimer?.cancel();
// //     _audioWaveTimer = null;
// //   }

// //   String formatDuration(Duration duration) {
// //     String twoDigits(int n) => n.toString().padLeft(2, "0");
// //     String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
// //     String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
// //     return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
// //   }

// //   // Alert helper methods
// //   void _showErrorAlert(String title, String message) {
// //     AlertService.showIOSAlert(
// //       context: Get.context!,
// //       title: title,
// //       message: message,
// //       confirmText: 'OK',
// //     );
// //   }

// //   void _showSuccessAlert(String title, String message) {
// //     AlertService.showIOSAlert(
// //       context: Get.context!,
// //       title: title,
// //       message: message,
// //       confirmText: 'OK',
// //     );
// //   }

// //   void _showSuccessAlertWithCallback(String title, String message) {
// //     AlertService.showIOSAlert(
// //       context: Get.context!,
// //       title: title,
// //       message: message,
// //       confirmText: 'OK',
// //       onConfirm: () {
// //         // Refresh audio list after successful recording
// //        // Get.find<AudioListController>().loadAudioFiles();
// //       },
// //     );
// //   }

// //   void _showInfoAlert(String title, String message) {
// //     AlertService.showIOSAlert(
// //       context: Get.context!,
// //       title: title,
// //       message: message,
// //       confirmText: 'OK',
// //     );
// //   }

// //   @override
// //   void onClose() {
// //     _stopTimer();
// //     _stopAudioWaveAnimation();
// //     try {
// //       _audioRecorder.closeRecorder();
// //     } catch (_) {}
// //     super.onClose();
// //   }
// // }
