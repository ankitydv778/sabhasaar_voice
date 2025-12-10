import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sabhasaar/home/home_controller.dart';
import 'package:sabhasaar/home/meeting_list.dart';
import 'package:sabhasaar/recording_list/recording_list_controller.dart';
import 'package:sabhasaar/voice_record/voice_record_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      initialBinding: InitialBindings(),
      title: 'Sabhasaar',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MeetingsListScreen(),
    );
  }
}

class InitialBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => VoiceRecordController(), fenix: true);
    Get.lazyPut(() => AudioListController(), fenix: true);
    Get.lazyPut(() => HomeController(), fenix: true);
  }
}

// // // Flutter WebView example - loads https://sabhasaar.panchayat.gov.in
// // // Save this file as `lib/main.dart`

// // import 'dart:io';
// // import 'package:flutter/material.dart';
// // import 'package:webview_flutter/webview_flutter.dart';

// // void main() {
// //   runApp(const MyApp());
// // }

// // class MyApp extends StatelessWidget {
// //   const MyApp({super.key});
// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       title: 'Sabhasaar WebView',
// //       theme: ThemeData(primarySwatch: Colors.blue),
// //       home: const WebViewPage(),
// //     );
// //   }
// // }

// // class WebViewPage extends StatefulWidget {
// //   const WebViewPage({super.key});
// //   @override
// //   State<WebViewPage> createState() => _WebViewPageState();
// // }

// // class _WebViewPageState extends State<WebViewPage> {
// //   late final WebViewController _controller;
// //   bool _isLoading = true;

// //   final String initialUrl = 'https://sabhasaar.panchayat.gov.in';

// //   @override
// //   @override
// //   void initState() {
// //     super.initState();

// //     _controller = WebViewController()
// //       ..setJavaScriptMode(JavaScriptMode.unrestricted)
// //       ..setBackgroundColor(const Color(0x00000000))
// //       ..setNavigationDelegate(
// //         NavigationDelegate(
// //           onPageStarted: (url) {
// //             setState(() => _isLoading = true);
// //           },
// //           onPageFinished: (url) {
// //             setState(() => _isLoading = false);
// //           },
// //         ),
// //       )
// //       ..loadRequest(Uri.parse(initialUrl));
// //   }

// //   Future<bool> _onWillPop() async {
// //     // If webview can go back, go back instead of exiting the app
// //     final canGoBack = await _controller.canGoBack();
// //     if (canGoBack) {
// //       _controller.goBack();
// //       return false;
// //     }
// //     return true;
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return WillPopScope(
// //       onWillPop: _onWillPop,
// //       child: Scaffold(
// //         appBar: AppBar(
// //           title: const Text('Sabhasaar'),
// //           actions: [
// //             IconButton(
// //               icon: const Icon(Icons.refresh),
// //               onPressed: () => _controller.reload(),
// //             ),
// //           ],
// //         ),
// //         body: Stack(
// //           children: [
// //             RefreshIndicator(
// //               onRefresh: () async => _controller.reload(),
// //               child: WebViewWidget(controller: _controller),
// //             ),

// //             if (_isLoading) const LinearProgressIndicator(),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:sabhasaar/home/meeting_list.dart';
// import 'package:sabhasaar/recording_list/recording_list_controller.dart';
// import 'package:sabhasaar/voice_record/voice_record_controller.dart';

// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   // Get.put(VoiceRecordController());
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       initialBinding: InitialBindings(),
//       title: 'Sabhasaar',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//       ),
//       home: const MeetingsListScreen(),
//     );
//   }
// }

// class InitialBindings extends Bindings {
//   @override
//   void dependencies() {
//     Get.lazyPut(() => VoiceRecordController(), fenix: true);
//     Get.lazyPut(() => AudioListController(), fenix: true);
//   }
// }
