import 'package:flutter/material.dart';
import 'api_service.dart';

class CheckIngredientsScreen extends StatefulWidget {
  final int fridgeId;
  final int recipeId;
  final String recipeName;
  final int userId;
  final String userName;

  const CheckIngredientsScreen({
    super.key,
    required this.fridgeId,
    required this.recipeId,
    required this.recipeName,
    required this.userId,
    required this.userName,
  });

  @override
  State<CheckIngredientsScreen> createState() => _CheckIngredientsScreenState();
}

class _CheckIngredientsScreenState extends State<CheckIngredientsScreen> {
  List ingredients = [];
  bool loading = false;
  int persons = 1;

  bool get isMissing => ingredients.any((e) => e['status'] == "missing");

  Future<void> check() async {
    setState(() => loading = true);

    final data = await ApiService.checkIngredients(
      fridgeId: widget.fridgeId,
      recipeId: widget.recipeId,
      persons: persons,
    );

    setState(() {
      ingredients = data;
      loading = false;
    });
  }

  Future<void> startCooking() async {
    if (isMissing) {
      final missingList = ingredients
          .where(
            (e) => e['status'].toString().toLowerCase().trim() == "missing",
          )
          .map((e) {
            double required = double.tryParse(e['required'].toString()) ?? 0;
            double available = double.tryParse(e['available'].toString()) ?? 0;

            double missingQty = required - available;

            return {
              "Name": e['name'], // ✅ FIXED
              "Quantity": missingQty,
              "Unit": e['unit'],
            };
          })
          .toList();

      await ApiService.sendMissingIngredients(
        fridgeId: widget.fridgeId,
        recipeId: widget.recipeId,
        userId: widget.userId,
        ingredients: missingList,
      );

      final msg = ingredients
          .where(
            (e) => e['status'].toString().toLowerCase().trim() == "missing",
          )
          .map((e) {
            double required = double.tryParse(e['required'].toString()) ?? 0;
            double available = double.tryParse(e['available'].toString()) ?? 0;

            double missingQty = required - available;

            return "${e['name']} : missing ${missingQty.toStringAsFixed(1)} ${e['unit']}";
          })
          .join("\n");

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Missing Ingredients"),
          content: Text(msg),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );

      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Start Cooking"),
        content: const Text("Continue cooking?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              setState(() => loading = true);

              try {
                await ApiService.acceptCooking(
                  fridgeId: widget.fridgeId,
                  recipeId: widget.recipeId,
                  userId: widget.userId,
                  userName: widget.userName,
                  recipeName: widget.recipeName,
                );

                await ApiService.startCooking(
                  fridgeId: widget.fridgeId,
                  recipeId: widget.recipeId,
                  persons: persons,
                  userId: widget.userId,
                  userName: widget.userName,
                );

                setState(() => loading = false);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Cooking started 🍳")),
                );

                Navigator.pop(context);
              } catch (e) {
                setState(() => loading = false);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("Error: $e")));
              }
            },
            child: const Text("Yes"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6fb),
      appBar: AppBar(
        title: Text(widget.recipeName),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        setState(() => persons = int.tryParse(v) ?? 1),
                    decoration: const InputDecoration(hintText: "Persons"),
                  ),
                ),
                ElevatedButton(onPressed: check, child: const Text("Check")),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: ingredients.length,
                    itemBuilder: (c, i) {
                      final ing = ingredients[i];
                      return ListTile(
                        leading: Icon(
                          ing['status'] == "missing"
                              ? Icons.close
                              : Icons.check,
                          color: ing['status'] == "missing"
                              ? Colors.red
                              : Colors.green,
                        ),
                        title: Text(ing['name']),
                        subtitle: Text(
                          "Need: ${ing['required']} | Have: ${ing['available']}",
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isMissing ? Colors.orange : Colors.green,
          ),
          onPressed: startCooking,
          child: Text(isMissing ? "Ingredients Missing" : "Start Cooking"),
        ),
      ),
    );
  }
}
