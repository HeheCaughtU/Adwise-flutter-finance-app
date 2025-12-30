import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'dart:async';
import 'Login.dart';
import 'authentication.dart';
 // Import your home screen

class SplashScreen2 extends StatefulWidget {
  @override
  _SplashScreen2State createState() => _SplashScreen2State();
}

class _SplashScreen2State extends State<SplashScreen2>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5), // Overall animation duration
    );

    // Smooth pop-up effect without initial shrink
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 20), // Pop up (slow for 2 sec)
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 15), // Back to normal size
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 20), // Pop up again
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 15), // Settle at normal size
    ]).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.forward();

    // Navigate to Home Screen after animation completes
    Future.delayed(const Duration(seconds: 2), () {
      FirebaseAuth.instance.authStateChanges().listen((User? user) {
        if (user != null) {
          // If the user is logged in, navigate to the AuthenticationPage
          Get.off(() => const AuthenticationPage());
        } else {
          // If the user is not logged in, navigate to the Login page
          Get.off(() => const Login());
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF041E3F), // Dark blue background
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value, // Smooth pop effect
              child: CircleAvatar(
                radius: 80, // Circular logo
                backgroundColor: Colors.white, // White border effect
                child: ClipOval(
                  child: Image.asset(
                    "assets/sam1.png",
                    width: 130,
                    height: 130,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Text(
                        "Image Not Found",
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
