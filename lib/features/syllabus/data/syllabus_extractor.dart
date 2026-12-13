import 'dart:typed_data' show Uint8List;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:syncfusion_flutter_pdf/pdf.dart';

class SyllabusFile {
  const SyllabusFile({required this.name, required this.text});
  final String name;
  final String text;
}

class SyllabusReadException implements Exception {
  SyllabusReadException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Top-level so it can run in a background isolate via [compute].
/// Takes [Uint8List] so it matches the `compute` message type exactly.
String _extractPdfText(Uint8List bytes) {
  final doc = PdfDocument(inputBytes: bytes);
  try {
    return PdfTextExtractor(doc).extractText();
  } finally {
    doc.dispose();
  }
}

/// Lets the user pick a PDF or .txt syllabus and returns its text.
/// Returns null if the picker was cancelled.
class SyllabusExtractor {
  static const maxChars = 30000; // keeps the Gemini prompt a sensible size
  static const maxBytes = 15 * 1024 * 1024;

  Future<SyllabusFile?> pick() async {
    // file_picker v12+: call the static method directly, no .platform
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'txt'],
    );
    if (files.isEmpty) return null;

    final f = files.single;

    // file_picker v12+: read bytes on demand (withData removed)
    Uint8List bytes;
    try {
      bytes = await f.readAsBytes();
    } catch (_) {
      throw SyllabusReadException(
          'Could not read that file. Please try another.');
    }
    if (bytes.length > maxBytes) {
      throw SyllabusReadException('That file is too large (max 15 MB).');
    }

    String text;
    if (f.extension?.toLowerCase() == 'pdf') {
      try {
        // Generics match _extractPdfText's signature exactly: Uint8List -> String
        text = await compute<Uint8List, String>(_extractPdfText, bytes);
      } catch (_) {
        throw SyllabusReadException(
            'This PDF could not be read. It may be protected or damaged. Try pasting the text instead.');
      }
    } else {
      text = String.fromCharCodes(bytes);
    }

    text = text
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    if (text.length < 40) {
      throw SyllabusReadException(
          'No readable text found. Scanned PDFs (images) are not supported yet, so please paste the text instead.');
    }
    if (text.length > maxChars) text = text.substring(0, maxChars);
    return SyllabusFile(name: f.name, text: text);
  }
}