import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'dart:convert';

import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class EditTranslationScreen extends StatefulWidget {
  final String filePath;
  final String englishTranslation;
  final String taskId;

  const EditTranslationScreen({
    super.key,
    required this.filePath,
    required this.englishTranslation,
    required this.taskId,
  });

  @override
  State<EditTranslationScreen> createState() => _EditTranslationScreenState();
}

class _EditTranslationScreenState extends State<EditTranslationScreen> {
  final TextEditingController _translationController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _translationController.text = widget.englishTranslation;
    _translationController.addListener(() {
      setState(() {
        _hasChanges = _translationController.text != widget.englishTranslation;
      });
    });
  }

  @override
  void dispose() {
    _translationController.dispose();
    super.dispose();
  }

  Future<void> generatePdf(String text) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "English Translation",
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text(text, style: const pw.TextStyle(fontSize: 14)),
            ],
          );
        },
      ),
    );

    // Flutter PDF Preview or Direct Save
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
  // Future<void> _generatePdf(String text) async {
  //   final pdf = pw.Document();

  //   pdf.addPage(
  //     pw.Page(
  //       build: (pw.Context context) {
  //         return pw.Container(
  //           padding: const pw.EdgeInsets.all(20),
  //           child: pw.Text(text, style: pw.TextStyle(fontSize: 14)),
  //         );
  //       },
  //     ),
  //   );

  //   final output = await getTemporaryDirectory();
  //   final file = File("${output.path}/translation.pdf");
  //   await file.writeAsBytes(await pdf.save());

  //   // Preview or Share
  //   await Printing.sharePdf(
  //     bytes: await pdf.save(),
  //     filename: 'translation.pdf',
  //   );
  // }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;

    final shouldPop = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Unsaved Changes'),
        content: const Text(
          'You have unsaved changes. Are you sure you want to leave?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Discard'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );

    return shouldPop ?? false;
  }

  Future<void> _saveTranslation() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);

      try {
        // Simulate API call - Replace with your actual API
        await Future.delayed(const Duration(seconds: 2));

        // Your actual API call would look like this:
        // const apiBaseUrl = 'http://ec2-43-204-184-65.ap-south-1.compute.amazonaws.com/api';
        // final url = Uri.parse('$apiBaseUrl/update-translation');
        // final response = await http.post(
        //   url,
        //   headers: {'Content-Type': 'application/json'},
        //   body: jsonEncode({
        //     'task_id': widget.taskId,
        //     'edited_translation': _translationController.text,
        //   }),
        // );

        // if (response.statusCode == 200) {
        //   final jsonResp = jsonDecode(response.body);
        //   if (jsonResp['msg_code'] == 200) {
        //     Get.back(result: _translationController.text);
        //     Get.snackbar(
        //       'Success',
        //       'Translation updated successfully',
        //       backgroundColor: Colors.green,
        //       colorText: Colors.white,
        //     );
        //   } else {
        //     throw Exception(jsonResp['msg'] ?? 'Failed to update translation');
        //   }
        // } else {
        //   throw Exception('API Error: ${response.statusCode}');
        // }

        // For now, simulate success
        Get.back(result: _translationController.text);
        Get.snackbar(
          'Success',
          'Translation updated successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to save translation: $e',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } finally {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF4A80B0),
          title: const Text('Summary', style: TextStyle(color: Colors.white)),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => _onWillPop().then((value) {
              if (value) Get.back();
            }),
          ),
          actions: [
            // if (_hasChanges && !_isSaving)
            //   IconButton(
            //     icon: const Icon(Icons.save, color: Colors.white),
            //     onPressed: _saveTranslation,
            //     tooltip: 'Save Changes',
            //   ),
            IconButton(
              icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
              onPressed: () {
                generatePdf(_translationController.text);
              },
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// File Info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.audiotrack,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'File: ${widget.filePath.split('/').last}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                /// Translation Editor
                Expanded(
                  child: SingleChildScrollView(
                    child: TextFormField(
                      controller: _translationController,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        hintText: 'Enter English translation...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: _hasChanges ? Colors.blue : Colors.grey,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Colors.blue,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.all(16),
                        suffixIcon: _hasChanges
                            ? const Icon(Icons.edit, color: Colors.blue)
                            : null,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter translation';
                        }
                        if (value.trim().length < 10) {
                          return 'Translation is too short';
                        }
                        return null;
                      },
                    ),
                  ),
                ),

                /// Save Button
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: InkWell(
                    onTap: _saveTranslation, // ⬅ No condition
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A80B0), // fixed color
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.save, color: Colors.white, size: 20),
                          const SizedBox(width: 10),
                          const Text(
                            "Save Translation",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
