import 'package:flutter/material.dart';
import 'api_service.dart';
import 'RequestScreen.dart';
import 'loginscreen.dart';

class FridgeUsersScreen extends StatefulWidget {
  final int fridgeId;
  final int currentUserId;

  const FridgeUsersScreen({
    super.key,
    required this.fridgeId,
    required this.currentUserId,
  });

  @override
  State<FridgeUsersScreen> createState() => _FridgeUsersScreenState();
}

class _FridgeUsersScreenState extends State<FridgeUsersScreen> {
  Map<String, dynamic>? fridgeData;
  List users = [];
  bool loading = true;
  String currentUserRole = "Member";

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() => loading = true);

    try {
      fridgeData = await ApiService.getFridge(widget.fridgeId);
      users = await ApiService.getFridgeUsers(widget.fridgeId);

      Map<String, dynamic>? currentUser;

      try {
        currentUser = users.firstWhere(
          (u) => u['u_Id'] == widget.currentUserId,
        );
      } catch (e) {
        currentUser = null;
      }

      currentUserRole = currentUser?['role'] ?? "Member";
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
    }

    setState(() => loading = false);
  }

  // ================= REMOVE USER =================
  Future<void> removeUser(int uId) async {
    try {
      await ApiService.removeFridgeUser(
        widget.fridgeId,
        widget.currentUserId,
        uId,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User removed successfully")),
      );

      fetchData();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // ================= MAKE OWNER FUNCTION =================
  Future<void> handleMakeOwner(int uId, String name) async {
    try {
      await ApiService.makeOwner(widget.fridgeId, widget.currentUserId, uId);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("$name is now an Owner")));

      fetchData(); // Refresh list to update UI roles
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // ================= CONFIRM DIALOGS =================
  Future<void> confirmRemove(int uId, String name) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Remove User"),
        content: Text("Are you sure you want to remove $name?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              removeUser(uId);
            },
            child: const Text("Remove"),
          ),
        ],
      ),
    );
  }

  Future<void> confirmMakeOwner(int uId, String name) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Promote to Owner"),
        content: Text("Are you sure you want to make $name an owner?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[800]),
            onPressed: () {
              Navigator.pop(context);
              handleMakeOwner(uId, name);
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }

  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Fridge Members"),
        centerTitle: true,
        backgroundColor: Colors.green,
        actions: [
          if (currentUserRole == "Owner")
            IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RequestScreen(fridgeId: widget.fridgeId),
                  ),
                ).then((_) => fetchData());
              },
            ),
          IconButton(onPressed: logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 🔥 Header Card
                Container(
                  margin: const EdgeInsets.all(15),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green.shade400, Colors.green.shade700],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.kitchen, size: 50, color: Colors.white),
                      const SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fridgeData?['Fridge_Name'] ?? '',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            "Rating: ${fridgeData?['Rating']}",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 👥 Users List
                Expanded(
                  child: ListView.builder(
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      var user = users[index];
                      bool isSelf = user['u_Id'] == widget.currentUserId;
                      bool isOwner = user['role'] == "Owner";

                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade300,
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isOwner
                                ? Colors.amber[100]
                                : Colors.green.shade200,
                            child: Text(user['u_Name'][0].toUpperCase()),
                          ),
                          title: Text(user['u_Name']),
                          subtitle: Text(user['role']),
                          trailing:
                              (currentUserRole == "Owner" &&
                                  !isSelf &&
                                  !isOwner)
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // 👑 Make Owner Button
                                    IconButton(
                                      icon: const Icon(
                                        Icons.stars,
                                        color: Colors.amber,
                                      ),
                                      onPressed: () => confirmMakeOwner(
                                        user['u_Id'],
                                        user['u_Name'],
                                      ),
                                    ),
                                    // ❌ Remove User Button
                                    IconButton(
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => confirmRemove(
                                        user['u_Id'],
                                        user['u_Name'],
                                      ),
                                    ),
                                  ],
                                )
                              : (isOwner
                                    ? const Icon(
                                        Icons.verified,
                                        color: Colors.blue,
                                        size: 20,
                                      )
                                    : null),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
