import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:sabhasaar/voice_record/voice_record_controller.dart';

class RecordingView extends StatefulWidget {
  final String selectedLanguage;

  const RecordingView({super.key, required this.selectedLanguage});

  @override
  State<RecordingView> createState() => _RecordingViewState();
}

class _RecordingViewState extends State<RecordingView> {
  final VoiceRecordController controller = Get.find<VoiceRecordController>();
  String? _currentLanguage;

  @override
  void initState() {
    super.initState();
    _currentLanguage = widget.selectedLanguage;
  }

  void _changeLanguage() async {
    final languages = [
      'English',
      'Hindi',
      'Tamil',
      'Telugu',
      'Bengali',
      'Marathi',
      'Gujarati',
      'Kannada',
      'Malayalam',
      'Punjabi',
    ];

    final selected = await showDialog<String>(
      context: Get.context!,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Change Recording Language',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: languages.map((language) {
                  return RadioListTile<String>(
                    title: Text(language),
                    value: language,
                    groupValue: _currentLanguage,
                    onChanged: (value) {
                      Navigator.pop(context, value);
                    },
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        _currentLanguage = selected;
      });

      // Get.snackbar(
      //   'Language Changed',
      //   'Recording language set to $selected',
      //   backgroundColor: Colors.blue,
      //   colorText: Colors.white,
      //   duration: const Duration(seconds: 2),
      // );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          /// Language Selection Header
          InkWell(
            onTap: _changeLanguage,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.translate_sharp,
                    color: Colors.blue.shade700,
                    size: 22,
                  ),

                  const SizedBox(width: 10),

                  const Text(
                    "Selected Language",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Monospace',
                      color: Colors.blue,
                    ),
                  ),

                  const Spacer(),

