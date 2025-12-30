import 'package:flutter/material.dart';
import 'BottomNavBar.dart';
import 'kotak_bank/Form1.dart';
import 'HDFCForm.dart';
import 'ICICIForm.dart';
import 'AxisForm.dart';
import 'SBIForm.dart';
import 'PNBForm.dart';
import 'drawer.dart';

class BankList extends StatefulWidget {
  @override
  _BankListState createState() => _BankListState();
}

class _BankListState extends State<BankList> {
  final List<Map<String, dynamic>> banks = [
    {"name": "HDFC Bank", "form": HDFCForm()},
    {"name": "ICICI Bank", "form": ICICIForm()},
    {"name": "Axis Bank", "form": AxisForm()},
    {"name": "State Bank of India", "form": SBIForm()},
    {"name": "Punjab National Bank", "form": PNBForm()},
    {"name": "Kotak Mahindara Bank", "form": SystematicInvestmentForm()},
    // Add other banks and their respective forms here.
  ];

  List<Map<String, dynamic>> filteredBanks = [];
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    filteredBanks = banks; // Initially, show all banks.
  }

  void updateSearchQuery(String query) {
    setState(() {
      searchQuery = query;
      filteredBanks = banks
          .where((bank) =>
          bank["name"].toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Bank List",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF041e3f),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 4,
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(8.0),
            color: Colors.grey[200], // Light grey background for search bar
            child: TextField(
              onChanged: updateSearchQuery,
              decoration: InputDecoration(
                hintText: "Search for a bank...",
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          // Bank List
          Expanded(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: ListView.builder(
                itemCount: filteredBanks.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => filteredBanks[index]["form"],
                        ),
                      );
                    },
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      elevation: 4,
                      child: ListTile(
                        leading: Icon(
                          Icons.account_balance,
                          color: const Color(0xFF0077B6),
                          size: 30,
                        ),
                        title: Text(
                          filteredBanks[index]["name"],
                          style: const TextStyle(
                            color: Color(0xFF004b8d),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.grey,
                          size: 18,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNavBar(selectedIndex: 1),
      drawer: const CustomDrawer(),
    );
  }
}
