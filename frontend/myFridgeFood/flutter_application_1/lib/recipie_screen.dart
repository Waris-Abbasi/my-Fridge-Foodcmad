import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'check_ingredients_screen.dart';

class RecipeScreen extends StatefulWidget {
  final int fridgeId;
  final int userId;
  final String userName;

  const RecipeScreen({
    super.key,
    required this.fridgeId,
    required this.userId,
    required this.userName,
  });

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  List recipes = [];
  List filteredRecipes = []; // Filtered list for display
  bool loading = true;

  // --- Filter Variables ---
  TextEditingController searchController = TextEditingController();
  String selectedCategory = "All";
  List<String> recipeCategories = [
    "All",
    "Breakfast",
    "Lunch",
    "Dinner",
    "Dessert",
    "Snacks",
  ];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final data = await ApiService.getRecipes(widget.fridgeId);
    setState(() {
      recipes = data;
      filteredRecipes = data; // Initially show all
      loading = false;
    });
  }

  // ---------------- FILTER LOGIC ----------------
  void applyFilters() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredRecipes = recipes.where((r) {
        final name = (r['recipe_Name'] ?? "").toString().toLowerCase();

        // 1. Search Filter
        bool matchesSearch = name.contains(query);

        // 2. Category Filter (Assuming your API returns 'cat_Name' for recipes too)
        bool matchesCategory =
            selectedCategory == "All" ||
            (r['cat_Name'] ?? "") == selectedCategory;

        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  // ================= USER SELECT + SEND REQUEST (RESTORED) =================
  Future<void> openUserSelector(int recipeId, String recipeName) async {
    final users = await ApiService.getFridgeUsers(widget.fridgeId);
    List<int> selectedUsers = [];

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Select User"),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final u = users[index];
                    return CheckboxListTile(
                      title: Text(u["u_Name"]),
                      value: selectedUsers.contains(u["u_Id"]),
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            selectedUsers.add(u["u_Id"]);
                          } else {
                            selectedUsers.remove(u["u_Id"]);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final nav = Navigator.of(context);
                    nav.pop();
                    for (int id in selectedUsers) {
                      await ApiService.sendRecipeRequest(
                        fridgeId: widget.fridgeId,
                        recipeId: recipeId,
                        userId: widget.userId,
                        targetUserId: id,
                        userName: widget.userName,
                        recipeName: recipeName,
                      );
                    }
                    if (!mounted) return;
                    messenger.showSnackBar(
                      const SnackBar(content: Text("Request Sent ✅")),
                    );
                  },
                  child: const Text("Send"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6fb),
      appBar: AppBar(
        title: const Text("🍽 Recipes"),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 🔍 1. SEARCH BAR
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: searchController,
                    onChanged: (val) => applyFilters(),
                    decoration: InputDecoration(
                      hintText: "Search recipes...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                // 📂 2. RECIPE CATEGORIES
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Row(
                    children: recipeCategories.map((cat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: selectedCategory == cat,
                          selectedColor: Colors.green.shade200,
                          onSelected: (selected) {
                            setState(() => selectedCategory = cat);
                            applyFilters();
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 8),

                // 📝 3. RECIPE LIST
                Expanded(
                  child: filteredRecipes.isEmpty
                      ? const Center(child: Text("No recipes found 🥣"))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredRecipes.length,
                          itemBuilder: (context, i) {
                            final r = filteredRecipes[i];
                            return recipeCard(r);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  // 🖼️ UI CARD WIDGET
  Widget recipeCard(Map r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.memory(
              base64Decode(r['recipe_Image'] ?? ""),
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(
                height: 180,
                color: Colors.grey[300],
                child: const Icon(Icons.image_not_supported, size: 50),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r['recipe_Name'] ?? "",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // CHECK BUTTON
                    ElevatedButton.icon(
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text("Check"),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CheckIngredientsScreen(
                              fridgeId: widget.fridgeId,
                              recipeId: r['recipe_Id'],
                              recipeName: r['recipe_Name'] ?? "",
                              userId: widget.userId,
                              userName: widget.userName,
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(width: 8),
                    // SEND BUTTON
                    ElevatedButton.icon(
                      icon: const Icon(Icons.send, size: 18),
                      label: const Text("Send"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      onPressed: () {
                        openUserSelector(
                          r['recipe_Id'],
                          r['recipe_Name'] ?? "",
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
