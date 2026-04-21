import 'package:flutter/material.dart';
import 'api_service.dart';
import 'main_screen.dart';

class JoinFridgeScreen extends StatefulWidget {
  final int userId;

  const JoinFridgeScreen({super.key, required this.userId});

  @override
  State<JoinFridgeScreen> createState() => _JoinFridgeScreenState();
}

class _JoinFridgeScreenState extends State<JoinFridgeScreen> {
  final TextEditingController fridgeIdController = TextEditingController();
  bool isLoading = false;

  void joinFridge() async {
    String fridgeIdText = fridgeIdController.text.trim();

    if (fridgeIdText.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Enter Fridge ID")));
      return;
    }

    setState(() => isLoading = true);

    try {
      var response = await ApiService.joinFridge(
        int.parse(fridgeIdText),
        widget.userId,
      );

      setState(() => isLoading = false);

      if (response == true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Joined Successfully 🎉")));

        // 👉 Navigate to Home / Fridge Screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MainScreen(
              userId: widget.userId,
              fridgeId: int.parse(fridgeIdController.text),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Already joined or error")),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Join Fridge")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 30),

            const Text(
              "Enter Fridge ID to Join",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: fridgeIdController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "Fridge ID",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : joinFridge,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Join"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
