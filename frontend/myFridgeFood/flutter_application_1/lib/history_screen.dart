import 'package:flutter/material.dart';
import 'api_service.dart';

// ✅ Updated ActivityLog model (with Recipe_Id support)
class ActivityLog {
  final int logId;
  final int userId;
  final int fridgeId;
  final int? itemId;
  final int? recipeId;
  final String itemName;
  final String actionType;
  final int quantity;
  final String description;
  final DateTime actionDate;

  ActivityLog({
    required this.logId,
    required this.userId,
    required this.fridgeId,
    this.itemId,
    this.recipeId,
    required this.itemName,
    required this.actionType,
    required this.quantity,
    required this.description,
    required this.actionDate,
  });

  factory ActivityLog.fromJson(Map<String, dynamic> json) => ActivityLog(
    logId: json['logId'],
    userId: json['userId'],
    fridgeId: json['fridgeId'],
    itemId: json['item_Id'],
    recipeId: json['recipe_Id'], // 🔥 NEW
    itemName: json['itemName'],
    actionType: json['actionType'],
    quantity: json['quantity'] ?? 0,
    description: json['description'],
    actionDate: DateTime.parse(json['actionDate']),
  );
}

class HistoryScreen extends StatefulWidget {
  final int fridgeId;

  const HistoryScreen({super.key, required this.fridgeId});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<ActivityLog> logs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    setState(() => isLoading = true);
    try {
      final data = await ApiService.getActivityLogs(widget.fridgeId);
      logs = data.map((e) => ActivityLog.fromJson(e)).toList();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to load history")));
    }
    setState(() => isLoading = false);
  }

  // 🔥 Icon + Color logic
  IconData getIcon(ActivityLog log) {
    if (log.recipeId != null) return Icons.restaurant_menu;
    if (log.actionType.toLowerCase().contains("delete")) return Icons.delete;
    if (log.actionType.toLowerCase().contains("add")) return Icons.add_circle;
    return Icons.info;
  }

  Color getColor(ActivityLog log) {
    if (log.recipeId != null) return Colors.orange;
    if (log.actionType.toLowerCase().contains("delete")) return Colors.red;
    if (log.actionType.toLowerCase().contains("add")) return Colors.green;
    return Colors.blueGrey;
  }

  String formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}  ${date.hour}:${date.minute}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Activity History"),
        centerTitle: true,
        backgroundColor: Colors.green[700],
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : logs.isEmpty
          ? const Center(child: Text("No history found 😔"))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final log = logs[index];
                final color = getColor(log);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),

                    // 🔥 Leading Icon
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(getIcon(log), color: color),
                    ),

                    // 🔥 Title
                    title: Text(
                      log.itemName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    // 🔥 Subtitle
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          "${log.actionType} • Qty: ${log.quantity}",
                          style: TextStyle(color: color),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          log.description,
                          style: const TextStyle(fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatDate(log.actionDate),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
