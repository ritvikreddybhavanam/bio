import 'package:bio/components/my_button.dart';
import 'package:bio/components/my_textfield.dart';
import 'package:bio/components/toggle_button.dart';
import 'package:bio/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../auth/signupuser.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final confirmPasswordFocus = FocusNode();

  String selectedRole = "Buyer";
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    confirmPasswordFocus.dispose();
    super.dispose();
  }

  // ✅ Success message and Navigate
  void showMessageAndNavigate(String message) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Success"),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                },
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  // ✅ Error Message and Clear Fields
  void showErrorAndClearFields(String message) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Error"),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);

                  // ✅ Clear all inputs
                  emailController.clear();
                  passwordController.clear();
                  confirmPasswordController.clear();

                  // ✅ Remove focus
                  emailFocus.unfocus();
                  passwordFocus.unfocus();
                  confirmPasswordFocus.unfocus();
                },
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  Future<void> registerUser() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirm = confirmPasswordController.text.trim();

    if (email.isEmpty || password.isEmpty || confirm.isEmpty) {
      showErrorAndClearFields("All fields are required");
      return;
    }

    if (password.length < 6) {
      showErrorAndClearFields("Password must be at least 6 characters");
      return;
    }

    if (password != confirm) {
      showErrorAndClearFields("Passwords do not match");
      return;
    }

    setState(() => isLoading = true);

    final result = await CreateUserService.createNewUser(
      email: email,
      password: password,
      role: selectedRole,
    );

    setState(() => isLoading = false);
    if (!mounted) return;

    if (result != "success") {
      showErrorAndClearFields(result ?? "Registration Failed");
      return;
    }

    // ✅ Navigate only after success OK
    showMessageAndNavigate(
      "Registration successful! Please check your email to verify your account.",
    );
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
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    const Mode(),
                    const SizedBox(height: 20),
                    Text(
                      "Create Account",
                      style: GoogleFonts.inter(fontSize: 34, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 40),

                    MyTextField(
                      controller: emailController,
                      focusNode: emailFocus,
                      hintText: "Email",
                      obscureText: false,
                    ),

                    const SizedBox(height: 15),

                    MyTextField(
                      controller: passwordController,
                      focusNode: passwordFocus,
                      hintText: "Password",
                      obscureText: true,
                    ),

                    const SizedBox(height: 15),

                    MyTextField(
                      controller: confirmPasswordController,
                      focusNode: confirmPasswordFocus,
                      hintText: "Confirm Password",
                      obscureText: true,
                    ),

                    const SizedBox(height: 25),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Register as",
                            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              ChoiceChip(
                                label: const Text("Buyer"),
                                selected: selectedRole == "Buyer",
                                onSelected: (_) => setState(() => selectedRole = "Buyer"),
                              ),
                              const SizedBox(width: 10),
                              ChoiceChip(
                                label: const Text("Seller"),
                                selected: selectedRole == "Seller",
                                onSelected:
                                    (_) => setState(() => selectedRole = "Seller"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    isLoading
                        ? const CircularProgressIndicator()
                        : MyButton(text: "Register", onTap: registerUser),
                  ],
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.only(bottom: bottomInset + 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have an account?"),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        PageRouteBuilder(
                          transitionDuration: const Duration(milliseconds: 400),
                          pageBuilder:
                              (context, animation, secondaryAnimation) =>
                                  const LoginPage(),
                          transitionsBuilder: (
                            context,
                            animation,
                            secondaryAnimation,
                            child,
                          ) {
                            const begin = Offset(-1.0, 0.0); // Slide from right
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
                    child: const Text(
                      "Login Here",
                      style: TextStyle(
                        color: Color(0xFF2482F2),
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
