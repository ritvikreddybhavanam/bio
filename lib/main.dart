import 'package:bio/components/appcolors.dart';
import 'package:bio/pages/Buyer/buyer_dashboard.dart';
import 'package:bio/pages/Seller/seller_dashboard.dart';
import 'package:bio/pages/get_started.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(ChangeNotifierProvider(create: (_) => ThemeController(), child: const MyApp()));
}

/* ----------------- APP ROOT ----------------- */

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Role-Based App',
      theme: ThemeData(
        scaffoldBackgroundColor: theme.colors.background,
        primaryColor: theme.colors.primaryBlue,
        brightness: theme.isDarkMode ? Brightness.dark : Brightness.light,
      ),

      // ✅ still SplashScreen, but smarter now
      home: const SplashScreen(),
    );
  }
}

/* ----------------- SPLASH SCREEN ----------------- */

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _handleStartup();
  }

  Future<void> _handleStartup() async {
    final prefs = await SharedPreferences.getInstance();

    final isFirstInstall = prefs.getBool("first_install") ?? true;

    // ✅ FIRST INSTALL → DIRECT GET STARTED (NO LOADING)
    if (isFirstInstall) {
      await prefs.setBool("first_install", false);
      _goToGetStarted();
      return;
    }

    // ✅ NORMAL APP FLOW
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _goToGetStarted();
      return;
    }

    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

      final data = snapshot.data();

      if (data == null || !data.containsKey('role')) {
        await FirebaseAuth.instance.signOut();
        _goToGetStarted();
        return;
      }

      final role = data['role'];

      if (role == 'Buyer') {
        _goToBuyerDashboard();
      } else if (role == 'Seller') {
        _goToSellerDashboard();
      } else {
        await FirebaseAuth.instance.signOut();
        _goToGetStarted();
      }
    } catch (e) {
      await FirebaseAuth.instance.signOut();
      _goToGetStarted();
    }
  }

  /* ------------ NAVIGATION'S ------------ */

  void _goToGetStarted() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const GetStartedPage(),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0), // 👉 start from right
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
            child: child,
          );
        },
      ),
    );
  }

  void _goToBuyerDashboard() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const BuyerDashboard(),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          );
        },
      ),
    );
  }

  void _goToSellerDashboard() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => SellerDashboard(),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();

    return Scaffold(
      backgroundColor: theme.colors.background,
      body: const Center(
        child: SizedBox.shrink(), // ✅ no loader shown
      ),
    );
  }
}
