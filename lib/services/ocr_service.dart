// lib/services/ocr_service.dart

import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:google_ml_kit/google_ml_kit.dart';

class OCRService {
  final ImagePicker _picker = ImagePicker();

  // ✅ تصوير فاتورة
  Future<XFile?> takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      return image;
    } catch (e) {
      print('❌ Camera Error: $e');
      return null;
    }
  }

  // ✅ اختيار من المعرض
  Future<XFile?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      return image;
    } catch (e) {
      print('❌ Gallery Error: $e');
      return null;
    }
  }

  // ✅ استخراج النص من الصورة
  Future<String> extractTextFromImage(XFile image) async {
    try {
      final inputImage = InputImage.fromFilePath(image.path);
      final textDetector = GoogleMlKit.vision.textRecognizer();

      final RecognizedText recognizedText = await textDetector.processImage(
        inputImage,
      );

      await textDetector.close();

      String fullText = '';
      for (TextBlock block in recognizedText.blocks) {
        for (TextLine line in block.lines) {
          fullText += '${line.text}\n';
        }
      }

      return fullText.trim();
    } catch (e) {
      print('❌ OCR Error: $e');
      return '';
    }
  }

  // ✅ استخراج المبلغ من النص
  double extractAmountFromText(String text) {
    // البحث عن أرقام
    final RegExp amountRegex = RegExp(
      r'(\d+\.\d{2})|(\d{2,})',
      caseSensitive: false,
    );

    final matches = amountRegex.allMatches(text);
    List<double> numbers = [];

    for (final match in matches) {
      final numStr = match.group(0) ?? '';
      final num = double.tryParse(numStr);
      if (num != null) {
        numbers.add(num);
      }
    }

    if (numbers.isEmpty) return 0.0;
    if (numbers.length == 1) return numbers.first;

    // خد أكتر رقم
    return numbers.reduce((a, b) => a > b ? a : b);
  }

  // ✅ مسح فاتورة (كاميرا)
  Future<double> scanReceipt() async {
    try {
      final XFile? image = await takePhoto();
      if (image == null) return 0.0;

      final String text = await extractTextFromImage(image);
      if (text.isEmpty) return 0.0;

      print('📄 Text: $text');

      final double amount = extractAmountFromText(text);
      print('💰 Amount: $amount');

      return amount;
    } catch (e) {
      print('❌ Scan Error: $e');
      return 0.0;
    }
  }

  // ✅ مسح فاتورة (معرض)
  Future<double> scanReceiptFromGallery() async {
    try {
      final XFile? image = await pickImageFromGallery();
      if (image == null) return 0.0;

      final String text = await extractTextFromImage(image);
      if (text.isEmpty) return 0.0;

      print('📄 Text: $text');

      final double amount = extractAmountFromText(text);
      print('💰 Amount: $amount');

      return amount;
    } catch (e) {
      print('❌ Scan Error: $e');
      return 0.0;
    }
  }
}
