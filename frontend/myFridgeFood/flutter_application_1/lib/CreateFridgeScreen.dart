import 'package:flutter/material.dart';
import 'api_service.dart';
import 'main_screen.dart';

class CreateFridgeScreen extends StatefulWidget {
  final int userId;
  final String userName;

  const CreateFridgeScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  State<CreateFridgeScreen> createState() => _CreateFridgeScreenState();
}

class _CreateFridgeScreenState extends State<CreateFridgeScreen> {
  final TextEditingController nameController = TextEditingController();
  int rating = 1;
  bool loading = false;

  void createFridge() async {
    final name = nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => loading = true);

    try {
      final res = await ApiService.createFridge(widget.userId, name, rating);

      final fridgeId = res['fridgeId'];

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => MainScreen(
            userId: widget.userId,
            fridgeId: fridgeId,
            userName: widget.userName, // 🔥 FIX
          ),
        ),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Fridge")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Fridge Name"),
            ),

            const SizedBox(height: 20),

            DropdownButton<int>(
              value: rating,
              items: [1, 2, 3]
                  .map(
                    (e) => DropdownMenuItem(value: e, child: Text("$e Stars")),
                  )
                  .toList(),
              onChanged: (v) => setState(() => rating = v!),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: loading ? null : createFridge,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Create"),
            ),
          ],
        ),
      ),
    );
  }
}
