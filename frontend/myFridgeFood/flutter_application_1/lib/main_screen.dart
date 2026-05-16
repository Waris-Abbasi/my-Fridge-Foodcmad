import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'shopping_list_screen.dart';
import 'recipie_screen.dart';
import 'history_screen.dart';
import 'CreateFridgeScreen.dart';
import 'JoinFridgeScreen.dart';
import 'pair_user_screen.dart';
import 'notification_screen.dart';
import 'api_service.dart';

class MainScreen extends StatefulWidget {
  final int userId;
  final int fridgeId;
  final String userName;

  const MainScreen({
    super.key,
    required this.userId,
    required this.fridgeId,
    required this.userName,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;
  int notificationCount = 0;

  final List<String> titles = [
    "My Fridge Items",
    "Shopping List",
    "Recipes",
    "Fridge Users",
  ];

  late final List<Widget> screens = [
    HomeScreen(userId: widget.userId, fridgeId: widget.fridgeId, userName: ''),
    ShoppingListScreen(fridgeId: widget.fridgeId),
    RecipeScreen(
      fridgeId: widget.fridgeId,
      userId: widget.userId,
      userName: widget.userName,
    ),
    FridgeUsersScreen(fridgeId: widget.fridgeId, currentUserId: widget.userId),
  ];

  @override
  void initState() {
    super.initState();
    loadNotificationCount();
  }

  Future<void> loadNotificationCount() async {
    try {
      final data = await ApiService.getNotifications(
        widget.userId,
        widget.fridgeId,
      );

      setState(() {
        notificationCount = data.length;
      });
    } catch (_) {}
  }

  void openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HistoryScreen(fridgeId: widget.fridgeId),
      ),
    );
  }

  void showMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.person_add),
              title: const Text("Join Fridge"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => JoinFridgeScreen(userId: widget.userId),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text("Create Fridge"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateFridgeScreen(
                      userId: widget.userId,
                      userName: widget.userName,
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green,
        centerTitle: true,
        title: Text(
          titles[currentIndex],
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),

        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NotificationScreen(
                        userId: widget.userId,
                        fridgeId: widget.fridgeId,
                        //userName: widget.userName,
                      ),
                    ),
                  );

                  // 🔥 refresh count after returning
                  loadNotificationCount();
                },
              ),

              if (notificationCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      notificationCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          IconButton(icon: const Icon(Icons.history), onPressed: openHistory),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: showMenu),
        ],
      ),

      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: screens[currentIndex],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() => currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.kitchen), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: "Shopping",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: "Recipes",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: "Users"),
        ],
      ),
    );
  }
}
