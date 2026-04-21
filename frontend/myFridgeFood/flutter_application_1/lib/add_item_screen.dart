import 'package:flutter/material.dart';
import 'api_service.dart';

class AddItemScreen extends StatefulWidget {
  final int userId;
  final int fridgeId;

  const AddItemScreen({
    super.key,
    required this.userId,
    required this.fridgeId,
  });

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _expiryController = TextEditingController();
  final _customCategoryController = TextEditingController();

  String _selectedCategory = 'Dairy';
  String _selectedUnit = 'Liters';
  bool _useCustomCategory = false;
  bool _isLoading = false;
  bool _isFreezer = false; // Freezer / Non-Freezer toggle

  Map<String, int> categoryMap = {
    'Dairy': 1,
    'Fruit': 7,
    'Vegetable': 8,
    'Meat': 9,
    'Frozen': 10,
  };

  List<String> units = ['Liters', 'Kg', 'Pieces', 'Pack'];

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.green),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.green, width: 2),
      ),
      filled: true,
      fillColor: Colors.grey[50],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Add New Item",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Item Details",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),

                // Item Name
                TextFormField(
                  controller: _nameController,
                  decoration: _buildInputDecoration(
                    "Item Name",
                    Icons.fastfood,
                  ),
                  validator: (v) => v!.isEmpty ? "Enter item name" : null,
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: _buildInputDecoration("Qty", Icons.numbers),
                        validator: (v) => v!.isEmpty ? "Required" : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedUnit,
                        decoration: _buildInputDecoration("Unit", Icons.scale),
                        items: units
                            .map(
                              (u) => DropdownMenuItem(value: u, child: Text(u)),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _selectedUnit = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Expiry Date
                TextFormField(
                  controller: _expiryController,
                  readOnly: true,
                  decoration: _buildInputDecoration(
                    "Expiry Date",
                    Icons.calendar_today,
                  ),
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        _expiryController.text = picked.toIso8601String().split(
                          'T',
                        )[0];
                      });
                    }
                  },
                ),
                const SizedBox(height: 20),

                const Divider(),

                // Freezer / Non-Freezer toggle
                Row(
                  children: [
                    const Text(
                      "Freezer Item?",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Switch(
                      value: _isFreezer,
                      activeThumbColor: Colors.green,
                      onChanged: (v) => setState(() => _isFreezer = v),
                    ),
                  ],
                ),

                // Category Section
                SwitchListTile(
                  title: const Text(
                    "Custom Category?",
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  value: _useCustomCategory,
                  activeThumbColor: Colors.green,
                  onChanged: (v) => setState(() => _useCustomCategory = v),
                ),
                _useCustomCategory
                    ? TextFormField(
                        controller: _customCategoryController,
                        decoration: _buildInputDecoration(
                          "Custom Category Name",
                          Icons.category,
                        ),
                      )
                    : DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: _buildInputDecoration(
                          "Category",
                          Icons.category,
                        ),
                        items: categoryMap.keys
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedCategory = v!),
                      ),
                const SizedBox(height: 32),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                    ),
                    onPressed: _isLoading ? null : _submitData,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "SAVE ITEM",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submitData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String categoryName = _useCustomCategory
          ? _customCategoryController.text.trim()
          : _selectedCategory;
      int categoryId = _useCustomCategory ? 1 : categoryMap[_selectedCategory]!;

      final msg = await ApiService.addItem(
        widget.userId,
        _nameController.text.trim(),
        double.parse(_quantityController.text.trim()),
        _selectedUnit,
        _expiryController.text.trim(),
        widget.fridgeId,
        categoryId,
        categoryName,
        isFreezer: _isFreezer, // ✅ send freezer status to API
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
