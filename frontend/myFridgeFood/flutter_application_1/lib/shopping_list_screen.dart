import 'package:flutter/material.dart';
import 'api_service.dart';

class ShoppingListScreen extends StatefulWidget {
  final int fridgeId;
  const ShoppingListScreen({super.key, required this.fridgeId});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  List<Map<String, dynamic>> expiringItems = [];
  bool isLoading = true;
  int expiryThresholdDays = 10;

  @override
  void initState() {
    super.initState();
    fetchExpiringSoon();
  }

  Future<void> fetchExpiringSoon() async {
    setState(() => isLoading = true);

    try {
      final allItems = await ApiService.getFridgeItems(widget.fridgeId);

      DateTime now = DateTime.now();
      DateTime thresholdDate = now.add(Duration(days: expiryThresholdDays));

      List<Map<String, dynamic>> filtered = [];

      // Filter items which are expired or near-expiry
      for (var item in allItems) {
        String expiryStr = item['expiry_Date']?.toString().split('T')[0] ?? "";
        if (expiryStr.isNotEmpty) {
          DateTime expiryDate = DateTime.parse(expiryStr);
          if (expiryDate.isBefore(thresholdDate.add(const Duration(days: 1)))) {
            filtered.add(item);
          }
        }
      }

      // SORT: expired items top, near-expiry bottom
      filtered.sort((a, b) {
        DateTime expiryA = DateTime.parse(
          a['expiry_Date'].toString().split('T')[0],
        );
        DateTime expiryB = DateTime.parse(
          b['expiry_Date'].toString().split('T')[0],
        );

        bool aExpired = expiryA.isBefore(now);
        bool bExpired = expiryB.isBefore(now);

        if (aExpired && !bExpired) return -1; // a top
        if (!aExpired && bExpired) return 1; // b top
        return expiryA.compareTo(expiryB); // baki ascending
      });

      setState(() {
        expiringItems = filtered;
        isLoading = false;
      });
    } catch (e) {
      print("ERROR: $e");
      setState(() => isLoading = false);
    }
  }

  Color getItemColor(DateTime expiryDate) {
    DateTime now = DateTime.now();
    if (expiryDate.isBefore(now)) return Colors.red.shade700; // Expired
    return Colors.orange.shade700; // Near expiry
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        actions: [
          IconButton(
            onPressed: fetchExpiringSoon,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : expiringItems.isEmpty
          ? Center(
              child: Text(
                "No items near expiry (Threshold: $expiryThresholdDays days)",
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: expiringItems.length,
              itemBuilder: (context, index) {
                final item = expiringItems[index];
                final expiryDate = DateTime.parse(
                  item['expiry_Date'].toString().split('T')[0],
                );
                final color = getItemColor(expiryDate);

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: color,
                      child: const Icon(
                        Icons.shopping_cart,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      item['item_Name'] ?? "Unnamed",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: color,
                      ),
                    ),
                    subtitle: Text(
                      "Expires: ${item['expiry_Date'].toString().split('T')[0]}",
                      style: TextStyle(color: color),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "${item['quantity']} ${item['unit']}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
