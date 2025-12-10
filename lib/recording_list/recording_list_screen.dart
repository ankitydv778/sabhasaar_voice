import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:sabhasaar/recording_list/recording_list_controller.dart';

class AudioListView extends StatefulWidget {
  final String selectedLanguage;
  final String selectedlanCode;

  const AudioListView({
    super.key,
    required this.selectedLanguage,
    required this.selectedlanCode,
  });

  @override
  State<AudioListView> createState() => _AudioListViewState();
}

class _AudioListViewState extends State<AudioListView> {
  final RefreshController _refreshController = RefreshController();
  final AudioListController controller = Get.find<AudioListController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadAudioFiles();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody());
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

      centerTitle: true,
      title: Container(
        width: double.infinity,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(width: 30),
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
              height: kToolbarHeight - 12,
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
      titleSpacing: 0,
    );
  }

  Widget _buildBody() {
    return Obx(() {
      if (controller.isLoading.value && controller.audioFiles.isEmpty) {
        return _buildLoadingState();
      }

      return SmartRefresher(
        controller: _refreshController,
        onRefresh: _onRefresh,
        enablePullDown: true,
        header: ClassicHeader(
          idleText: 'Pull down to refresh',
          releaseText: 'Release to refresh',
          refreshingText: 'Refreshing...',
          completeText: 'Refresh complete',
          failedText: 'Refresh failed',
          height: 60,
        ),
        child: controller.audioFiles.isEmpty
            ? _buildEmptyState()
            : _buildAudioList(),
      );
    });
  }

  void _onRefresh() async {
    await controller.loadAudioFiles();
    _refreshController.refreshCompleted();
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Loading recordings...',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.audiotrack, size: 100, color: Colors.grey.shade400),
            const SizedBox(height: 24),
            Text(
              'No recordings yet',
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Start recording to see your audio files here',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioList() {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reordered Voice ',
            style: TextStyle(
              fontSize: 19,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey.shade300),
              gradient: const LinearGradient(
                colors: [Color(0xffFDFDFD), Color(0xffE3F2FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _item("Registered on :", "08-12-2025  11:35 AM"),
                const SizedBox(height: 6),

                _item("Type :", "Panchayat-Level Review Meeting", bold: true),
                const SizedBox(height: 6),

                _item("Tittle :", "Meeting [ID: 4779272]"),
                const SizedBox(height: 6),

                _item("Description :", "Training Meeting"),
                const SizedBox(height: 6),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      "Meeting Date / Time :",
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.black87,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.calendar_month,
                      color: Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      "09/12/2025 - 05:30 PM",
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: ListView.builder(
              itemCount: controller.audioFiles.length,
              itemBuilder: (context, index) {
                final file = File(controller.audioFiles[index].path);
                final duration = controller.audioDurations[file.path];
                return _buildAudioItem(index, file, duration);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioItem(int index, File file, Duration? duration) {
    final stat = file.statSync();
    final fileName = file.path.split('/').last;
    final hasTranscription =
        controller.audioTexts[file.path]?.isNotEmpty == true;
    final isFileProcessed = controller.isFileProcessed(file.path);
    final transcriptionData = controller.getTranscriptionData(file.path);
    final englishTranslation =
        transcriptionData?['translated_transcript_en']?.toString() ?? '';
    final englishSummary = transcriptionData?['summary_en']?.toString() ?? '';
    final translatedSummary =
        transcriptionData?['summary_translated']?.toString() ?? '';

    return Obx(() {
      final isExpanded = controller.expandedCards[file.path] ?? false;
      final isProcessing = controller.isProcessing.value;
      final isCurrentFile = controller.currentFile.value == file.path;
      final allCompleted = controller.isAllCompleted.value;

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: isFileProcessed
                ? Colors.green.shade200
                : Colors.grey.shade200,
            width: isFileProcessed ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            /// Audio File Info
            ListTile(
              contentPadding: const EdgeInsets.all(10),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isFileProcessed
                      ? Colors.green.shade100
                      : Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.audiotrack,
                  color: isFileProcessed ? Colors.green : Colors.blue,
                ),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          fileName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isFileProcessed
                                ? Colors.green.shade800
                                : Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isFileProcessed)
                        Container(
                          margin: const EdgeInsets.only(left: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Completed',
                            style: TextStyle(
                              fontSize: 9,
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _buildInfoChip(
                        Icons.schedule,
                        controller.formatDuration(duration),
                        Colors.blueGrey,
                      ),
                      const SizedBox(width: 8),
                      _buildInfoChip(
                        Icons.storage,
                        controller.getFileSize(file),
                        Colors.blueGrey,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 12,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${DateFormat('MMM dd, yyyy - HH:mm').format(stat.modified)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: InkWell(
                onTap: () => controller.openAudioPlayer(file.path),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.grey.shade300),
                    gradient: const LinearGradient(
                      colors: [Color(0xffFDFDFD), Color(0xffFDFDFD)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xff00000040),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xff4983B7),
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Icon(Icons.play_arrow, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),

            /// Transcription Section
            if (hasTranscription)
              _buildTranscriptionSection(
                file,
                isExpanded,
                englishTranslation,
                englishSummary,
                translatedSummary,
              ),

            /// Processing Section
            _buildProcessingSection(
              file,
              isProcessing,
              isCurrentFile,
              allCompleted,
              englishTranslation,
              englishSummary,
            ),
          ],
        ),
      );
    });
  }

  Widget _item(String title, String value, {bool bold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.black87,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 10,
              color: Colors.black87,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranscriptionSection(
    File file,
    bool isExpanded,
    String englishTranslation,
    String englishSummary,
    String translatedSummary,
  ) {
    return Column(
      children: [
        /// Expand/Collapse Button
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: Colors.grey.shade200)),
          ),
          child: TextButton.icon(
            onPressed: () => controller.toggleExpansion(file.path),
            style: TextButton.styleFrom(
              foregroundColor: Colors.blue,
              padding: const EdgeInsets.all(12),
            ),
            icon: Icon(
              isExpanded ? Icons.expand_less : Icons.expand_more,
              size: 16,
            ),
            label: Text(
              isExpanded ? 'Hide Transcription' : 'Show Transcription',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ),

        /// Transcription Content
        if (isExpanded)
          _buildTranscriptionContent(
            file,
            englishTranslation,
            englishSummary,
            translatedSummary,
          ),
      ],
    );
  }

  Widget _buildTranscriptionContent(
    File file,
    String englishTranslation,
    String englishSummary,
    String translatedSummary,
  ) {
    final transcriptionData = controller.getTranscriptionData(file.path);
    final originalTranscript =
        transcriptionData?['original_transcript']?.toString() ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (originalTranscript.isNotEmpty)
            _buildTranscriptCard(
              'Source Transcript',
              originalTranscript,
              Icons.translate,
              Colors.blue,
            ),
          if (englishTranslation.isNotEmpty) const SizedBox(height: 12),
          if (englishTranslation.isNotEmpty)
            _buildTranscriptCard(
              'English Translation',
              englishTranslation,
              Icons.language,
              Colors.green,
              showEditButton: true,
              onEdit: () {
                controller.navigateToEditTranslation(
                  file.path,
                  englishTranslation,
                );
              },
            ),
          if (englishSummary.isNotEmpty) const SizedBox(height: 12),
          if (englishSummary.isNotEmpty)
            _buildTranscriptCard(
              'Meeting Summary',
              _cleanHtmlSummary(englishSummary),
              Icons.summarize,
              Colors.purple,
            ),
          if (translatedSummary.isNotEmpty) const SizedBox(height: 12),
          if (translatedSummary.isNotEmpty)
            _buildTranscriptCard(
              'Convert to the Local language',
              _cleanHtmlSummary(translatedSummary),
              Icons.translate,
              Colors.amber.shade700,
            ),
          if (englishSummary.isNotEmpty && translatedSummary.isEmpty)
            const SizedBox(height: 12),
          if (englishSummary.isNotEmpty && translatedSummary.isEmpty)
            _buildTranslateButton(file, englishSummary),
        ],
      ),
    );
  }

  Widget _buildTranslateButton(File file, String englishSummary) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          controller.translateMeetingSummary(
            filePath: file.path,
            englishSummary: englishSummary,
            targetLanguage: widget.selectedlanCode,
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.amber.shade700,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
        icon: const Icon(Icons.translate, size: 18),
        label: const Text(
          'Translate Summary to Local Language',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildTranscriptCard(
    String title,
    String content,
    IconData icon,
    Color color, {
    bool showEditButton = false,
    VoidCallback? onEdit,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (showEditButton && onEdit != null)
                  IconButton(
                    icon: Icon(Icons.edit, size: 16, color: color),
                    onPressed: onEdit,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SelectableText(
              content,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingSection(
    File file,
    bool isProcessing,
    bool isCurrentFile,
    bool allCompleted,
    String englishTranslation,
    String englishSummary,
  ) {
    final isFileProcessed = controller.isFileProcessed(file.path);
    final currentStep = controller.currentProcessingStep.value;
    final currentProgress = controller.currentStepProgress.value;
    final transcriptionData = controller.getTranscriptionData(file.path);
    final translatedSummary =
        transcriptionData?['summary_translated']?.toString() ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isFileProcessed
              ? const SizedBox()
              : (isProcessing && isCurrentFile)
              ? _buildProgressStepsWithStatus()
              : const SizedBox(),
          const SizedBox(height: 10),

          /// Current Step Info
          if (isProcessing && isCurrentFile && currentStep.isNotEmpty)
            _buildCurrentStepInfo(currentStep, currentProgress),

          SizedBox(
            width: double.infinity,
            height: 45,
            child: ElevatedButton(
              onPressed: isFileProcessed || (isProcessing && isCurrentFile)
                  ? null
                  : () => controller.startAutomaticProcessing(
                      file,
                      targetLanguage: widget.selectedlanCode,
                    ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isFileProcessed
                    ? Colors.grey
                    : const Color(0xFF035B38),
                disabledBackgroundColor: Colors.grey.shade300,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 2,
              ),
              child: isProcessing && isCurrentFile
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Processing...',
                          style: TextStyle(fontSize: 15, color: Colors.white),
                        ),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.cloud_upload, color: Colors.white),
                        const SizedBox(width: 8),
                        const Text(
                          'Upload Server',
                          style: TextStyle(fontSize: 15, color: Colors.white),
                        ),
                      ],
                    ),
            ),
          ),

          if (allCompleted && isCurrentFile && !isProcessing) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'All processing steps completed successfully!',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Manual Translation Button (only show if translation failed or wasn't done automatically)
          if (isFileProcessed &&
              englishSummary.isNotEmpty &&
              translatedSummary.isEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  controller.translateMeetingSummary(
                    filePath: file.path,
                    englishSummary: englishSummary,
                    targetLanguage: widget.selectedlanCode,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.translate, size: 18),
                label: const Text(
                  'Translate Summary to Local Language',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressStepsWithStatus() {
    return Column(
      children: [
        _buildStepWithStatus(
          'Upload',
          controller.transcriptionDone.value,
          controller.transcriptionDone.value,
        ),
        _buildStepDivider(),
        _buildStepWithStatus(
          'Transcription',
          controller.transliterationDone.value,
          controller.transcriptionDone.value &&
              !controller.transliterationDone.value,
        ),
        _buildStepDivider(),
        _buildStepWithStatus(
          'Translation to English',
          controller.translationDone.value,
          controller.transliterationDone.value &&
              !controller.translationDone.value,
        ),
        _buildStepDivider(),
        _buildStepWithStatus(
          'Summary Generated',
          controller.summaryGenerationDone.value,
          controller.translationDone.value &&
              !controller.summaryGenerationDone.value,
        ),
        _buildStepDivider(),
        _buildStepWithStatus(
          'Summary Translated to Local Language',
          controller.summaryTranslationDone.value,
          controller.summaryGenerationDone.value &&
              !controller.summaryTranslationDone.value,
        ),
      ],
    );
  }

  Widget _buildStepWithStatus(String label, bool completed, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: completed
                  ? Colors.green
                  : active
                  ? Colors.amber.shade700
                  : Colors.grey.shade300,
            ),
            child: Center(
              child: completed
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : active
                  ? SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: completed
                  ? Colors.green
                  : active
                  ? Colors.amber.shade700
                  : Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepDivider() {
    return Container(
      height: 20,
      width: 1,
      margin: const EdgeInsets.only(left: 9.5),
      color: Colors.grey.shade300,
    );
  }

  Widget _buildCurrentStepInfo(String currentStep, double currentProgress) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.amber.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current: $currentStep',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.amber.shade700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Progress: ${(currentProgress * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.amber.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: currentProgress,
          backgroundColor: Colors.grey.shade300,
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
        ),
        const SizedBox(height: 4),
        Text(
          '${(currentProgress * 100).toStringAsFixed(1)}%',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: Colors.amber.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _cleanHtmlSummary(String htmlSummary) {
    return htmlSummary
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'\*\*'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
