import 'package:flutter/material.dart';
import 'api_service.dart';

class EditItemScreen extends StatefulWidget {
  final Map<String, dynamic> item;
  final Function onUpdated;

  const EditItemScreen({
    super.key,
    required this.item,
    required this.onUpdated,
  });

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  late TextEditingController nameController;
  late TextEditingController qtyController;
  late TextEditingController expiryController;

  String selectedUnit = 'Kg';

  bool _isSaving = false;
  bool _isFreezer = false;

  final List<String> units = ['Kg', 'Liters', 'Pieces', 'Pack'];

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.item['item_Name'] ?? '',
    );

    qtyController = TextEditingController(
      text: (widget.item['quantity'] ?? '').toString(),
    );

    // ✅ SAFE DATE FORMAT
    String expiry = '';

    if (widget.item['expiry_Date'] != null) {
      expiry = widget.item['expiry_Date']
          .toString()
          .split(' ')[0]
          .split('T')[0];
    }

    expiryController = TextEditingController(text: expiry);

    selectedUnit = widget.item['unit'] ?? 'Kg';

    _isFreezer = widget.item['isFreezer'] ?? false;
  }

  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.green.shade700),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.green, width: 2),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,

      appBar: AppBar(
        title: const Text(
          "Edit Item Details",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),

          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      "Update Information",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.blueGrey,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 🔹 ITEM NAME
                    TextField(
                      controller: nameController,
                      decoration: _inputStyle(
                        "Item Name",
                        Icons.edit_note_rounded,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 🔹 QUANTITY + UNIT
                    Row(
                      children: [
                        Expanded(
                          flex: 2,

                          child: TextField(
                            controller: qtyController,
                            keyboardType: TextInputType.number,

                            decoration: _inputStyle(
                              "Qty",
                              Icons.numbers_rounded,
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          flex: 3,

                          child: DropdownButtonFormField<String>(
                            initialValue: selectedUnit,

                            decoration: _inputStyle(
                              "Unit",
                              Icons.straighten_rounded,
                            ),

                            items: units
                                .map(
                                  (u) => DropdownMenuItem(
                                    value: u,
                                    child: Text(u),
                                  ),
                                )
                                .toList(),

                            onChanged: (v) {
                              setState(() {
                                selectedUnit = v!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 🔹 EXPIRY DATE
                    TextField(
                      controller: expiryController,
                      readOnly: true,

                      decoration: _inputStyle(
                        "Expiry Date",
                        Icons.calendar_today,
                      ),

                      onTap: () async {
                        FocusScope.of(context).unfocus();

                        DateTime initialDate = DateTime.now();

                        try {
                          if (expiryController.text.trim().isNotEmpty) {
                            String cleanDate = expiryController.text
                                .trim()
                                .split(' ')[0]
                                .split('T')[0];

                            DateTime? parsed = DateTime.tryParse(cleanDate);

                            if (parsed != null) {
                              initialDate = parsed;
                            }
                          }
                        } catch (e) {
                          initialDate = DateTime.now();
                        }

                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: initialDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );

                        if (picked != null) {
                          String formattedDate =
                              "${picked.year.toString().padLeft(4, '0')}-"
                              "${picked.month.toString().padLeft(2, '0')}-"
                              "${picked.day.toString().padLeft(2, '0')}";

                          setState(() {
                            expiryController.text = formattedDate;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 20),

                    // 🔹 FREEZER SWITCH
                    Row(
                      children: [
                        const Text(
                          "Freezer Item?",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),

                        Switch(
                          value: _isFreezer,
                          activeThumbColor: Colors.green,

                          onChanged: (v) {
                            setState(() {
                              _isFreezer = v;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // 🔹 SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: Colors.green.withOpacity(0.4),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),

                  onPressed: _isSaving ? null : _saveChanges,

                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "SAVE CHANGES",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 15),

              // 🔹 CANCEL BUTTON
              TextButton(
                onPressed: () => Navigator.pop(context),

                child: Text(
                  "Cancel",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveChanges() async {
    setState(() => _isSaving = true);

    final updatedItem = {
      "Item_Id": widget.item['item_Id'],

      "Item_Name": nameController.text,

      "Quantity":
          double.tryParse(qtyController.text) ?? widget.item['quantity'],

      "Unit": selectedUnit,

      "Expiry_Date": expiryController.text.isNotEmpty
          ? expiryController.text
          : null,

      "Fridge_Id": widget.item['fridge_Id'],

      "Cat_Id": widget.item['cat_Id'],

      "IsFreezer": _isFreezer,
    };

    final success = await ApiService.editItem(updatedItem);

    if (success) {
      widget.onUpdated();

      if (mounted) {
        Navigator.pop(context);
      }
    }

    setState(() => _isSaving = false);
  }
}
