import 'package:flutter/material.dart';
import 'CreateFridgeScreen.dart';
import 'JoinFridgeScreen.dart';

class FirstTimeSetupScreen extends StatelessWidget {
  final int userId;

  const FirstTimeSetupScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Setup Fridge")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.kitchen, size: 100, color: Colors.green),

            const SizedBox(height: 20),

            const Text(
              "Welcome!\nCreate or Join a Fridge",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          CreateFridgeScreen(userId: userId, userName: ''),
                    ),
                  );
                },
                child: const Text("Create New Fridge"),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => JoinFridgeScreen(userId: userId),
                    ),
                  );
                },
                child: const Text("Join Existing Fridge"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
