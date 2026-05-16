import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'api_service.dart';

class AddRecipeScreen extends StatefulWidget {
  final int fridgeId;
  const AddRecipeScreen({super.key, required this.fridgeId});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _recipeNameController = TextEditingController();
  final _ingredientNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _customUnitController = TextEditingController();
  final _servingsController = TextEditingController(text: "1");

  final ImagePicker _picker = ImagePicker();

  Uint8List? _webImage;
  String? _base64Image;

  final List<Map<String, dynamic>> _ingredients = [];
  List<Map<String, dynamic>> _categories = [];
  int? _selectedCategoryId;
  final List<String> _units = ["kg", "g", "L", "ml", "pcs"];
  String? _selectedUnit;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    fetchCategories();
    _selectedUnit = _units[0];
  }

  Future<void> fetchCategories() async {
    try {
      final cats = await ApiService.getCategories();
      setState(() {
        _categories = cats
            .map(
              (c) => {
                'Cat_Id': c['cat_Id'],
                'Cat_Name': c['cat_Name'] ?? 'Unnamed',
              },
            )
            .toList();
        if (_categories.isNotEmpty) {
          _selectedCategoryId = _categories.first['Cat_Id'];
        }
      });
    } catch (e) {
      debugPrint("Category error: $e");
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 40,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImage = bytes;
          _base64Image = base64Encode(bytes);
        });
      }
    } catch (e) {
      debugPrint("Pick error: $e");
    }
  }

  void addIngredient() {
    final name = _ingredientNameController.text.trim();
    final qtyText = _quantityController.text.trim();
    if (name.isEmpty || qtyText.isEmpty || _selectedCategoryId == null) return;

    setState(() {
      _ingredients.add({
        "name": name,
        "quantity": double.tryParse(qtyText) ?? 0.0,
        "unit": _customUnitController.text.isNotEmpty
            ? _customUnitController.text
            : _selectedUnit,
        "catId": _selectedCategoryId,
      });
      _ingredientNameController.clear();
      _quantityController.clear();
    });
  }

  Future<void> saveRecipe() async {
    if (_recipeNameController.text.isEmpty || _ingredients.isEmpty) return;
    setState(() => isSaving = true);
    final servings = int.tryParse(_servingsController.text) ?? 1;

    if (servings <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Servings must be at least 1")),
      );
      return;
    }
    try {
      final recipeId = await ApiService.addRecipe(
        _recipeNameController.text,
        widget.fridgeId,
        _base64Image,
        servings, // 🔥 NEW
      );

      // 🔥 Ingredient name bhi send kar rahe backend ko
      for (var ing in _ingredients) {
        await ApiService.addRecipeIngredient(
          recipeId: recipeId,
          catId: ing['catId'],
          quantity: ing['quantity'],
          unit: ing['unit'],
          name: ing['name'], // ye important hai
        );
      }
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Recipe"),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: _webImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.memory(_webImage!, fit: BoxFit.cover),
                      )
                    : const Icon(
                        Icons.add_a_photo,
                        size: 50,
                        color: Colors.green,
                      ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _recipeNameController,
              decoration: const InputDecoration(labelText: "Recipe Name"),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _servingsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Servings (No. of persons)",
              ),
            ),
            const SizedBox(height: 20),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _ingredientNameController,
                      decoration: const InputDecoration(
                        labelText: "Ingredient",
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _quantityController,
                            decoration: const InputDecoration(labelText: "Qty"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButton<String>(
                            value: _selectedUnit,
                            isExpanded: true,
                            items: _units
                                .map(
                                  (u) => DropdownMenuItem(
                                    value: u,
                                    child: Text(u),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _selectedUnit = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: addIngredient,
                      icon: const Icon(Icons.add),
                      label: const Text("Add Ingredient"),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              "Ingredients List:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _ingredients.length,
              itemBuilder: (c, i) => ListTile(
                title: Text(_ingredients[i]['name']),
                subtitle: Text(
                  "${_ingredients[i]['quantity']} ${_ingredients[i]['unit']}",
                ),
              ),
            ),

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveRecipe,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("SAVE RECIPE"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
