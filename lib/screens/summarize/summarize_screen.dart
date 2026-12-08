import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';

class SummarizeScreen extends StatefulWidget {
  const SummarizeScreen({super.key});

  @override
  State<SummarizeScreen> createState() => _SummarizeScreenState();
}

class _SummarizeScreenState extends State<SummarizeScreen> {
  final TextEditingController _textController = TextEditingController();
  String _summary = '';
  bool _isLoading = false;
  String _statusMessage = 'Paste document text below or upload a text file.';

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt', 'csv', 'md'],
      );

      if (result == null) return;

      if (kIsWeb) {
        final bytes = result.files.single.bytes;
        if (bytes != null) {
          _textController.text = utf8.decode(bytes);
          setState(() {
            _statusMessage = 'File loaded successfully (${result.files.single.name})';
          });
        }
      } else {
        final path = result.files.single.path;
        if (path != null) {
          final file = File(path);
          _textController.text = await file.readAsString();
          setState(() {
            _statusMessage = 'File loaded successfully (${result.files.single.name})';
          });
        }
      }
        } catch (e) {
      setState(() {
        _statusMessage = 'Error loading file: $e';
      });
    }
  }

  Future<void> _generateSummary() async {
    final textToSummarize = _textController.text.trim();
    if (textToSummarize.isEmpty) {
      setState(() => _statusMessage = 'Please provide some text to summarize.');
      return;
    }

    setState(() {
      _isLoading = true;
      _summary = '';
      _statusMessage = 'Analyzing legal document...';
    });

    try {
      final apiKey = dotenv.env['GEMINI_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        throw Exception('Gemini API Key not found in .env');
      }

      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);
      final prompt = 'You are a senior lawyer reviewing a legal document. Please provide a concise, high-level summary of the following document highlighting the key facts, involved parties, critical dates, and main legal issues. Format it nicely with markdown bullet points if appropriate. Document text: \n\n$textToSummarize';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      setState(() {
        _summary = response.text ?? 'No summary generated.';
        _statusMessage = 'Summary generated successfully.';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _summary = '';
        _statusMessage = 'Error: $e';
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        title: Text('Document Summariser', 
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        backgroundColor: AppColors.pageBg,
        elevation: 0,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Icon(Icons.document_scanner, color: AppColors.primary),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _statusMessage,
                      style: const TextStyle(fontSize: 13, color: AppColors.secondaryText),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              flex: 2,
              child: AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Upload or Paste Text', style: TextStyle(fontWeight: FontWeight.bold)),
                        ElevatedButton.icon(
                          onPressed: _pickFile,
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Upload File'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            textStyle: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        decoration: InputDecoration(
                          hintText: 'Enter case details, judgments, or any legal text here...',
                          filled: true,
                          fillColor: AppColors.inputBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _generateSummary,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.secondary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.secondary, strokeWidth: 2))
                  : Text('Generate Summary', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            Expanded(
              flex: 3,
              child: AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('AI Summary', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        child: _summary.isEmpty && !_isLoading
                            ? const Center(
                                child: Text('Your summary will appear here.', style: TextStyle(color: AppColors.secondaryText)),
                              )
                            : Text(_summary, style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.primaryText)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
