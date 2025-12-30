import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;
import 'package:path_provider/path_provider.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> generateAndUploadPDF(
    String docId,
    Map<String, String> formData,
    Uint8List? signatureImage,
    ) async {
  // Load base SIP form PDF
  final ByteData pdfData = await rootBundle.load('assets/SIP_Form_Unlocked.pdf');
  final Uint8List pdfBytes = pdfData.buffer.asUint8List();

  // Regular Helvetica font for field text
  final sf.PdfFont regularFont = sf.PdfStandardFont(sf.PdfFontFamily.helvetica, 9);

  // Load PDF and access first page
  final sf.PdfDocument pdfDocument = sf.PdfDocument(inputBytes: pdfBytes);
  final sf.PdfPage page = pdfDocument.pages[0];
  final sf.PdfGraphics graphics = page.graphics;

  // Helper to draw digit-wise spaced text
  void drawDigits(String? text, double startX, double y, {double boxWidth = 10.0}) {
    if (text != null) {
      for (int i = 0; i < text.length; i++) {
        final String digit = text[i];
        final double digitX = startX + i * boxWidth;

        // Measure character width for centering (approx)
        final double charWidth = 5.5; // Approx width of 1 digit at font size 9
        final double centeredX = digitX + (boxWidth - charWidth) / 2;

        graphics.drawString(
          digit,
          regularFont,
          bounds: Rect.fromLTWH(centeredX, y, boxWidth, 15),
        );
      }
    }
  }


  // Fill form fields
  graphics.drawString(formData['firstApplicantName'] ?? 'N/A', regularFont, bounds: Rect.fromLTWH(105, 240, 200, 20));
  graphics.drawString(formData['firstApplicantPan'] ?? 'N/A', regularFont, bounds: Rect.fromLTWH(102, 261, 200, 20));
  drawDigits(formData['bankAccountNumber'], 158, 348, boxWidth: 13.5);
  graphics.drawString(formData['bankName'] ?? 'N/A', regularFont, bounds: Rect.fromLTWH(77, 365, 200, 20));
  drawDigits(formData['ifsc'], 285, 364, boxWidth: 12);
  drawDigits(formData['micr'], 449, 365, boxWidth: 12.2);
  graphics.drawString('Regular', regularFont, bounds: Rect.fromLTWH(75, 572, 200, 20));
  graphics.drawString(formData['amountInWords'] ?? 'N/A', regularFont, bounds: Rect.fromLTWH(112, 383, 300, 20));
  graphics.drawString(formData['amountInNumber'] ?? 'N/A', regularFont, bounds: Rect.fromLTWH(478, 381, 200, 20));
  graphics.drawString(formData['phoneNumber'] ?? 'N/A', regularFont, bounds: Rect.fromLTWH(413, 415, 200, 20));
  graphics.drawString(formData['email'] ?? 'N/A', regularFont, bounds: Rect.fromLTWH(405, 430, 200, 20));
  drawDigits(formData['fromDate']?.replaceAll('/', ' '), 67, 473, boxWidth: 11.05);
  graphics.drawString(formData['schemeName'] ?? 'N/A', regularFont, bounds: Rect.fromLTWH(71, 558, 200, 20));
  drawDigits(formData['sipDate']?.replaceAll('/', ''), 67, 617, boxWidth: 6);
  graphics.drawString(formData['sipFrom'] ?? 'N/A', regularFont, bounds: Rect.fromLTWH(393, 614, 200, 20));
  drawDigits(formData['bankAccountNumber'], 319, 644, boxWidth: 13.8);
  graphics.drawString(formData['soleApplicantName'] ?? 'N/A', regularFont, bounds: Rect.fromLTWH(217, 501, 200, 20));
  graphics.drawString(formData['bankName'] ?? 'N/A', regularFont, bounds: Rect.fromLTWH(82, 644, 200, 20));

  void drawDot(double x, double y) {
    graphics.drawEllipse(Rect.fromCircle(center: Offset(x + 5, y + 5), radius: 3),
        pen: sf.PdfPen(sf.PdfColor(0, 0, 0)),
        brush: sf.PdfBrushes.black);
  }

// Draw dots instead of ticks
  drawDot(132, 585); // Monthly Frequency
  drawDot(395, 556); // Growth Option

  String selectedAmount = formData['sipAmount'] ?? '';
  String otherAmount = formData['otherAmount'] ?? '';

  void dotSIPAmount(String amount, double x, double y) {
    if (selectedAmount == amount) {
      drawDot(x, y);
    }
  }

  dotSIPAmount('20000', 97, 597);
  dotSIPAmount('10000', 128, 597);
  dotSIPAmount('5000', 157, 597);
  dotSIPAmount('1000', 182, 597);
  dotSIPAmount('other', 207, 597);



  if (selectedAmount == 'other' && otherAmount.isNotEmpty) {
    graphics.drawString(formData['otherAmount'] ?? 'N/A', regularFont, bounds: Rect.fromLTWH(279, 597, 200, 20));
  }

  // ✅ Attach signature at two locations
  if (signatureImage != null) {
    final sf.PdfBitmap signature = sf.PdfBitmap(signatureImage);
    graphics.drawImage(signature, Rect.fromLTWH(194, 454, 100, 40));
    graphics.drawImage(signature, Rect.fromLTWH(60, 790, 80, 40));
  }

  // ✅ Save PDF and Upload to Firebase Storage
  final userName = formData['firstApplicantName'] ?? 'Unnamed';
  final timestamp = DateTime.now().millisecondsSinceEpoch;
  final pdfFileName = "${userName.replaceAll(' ', '_')}_$timestamp.pdf";

  // Save PDF to a temporary file
  final List<int> finalPdfBytes = await pdfDocument.save();
  pdfDocument.dispose();

  final Directory tempDir = await getTemporaryDirectory();
  final File pdfFile = File('${tempDir.path}/$pdfFileName'); // Use user-friendly filename
  await pdfFile.writeAsBytes(finalPdfBytes);

  // Upload to Firebase Storage with the new filename
  final ref = FirebaseStorage.instance.ref().child('generated_pdfs/$pdfFileName');
  await ref.putFile(pdfFile);
  final downloadUrl = await ref.getDownloadURL();

  // ✅ Update Firestore with the PDF URL
  await FirebaseFirestore.instance.collection('investmentForms').doc(docId).update({
    'pdfUrl': downloadUrl,
  });

  print('✅ PDF stored and uploaded at: $downloadUrl');
}