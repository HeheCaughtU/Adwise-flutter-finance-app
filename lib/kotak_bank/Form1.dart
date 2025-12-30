import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../BottomNavBar.dart';
import 'Form2.dart';
import '../FormDataController.dart';
import '../drawer.dart';

class SystematicInvestmentForm extends StatefulWidget {
  final int stepNumber;

  const SystematicInvestmentForm({super.key, this.stepNumber = 1});

  @override
  _SystematicInvestmentFormState createState() => _SystematicInvestmentFormState();
}

class _SystematicInvestmentFormState extends State<SystematicInvestmentForm> {
  final _formKey = GlobalKey<FormBuilderState>();
  final controller = Get.put(FormDataController());

  final firstApplicantNameController = TextEditingController();
  final firstApplicantPanController = TextEditingController();
  final secondApplicantNameController = TextEditingController();
  final secondApplicantPanController = TextEditingController();
  final thirdApplicantNameController = TextEditingController();
  final thirdApplicantPanController = TextEditingController();



  @override
  void initState() {
    super.initState();
    _initializeFormData();
  }

  void _initializeFormData() {
    firstApplicantNameController.text = controller.firstApplicantName.value;
    firstApplicantPanController.text = controller.firstApplicantPan.value;
    secondApplicantNameController.text = controller.secondApplicantName.value;
    secondApplicantPanController.text = controller.secondApplicantPan.value;
    thirdApplicantNameController.text = controller.thirdApplicantName.value;
    thirdApplicantPanController.text = controller.thirdApplicantPan.value;
  }


  void _updateControllerData() {
    controller.updateForm1Data(
      firstApplicantName: firstApplicantNameController.text,
      firstApplicantPan: firstApplicantPanController.text,
      secondApplicantName: secondApplicantNameController.text,
      secondApplicantPan: secondApplicantPanController.text,
      thirdApplicantName: thirdApplicantNameController.text,
      thirdApplicantPan: thirdApplicantPanController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Bank Form",
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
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
              padding: const EdgeInsets.all(10.0),
              child: FormBuilder(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Systematic Investment Plan Form - Top-up Facility',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      _buildTextField(firstApplicantNameController, 'firstApplicantName', "First Applicant Name", true),
                      const SizedBox(height: 10),
                      _buildTextField(firstApplicantPanController, 'firstApplicantPan', "First Applicant PAN", true, pan: true),
                      const SizedBox(height: 10),
                      _buildTextField(secondApplicantNameController, 'secondApplicantName', "Second Applicant Name", false),
                      const SizedBox(height: 10),
                      _buildTextField(secondApplicantPanController, 'secondApplicantPan', "Second Applicant PAN", false, pan: true),
                      const SizedBox(height: 10),
                      _buildTextField(thirdApplicantNameController, 'thirdApplicantName', "Third Applicant Name", false),
                      const SizedBox(height: 10),
                      _buildTextField(thirdApplicantPanController, 'thirdApplicantPan', "Third Applicant PAN", false, pan: true),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF041e3f), foregroundColor: Colors.white),
                            onPressed: () async {
                              if (_formKey.currentState?.saveAndValidate() ?? false) {
                                _updateControllerData();
                                Get.to(() => OneTimeMandateForm());
                              } else {
                                print('Form is invalid');
                              }
                            },
                            child: const Text('Next'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNavBar(selectedIndex: 1),
      drawer: const CustomDrawer(),
    );
  }
  Widget _buildTextField(
      TextEditingController controller,
      String name,
      String labelText,
      bool required,
      {bool pan = false}) {
    return FormBuilderTextField(
      controller: controller,
      name: name,
      decoration: InputDecoration(
        labelText: labelText,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (required && (value == null || value.isEmpty)) {
          return '$labelText is required';
        }
        if (pan && value != null && value.isNotEmpty) {
          if (!RegExp(r'^[A-Z]{5}\d{4}[A-Z]{1}$').hasMatch(value)) {
            return 'Invalid PAN format (ABCDE1234F)';
          }
        }
        return null;
      },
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
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF041e3f)),
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF041e3f)),
              minHeight: 10,
            ),
          ),
        ],
      ),
    );
  }
}
