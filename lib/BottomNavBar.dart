import 'package:ads/Banklist.dart';
import 'package:ads/calculator/calc/profilepage.dart';
import 'package:flashy_tab_bar2/flashy_tab_bar2.dart';
import 'package:flutter/material.dart';

import 'kotak_bank/Form1.dart';
import 'Formpage.dart';
import 'NotificationPage.dart';
import 'home.dart';

class BottomNavBar extends StatefulWidget {
  final int selectedIndex;

  const BottomNavBar({Key? key, required this.selectedIndex}) : super(key: key);

  @override
  _BottomNavBarState createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Use pushReplacement to avoid stacking the navigation and replace the screen
    switch (index) {
      case 0:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => const Home()));
        break;
      case 1:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => BankList()));
        break;
      case 2:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) =>  ChatScreen()));
        break;
      case 3:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => const SipPage()));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FlashyTabBar(
      selectedIndex: _selectedIndex, // Ensure this correctly reflects the state
      showElevation: true,
      onItemSelected: _onItemTapped, // Set the callback for item selection
      items: [
        FlashyTabBarItem(
          icon: Icon(Icons.home),
          title: Text('Home'),
        ),
        FlashyTabBarItem(
          icon: Icon(Icons.list_alt_rounded),
          title: Text('Form'),
        ),
        FlashyTabBarItem(
          icon: Icon(Icons.smart_toy_rounded),
          title: Text('AI'),
        ),
        FlashyTabBarItem(
          icon: Icon(Icons.calculate_outlined),
          title: Text('Calculator'),
        ),
      ],
    );
  }
}