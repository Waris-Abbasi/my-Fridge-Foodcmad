import 'package:flutter/material.dart';
import 'api_service.dart';
import 'add_item_screen.dart';
import 'consume_item.dart';
import 'edit_item.dart';
import 'delete_item.dart';

class HomeScreen extends StatefulWidget {
  final int userId;
  final int fridgeId;

  const HomeScreen({
    super.key,
    required this.userId,
    required this.fridgeId,
    required String userName,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> fridgeItems = [];
  List<Map<String, dynamic>> filteredItems = [];
  bool loading = true;
  bool showFreezer = false;

  // --- Filter States ---
  String selectedCategory = "All";
  String selectedExpiryStatus = "All";
  List<String> categories = [
    "All",
    "Vegetables",
    "Fruits",
    "Dairy",
    "Meat",
    "Drinks",
  ];

  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchFridgeItems();
    loadNotifications();
  }

  // ---------------- ITEMS ----------------
  void fetchFridgeItems() async {
    setState(() => loading = true);
    try {
      final items = await ApiService.getFridgeItems(widget.fridgeId);
      setState(() {
        fridgeItems = items;
        applyFilters(); // Initial filter apply
      });
    } catch (e) {
      print("Error fetching fridge items: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  // ---------------- NOTIFICATIONS ----------------
  Future<void> loadNotifications() async {
    await ApiService.checkLowStock();
    await ApiService.checkExpiry();
  }

  // ---------------- MULTI-FILTER LOGIC ----------------
  void applyFilters() {
    final query = searchController.text.toLowerCase();

    final results = fridgeItems.where((item) {
      // 1. Search Filter
      final name = item['item_Name'].toString().toLowerCase();
      bool matchesSearch = name.contains(query);

      // 2. Freezer Filter
      bool matchesFreezer = item['isFreezer'] == showFreezer;

      // 3. Category Filter
      bool matchesCategory =
          selectedCategory == "All" || item['cat_Name'] == selectedCategory;

      // 4. Expiry Filter
      bool matchesExpiry = true;
      if (item['finalExpiry'] != null) {
        final expiry = DateTime.parse(item['finalExpiry']);
        final now = DateTime.now();
        if (selectedExpiryStatus == "Expired") {
          matchesExpiry = expiry.isBefore(now);
        } else if (selectedExpiryStatus == "Expiring Soon") {
          matchesExpiry =
              expiry.isAfter(now) && expiry.difference(now).inDays <= 3;
        }
      }

      return matchesSearch &&
          matchesFreezer &&
          matchesCategory &&
          matchesExpiry;
    }).toList();

    setState(() {
      filteredItems = results;
    });
  }

  // ---------------- IMAGE ----------------
  String getItemImage(String itemName) {
    return 'assets/${itemName.toLowerCase()}.png';
  }

  // ---------------- EXPIRY COLOR ----------------
  Color getExpiryColor(String? expiryDate) {
    if (expiryDate == null) return Colors.grey;
    try {
      final expiry = DateTime.parse(expiryDate);
      final now = DateTime.now();
      if (expiry.isBefore(now)) return Colors.red;
      if (expiry.difference(now).inDays <= 3) return Colors.orange;
      return Colors.green;
    } catch (e) {
      return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //  TITLE & HEADER
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                "My Fridge Items",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),

            // 🔍 SEARCH BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                controller: searchController,
                onChanged: (val) => applyFilters(),
                decoration: InputDecoration(
                  hintText: "Search item name...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            //  CATEGORY FILTERS (Chips)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: selectedCategory == cat,
                      onSelected: (selected) {
                        setState(() => selectedCategory = cat);
                        applyFilters();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            // ❄️ FREEZER & EXPIRY TOGGLES
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text("Freezer"),
                      Switch(
                        value: showFreezer,
                        onChanged: (val) {
                          setState(() => showFreezer = val);
                          applyFilters();
                        },
                      ),
                    ],
                  ),
                  DropdownButton<String>(
                    value: selectedExpiryStatus,
                    underline: Container(),
                    items: ["All", "Expired", "Expiring Soon"].map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() => selectedExpiryStatus = val!);
                      applyFilters();
                    },
                  ),
                ],
              ),
            ),

            //  LIST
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
                        final expiryRaw = item['finalExpiry'];
                        final expiry = expiryRaw != null
                            ? expiryRaw.toString().split(' ')[0]
                            : 'N/A';

                        return fridgeItem(
                          item,
                          "${item['quantity']} ${item['unit']}",
                          item['cat_Name'] ?? '',
                          expiry,
                          getItemImage(itemName),
                          getExpiryColor(expiryRaw),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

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
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // ---------------- ITEM UI (RESTORED ORIGINAL) ----------------
  Widget fridgeItem(
    Map<String, dynamic> item,
    String units,
    String category,
    String expiry,
    String image,
    Color expiryColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15, left: 12, right: 12),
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
            errorBuilder: (c, e, s) => const Icon(Icons.fastfood, size: 50),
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
                Text(units, style: const TextStyle(color: Colors.green)),
                Text(
                  category,
                  style: const TextStyle(color: Colors.orange, fontSize: 12),
                ),
                Text(
                  "Expiry: $expiry",
                  style: TextStyle(color: expiryColor, fontSize: 12),
                ),
              ],
            ),
          ),
          Row(
            children: [
              InkWell(
                onTap: () =>
                    ConsumeItemDialog.show(context, item, fetchFridgeItems),
                child: const Icon(Icons.remove_circle, color: Colors.red),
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
                onTap: () =>
                    DeleteItemDialog.show(context, item, fetchFridgeItems),
                child: const Icon(Icons.delete, color: Colors.red),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
