import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:sabhasaar/home/home_screen.dart';

class VoiceRecordingScreen extends StatefulWidget {
  const VoiceRecordingScreen({super.key});

  @override
  State<VoiceRecordingScreen> createState() => _VoiceRecordingScreenState();
}

class _VoiceRecordingScreenState extends State<VoiceRecordingScreen> {
  String? selectedLanguageName;
  String? selectedLanguageCode;
  bool isRecordingEnabled = false;

  final Map<String, String> languageMap = {
    "English": "en",
    "Hindi": "hi",
    "Tamil": "ta",
    "Telugu": "te",
    "Bengali": "bn",
    "Marathi": "mr",
    "Gujarati": "gu",
    "Kannada": "kn",
    "Malayalam": "ml",
    "Punjabi": "pa",
  };

  Future<void> _showLanguageDialog() async {
    String? tempSelected = selectedLanguageName;

    final selected = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Select Language",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: languageMap.keys.map((lang) {
                  return RadioListTile<String>(
                    title: Text(lang),
                    value: lang,
                    groupValue: tempSelected,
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
        selectedLanguageName = selected;
        selectedLanguageCode = languageMap[selected];
        isRecordingEnabled = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Center(child: _buildContentCard()),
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

  Widget _buildContentCard() {
    return Container(
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(15),
      constraints: const BoxConstraints(maxWidth: 500),
      decoration: BoxDecoration(
        color: const Color(0xFFEDFFF6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300, width: 2.2),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildLanguageDisplay(),
          const SizedBox(height: 30),
          _buildMicrophoneIcon(),
          const SizedBox(height: 40),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildLanguageDisplay() {
    return Column(
      children: [
        if (selectedLanguageName == null)
          const Text(
            "Please select the intended language and start recording",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          )
        else
          Column(
            children: [
              const Text(
                "Selected Language",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: Colors.green.shade300),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  "$selectedLanguageName (${selectedLanguageCode!.toUpperCase()})",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                "You can now start recording",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildMicrophoneIcon() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFFE3F2FF), Color(0xFFB3D4FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Icon(Icons.mic, size: 60, color: Color(0xFF3C7BCF)),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLanguageButton(),
        const SizedBox(width: 20),
        _buildStartRecordingButton(),
      ],
    );
  }

  Widget _buildLanguageButton() {
    return InkWell(
      onTap: _showLanguageDialog,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF6A8FB8),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.20),
              offset: const Offset(0, 2),
              blurRadius: 4,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(FontAwesomeIcons.language, size: 16, color: Colors.red),
            SizedBox(width: 8),
            Text(
              "Language",
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartRecordingButton() {
    return InkWell(
      onTap: isRecordingEnabled
          ? () {
              Get.off(
                () => HomeView(
                  selectedLanguage: selectedLanguageName!,
                  selectedlanCode: selectedLanguageCode!,
                ),
              );
            }
          : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: isRecordingEnabled
              ? const Color(0xFFD87E2D)
              : Colors.grey.shade400,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.mic, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            const Text(
              "Start Recording",
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:get/get.dart';

// import 'home_screen.dart';

// class VoiceRecordingScreen extends StatefulWidget {
//   const VoiceRecordingScreen({super.key});

//   @override
//   State<VoiceRecordingScreen> createState() => _VoiceRecordingScreenState();
// }

// class _VoiceRecordingScreenState extends State<VoiceRecordingScreen> {
//   String? selectedLanguageName;
//   String? selectedLanguageCode;
//   bool isRecordingEnabled = false;

//   // Map of languages with their codes
//   final Map<String, String> languageMap = {
//     "English": "en",
//     "Hindi": "hi",
//     "Tamil": "ta",
//     "Telugu": "te",
//     "Bengali": "bn",
//     "Marathi": "mr",
//     "Gujarati": "gu",
//     "Kannada": "kn",
//     "Malayalam": "ml",
//     "Punjabi": "pa",
//   };

//   void _showLanguageDialog() async {
//     String? tempSelected;
//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text(
//             "Select Language",
//             style: TextStyle(fontWeight: FontWeight.bold),
//           ),
//           content: SizedBox(
//             width: double.maxFinite,
//             child: ListView(
//               shrinkWrap: true,
//               children: languageMap.keys.map((lang) {
//                 return RadioListTile<String>(
//                   title: Text(lang),
//                   value: lang,
//                   groupValue: tempSelected ?? selectedLanguageName,
//                   onChanged: (value) {
//                     tempSelected = value;
//                     Navigator.pop(context, value);
//                   },
//                 );
//               }).toList(),
//             ),
//           ),
//         );
//       },
//     ).then((value) {
//       if (value != null) {
//         setState(() {
//           selectedLanguageName = value;
//           selectedLanguageCode = languageMap[value];
//           isRecordingEnabled = true;
//         });
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF4A80B0),
//         elevation: 0,
//         titleSpacing: 0,
//         automaticallyImplyLeading: false,
//         title: const Padding(
//           padding: EdgeInsets.symmetric(horizontal: 12.0),
//           child: Row(
//             children: [
//               Icon(Icons.arrow_back, color: Colors.white),
//               SizedBox(width: 10),
//               Text(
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
//       body: Center(
//         child: Container(
//           margin: const EdgeInsets.all(15),
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             color: const Color(0xFFF3F9E8),
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.grey.withOpacity(0.25),
//                 blurRadius: 8,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               RichText(
//                 textAlign: TextAlign.center,
//                 text: TextSpan(
//                   style: const TextStyle(
//                     fontSize: 16,
//                     color: Colors.black87,
//                     fontWeight: FontWeight.w500,
//                   ),
//                   children: [
//                     if (selectedLanguageName == null)
//                       const TextSpan(
//                         text:
//                             "Please select the intended language and\nstart recording",
//                       )
//                     else ...[
//                       const TextSpan(text: "Selected Language: "),
//                       TextSpan(
//                         text:
//                             "$selectedLanguageName (${selectedLanguageCode!.toUpperCase()})",
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           color: Colors.green,
//                         ),
//                       ),
//                       const TextSpan(text: "\nYou can now start recording"),
//                     ],
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 25),
//               Stack(
//                 alignment: Alignment.center,
//                 children: [
//                   Container(
//                     width: 100,
//                     height: 100,
//                     decoration: const BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: Color(0xFFE3F2FF),
//                     ),
//                   ),
//                   const Icon(Icons.mic, size: 55, color: Color(0xFF3C7BCF)),
//                 ],
//               ),
//               const SizedBox(height: 30),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   ElevatedButton.icon(
//                     onPressed: _showLanguageDialog,
//                     icon: const Icon(
//                       FontAwesomeIcons.language,
//                       size: 16,
//                       color: Colors.white,
//                     ),
//                     label: const Text(
//                       "Select Language",
//                       style: TextStyle(color: Colors.white),
//                     ),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF6A8FB8),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 8,
//                       ),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(6),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   ElevatedButton.icon(
//                     onPressed: isRecordingEnabled
//                         ? () {
//                             Get.to(
//                               HomeView(
//                                 selectedLanguage: selectedLanguageName
//                                     .toString(),
//                                 selectedlanCode: selectedLanguageCode
//                                     .toString(),
//                               ),
//                             );
//                           }
//                         : null,
//                     icon: const Icon(Icons.mic, color: Colors.white, size: 18),
//                     label: const Text(
//                       "Start Recording",
//                       style: TextStyle(color: Colors.white),
//                     ),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: isRecordingEnabled
//                           ? const Color(0xFFD87E2D)
//                           : Colors.grey,
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 8,
//                       ),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(6),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
