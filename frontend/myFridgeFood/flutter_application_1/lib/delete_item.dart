import 'package:flutter/material.dart';
import 'api_service.dart';

class DeleteItemDialog {
  static void show(
    BuildContext context,
    Map<String, dynamic> item,
    Function onDeleted,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Item"),
        content: Text("Are you sure you want to delete ${item['item_Name']}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              final success = await ApiService.deleteItem(item['item_Id']);
              if (success) onDeleted();
              Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}
