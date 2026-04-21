import 'package:flutter/material.dart';
import 'api_service.dart';
import 'loginscreen.dart'; // 👈 add this

class FridgeUsersScreen extends StatefulWidget {
  final int fridgeId;

  const FridgeUsersScreen({super.key, required this.fridgeId});

  @override
  State<FridgeUsersScreen> createState() => _FridgeUsersScreenState();
}

class _FridgeUsersScreenState extends State<FridgeUsersScreen> {
  Map<String, dynamic>? fridgeData;
  List<Map<String, dynamic>> users = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchFridgeUsers();
  }

  Future<void> fetchFridgeUsers() async {
    setState(() => loading = true);
    try {
      fridgeData = await ApiService.getFridge(widget.fridgeId);
      users = await ApiService.getFridgeUsers(widget.fridgeId);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching fridge users: $e")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> addUser() async {
    int newUserId = 20;
    try {
      await ApiService.addFridgeUser(widget.fridgeId, newUserId, 'Member');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("User added")));
      fetchFridgeUsers();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to add user: $e")));
    }
  }

  Future<void> removeUser(int uId) async {
    try {
      await ApiService.removeFridgeUser(widget.fridgeId, uId);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("User removed")));
      fetchFridgeUsers();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to remove user: $e")));
    }
  }

  // ✅ ONLY ADDED THIS
  Future<void> logout() async {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.green,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        actions: [
          IconButton(
            onPressed: addUser,
            icon: const Icon(Icons.person_add),
            tooltip: "Add User",
          ),

          // ✅ LOGOUT BUTTON ADDED
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: fetchFridgeUsers,
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(10),
                children: [
                  if (fridgeData != null)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.green.shade300,
                            Colors.green.shade600,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.kitchen,
                          size: 50,
                          color: Colors.white,
                        ),
                        title: Text(
                          fridgeData!['Fridge_Name'] ?? 'Unknown Fridge',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        subtitle: Text(
                          "${fridgeData!['Rating'] ?? 'N/A'} / 5",
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  ...users.map((user) {
                    return ListTile(
                      title: Text(user['u_Name'] ?? 'Unknown'),
                      subtitle: Text(user['role'] ?? ''),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.remove_circle,
                          color: Colors.red,
                        ),
                        onPressed: () => removeUser(user['u_Id']),
                      ),
                    );
                  }),
                ],
              ),
      ),
    );
  }
}