                  /// Selected language button
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.green.shade600,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _currentLanguage ?? widget.selectedLanguage,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Monospace',
                            color: Colors.green.shade700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.green.shade700,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// Main Content
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                /// Visualizer Section
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 25),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Obx(
                        () => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: controller.isRecording.value ? 160 : 140,
                          height: controller.isRecording.value ? 160 : 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: controller.isRecording.value
                                ? Colors.blue.withOpacity(0.1)
                                : Colors.transparent,
                            border: Border.all(
                              color: controller.isRecording.value
                                  ? Colors.blue.shade300
                                  : Colors.blue.shade100,
                              width: controller.isRecording.value ? 3 : 2,
                            ),
                          ),
                        ),
                      ),
                      const Icon(Icons.mic, size: 48, color: Color(0xFF4A80B0)),
                    ],
                  ),
                ),

                /// Timer Display
                Obx(
                  () => Text(
                    controller.formatDuration(
                      controller.recordingDuration.value,
                    ),
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Monospace',
                      color: Colors.black87,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                /// Audio Wave Visualizer
                _buildAudioWaveVisualizer(),
                const SizedBox(height: 40),
                // const Spacer(),

                /// Status Info
                Obx(
                  () =>
                      controller.isRecording.value &&
                          controller.currentPath.value.isNotEmpty
                      ? Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.blue[100]!),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.radio_button_checked,
                                size: 16,
                                color: Colors.blue[700],
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Recording in progress...',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.blue[800],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.red,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'LIVE',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.red.shade800,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      : Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.info,
                                size: 16,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Ready to record in $_currentLanguage',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                ),

                const SizedBox(height: 32),

                /// Control Buttons
                _buildControlButtons(),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xff4983B7),
      elevation: 0,
      leadingWidth: 46,

      leading: Builder(
        builder: (context) {
          return IconButton(
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
          );
        },
      ),

      centerTitle: true, // This ensures the title is centered

      title: Container(
        width: double.infinity,
        child: Row(
          mainAxisAlignment:
              MainAxisAlignment.start, // Center asll items horizontally
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 30),
            // Emblem
            Image.asset(
              'assets/emblem_logo.png',
              height: 42,
              width: 42,
              color: Colors.white,
            ),

            // First Logo
            Image.asset(
              'assets/headernewlogo.png',
              height:
                  kToolbarHeight - 12, // Slightly smaller for better proportion
              fit: BoxFit.contain,
            ),

            // Second Logo with Version
            Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/logo_2.png',
                  height: kToolbarHeight - 20,
                  fit: BoxFit.contain,
                ),
                Positioned(
                  top: 2,
                  right: 2,
                  child: Text(
                    '0.0.1',
                    style: TextStyle(
                      fontSize: 8,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      // Optional: Add some spacing if needed
      titleSpacing: 0,
    );
  }

  /// Audio Wave Visualizer
  Widget _buildAudioWaveVisualizer() {
    return Obx(() {
      if (!controller.isRecording.value || controller.audioLevels.isEmpty) {
        return Container(
          height: 60,
          width: MediaQuery.of(context).size.width * 0.80,
          alignment: Alignment.center,
          child: Text(
            'Audio levels will appear when recording',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        );
      }

      return Container(
        height: 60,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: controller.audioLevels.map((level) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              width: 3,
              height: level * 20,
              margin: const EdgeInsets.symmetric(horizontal: 0.5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.blue.shade300,
                    Colors.blue,
                    Colors.blue.shade700,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(1.5),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  /// Control Buttons
  Widget _buildControlButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          /// Pause/Resume Button
          Obx(
            () => controller.isRecording.value
                ? _buildControlButton(
                    icon: controller.isPaused.value
                        ? Icons.play_arrow
                        : Icons.pause,
                    color: Colors.orange,
                    onTap: controller.isPaused.value
                        ? controller.resumeRecording
                        : controller.pauseRecording,
                    isActive: controller.isRecording.value,
                    label: controller.isPaused.value ? 'Resume' : 'Pause',
                    tooltip: controller.isPaused.value
                        ? 'Resume Recording'
                        : 'Pause Recording',
                  )
                : _buildControlButton(
                    icon: Icons.pause,
                    color: Colors.grey,
                    onTap: null,
                    isActive: false,
                    label: 'Pause',
                    tooltip: 'Recording not started',
                  ),
          ),

          const SizedBox(width: 32),

          /// Start/Stop Button
          Obx(
            () => _buildControlButton(
              icon: controller.isRecording.value ? Icons.stop : Icons.mic,
              color: controller.isRecording.value
                  ? Colors.red
                  : const Color(0xFF4A80B0),
              onTap: controller.isRecording.value
                  ? controller.stopRecording
                  : controller.startRecording,
              isActive: true,
              isRecording: controller.isRecording.value,
              label: controller.isRecording.value ? 'Stop' : 'Record',
              tooltip: controller.isRecording.value
                  ? 'Stop Recording'
                  : 'Start Recording',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required Color color,
    required VoidCallback? onTap,
    required bool isActive,
    bool isRecording = false,
    required String label,
    required String tooltip,
  }) {
    return Column(
      children: [
        Tooltip(
          message: tooltip,
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isRecording ? color.withOpacity(0.1) : Colors.transparent,
              border: Border.all(
                color: isActive ? color : Colors.grey[300]!,
                width: 2,
              ),
              boxShadow: isRecording
                  ? [
                      BoxShadow(
                        color: color.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ]
                  : [],
            ),
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                borderRadius: BorderRadius.circular(35),
                onTap: onTap,
                child: Center(
                  child: Icon(
                    icon,
                    size: 32,
                    color: isActive ? color : Colors.grey[300],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isActive ? color : Colors.grey[400],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'package:sabhasaar/voice_record/voice_record_controller.dart';

// class RecordingView extends StatelessWidget {
//   final String selectedLanguage;

//   RecordingView({super.key, required this.selectedLanguage});

//   final VoiceRecordController controller = Get.find<VoiceRecordController>();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF4A80B0),
//         elevation: 0,
//         titleSpacing: 0,
//         automaticallyImplyLeading: false,
//         title: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 12.0),
//           child: Row(
//             children: [
//               GestureDetector(
//                 onTap: () => Get.back(),
//                 child: const Icon(Icons.arrow_back, color: Colors.white),
//               ),
//               const SizedBox(width: 10),
//               const Text(
//                 "Panchayat NIRNAY",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                   height: 1.1,
//                   fontSize: 16,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),

//       body: Column(
//         children: [
//           /// Header Section
//           Container(
//             padding: const EdgeInsets.all(16),
//             color: Colors.grey[50],
//             child: Column(
//               children: [
//                 const SizedBox(height: 8),
//                 const Text(
//                   'Voice Recorder',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.w700,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   selectedLanguage,
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.red,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           /// Main Content
//           Expanded(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 /// Visualizer Section
//                 Container(
//                   padding: const EdgeInsets.symmetric(vertical: 32),
//                   child: Stack(
//                     alignment: Alignment.center,
//                     children: [
//                       SvgPicture.asset(
//                         "assets/voice_rec_icon.svg",
//                         width: 140,
//                         height: 140,
//                         color: Colors.blue.withOpacity(0.3),
//                       ),
//                       Obx(
//                         () => AnimatedContainer(
//                           duration: Duration(milliseconds: 200),
//                           width: controller.isRecording.value ? 160 : 140,
//                           height: controller.isRecording.value ? 160 : 140,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             color: controller.isRecording.value
//                                 ? Colors.blue.withOpacity(0.1)
//                                 : Colors.transparent,
//                           ),
//                         ),
//                       ),
//                       const Icon(Icons.mic, size: 48, color: Color(0xFF4A80B0)),
//                     ],
//                   ),
//                 ),

//                 /// Timer Display
//                 Obx(
//                   () => Text(
//                     controller.formatDuration(
//                       controller.recordingDuration.value,
//                     ),
//                     style: const TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.w600,
//                       fontFamily: 'Monospace',
//                       color: Colors.black87,
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 24),

//                 /// Audio Wave Visualizer
//                 _buildAudioWaveVisualizer(),

//                 const Spacer(),

//                 /// Status Info
//                 Obx(
//                   () =>
//                       controller.isRecording.value &&
//                           controller.currentPath.value.isNotEmpty
//                       ? Container(
//                           margin: const EdgeInsets.symmetric(horizontal: 20),
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: Colors.blue[50],
//                             borderRadius: BorderRadius.circular(10),
//                             border: Border.all(color: Colors.blue[100]!),
//                           ),
//                           child: Row(
//                             children: [
//                               Icon(
//                                 Icons.info_outline,
//                                 size: 16,
//                                 color: Colors.blue[700],
//                               ),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: Text(
//                                   'Recording: ${controller.currentPath.value.split('/').last}',
//                                   overflow: TextOverflow.ellipsis,
//                                   style: TextStyle(
//                                     fontSize: 12,
//                                     color: Colors.blue[800],
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         )
//                       : Container(
//                           margin: const EdgeInsets.symmetric(horizontal: 20),
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: Colors.grey[50],
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(
//                                 Icons.info,
//                                 size: 16,
//                                 color: Colors.grey[600],
//                               ),
//                               const SizedBox(width: 8),
//                               Text(
//                                 'Ready to record',
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   color: Colors.grey[700],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                 ),

//                 const SizedBox(height: 32),

//                 /// Control Buttons
//                 _buildControlButtons(),

//                 const SizedBox(height: 32),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// Audio Wave Visualizer
//   Widget _buildAudioWaveVisualizer() {
//     return Obx(() {
//       if (!controller.isRecording.value || controller.audioLevels.isEmpty) {
//         return Container(
//           height: 60,
//           width: 200,
//           alignment: Alignment.center,
//           child: Text(
//             'Audio levels will appear here',
//             style: TextStyle(color: Colors.grey[600]),
//           ),
//         );
//       }

//       return Container(
//         height: 60,
//         margin: const EdgeInsets.symmetric(horizontal: 20),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: controller.audioLevels.map((level) {
//             return AnimatedContainer(
//               duration: Duration(milliseconds: 100),
//               width: 3,
//               height: level * 20,
//               margin: const EdgeInsets.symmetric(horizontal: 0.5),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     Colors.blue.shade300,
//                     Colors.blue,
//                     Colors.blue.shade700,
//                   ],
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                 ),
//                 borderRadius: BorderRadius.circular(1.5),
//               ),
//             );
//           }).toList(),
//         ),
//       );
//     });
//   }

//   /// Control Buttons
//   Widget _buildControlButtons() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 32),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           /// Pause/Resume Button
//           Obx(
//             () => controller.isRecording.value
//                 ? _buildControlButton(
//                     icon: controller.isPaused.value
//                         ? Icons.play_arrow
//                         : Icons.pause,
//                     color: Colors.orange,
//                     onTap: controller.isPaused.value
//                         ? controller.resumeRecording
//                         : controller.pauseRecording,
//                     isActive: controller.isRecording.value,
//                     label: controller.isPaused.value ? 'Resume' : 'Pause',
//                   )
//                 : _buildControlButton(
//                     icon: Icons.pause,
//                     color: Colors.grey,
//                     onTap: null,
//                     isActive: false,
//                     label: 'Pause',
//                   ),
//           ),

//           const SizedBox(width: 32),

//           /// Start/Stop Button
//           Obx(
//             () => _buildControlButton(
//               icon: controller.isRecording.value ? Icons.stop : Icons.mic,
//               color: controller.isRecording.value ? Colors.red : Colors.green,
//               onTap: controller.isRecording.value
//                   ? controller.stopRecording
//                   : controller.startRecording,
//               isActive: true,
//               isRecording: controller.isRecording.value,
//               label: controller.isRecording.value ? 'Stop' : 'Record',
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildControlButton({
//     required IconData icon,
//     required Color color,
//     required VoidCallback? onTap,
//     required bool isActive,
//     bool isRecording = false,
//     required String label,
//   }) {
//     return Column(
//       children: [
//         Container(
//           width: 70,
//           height: 70,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             color: isRecording ? color.withOpacity(0.1) : Colors.transparent,
//             border: Border.all(
//               color: isActive ? color : Colors.grey[300]!,
//               width: 2,
//             ),
//             boxShadow: isRecording
//                 ? [
//                     BoxShadow(
//                       color: color.withOpacity(0.3),
//                       blurRadius: 10,
//                       spreadRadius: 2,
//                     ),
//                   ]
//                 : [],
//           ),
//           child: Material(
//             color: Colors.transparent,
//             shape: CircleBorder(),
//             child: InkWell(
//               borderRadius: BorderRadius.circular(35),
//               onTap: onTap,
//               child: Center(
//                 child: Icon(
//                   icon,
//                   size: 32,
//                   color: isActive ? color : Colors.grey[300],
//                 ),
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(height: 8),
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 12,
//             color: isActive ? color : Colors.grey[400],
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ],
//     );
//   }
// }

// // import 'package:flutter/material.dart';
// // import 'package:flutter_svg/flutter_svg.dart';
// // import 'package:get/get.dart';
// // import 'package:sabhasaar/voice_record/voice_record_controller.dart';

// // class RecordingView extends StatelessWidget {
// //   final String selectedLanguage;

// //   RecordingView({super.key, required this.selectedLanguage});

// //   final VoiceRecordController controller = Get.put(
// //     VoiceRecordController(),
// //   ); // FIX ADDED

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         backgroundColor: const Color(0xFF4A80B0),
// //         elevation: 0,
// //         titleSpacing: 0,
// //         automaticallyImplyLeading: false,
// //         title: Padding(
// //           padding: const EdgeInsets.symmetric(horizontal: 12.0),
// //           child: Row(
// //             children: [
// //               GestureDetector(
// //                 onTap: () => Get.back(),
// //                 child: const Icon(Icons.arrow_back, color: Colors.white),
// //               ),
// //               const SizedBox(width: 10),
// //               const Text(
// //                 "Panchayat NIRNAY",
// //                 style: TextStyle(
// //                   color: Colors.white,
// //                   fontWeight: FontWeight.bold,
// //                   height: 1.1,
// //                   fontSize: 16,
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),

// //       body: Column(
// //         mainAxisAlignment: MainAxisAlignment.start,
// //         children: [
// //           Expanded(
// //             flex: 2,
// //             child: Column(
// //               children: [
// //                 SizedBox(height: 16),
// //                 Text(
// //                   'Voice Recorder',
// //                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
// //                 ),
// //                 Text(
// //                   selectedLanguage,
// //                   style: TextStyle(
// //                     fontSize: 20,
// //                     fontWeight: FontWeight.w700,
// //                     color: Colors.red,
// //                   ),
// //                 ),
// //                 SizedBox(height: 24),
// //                 Container(
// //                   padding: EdgeInsets.all(26),
// //                   child: Stack(
// //                     children: [
// //                       Center(
// //                         child: SvgPicture.asset(
// //                           "assets/voice_rec_icon.svg",
// //                           width: 120,
// //                           height: 120,
// //                         ),
// //                       ),
// //                       const Positioned(
// //                         left: 0,
// //                         right: 0,
// //                         top: 0,
// //                         bottom: 0,
// //                         child: Center(child: Icon(Icons.mic, size: 44)),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 SizedBox(height: 18),
// //                 Obx(
// //                   () => Text(
// //                     controller.formatDuration(
// //                       controller.recordingDuration.value,
// //                     ),
// //                     style: TextStyle(
// //                       fontSize: 20,
// //                       fontWeight: FontWeight.w600,
// //                       fontFamily: 'Monospace',
// //                     ),
// //                   ),
// //                 ),
// //                 _buildAudioWaveVisualizer(),
// //               ],
// //             ),
// //           ),
// //           Expanded(
// //             child: Column(
// //               children: [
// //                 SizedBox(height: 22),
// //                 _buildControlButtons(),
// //                 SizedBox(height: 18),
// //                 Obx(
// //                   () =>
// //                       controller.isRecording.value &&
// //                           controller.currentPath.value.isNotEmpty
// //                       ? Container(
// //                           padding: EdgeInsets.all(12),
// //                           decoration: BoxDecoration(
// //                             color: Colors.grey[100],
// //                             borderRadius: BorderRadius.circular(10),
// //                           ),
// //                           child: Row(
// //                             mainAxisSize: MainAxisSize.min,
// //                             children: [
// //                               Icon(
// //                                 Icons.info_outline,
// //                                 size: 16,
// //                                 color: Colors.grey[700],
// //                               ),
// //                               SizedBox(width: 8),
// //                               Flexible(
// //                                 child: Text(
// //                                   'File: ${controller.currentPath.value.split('/').last}',
// //                                   overflow: TextOverflow.ellipsis,
// //                                 ),
// //                               ),
// //                             ],
// //                           ),
// //                         )
// //                       : SizedBox.shrink(),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   /// ---------- WAVE VISUALIZER ----------
// //   Widget _buildAudioWaveVisualizer() {
// //     return Obx(() {
// //       if (!controller.isRecording.value || controller.audioLevels.isEmpty) {
// //         return SizedBox.shrink();
// //       }

// //       return Container(
// //         height: 60,
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: controller.audioLevels.map((level) {
// //             return AnimatedContainer(
// //               duration: Duration(milliseconds: 100),
// //               width: 4,
// //               height: level * 20,
// //               margin: EdgeInsets.symmetric(horizontal: 1),
// //               decoration: BoxDecoration(
// //                 gradient: LinearGradient(
// //                   colors: [
// //                     Colors.blue.shade300,
// //                     Colors.blue,
// //                     Colors.blue.shade700,
// //                   ],
// //                   begin: Alignment.topCenter,
// //                   end: Alignment.bottomCenter,
// //                 ),
// //                 borderRadius: BorderRadius.circular(2),
// //               ),
// //             );
// //           }).toList(),
// //         ),
// //       );
// //     });
// //   }

// //   /// ---------- CONTROL BUTTONS ----------
// //   Widget _buildControlButtons() {
// //     return Row(
// //       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// //       children: [
// //         /// START | STOP BUTTON
// //         Container(
// //           height: 50,
// //           decoration: BoxDecoration(
// //             borderRadius: BorderRadius.circular(50),
// //             border: Border.all(color: Colors.grey.shade200, width: 2),
// //           ),
// //           child: InkWell(
// //             borderRadius: BorderRadius.circular(50),
// //             onTap: () {
// //               controller.isRecording.value
// //                   ? controller.stopRecording()
// //                   : controller.startRecording();
// //             },
// //             child: Obx(
// //               () => controller.isRecording.value
// //                   ? Center(
// //                       child: Padding(
// //                         padding: const EdgeInsets.all(8.0),
// //                         child: Icon(Icons.stop, size: 30, color: Colors.red),
// //                       ),
// //                     )
// //                   : Center(
// //                       child: SvgPicture.asset(
// //                         "assets/start_rec_icon.svg",
// //                         width: 45,
// //                         height: 45,
// //                       ),
// //                     ),
// //             ),
// //           ),
// //         ),

// //         SizedBox(width: 12),

// //         /// PAUSE | RESUME BUTTON
// //         Container(
// //           height: 50,
// //           decoration: BoxDecoration(
// //             borderRadius: BorderRadius.circular(50),
// //             border: Border.all(color: Colors.grey.shade200, width: 2),
// //           ),
// //           child: InkWell(
// //             borderRadius: BorderRadius.circular(50),
// //             onTap: () {
// //               if (controller.isRecording.value) {
// //                 controller.isPaused.value
// //                     ? controller.resumeRecording()
// //                     : controller.pauseRecording();
// //               }
// //             },
// //             child: Obx(
// //               () => Padding(
// //                 padding: const EdgeInsets.all(8.0),
// //                 child: controller.isPaused.value
// //                     ? Icon(Icons.play_arrow, size: 30, color: Colors.red)
// //                     : Icon(
// //                         Icons.pause,
// //                         size: 30,
// //                         color: controller.isRecording.value
// //                             ? Colors.red
// //                             : Colors.grey.shade300,
// //                       ),
// //               ),
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }
