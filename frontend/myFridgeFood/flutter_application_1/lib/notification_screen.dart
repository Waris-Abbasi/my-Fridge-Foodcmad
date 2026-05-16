import 'package:flutter/material.dart';
import 'package:flutter_application_1/check_ingredients_screen.dart';
import 'api_service.dart';

class NotificationScreen extends StatefulWidget {
  final int userId;
  final int fridgeId;

  const NotificationScreen({
    super.key,
    required this.userId,
    required this.fridgeId,
  });

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List notifications = [];
  List filteredNotifications = []; // Filtered data for display
  bool loading = true;

  // --- Filter Variables ---
  String selectedFilter = "All";
  final List<String> filterOptions = [
    "All",
    "Alerts",
    "Requests",
    "Stock",
    "Read",
  ];

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  // ================= FETCH DATA =================
  void fetchNotifications() async {
    setState(() => loading = true);

    try {
      // Auto-trigger background checks
      await ApiService.checkLowStock();
      await ApiService.checkExpiry();

      final data = await ApiService.getNotifications(
        widget.userId,
        widget.fridgeId,
      );

      setState(() {
        notifications = data;
        applyFilter(selectedFilter); // Refresh filters after fetch
        loading = false;
      });
    } catch (e) {
      setState(() {
        notifications = [];
        filteredNotifications = [];
        loading = false;
      });
    }
  }

  // ================= FILTER LOGIC =================
  void applyFilter(String filter) {
    setState(() {
      selectedFilter = filter;
      if (filter == "All") {
        filteredNotifications = notifications;
      } else if (filter == "Alerts") {
        filteredNotifications = notifications.where((n) {
          final type = n["type"]?.toString().toLowerCase() ?? "";
          return type.contains("expiry") ||
              type.contains("expired") ||
              type.contains("warning");
        }).toList();
      } else if (filter == "Requests") {
        filteredNotifications = notifications.where((n) {
          final type = n["type"]?.toString().toLowerCase() ?? "";
          return type.contains("request") || type.contains("taken");
        }).toList();
      } else if (filter == "Stock") {
        filteredNotifications = notifications.where((n) {
          final type = n["type"]?.toString().toLowerCase() ?? "";
          return type.contains("low") || type.contains("missing");
        }).toList();
      } else if (filter == "Read") {
        filteredNotifications = notifications
            .where((n) => n["is_Read"] == true)
            .toList();
      }
    });
  }

  // ================= ICON COLOR =================
  Color getIconColor(String? type) {
    switch (type) {
      case "expiry":
        return Colors.orange;
      case "expired":
        return Colors.red;
      case "low":
        return Colors.amber;
      case "recipe-missing":
        return Colors.purple;
      case "recipe-request":
        return Colors.blue;
      case "ingredient-missing":
        return Colors.green;
      case "ingredient-taken":
        return Colors.green;
      case "ingredient-accepted":
        return Colors.teal;
      case "recipe":
        return Colors.deepOrange;
      default:
        return Colors.grey;
    }
  }

  // ================= ICON DATA =================
  IconData getIcon(String? type) {
    switch (type) {
      case "expiry":
      case "expired":
        return Icons.timer;
      case "low":
        return Icons.warning;
      case "recipe-missing":
        return Icons.restaurant;
      case "recipe-request":
        return Icons.notifications_active;
      case "ingredient-missing":
      case "ingredient-taken":
        return Icons.shopping_cart;
      case "ingredient-accepted":
        return Icons.check_circle;
      case "recipe":
        return Icons.food_bank;
      default:
        return Icons.notifications;
    }
  }

  // ================= ACCEPT INGREDIENT =================
  Future<void> acceptIngredient(dynamic n) async {
    try {
      await ApiService.acceptIngredient(
        fridgeId: widget.fridgeId,
        userId: widget.userId,
        ingredientName: n["ingredientName"] ?? "",
        recipeName: n["recipeName"] ?? "",
      );

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Ingredient accepted ✅")));

      fetchNotifications();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Error ❌")));
    }
  }

  // ================= START COOKING =================
  Future<void> startCooking(dynamic n) async {
    try {
      final fridgeId = widget.fridgeId;
      final recipeId = n["recipe_Id"] ?? n["recipeId"];
      final recipeName = n["recipeName"] ?? "";

      if (recipeId == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Recipe ID missing ❌")));
        return;
      }

      await ApiService.recipeSelected(
        fridgeId: fridgeId,
        userId: widget.userId,
        userName: widget.userId.toString(),
        recipeName: recipeName,
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CheckIngredientsScreen(
            fridgeId: fridgeId,
            recipeId: recipeId,
            recipeName: recipeName,
            userId: widget.userId,
            userName: widget.userId.toString(),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error ❌ $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6fb),
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: Colors.green,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchNotifications,
          ),
        ],
      ),
      body: Column(
        children: [
          // ================= FILTER BAR (HORIZONTAL CHIPS) =================
          Container(
            width: double.infinity,
            color: Colors.green,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: filterOptions.map((filter) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: selectedFilter == filter,
                      selectedColor: Colors.white,
                      backgroundColor: Colors.green.shade400,
                      labelStyle: TextStyle(
                        color: selectedFilter == filter
                            ? Colors.green
                            : Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (bool selected) {
                        if (selected) applyFilter(filter);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // ================= MAIN CONTENT =================
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : filteredNotifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.notifications_off,
                          size: 60,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "No $selectedFilter Notifications",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async => fetchNotifications(),
                    child: ListView.builder(
                      itemCount: filteredNotifications.length,
                      padding: const EdgeInsets.only(top: 10, bottom: 20),
                      itemBuilder: (context, index) {
                        final n = filteredNotifications[index];
                        final type = n["type"]?.toString();

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              children: [
                                // --- Notification Item ---
                                ListTile(
                                  leading: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: getIconColor(
                                        type,
                                      ).withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      getIcon(type),
                                      color: getIconColor(type),
                                    ),
                                  ),
                                  title: Text(
                                    n["message"] ?? "",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 15,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      type?.toUpperCase() ?? "GENERAL",
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade600,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  trailing: _buildTrailing(n, type),
                                ),

                                // --- Action: Recipe Request ---
                                if (type == "recipe-request")
                                  _buildActionButton(
                                    label: "Start Cooking",
                                    color: Colors.green,
                                    icon: Icons.restaurant,
                                    onPressed: () => startCooking(n),
                                  ),

                                // --- Action: Ingredient Taken ---
                                if (type == "ingredient-taken")
                                  _buildActionButton(
                                    label: "Accept Ingredient",
                                    color: Colors.orange,
                                    icon: Icons.check_circle_outline,
                                    onPressed: () => acceptIngredient(n),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ================= WIDGET HELPERS =================

  Widget _buildTrailing(dynamic n, String? type) {
    if (type == "ingredient-missing") {
      return IconButton(
        icon: const Icon(Icons.shopping_cart_checkout, color: Colors.green),
        onPressed: () async {
          try {
            final ingredient = n["message"]
                .toString()
                .split("|")[0]
                .replaceAll("Missing:", "")
                .trim();

            await ApiService.claimIngredient(
              fridgeId: n["fridge_Id"],
              recipeId: n["recipe_Id"],
              userId: widget.userId,
              userName: widget.userId.toString(),
              ingredientName: ingredient,
            );

            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("You claimed $ingredient ✅")),
            );
            fetchNotifications();
          } catch (e) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("Error ❌ $e")));
          }
        },
      );
    } else {
      return (n["is_Read"] == true)
          ? const Icon(Icons.done_all, color: Colors.green, size: 20)
          : const Icon(Icons.circle, color: Colors.red, size: 10);
    }
  }

  Widget _buildActionButton({
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: SizedBox(
        width: double.infinity,
        height: 40,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          icon: Icon(icon, size: 18),
          label: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }
}
