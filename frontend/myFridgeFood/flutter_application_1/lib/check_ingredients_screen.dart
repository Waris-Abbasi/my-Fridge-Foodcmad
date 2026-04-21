import 'package:flutter/material.dart';
import 'api_service.dart';

class CheckIngredientsScreen extends StatefulWidget {
  final int fridgeId;
  final int recipeId;

  const CheckIngredientsScreen({
    super.key,
    required this.fridgeId,
    required this.recipeId,
  });

  @override
  State<CheckIngredientsScreen> createState() => _CheckIngredientsScreenState();
}

class _CheckIngredientsScreenState extends State<CheckIngredientsScreen> {
  List<Map<String, dynamic>> ingredientsResult = [];
  bool checking = false;
  int persons = 1;
  final TextEditingController _personsController = TextEditingController(
    text: "1",
  );

  Future<void> checkIngredients() async {
    setState(() => checking = true);
    try {
      final result = await ApiService.checkIngredients(
        fridgeId: widget.fridgeId,
        recipeId: widget.recipeId,
        persons: persons,
      );
      setState(() {
        ingredientsResult = List<Map<String, dynamic>>.from(result);
        checking = false;
      });
    } catch (e) {
      setState(() => checking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _sendActionNotification(bool isCooking) {
    String title = isCooking ? "Cooking Started! 🍳" : "Missing Items! ⚠️";
    String msg = isCooking ? "Recipie is being cooked." : "items are missing";

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCooking ? Icons.restaurant_menu : Icons.notification_important,
              size: 50,
              color: isCooking ? Colors.blue : Colors.orange,
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isCooking ? Colors.blue : Colors.orange,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text("Done", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool hasMissing = ingredientsResult.any(
      (ing) => ing['status'] == "missing",
    );
    bool hasData = ingredientsResult.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Recipe Inventory Check",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: Column(
        children: [
          // 🔹 Header Section
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _personsController,
                        keyboardType: TextInputType.number,
                        onChanged: (val) => persons = int.tryParse(val) ?? 1,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.people_outline),
                          labelText: "Serving Size (Persons)",
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[600],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: checkIngredients,
                        child: const Text(
                          "Check",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 🔹 Ingredients List
          Expanded(
            child: checking
                ? const Center(child: CircularProgressIndicator())
                : !hasData
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "lets check the inventory",
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: ingredientsResult.length,
                    itemBuilder: (context, index) {
                      final ing = ingredientsResult[index];
                      bool isAvailable = ing['status'] == "available";

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: isAvailable
                                ? Colors.green[50]
                                : Colors.red[50],
                            child: Icon(
                              isAvailable ? Icons.check : Icons.close,
                              color: isAvailable ? Colors.green : Colors.red,
                            ),
                          ),
                          title: Text(
                            ing['name'].toString().toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13,
                              ),
                              children: [
                                const TextSpan(text: "Need: "),
                                TextSpan(
                                  text: "${ing['required']}g",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const TextSpan(text: "  |  In Fridge: "),
                                TextSpan(
                                  text: "${ing['available']}g",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isAvailable
                                        ? Colors.green[700]
                                        : Colors.red[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      // 🔥 Professional Bottom Action Bar
      bottomNavigationBar: hasData && !checking
          ? Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
              ),
              child: ElevatedButton.icon(
                onPressed: () => _sendActionNotification(!hasMissing),
                icon: Icon(
                  hasMissing
                      ? Icons.warning_amber_rounded
                      : Icons.restaurant_menu,
                ),
                label: Text(
                  hasMissing
                      ? "Alert Family: ingredients are missing!"
                      : "Everything's Ready: Start Cooking!",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: hasMissing
                      ? Colors.orange[800]
                      : Colors.blue[800],
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
