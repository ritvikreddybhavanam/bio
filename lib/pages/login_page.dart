import 'package:bio/components/my_button.dart';
import 'package:bio/components/my_textfield.dart';
import 'package:bio/components/toggle_button.dart';
import 'package:bio/pages/forgot_password.dart';
import 'package:bio/pages/register_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../auth/signinuser.dart';
import 'Buyer/buyer_dashboard.dart';
import 'Seller/seller_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    super.dispose();
  }

  // ✅ Show dialog and clear controllers after pressing OK
  void showMessageAndClear(String message) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Message"),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  emailController.clear();
                  passwordController.clear();
                },
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  void showLoader() {
    if (isLoading) return;
    isLoading = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
  }

  void hideLoader() {
    if (!isLoading) return;
    isLoading = false;
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 30),
                child: Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 15),
                      const Mode(),
                      const SizedBox(height: 25),
                      Text(
                        "Log In",
                        style: GoogleFonts.inter(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 50),
                      MyTextField(
                        controller: emailController,
                        hintText: 'Email',
                        obscureText: false,
                        focusNode: emailFocus,
                      ),
                      const SizedBox(height: 15),
                      MyTextField(
                        controller: passwordController,
                        hintText: 'Password',
                        obscureText: true,
                        focusNode: passwordFocus,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const ForgotPassword()),
                              );
                              emailController.clear();
                              passwordController.clear();
                            },
                            child: Text(
                              "Forgot Password?",
                              style: GoogleFonts.inter(
                                color: const Color(0xFF2482F2),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),
                      MyButton(
                        text: 'Sign In',
                        onTap: () async {
                          final email = emailController.text.trim();
                          final password = passwordController.text.trim();

                          if (email.isEmpty || password.isEmpty) {
                            showMessageAndClear("All fields are required");
                            return;
                          }

                          showLoader();
                          final result = await SignInService.signInUser(
                            email: email,
                            password: password,
                          );
                          hideLoader();

                          if (!mounted) return;

                          if (result == null || result.containsKey("error")) {
                            final errorMessage = result?["error"] ?? "Login failed";
                            showMessageAndClear(errorMessage);
                            emailFocus.requestFocus();

                            if (errorMessage.toLowerCase().contains("password")) {
                              passwordFocus.requestFocus();
                            }

                            if (errorMessage.toLowerCase().contains("no account")) {
                              emailFocus.requestFocus();
                            }
                            return;
                          }

                          final role = result["role"];

                          if (role == "Buyer") {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const BuyerDashboard()),
                            );
                          } else if (role == "Seller") {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => SellerDashboard()),
                            );
                          } else {
                            showMessageAndClear("Role not recognized.");
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.only(bottom: bottomInset + 12, top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account?", style: GoogleFonts.inter()),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        PageRouteBuilder(
                          transitionDuration: const Duration(milliseconds: 400),
                          pageBuilder:
                              (context, animation, secondaryAnimation) =>
                                  const RegisterPage(),
                          transitionsBuilder: (
                            context,
                            animation,
                            secondaryAnimation,
                            child,
                          ) {
                            const begin = Offset(1.0, 0.0); // Slide from right
                            const end = Offset.zero;

                            final tween = Tween(begin: begin, end: end);
                            final curveAnimation = CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOut,
                            );

                            return SlideTransition(
                              position: tween.animate(curveAnimation),
                              child: child,
                            );
                          },
                        ),
                      );
                    },
                    child: Text(
                      "Register Now",
                      style: GoogleFonts.inter(
                        color: const Color(0xFF2482F2),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
