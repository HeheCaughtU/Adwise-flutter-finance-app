import 'dart:convert';
import 'dart:io';
import 'dart:typed_data'; // ✅ Fix import issue
import 'package:ads/kotak_bank/Form3.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../FormDataController.dart';
import 'package:get/get.dart';
import '../home.dart';
import '../services/pdf_generator.dart'; // Import your PDF function

class ChequeUploadForm extends StatefulWidget {
  final int stepNumber;

  const ChequeUploadForm({super.key, this.stepNumber = 4});

  @override
  State<ChequeUploadForm> createState() => _ChequeUploadFormState();
}

class _ChequeUploadFormState extends State<ChequeUploadForm> {
  final controller = Get.find<FormDataController>();


  File? _chequeImage;
  bool _isUploading = false;
  String? chequeUrl;
  String? signatureUrl;

  @override
  void initState() {
    super.initState();

    // ✅ Load image if already uploaded
    if (controller.chequeImageUrl.value.isNotEmpty) {
      _chequeImage = File(controller.chequeImageUrl.value);
    }
  }

  Future<void> _pickChequeImage() async {
    final ImagePicker picker = ImagePicker();

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.photo),
              title: Text('Pick from Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text('Capture using Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source != null) {
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _chequeImage = File(image.path);
          controller.chequeImageUrl.value = image.path;
        });
      }
    }
  }

  Future<void> _uploadCheque() async {
    if (_chequeImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a cheque image first.')),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final uri = Uri.parse('https://3c4c-2401-4900-aabb-ef26-81e7-bb39-5e7b-79f1.ngrok-free.app/upload'); // ✅ Use your correct API URL
      final request = http.MultipartRequest('POST', uri);
      request.files.add(await http.MultipartFile.fromPath('file', _chequeImage!.path));

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = json.decode(responseBody);

        // ✅ Save to Firestore and get document ID
        String docId = await _saveFormToFirestore(data['cheque_url'], data['signature_url']);

        // ✅ Fetch Signature Image
        Uint8List? signatureImage;
        if (data['signature_url'] != null) {
          final signatureResponse = await http.get(Uri.parse(data['signature_url']));
          signatureImage = signatureResponse.bodyBytes; // ✅ Fixed Uint8List issue
        }


        // ✅ Generate and Upload the PDF
        await generateAndUploadPDF(docId, {
          'firstApplicantName': controller.firstApplicantName.value,
          'firstApplicantPan': controller.firstApplicantPan.value,
          'secondApplicantName': controller.secondApplicantName.value,
          'secondApplicantPan': controller.secondApplicantPan.value,
          'thirdApplicantName': controller.thirdApplicantName.value,
          'thirdApplicantPan': controller.thirdApplicantPan.value,
          'bankAccountNumber': controller.bankAccountNumber.value,
          'bankName': controller.bankName.value,
          'ifsc': controller.ifsc.value,
          'micr': controller.micr.value,
          'phoneNumber': controller.phoneNumber.value,
          'email': controller.email.value,
          'fromDate': controller.fromDate.value,
          'otherAmount': controller.otherAmount.value,
          'amountInNumber': controller.amount.value,
          'amountInWords': controller.amountInWords.value,
          'schemeName': controller.schemeName.value,
          'sipAmount': controller.sipAmount.value,
          'sipDate': controller.sipDate.value,
          'sipFrom': controller.sipFrom.value,
          'soleApplicantName' : controller.soleApplicantName.value,
        }, signatureImage);

        _showSuccessDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: ${response.reasonPhrase}\n$responseBody')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<String> _saveFormToFirestore(String chequeUrl, String signatureUrl) async {
    final user = FirebaseAuth.instance.currentUser;
    final userName = controller.firstApplicantName.value.trim(); 
    final formData = {
      'userId': user?.uid,
      'userName': userName,
      'firstApplicantName': controller.firstApplicantName.value,
      'firstApplicantPan': controller.firstApplicantPan.value,
      'secondApplicantName': controller.secondApplicantName.value,
      'secondApplicantPan': controller.secondApplicantPan.value,
      'thirdApplicantName': controller.thirdApplicantName.value,
      'thirdApplicantPan': controller.thirdApplicantPan.value,
      'bankAccountNumber': controller.bankAccountNumber.value,
      'bankName': controller.bankName.value,
      'ifsc': controller.ifsc.value,
      'otherAmount': controller.otherAmount.value,
      'micr': controller.micr.value,
      'fromDate': controller.fromDate.value,
      'amountInNumber': controller.amount.value,
      'amountInWords': controller.amountInWords.value,
      'schemeName': controller.schemeName.value,
      'sipAmount': controller.sipAmount.value,
      'sipDate': controller.sipDate.value,
      'sipFrom': controller.sipFrom.value,
      'soleApplicantName' : controller.soleApplicantName.value,
      'chequeImageUrl': chequeUrl,
      'signatureImageUrl': signatureUrl,
      'timestamp': FieldValue.serverTimestamp(),
    };

    DocumentReference docRef =
    await FirebaseFirestore.instance.collection('investmentForms').add(formData);

    return docRef.id;
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Success'),
        content: Text('Form submitted successfully!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearFormAndNavigateHome();
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _clearFormAndNavigateHome() {
    setState(() {
      _chequeImage = null;
      controller.resetAllFormData();
    });
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => Home()),
          (route) => false,
    );
  }
  Widget _buildProgressBar() {
    double progress = widget.stepNumber / 4;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Step ${widget.stepNumber} of 4 final step',
            style: const TextStyle(fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF041e3f)),
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF041e3f)),
              minHeight: 10,
            ),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Upload Your Cheque', style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),),
        backgroundColor: Color(0xFF041e3f),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildProgressBar(),
            SizedBox(height: 10),
            GestureDetector(
              onTap: _pickChequeImage,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                height: MediaQuery.of(context).size.width * 0.9 * 0.46,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _chequeImage != null
                    ? Image.file(_chequeImage!, fit: BoxFit.cover, width: double.infinity, height: double.infinity)
                    : Center(child: Text('Tap to upload cheque\n(Choose Camera/Gallery)', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))),
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF041e3f), foregroundColor: Colors.white),
                  onPressed: () {
                    Get.to(SipTopUpForm());
                   }, // ✅ Previous button
                  child: Text('Previous'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF041e3f), foregroundColor: Colors.white),
                  onPressed: _isUploading ? null : _uploadCheque,
                  child: _isUploading ? CircularProgressIndicator(color: Colors.white) : Text('Submit'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
