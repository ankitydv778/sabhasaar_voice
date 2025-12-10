import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'audio_player_controller.dart';

class AudioPlayerView extends GetView<AudioPlayerController> {
  final TextEditingController _textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: _buildAppBar(),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Audio Info Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF4A80B0), Color(0xFF3A70A0)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.audiotrack,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.fileName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        controller.formatDuration(
                          controller.totalDuration.value,
                        ),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                /// Audio Player Controls
                Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.white,
                  child: Column(
                    children: [
                      // Progress Bar
                      Slider(
                        value: controller.sliderValue,
                        min: 0.0,
                        max: 1.0,
                        onChanged: controller.seekAudio,
                        activeColor: const Color(0xFF4A80B0),
                        inactiveColor: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            controller.formatDuration(
                              controller.position.value,
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            controller.formatDuration(
                              controller.totalDuration.value,
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Control Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Speed Control
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: IconButton(
                              icon: Text(
                                '${controller.playbackSpeed.value}x',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4A80B0),
                                ),
                              ),
                              onPressed: controller.changePlaybackSpeed,
                              tooltip: 'Playback Speed',
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Rewind 10s
                          IconButton(
                            icon: Icon(
                              Icons.replay_10,
                              color: Colors.grey.shade700,
                              size: 30,
                            ),
                            onPressed: controller.seekBackward,
                            tooltip: 'Rewind 10 seconds',
                          ),
                          const SizedBox(width: 20),

                          // Play/Pause
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF4A80B0),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.3),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: IconButton(
                              icon: Icon(
                                controller.isPlaying.value
                                    ? Icons.pause
                                    : Icons.play_arrow,
                                color: Colors.white,
                                size: 36,
                              ),
                              onPressed: controller.playPauseAudio,
                              tooltip: controller.isPlaying.value
                                  ? 'Pause'
                                  : 'Play',
                            ),
                          ),
                          const SizedBox(width: 20),

                          // Forward 10s
                          IconButton(
                            icon: Icon(
                              Icons.forward_10,
                              color: Colors.grey.shade700,
                              size: 30,
                            ),
                            onPressed: controller.seekForward,
                            tooltip: 'Forward 10 seconds',
                          ),
                          const SizedBox(width: 16),

                          // Display Mode Toggle
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.switch_left,
                                color: Color(0xFF4A80B0),
                              ),
                              onPressed: controller.toggleDisplayMode,
                              tooltip: 'Switch View',
                            ),
                          ),
                        ],
                      ),

                      // // Display Mode Indicator
                      // const SizedBox(height: 16),
                      // Container(
                      //   padding: const EdgeInsets.symmetric(
                      //     horizontal: 16,
                      //     vertical: 6,
                      //   ),
                      //   decoration: BoxDecoration(
                      //     color: Colors.blue.shade50,
                      //     borderRadius: BorderRadius.circular(20),
                      //   ),
                      //   child: Row(
                      //     mainAxisSize: MainAxisSize.min,
                      //     children: [
                      //       Icon(
                      //         Icons.text_fields,
                      //         size: 14,
                      //         color: Colors.blue.shade700,
                      //       ),
                      //       const SizedBox(width: 6),
                      //       Text(
                      //         'Viewing: ${controller.displayModeName}',
                      //         style: TextStyle(
                      //           fontSize: 12,
                      //           color: Colors.blue.shade700,
                      //           fontWeight: FontWeight.w500,
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                    ],
                  ),
                ),

                /// Transcription Section
                // _buildTranscriptionSection(),
              ],
            ),
          ),
        );
      }),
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

  // Widget _buildTranscriptionSection() {
  //   return Container(
  //     padding: const EdgeInsets.all(20),
  //     color: Colors.grey.shade50,
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         // Header
  //         Row(
  //           children: [
  //             Icon(Icons.transcribe, color: Colors.blue.shade700),
  //             const SizedBox(width: 8),
  //             Text(
  //               'Transcription',
  //               style: TextStyle(
  //                 fontSize: 18,
  //                 fontWeight: FontWeight.bold,
  //                 color: Colors.blue.shade700,
  //               ),
  //             ),
  //             const Spacer(),
  //             Obx(
  //               () => Container(
  //                 padding: const EdgeInsets.symmetric(
  //                   horizontal: 12,
  //                   vertical: 6,
  //                 ),
  //                 decoration: BoxDecoration(
  //                   color: controller.displayMode == 0
  //                       ? Colors.blue.shade100
  //                       : controller.displayMode == 1
  //                       ? Colors.green.shade100
  //                       : Colors.purple.shade100,
  //                   borderRadius: BorderRadius.circular(16),
  //                 ),
  //                 child: Row(
  //                   children: [
  //                     Icon(
  //                       controller.displayMode == 0
  //                           ? Icons.language
  //                           : controller.displayMode == 1
  //                           ? Icons.translate
  //                           : Icons.summarize,
  //                       size: 14,
  //                       color: controller.displayMode == 0
  //                           ? Colors.blue.shade700
  //                           : controller.displayMode == 1
  //                           ? Colors.green.shade700
  //                           : Colors.purple.shade700,
  //                     ),
  //                     const SizedBox(width: 6),
  //                     Text(
  //                       controller.displayModeName,
  //                       style: TextStyle(
  //                         fontSize: 12,
  //                         color: controller.displayMode == 0
  //                             ? Colors.blue.shade700
  //                             : controller.displayMode == 1
  //                             ? Colors.green.shade700
  //                             : Colors.purple.shade700,
  //                         fontWeight: FontWeight.w600,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //         const SizedBox(height: 16),

  //         // Transcription Content
  //         Obx(
  //           () => controller.isEditingText.value
  //               ? _buildTextEditor()
  //               : _buildTranscriptionDisplay(),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildTextEditor() {
    // Initialize text controller with current display text
    _textController.text = controller.displayText;

    return Column(
      children: [
        TextField(
          controller: _textController,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: 'Edit transcription...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () {
                controller.toggleTextEditing();
                _textController.clear();
              },
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: () {
                if (_textController.text.isNotEmpty) {
                  // Update the appropriate text based on display mode
                  switch (controller.displayMode.value) {
                    case 0:
                      controller.originalTranscript.value =
                          _textController.text;
                      break;
                    case 1:
                      controller.translatedTranscript.value =
                          _textController.text;
                      break;
                    case 2:
                      controller.summary.value = _textController.text;
                      break;
                  }
                  controller.toggleTextEditing();
                  Get.snackbar(
                    'Success',
                    'Transcription updated',
                    backgroundColor: Colors.green,
                    colorText: Colors.white,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A80B0),
              ),
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTranscriptionDisplay() {
    final text = controller.displayText;

    if (text.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            Icon(Icons.text_snippet, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'No transcription available',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              controller.displayMode.value == 1
                  ? 'English translation is not available'
                  : controller.displayMode.value == 2
                  ? 'Summary is not available'
                  : 'Original transcript is not available',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: controller.displayMode == 0
              ? Colors.blue.shade200
              : controller.displayMode == 1
              ? Colors.green.shade200
              : Colors.purple.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${controller.displayModeName} View',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: controller.displayMode == 0
                        ? Colors.blue.shade700
                        : controller.displayMode == 1
                        ? Colors.green.shade700
                        : Colors.purple.shade700,
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.edit,
                      size: 18,
                      color: Colors.grey.shade600,
                    ),
                    onPressed: controller.toggleTextEditing,
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.copy,
                      size: 18,
                      color: Colors.grey.shade600,
                    ),
                    onPressed: () {
                      // Implement copy to clipboard
                    },
                    tooltip: 'Copy',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          SelectableText(
            text,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
