import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sabhasaar/recording_list/recording_list_controller.dart';
import 'package:sabhasaar/recording_list/recording_list_screen.dart';
import '../voice_record/record_screen.dart';
import 'home_controller.dart';

class HomeView extends StatefulWidget {
  final String selectedLanguage;
  final String selectedlanCode;

  const HomeView({
    super.key,
    required this.selectedLanguage,
    required this.selectedlanCode,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final HomeController homeController = Get.find<HomeController>();
  final AudioListController audioListController =
      Get.find<AudioListController>();

  @override
  void initState() {
    super.initState();
    // Load audio files when home screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      audioListController.loadAudioFiles();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Obx(() => _buildCurrentPage()),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildCurrentPage() {
    return IndexedStack(
      index: homeController.currentIndex.value,
      children: [
        RecordingView(selectedLanguage: widget.selectedLanguage),
        AudioListView(
          selectedLanguage: widget.selectedLanguage,
          selectedlanCode: widget.selectedlanCode,
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar() {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: homeController.currentIndex.value,
          selectedItemColor: const Color(0xFF4A80B0),
          unselectedItemColor: Colors.grey[600],
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          showUnselectedLabels: true,
          backgroundColor: Colors.white,
          elevation: 0,
          onTap: homeController.changeTab,
          items: [
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: homeController.currentIndex.value == 0
                    ? BoxDecoration(
                        color: const Color(0xFF4A80B0).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      )
                    : null,
                child: const Icon(Icons.mic, size: 24),
              ),
              label: 'Record',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: homeController.currentIndex.value == 1
                    ? BoxDecoration(
                        color: const Color(0xFF4A80B0).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      )
                    : null,
                child: const Icon(Icons.library_music, size: 24),
              ),
              label: 'Recordings',
            ),
          ],
        ),
      ),
    );
  }
}
