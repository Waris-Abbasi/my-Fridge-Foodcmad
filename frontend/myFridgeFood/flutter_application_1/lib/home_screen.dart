import 'package:flutter/material.dart';
import 'api_service.dart';
import 'add_item_screen.dart';
import 'consume_item.dart';
import 'edit_item.dart';
import 'delete_item.dart';

class HomeScreen extends StatefulWidget {
  final int userId;
  final int fridgeId;

  const HomeScreen({super.key, required this.userId, required this.fridgeId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> fridgeItems = [];
  bool loading = true;
  bool showFreezer = false;

  @override
  void initState() {
    super.initState();
    fetchFridgeItems();
  }

  void fetchFridgeItems() async {
    setState(() => loading = true);
    try {
      final items = await ApiService.getFridgeItems(widget.fridgeId);
      setState(() => fridgeItems = items);
    } catch (e) {
      print("Error fetching fridge items: $e");
      setState(() => fridgeItems = []);
    } finally {
      setState(() => loading = false);
    }
  }

  String getItemImage(String itemName) {
    final name = itemName.toLowerCase();
    return 'assets/$name.png';
  }

  Color getExpiryColor(String expiryDate) {
    try {
      final expiry = DateTime.parse(expiryDate);
      final now = DateTime.now();
      if (expiry.isBefore(now)) return Colors.red;
      if (expiry.difference(now).inDays <= 3) return Colors.orange;
      return Colors.grey;
    } catch (e) {
      return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = fridgeItems
        .where((item) => item['isFreezer'] == showFreezer)
        .toList();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      // No AppBar here to avoid duplication
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddItemScreen(
                userId: widget.userId,
                fridgeId: widget.fridgeId,
              ),
            ),
          );
          fetchFridgeItems();
        },
        child: const Icon(Icons.add, size: 30, color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filter Buttons logic remains the same
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Show: ",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Radio(
                    value: false,
                    groupValue: showFreezer,
                    onChanged: (val) => setState(() => showFreezer = val!),
                  ),
                  const Text("Non-Freezer"),
                  Radio(
                    value: true,
                    groupValue: showFreezer,
                    onChanged: (val) => setState(() => showFreezer = val!),
                  ),
                  const Text("Freezer"),
                ],
              ),
              const SizedBox(height: 10),

              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : filteredItems.isEmpty
                    ? const Center(child: Text("No items found"))
                    : ListView.builder(
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final item = filteredItems[index];
                          final itemName = item['item_Name'] ?? 'Item';
                          final quantity = item['quantity'] ?? 1;
                          final unit = item['unit'] ?? 'Units';
                          final category = item['cat_Name'] ?? '';
                          final expiry = item['expiry_Date'] != null
                              ? DateTime.parse(
                                  item['expiry_Date'],
                                ).toString().split(' ')[0]
                              : '';
                          final expiryColor = getExpiryColor(expiry);

                          return fridgeItem(
                            item,
                            "$quantity $unit",
                            category,
                            expiry,
                            getItemImage(itemName),
                            expiryColor,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget fridgeItem(
    Map<String, dynamic> item,
    String units,
    String category,
    String expiry,
    String image,
    Color expiryColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5),
        ],
      ),
      child: Row(
        children: [
          Image.asset(
            image,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.fastfood, size: 50, color: Colors.grey),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['item_Name'] ?? 'Item',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: expiryColor,
                  ),
                ),
                Text(
                  units,
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(category, style: const TextStyle(color: Colors.orange)),
                Text("Expiry: $expiry", style: TextStyle(color: expiryColor)),
              ],
            ),
          ),
          Row(
            children: [
              InkWell(
                onTap: () =>
                    ConsumeItemDialog.show(context, item, fetchFridgeItems),
                child: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.red,
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditItemScreen(
                        item: item,
                        onUpdated: fetchFridgeItems,
                      ),
                    ),
                  );
                  fetchFridgeItems();
                },
                child: const Icon(Icons.edit, color: Colors.blue),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () => DeleteItemDialog.show(context, item, () {
                  setState(() {
                    fridgeItems.remove(item);
                  });
                }),
                child: const Icon(Icons.delete_outline, color: Colors.red),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
