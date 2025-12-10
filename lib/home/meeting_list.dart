import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sabhasaar/home/select_lang_screen.dart';

class MeetingsListScreen extends StatefulWidget {
  const MeetingsListScreen({super.key});

  @override
  State<MeetingsListScreen> createState() => _MeetingsListScreenState();
}

class _MeetingsListScreenState extends State<MeetingsListScreen> {
  DateTime? _lastBackPressTime;
  OverlayEntry? _overlayEntry;

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    final now = DateTime.now();

    // Check if back button was pressed within 2 seconds
    if (_lastBackPressTime == null ||
        now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
      // First tap - show toast message
      _lastBackPressTime = now;
      _showExitToast();
      return false;
    }

    // Second tap within 2 seconds - exit app
    return true;
  }

  void _showExitToast() {
    // Remove any existing overlay
    _removeOverlay();

    // Create a simple toast message using overlay
    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: MediaQuery.of(context).viewInsets.bottom + 100,
        left: 0,
        right: 0,
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.85),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.info_outline, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Press back again to exit',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Insert overlay
    Overlay.of(context).insert(_overlayEntry!);

    // Remove after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      _removeOverlay();
    });
  }

  void _removeOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(appBar: _buildAppBar(), body: _buildBody()),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xff4983B7),
      elevation: 0,
      leadingWidth: 46,

      // leading: Builder(
      //   builder: (context) {
      //     return IconButton(
      //       onPressed: () {
      //         if (Navigator.canPop(context)) {
      //           Navigator.pop(context);
      //         }
      //       },
      //       icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
      //     );
      //   },
      // ),
      centerTitle: true, // This ensures the title is centered

      title: Container(
        width: double.infinity,
        child: Row(
          mainAxisAlignment:
              MainAxisAlignment.start, // Center all items horizontally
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

  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFDFDFD), // top
              Color(0xFFE3F2FF), // bottom
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFF4983B7), width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow(
                label: "Registered On :",
                value: "08-12-2025  11:35 AM",
              ),
              _buildInfoRow(
                label: "Type :",
                value: "Panchayat-Level Review Meeting",
                bold: true,
              ),
              _buildInfoRow(label: "Title :", value: "Meeting [ID: 4779272]"),
              _buildInfoRow(
                label: "Description :",
                value: "Training Meetings.",
                isMultiLine: true,
              ),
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
                  const Icon(Icons.calendar_month, color: Colors.red, size: 16),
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
              const SizedBox(height: 8),

              _buildRecordButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
    bool isMultiLine = false,
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5.0),
      child: Row(
        crossAxisAlignment: isMultiLine
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w400,
                color: Color(0xff969696),
                fontSize: 10,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                color: Color(0xff1B1D1F),
                fontSize: 12,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordButton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Signed and Stamped copy of Meeting Notice",
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: Color(0xff404040),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 40,
          child: ElevatedButton.icon(
            onPressed: () {
              Get.to(() => const VoiceRecordingScreen());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A80B0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 2,
            ),
            icon: const Icon(Icons.mic, color: Colors.white, size: 20),
            label: const Text(
              "Record",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
