import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'Form1.dart';
import 'Form3.dart';
import '../FormDataController.dart';

class OneTimeMandateForm extends StatefulWidget {
  final int stepNumber;

  const OneTimeMandateForm({super.key, this.stepNumber = 2});

  @override
  _OneTimeMandateFormState createState() => _OneTimeMandateFormState();
}

class _OneTimeMandateFormState extends State<OneTimeMandateForm> {
  final _formKey = GlobalKey<FormState>();
  final controller = Get.find<FormDataController>();

  final dateController = TextEditingController();
  final fromDateController = TextEditingController();
  final toDateController = TextEditingController();

  final amountInNumberController = TextEditingController();
  final amountInWordsController = TextEditingController();
  final bankAccountNumberController = TextEditingController();
  final bankNameController = TextEditingController();
  final ifscController = TextEditingController();
  final micrController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final emailController = TextEditingController();
  final soleApplicantNameController = TextEditingController();
  final secondApplicantBankNameController = TextEditingController();
  final thirdApplicantBankNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    dateController.text = controller.date.value;
    fromDateController.text = controller.fromDate.value;
    toDateController.text = controller.toDate.value;

    amountInNumberController.text = controller.amount.value;
    amountInWordsController.text = controller.amountInWords.value;

    bankAccountNumberController.text = controller.bankAccountNumber.value;
    bankNameController.text = controller.bankName.value;
    ifscController.text = controller.ifsc.value;
    micrController.text = controller.micr.value;
    phoneNumberController.text = controller.phoneNumber.value;
    emailController.text = controller.email.value;
    soleApplicantNameController.text = controller.soleApplicantName.value;
    secondApplicantBankNameController.text = controller.secondApplicantBankName.value;
    thirdApplicantBankNameController.text = controller.thirdApplicantBankName.value;
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selectedDate != null) {
      controller.text = DateFormat('dd/MM/yyyy').format(selectedDate);
    }
  }

  void _updateFormData() {
    controller.updateForm2Data(

      bankAccountNumber: bankAccountNumberController.text,
      bankName: bankNameController.text,
      ifsc: ifscController.text,
      micr: micrController.text,
      phoneNumber: phoneNumberController.text,
      email: emailController.text,
      fromDate: fromDateController.text,
      amount: amountInNumberController.text,
      amountInWords: amountInWordsController.text,
      soleApplicantName: soleApplicantNameController.text,
      secondApplicantBankName: secondApplicantBankNameController.text,
      thirdApplicantBankName: thirdApplicantBankNameController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('One Time Mandate Form', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF041e3f),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 4,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          _buildProgressBar(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      buildTextFormField(bankAccountNumberController, 'Bank A/c Number', validator: _validateAccountNumber),
                      buildDropdownFormField(),
                      buildTextFormField(ifscController, 'IFSC Code', validator: _validateIFSC),
                      buildTextFormField(micrController, 'MICR Code', validator: _validateMICR),
                      buildTextFormField(phoneNumberController, 'Phone Number', keyboardType: TextInputType.phone, validator: _validatePhone),
                      buildTextFormField(emailController, 'Email Address', keyboardType: TextInputType.emailAddress, validator: _validateEmail),
                      buildTextFormField(soleApplicantNameController, 'Sole name as in bank', validator: _requiredValidator),
                      buildTextFormField(secondApplicantBankNameController, 'Second applicant name as in bank'),
                      buildTextFormField(thirdApplicantBankNameController, 'Third applicant name as in bank'),

                      const SizedBox(height: 15),
                      const Text('PERIOD', style: TextStyle(fontWeight: FontWeight.bold)),
                      buildTextFormField(fromDateController, 'From Date', readOnly: true, onTap: () => _selectDate(context, fromDateController), validator: _validateFromDate),

                      const SizedBox(height: 15),
                      const Text('Amount Details', style: TextStyle(fontWeight: FontWeight.bold)),
                      buildTextFormField(amountInNumberController, 'Amount in Numbers', keyboardType: TextInputType.number, validator: _requiredValidator),
                      buildTextFormField(amountInWordsController, 'Amount in Words', validator: _requiredValidator),

                      const SizedBox(height: 20),
                      _buildNavigationButtons(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget buildDropdownFormField() {
    List<String> bankNames = [
      "State Bank of India", "HDFC Bank", "ICICI Bank", "Axis Bank", "Kotak Mahindra Bank",
      "Punjab National Bank", "Bank of Baroda", "Canara Bank", "Union Bank of India", "IDBI Bank",
      "Indian Bank", "Bank of India", "Central Bank of India", "UCO Bank", "Indian Overseas Bank",
      "Bank of Maharashtra", "Punjab & Sind Bank", "Federal Bank", "South Indian Bank",
      "Karur Vysya Bank", "Tamilnad Mercantile Bank", "Dhanlaxmi Bank", "RBL Bank", "Yes Bank",
      "IndusInd Bank",
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DropdownButtonFormField<String>(
        value: bankNameController.text.isNotEmpty ? bankNameController.text : null,
        items: bankNames.map((bank) {
          return DropdownMenuItem(
            value: bank,
            child: Row(
              children: [
                const Icon(Icons.account_balance, color: Colors.blue), // Bank Icon
                const SizedBox(width: 10),
                Text(bank, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ],
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() => bankNameController.text = value ?? '');
        },
        decoration: InputDecoration(
          labelText: 'Select Bank Name',
          labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), // Rounded Borders
            borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
        dropdownColor: Colors.white,
        icon: const Icon(Icons.arrow_drop_down_circle, color: Colors.blue), // Stylish Dropdown Icon
        validator: (value) => value == null || value.isEmpty ? 'Please select a bank' : null,
      ),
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
            'Step ${widget.stepNumber} of 4',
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

    Widget _buildNavigationButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildButton('Previous', () {
          _updateFormData();
          Get.to(SystematicInvestmentForm());
        }),
        _buildButton('Next', () {
          if (_formKey.currentState?.validate() ?? false) {
            _updateFormData();
            Get.to(SipTopUpForm());
          }
        }),
      ],
    );
  }

  Widget _buildButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(label),
      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF041e3f), foregroundColor: Colors.white),
    );
  }

  Widget buildTextFormField(TextEditingController controller, String label,
      {bool readOnly = false, TextInputType keyboardType = TextInputType.text, VoidCallback? onTap, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(controller: controller, readOnly: readOnly, keyboardType: keyboardType, onTap: onTap, validator: validator, decoration: InputDecoration(labelText: label, border: OutlineInputBorder())),
    );
  }
}

String? _requiredValidator(String? value) => value?.isEmpty ?? true ? 'Required' : null;

String? _validateAccountNumber(String? v) => (v?.length ?? 0) < 12 ? 'At least 12 digits or 14 digits' : null;
String? _validateIFSC(String? v) =>
    RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(v ?? '')
        ? null
        : 'Invalid IFSC. Must be 11 characters, 5th must be 0.';
String? _validateMICR(String? v) => RegExp(r'^\d{9}$').hasMatch(v ?? '') ? null : 'Invalid MICR';
String? _validatePhone(String? v) => v?.length == 10 ? null : 'Invalid phone';
String? _validateEmail(String? v) => GetUtils.isEmail(v ?? '') ? null : 'Invalid email';
String? _validateFromDate(String? v) => v?.isEmpty ?? true ? 'From Date required' : null;

