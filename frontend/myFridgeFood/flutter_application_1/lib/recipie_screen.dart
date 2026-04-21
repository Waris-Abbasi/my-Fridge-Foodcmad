import 'dart:convert';
import 'package:flutter/material.dart';
import 'add_recipie_screen.dart';
import 'api_service.dart';
import 'check_ingredients_screen.dart';

class RecipeScreen extends StatefulWidget {
  final int fridgeId;
  const RecipeScreen({super.key, required this.fridgeId});

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  List<Map<String, dynamic>> recipes = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRecipes();
  }

  Future<void> fetchRecipes() async {
    try {
      final data = await ApiService.getRecipes(widget.fridgeId);
      setState(() {
        recipes = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Fetch Error: $e");
    }
  }

  Widget _buildRecipeImage(String? imageData) {
    if (imageData == null || imageData.isEmpty) {
      return Container(
        height: 220,
        decoration: BoxDecoration(color: Colors.grey[300]),
        child: const Center(
          child: Icon(Icons.fastfood, size: 60, color: Colors.grey),
        ),
      );
    }

    if (imageData.startsWith('http')) {
      return Image.network(
        imageData,
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    } else {
      return Image.memory(
        base64Decode(imageData),
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }
  }

  Widget _actionButton(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.green[700],
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : recipes.isEmpty
          ? const Center(
              child: Text(
                "No recipes found 🍽️",
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                final r = recipes[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        _buildRecipeImage(r['recipe_Image']),

                        // Gradient overlay
                        Container(
                          height: 220,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.black.withOpacity(0.6),
                                Colors.transparent,
                              ],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                          ),
                        ),

                        // Content
                        Positioned(
                          bottom: 15,
                          left: 15,
                          right: 15,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  r['recipe_Name'] ?? "Unnamed Recipe",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              Row(
                                children: [
                                  _actionButton(
                                    Icons.delete,
                                    Colors.redAccent,
                                    () async {
                                      bool confirm =
                                          await showDialog(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(15),
                                              ),
                                              title: const Text("Delete?"),
                                              content: const Text(
                                                "Remove this recipe?",
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(ctx, false),
                                                  child: const Text("No"),
                                                ),
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(ctx, true),
                                                  child: const Text("Yes"),
                                                ),
                                              ],
                                            ),
                                          ) ??
                                          false;

                                      if (!confirm) return;

                                      try {
                                        final success =
                                            await ApiService.deleteRecipe(
                                              r['recipe_Id'],
                                            );

                                        if (success == true) {
                                          setState(() {
                                            recipes.removeWhere(
                                              (item) =>
                                                  item['recipe_Id'] ==
                                                  r['recipe_Id'],
                                            );
                                          });

                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text("Recipe deleted ✅"),
                                            ),
                                          );
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text("Delete failed ❌"),
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text("Server error ❌"),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  _actionButton(
                                    Icons.check_circle,
                                    Colors.green,
                                    () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              CheckIngredientsScreen(
                                                fridgeId: widget.fridgeId,
                                                recipeId: r['recipe_Id'],
                                              ),
                                        ),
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
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddRecipeScreen(fridgeId: widget.fridgeId),
            ),
          );
          if (added == true) fetchRecipes();
        },
        label: const Text("Add Recipe"),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.green[700],
      ),
    );
  }
}
