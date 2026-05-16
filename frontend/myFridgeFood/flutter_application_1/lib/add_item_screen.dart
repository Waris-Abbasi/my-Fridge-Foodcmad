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

  String _selectedUnit = 'Liters';

  bool _useCustomCategory = false;
  bool _isLoading = false;
  bool _isFreezer = false;

  // ✅ DYNAMIC CATEGORIES

  List<dynamic> categories = [];

  int _selectedCategoryId = 0;
  String _selectedCategoryName = "";

  List<String> units = ['Liters', 'Kg', 'Pieces', 'Pack'];

  @override
  void initState() {
    super.initState();

    fetchCategories();
  }

  // ✅ FETCH CATEGORIES

  Future<void> fetchCategories() async {
    try {
      final data = await ApiService.getCategories();

      setState(() {
        categories = data;

        if (data.isNotEmpty) {
          _selectedCategoryId = data[0]["cat_Id"];

          _selectedCategoryName = data[0]["cat_Name"];
        }
      });
    } catch (e) {
      print(e);
    }
  }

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
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  "Item Details",

                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                // ITEM NAME
                TextFormField(
                  controller: _nameController,

                  decoration: _buildInputDecoration(
                    "Item Name",
                    Icons.fastfood,
                  ),

                  validator: (v) => v!.isEmpty ? "Enter item name" : null,
                ),

                const SizedBox(height: 16),

                // QTY + UNIT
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

                        onChanged: (v) {
                          setState(() {
                            _selectedUnit = v!;
                          });
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // DATE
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

                // FREEZER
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

                // CUSTOM CATEGORY
                SwitchListTile(
                  title: const Text("Custom Category?"),

                  value: _useCustomCategory,

                  activeThumbColor: Colors.green,

                  onChanged: (v) {
                    setState(() {
                      _useCustomCategory = v;
                    });
                  },
                ),

                // CATEGORY SECTION
                _useCustomCategory
                    ? TextFormField(
                        controller: _customCategoryController,

                        decoration: _buildInputDecoration(
                          "Custom Category",
                          Icons.category,
                        ),
                      )
                    : DropdownButtonFormField<int>(
                        initialValue: _selectedCategoryId == 0
                            ? null
                            : _selectedCategoryId,

                        decoration: _buildInputDecoration(
                          "Category",
                          Icons.category,
                        ),

                        items: categories.map((c) {
                          return DropdownMenuItem<int>(
                            value: c["cat_Id"],

                            child: Text(c["cat_Name"]),
                          );
                        }).toList(),

                        onChanged: (v) {
                          final selected = categories.firstWhere(
                            (e) => e["cat_Id"] == v,
                          );

                          setState(() {
                            _selectedCategoryId = v!;

                            _selectedCategoryName = selected["cat_Name"];
                          });
                        },
                      ),

                const SizedBox(height: 32),

                // BUTTON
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

  // ✅ SUBMIT

  void _submitData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      String categoryName = "";
      int categoryId = 0;

      // CUSTOM CATEGORY

      if (_useCustomCategory) {
        categoryId = await ApiService.createCategory(
          _customCategoryController.text.trim(),

          widget.userId,
        );

        categoryName = _customCategoryController.text.trim();
      } else {
        categoryId = _selectedCategoryId;

        categoryName = _selectedCategoryName;
      }

      final msg = await ApiService.addItem(
        widget.userId,

        _nameController.text.trim(),

        double.parse(_quantityController.text.trim()),

        _selectedUnit,

        _expiryController.text.trim(),

        widget.fridgeId,

        categoryId,

        categoryName,

        isFreezer: _isFreezer,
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
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
