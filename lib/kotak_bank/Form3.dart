import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../FormDataController.dart';
import 'Form2.dart';
import 'cheque.dart';

class SipTopUpForm extends StatefulWidget {
  final int stepNumber;

  const SipTopUpForm({super.key, this.stepNumber = 3});

  @override
  State<SipTopUpForm> createState() => _SipTopUpFormState();
}

class _SipTopUpFormState extends State<SipTopUpForm> {
  final _formKey = GlobalKey<FormBuilderState>();
  final controller = Get.find<FormDataController>();
  final dateFormat = DateFormat('dd/MM/yyyy');
  RxString selectedSipAmount = ''.obs;

  @override
  void initState() {
    super.initState();
    selectedSipAmount.value = controller.sipAmount.value;
  }

  void _updateForm3Data() {
    controller.updateForm3Data(
      schemeName: controller.schemeName.value,
      sipAmount: selectedSipAmount.value,
      otherAmount: controller.otherAmount.value,
      sipDate: controller.sipDate.value,     // just dd/MM format
      sipFrom: controller.sipFrom.value,     // full dd/MM/yyyy
      bankName: controller.form3BankName.value,
      bankAccountNumber: controller.form3BankAccountNumber.value,
    );
  }

  void _showErrorSnackBar(String message) {
    Get.snackbar(
      'Form Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  DateTime? _parseDate(String dateStr) {
    if (dateStr.isEmpty) return null;
    try {
      return dateFormat.parse(dateStr);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'SIP Top-Up Form',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF041e3f),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: FormBuilder(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProgressBar(),
                SizedBox(height: 10),
                _buildTextField(
                  name: 'schemeName',
                  label: 'Scheme Name',
                  initialValue: controller.schemeName.value,
                  onChanged: (val) => controller.schemeName.value = val ?? '',
                  validator: (val) => val?.isEmpty == true ? 'Please enter a scheme name' : null,
                ),
                SizedBox(height: 10),
                _buildStaticField('Plan', 'Regular'),
                SizedBox(height: 10),
                const Text('SIP Amount:', style: TextStyle(fontWeight: FontWeight.bold)),
                Obx(() => _buildSipAmountRadioGroup()),
                Obx(() => selectedSipAmount.value == 'other'
                    ? _buildTextField(
                  name: 'otherAmount',
                  label: 'Other Amount (if selected)',
                  keyboardType: TextInputType.number,
                  initialValue: controller.otherAmount.value,
                  onChanged: (val) => controller.otherAmount.value = val ?? '',
                  validator: _validateOtherAmount,
                )
                    : const SizedBox.shrink()),
                SizedBox(height: 10),
                _buildDatePicker(
                  name: 'sipDate',
                  label: 'SIP Date',
                  initialValue: _parseDate(controller.sipFrom.value),
                  onChanged: (date) {
                    if (date != null) {
                      // Display only dd/MM on the UI
                      String formattedSipDate = DateFormat("dd/MM").format(date);
                      controller.sipDate.value = formattedSipDate;

                      // Set sipFrom (next month full date)
                      int year = date.year;
                      int month = date.month + 1;
                      if (month > 12) {
                        month = 1;
                        year++;
                      }

                      final nextMonthDate = DateTime(year, month, date.day);
                      controller.sipFrom.value = DateFormat("dd/MM/yyyy").format(nextMonthDate);
                    }
                  },
                ),
                _buildNavigationButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF041e3f), foregroundColor: Colors.white),
          onPressed: () {
            _updateForm3Data();
            Get.to(OneTimeMandateForm());
          },
          child: const Text('Previous'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF041e3f), foregroundColor: Colors.white),
          onPressed: () async {
            if (_formKey.currentState?.saveAndValidate() ?? false) {
              _updateForm3Data();
              Get.to(ChequeUploadForm());
            } else {
              _showErrorSnackBar('Please correct the form errors');
            }
          },
          child: const Text('Next'),
        ),
      ],
    );
  }

  Widget _buildStaticField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, border: OutlineInputBorder()),
        child: Text(value, style: TextStyle(fontSize: 16)),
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
    Widget _buildTextField({
    required String name,
    required String label,
    String? initialValue,
    TextInputType keyboardType = TextInputType.text,
    void Function(String?)? onChanged,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FormBuilderTextField(
        name: name,
        initialValue: initialValue,
        decoration: InputDecoration(labelText: label, border: OutlineInputBorder()),
        keyboardType: keyboardType,
        onChanged: onChanged,
        validator: validator,
      ),
    );
  }

  Widget _buildDatePicker({
    required String name,
    required String label,
    DateTime? initialValue,
    void Function(DateTime?)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FormBuilderDateTimePicker(
        name: name,
        initialValue: initialValue,
        format: DateFormat("dd/MM"),
        decoration: InputDecoration(labelText: label, border: OutlineInputBorder()),
        inputType: InputType.date,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildSipAmountRadioGroup() {
    return FormBuilderRadioGroup<String>(
      name: 'sipAmount',
      initialValue: selectedSipAmount.value,
      onChanged: (val) {
        selectedSipAmount.value = val ?? '';
        controller.sipAmount.value = val ?? '';
      },
      options: ['20000', '10000', '5000', '1000', 'other']
          .map((amount) => FormBuilderFieldOption(
        value: amount,
        child: Text(amount == 'other' ? 'Other Amount' : 'Rs. $amount'),
      ))
          .toList(),
      decoration: const InputDecoration(border: OutlineInputBorder()),
      validator: (val) => val == null ? 'Please select an SIP amount' : null,
    );
  }
}

String? _validateOtherAmount(String? val) {
  final amount = double.tryParse(val ?? '');
  if (amount == null || amount <= 0 || amount > 25000) {
    return 'Amount must be between 1 and 25000';
  }
  return null;
}
