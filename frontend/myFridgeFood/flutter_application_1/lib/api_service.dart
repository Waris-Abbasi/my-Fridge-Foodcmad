import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:5073/api';

  // ---------------- USER AUTH ----------------
  static Future<List<dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/users/login');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Login failed: ${response.body}');
  }

  static Future<String> register(
    String name,
    String email,
    String password,
  ) async {
    final url = Uri.parse('$baseUrl/users/register');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'U_Name': name, 'Email': email, 'Password': password}),
    );
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result['message'] ?? 'User Registered Successfully';
    }
    throw Exception('Registration failed: ${response.body}');
  }

  // ---------------- FRIDGE MANAGEMENT ----------------
  static Future<Map<String, dynamic>> createFridge(
    int userId,
    String fridgeName,
    int rating,
  ) async {
    final url = Uri.parse('$baseUrl/fridge');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'U_Id': userId,
        'Fridge_Name': fridgeName,
        'Rating': rating,
      }),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Error: ${response.body}');
  }

  static Future<Map<String, dynamic>> getFridge(int fridgeId) async {
    final url = Uri.parse('$baseUrl/fridge/$fridgeId');
    final response = await http.get(url);
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to fetch fridge info');
  }

  // ---------------- ITEMS MANAGEMENT ----------------
  static Future<List<Map<String, dynamic>>> getFridgeItems(int fridgeId) async {
    final url = Uri.parse('$baseUrl/items/$fridgeId');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
    throw Exception('Failed to fetch fridge items');
  }

  static Future<String> addItem(
    int userId,
    String name,
    num quantity,
    String unit,
    String expiry,
    int fridgeId,
    int categoryId,
    String categoryName, {
    bool isFreezer = false,
  }) async {
    final url = Uri.parse('$baseUrl/items');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "U_Id": userId,
        "Item_Name": name,
        "Quantity": quantity,
        "Unit": unit,
        "Expiry_Date": expiry,
        "Fridge_Id": fridgeId,
        "Cat_Id": categoryId,
        "Cat_Name": categoryName,
        "IsFreezer": isFreezer,
      }),
    );
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result["message"] ?? "Item added successfully";
    }
    throw Exception("Failed to add item: ${response.body}");
  }

  static Future<bool> consumeItem(int itemId, double quantity) async {
    final url = Uri.parse('$baseUrl/items/consume/$itemId');
    final response = await http.patch(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"Quantity": quantity}),
    );
    return response.statusCode == 200;
  }

  static Future<bool> editItem(Map<String, dynamic> item) async {
    final url = Uri.parse('$baseUrl/items');
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "Item_Id": item['Item_Id'],
        "Item_Name": item['Item_Name'],
        "Quantity": item['Quantity'],
        "Unit": item['Unit'],
        "Expiry_Date": item['Expiry_Date'],
        "Fridge_Id": item['Fridge_Id'],
        "Cat_Id": item['Cat_Id'],
        "Cat_Name": item['Cat_Name'] ?? "Default",
        "IsFreezer": item['IsFreezer'] ?? false,
      }),
    );
    return response.statusCode == 200;
  }

  static Future<bool> deleteItem(int itemId) async {
    final url = Uri.parse('$baseUrl/items/$itemId');
    final response = await http.delete(url);
    return response.statusCode == 200;
  }

  // ---------------- RECIPES ----------------
  static Future<List<Map<String, dynamic>>> getRecipes(int fridgeId) async {
    final url = Uri.parse('$baseUrl/Recipes/$fridgeId');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
    throw Exception("Failed to fetch recipes");
  }

  static Future<int> addRecipe(
    String recipeName,
    int fridgeId,
    String? imageData,
  ) async {
    final url = Uri.parse('$baseUrl/Recipes');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "recipe_Name": recipeName,
        "fridge_Id": fridgeId,
        "recipe_Image": (imageData != null && imageData.isNotEmpty)
            ? imageData
            : null,
      }),
    );
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result["recipe_Id"] ?? result["Recipe_Id"] ?? 0;
    }
    throw Exception("Failed to add recipe: ${response.body}");
  }

  static Future<bool> deleteRecipe(int recipeId) async {
    try {
      final url = Uri.parse('$baseUrl/Recipes/$recipeId');
      final response = await http.delete(url);

      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("ERROR: $e");
      return false;
    }
  }

  // ---------------- RECIPE INGREDIENTS ----------------
  // 🔥 UPDATED: ingredient name bhi send ho raha
  static Future<String> addRecipeIngredient({
    required int recipeId,
    required int catId,
    required double quantity,
    required String unit,
    required String name, // name bhi required
  }) async {
    final url = Uri.parse('$baseUrl/RecipeIngredients');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "Recipe_Id": recipeId,
        "Cat_Id": catId,
        "Quantity": quantity,
        "Unit": unit,
        "Item_Name": name, // 🔥 backend me name bhej rahe
      }),
    );
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result["message"] ?? "Ingredient added";
    }
    throw Exception("Failed to add ingredient");
  }

  // ✅ Check Ingredients Availability for a recipe
  static Future<List<dynamic>> checkIngredients({
    required int fridgeId,
    required int recipeId,
    required int persons,
  }) async {
    final url = Uri.parse(
      '$baseUrl/Recipes/check-ingredients?fridgeId=$fridgeId&recipeId=$recipeId&persons=$persons',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception("Failed to check ingredients");
  }

  // ---------------- CATEGORIES ----------------
  static Future<List<Map<String, dynamic>>> getCategories() async {
    final url = Uri.parse('$baseUrl/category');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
    throw Exception("Failed to fetch categories");
  }

  // ---------------- FRIDGE USERS ----------------
  static Future<List<Map<String, dynamic>>> getFridgeUsers(int fridgeId) async {
    final url = Uri.parse('$baseUrl/FridgeUsers/fridge/$fridgeId');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
    throw Exception('Failed to fetch fridge users');
  }

  static Future<void> addFridgeUser(
    int fridgeId,
    int newUserId,
    String s,
  ) async {}
  static Future<void> removeFridgeUser(int fridgeId, int uId) async {}

  // ---------------- ACTIVITY LOGS ----------------
  static Future<List<Map<String, dynamic>>> getActivityLogs(
    int fridgeId,
  ) async {
    final url = Uri.parse('$baseUrl/ActivityLogs/$fridgeId');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
    throw Exception("Failed to fetch activity logs");
  }
  // ---------------- join fridge ----------------

  static Future<bool> joinFridge(int fridgeId, int userId) async {
    final url = Uri.parse('$baseUrl/fridgeusers/join');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"fridge_Id": fridgeId, "u_Id": userId}),
    );

    return response.statusCode == 200;
  }

  static Future<List> getNotifications(int userId) async {
    final response = await http.get(
      Uri.parse("http://localhost:5073/api/notifications/user/$userId"),
    );

    return jsonDecode(response.body);
  }
}
