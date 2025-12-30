import 'package:ads/calculator/calc/storage_helper.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../BottomNavBar.dart';
import '../../drawer.dart';


class SipPage extends StatefulWidget {
  const SipPage({super.key});

  @override
  _SipPageState createState() => _SipPageState();
}

class _SipPageState extends State<SipPage> {
  final TextEditingController initialInvestmentController = TextEditingController();
  final TextEditingController rateOfReturnController = TextEditingController();
  final TextEditingController durationController = TextEditingController();

  double? investedAmount;
  double? maturityValue;
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    initialInvestmentController.dispose();
    rateOfReturnController.dispose();
    durationController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    history = await StorageHelper.loadHistory();
    setState(() {});
  }

  void _calculateResults() {
    if (initialInvestmentController.text.isNotEmpty &&
        rateOfReturnController.text.isNotEmpty &&
        durationController.text.isNotEmpty) {
      setState(() {
        double initialInvestment = double.parse(initialInvestmentController.text);
        double rateOfReturn = double.parse(rateOfReturnController.text);
        int duration = int.parse(durationController.text);

        investedAmount = initialInvestment * duration * 12;
        maturityValue = calculateSIP(initialInvestment, rateOfReturn, duration);

        history.add({
          'investedAmount': investedAmount!.toStringAsFixed(2),
          'maturityValue': maturityValue!.toStringAsFixed(2),
          'duration': duration,
        });

        StorageHelper.saveHistory(history);
      });
    }
  }

  double calculateSIP(double initialInvestment, double annualRate, int years) {
    double monthlyRate = annualRate / 12 / 100;
    int months = years * 12;
    return initialInvestment * (pow(1 + monthlyRate, months) - 1) / monthlyRate * (1 + monthlyRate);
  }

  Future<bool> _onWillPop(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirm Exit"),
          content: const Text("Do you really want to exit the SIP Calculator?"),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text("Yes"),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text("No"),
            ),
          ],
        );
      },
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => _onWillPop(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text("SIP Calculator", style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,)),
          backgroundColor: const Color(0xFF041e3f),
          iconTheme: const IconThemeData(color: Colors.white),
          elevation: 4,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildInputCard("Initial Investment (₹)", initialInvestmentController, Icons.account_balance_wallet),
              const SizedBox(height: 20),
              _buildInputCard("Rate of Return (% per annum)", rateOfReturnController, Icons.percent),
              const SizedBox(height: 20),
              _buildInputCard("Duration (years)", durationController, Icons.calendar_today),
              const SizedBox(height: 20),

              // Invested Amount Column
              _buildResultCard("Invested Amount (₹)", investedAmount),
              const SizedBox(height: 20),

              // Maturity Value Column
              _buildResultCard("Maturity Value (₹)", maturityValue),
              const SizedBox(height: 30),

              // Buttons Row (Calculate & Clear)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.4,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF041e3f),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _calculateResults,
                      child: const Text("Calculate", style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.4,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF041e3f),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        setState(() {
                          initialInvestmentController.clear();
                          rateOfReturnController.clear();
                          durationController.clear();
                          investedAmount = null;
                          maturityValue = null;
                        });
                      },
                      child: const Text("Clear", style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),
              const Text("Calculation History", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

              history.isEmpty
                  ? const Text("No calculations yet.")
                  : Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final item = history[index];
                    return ListTile(
                      title: Text("Invested: ₹${item['investedAmount']}, Maturity: ₹${item['maturityValue']}"),
                      subtitle: Text("Duration: ${item['duration']} years"),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const BottomNavBar(selectedIndex: 3),
        drawer: const CustomDrawer(),
      ),
    );
  }

  Widget _buildInputCard(String label, TextEditingController controller, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF041e3f)),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: label),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(String label, double? value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.attach_money, color: const Color(0xFF041e3f)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value != null ? "$label: ₹${value.toStringAsFixed(2)}" : "$label: -",
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
