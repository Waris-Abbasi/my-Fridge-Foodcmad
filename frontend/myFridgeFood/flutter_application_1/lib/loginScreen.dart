import 'package:flutter/material.dart';
import 'FirstTimeSetupScreen.dart';
import 'api_service.dart';
import 'main_screen.dart';
import 'signup_screen.dart';
import 'select_fridge_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  bool passwordVisible = false;

  void loginUser() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      print(" VALIDATION ERROR: Empty fields");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("All fields are required")));
      return;
    }

    setState(() => loading = true);

    try {
      print(" LOGIN REQUEST STARTED");
      print(" Email: $email");
      print(" Password: $password");

      final List result = await ApiService.login(email, password);

      print(" RAW LOGIN RESPONSE: $result");

      if (result.isEmpty) {
        print(" LOGIN FAILED: Empty response");
        throw Exception("Invalid Email or Password");
      }

      print("👤 USER DATA: ${result[0]}");

      int userId = result[0]['u_Id'];
      String userName = result[0]['u_Name'];

      print(" USER ID: $userId");
      print(" USER NAME: $userName");

      List fridges = result.where((e) => e['fridgeId'] != 0).toList();

      print(" FRIDGES LIST: $fridges");

      // navigation debug
      print(" NAVIGATION STARTED");

      if (!mounted) return;

      if (fridges.isEmpty) {
        print(" GOING TO FIRST TIME SETUP");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => FirstTimeSetupScreen(userId: userId),
          ),
        );
      } else if (fridges.length == 1) {
        print(" GOING TO MAIN SCREEN");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MainScreen(
              userId: userId,
              fridgeId: fridges[0]['fridgeId'],
              userName: userName,
            ),
          ),
        );
      } else {
        print(" GOING TO SELECT FRIDGE SCREEN");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => SelectFridgeScreen(
              userId: userId,
              userName: userName,
              fridges: fridges,
            ),
          ),
        );
      }
    } catch (e) {
      print(" LOGIN ERROR CAUGHT:");
      print(" ERROR TYPE: ${e.runtimeType}");
      print("ERROR DETAILS: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      print(" LOGIN PROCESS ENDED");
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade400, Colors.blue.shade900],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Icon(Icons.lock, size: 100, color: Colors.white),
                const SizedBox(height: 20),

                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: "Email",
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: Icon(Icons.email),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: passwordController,
                  obscureText: !passwordVisible,
                  decoration: InputDecoration(
                    labelText: "Password",
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        passwordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() => passwordVisible = !passwordVisible);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                ElevatedButton(
                  onPressed: loading ? null : loginUser,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue,
                  ),
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.blue)
                      : const Text("Login", style: TextStyle(fontSize: 18)),
                ),

                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: TextStyle(color: Colors.white),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SignUpScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        "Sign Up",
                        style: TextStyle(
                          color: Colors.yellowAccent,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
