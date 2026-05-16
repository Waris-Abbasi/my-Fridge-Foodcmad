import 'package:flutter/material.dart';
import 'package:flutter_application_1/home_screen.dart';
import 'main_screen.dart';
import 'JoinFridgeScreen.dart';
import 'CreateFridgeScreen.dart';

class SelectFridgeScreen extends StatelessWidget {
  final int userId;
  final String userName;
  final List fridges;

  const SelectFridgeScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.fridges,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Fridge"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: fridges.length,
                itemBuilder: (context, index) {
                  final fridge = fridges[index];

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: const Icon(Icons.kitchen, color: Colors.green),
                      title: Text("Fridge ${fridge['fridgeId']}"),
                      subtitle: Text("Role: ${fridge['role']}"),
                      trailing: fridge['role'] == "Owner"
                          ? const Icon(Icons.verified, color: Colors.orange)
                          : const Icon(Icons.person, color: Colors.blue),

                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MainScreen(
                              userId: userId,
                              fridgeId: fridge['fridgeId'],
                              userName: userName, // 🔥 FIX
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text("Create"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CreateFridgeScreen(
                            userId: userId,
                            userName: userName, // 🔥 FIX
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text("join fridges"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HomeScreen(
                            userId: userId,
                            userName: userName,
                            fridgeId: 23, //
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.link),
                    label: const Text("Join"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => JoinFridgeScreen(userId: userId),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
