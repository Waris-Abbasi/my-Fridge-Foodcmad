import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://192.168.21.163:5073/api';

  // ---------------- USER AUTH ----------------
  static Future<List<dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/users/login');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'Email': email, 'Password': password}),
    );

    print("🔵 LOGIN STATUS: ${response.statusCode}");
    print("🔵 LOGIN BODY: ${response.body}");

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

  static Future<List<Map<String, dynamic>>> getall(int userId) async {
    final url = Uri.parse('$baseUrl/items/$userId');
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
    int servings, // 🔥 NEW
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
        "servings": servings, // 🔥 IMPORTANT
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

  // ---------------- CATEGORIES ----------------
  static Future<List<dynamic>> getCategories() async {
    final url = Uri.parse("$baseUrl/Category");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception("Failed to load categories");
  }

  // ✅ CREATE CATEGORY

  static Future<int> createCategory(String name, int userId) async {
    final url = Uri.parse("$baseUrl/Category");

    final response = await http.post(
      url,

      headers: {"Content-Type": "application/json"},

      body: jsonEncode({"Cat_Name": name, "U_Id": userId}),
    );

    print(response.body);

    if (response.statusCode == 200) {
      // ✅ CATEGORY SUCCESS
      // backend sirf string bhej raha ha

      // 🔥 NOW FETCH ALL CATEGORIES AGAIN

      final categories = await getCategories();

      // 🔥 LAST CATEGORY RETURN

      final last = categories.last;

      return last["cat_Id"];
    }

    throw Exception("Category create failed");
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
    String role,
  ) async {
    final url = Uri.parse('$baseUrl/FridgeUsers');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "Fridge_Id": fridgeId,
        "U_Id": newUserId,
        "Role": role,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to add user: ${response.body}");
    }
  }

  static Future<void> removeFridgeUser(
    int fridgeId,
    int ownerId,
    int removeUserId,
  ) async {
    final url = Uri.parse(
      '$baseUrl/FridgeUsers/remove-user?fridgeId=$fridgeId&ownerId=$ownerId&removeUserId=$removeUserId',
    );

    final response = await http.delete(url);

    if (response.statusCode != 200) {
      throw Exception("Failed to remove user: ${response.body}");
    }
  }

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

  // ApiService.dart
  static Future<List<dynamic>> getNotifications(
    int userId,
    int fridgeId,
  ) async {
    try {
      // Backend expects: /api/Notifications/user/{userId}/{fridgeId}
      final url = Uri.parse('$baseUrl/Notifications/user/$userId/$fridgeId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("Server Error: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Error: $e");
      return [];
    }
  }

  static Future<String> sendMissingRecipeAlert({
    required int fridgeId,
    required int recipeId,
    required String recipeName,
  }) async {
    final url = Uri.parse(
      'http://192.168.21.163:5073/api/notifications/missing-recipe-alert',
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "fridgeId": fridgeId,
        "recipeId": recipeId,
        "recipeName": recipeName,
      }),
    );

    if (response.statusCode == 200) {
      return "Notification sent";
    }

    throw Exception("Failed to send notification: ${response.body}");
  }

  static Future<void> checkLowStock() async {
    final url = Uri.parse('$baseUrl/notifications/check-low-stock');

    await http.post(url, headers: {'Content-Type': 'application/json'});
  }

  static Future<void> checkExpiry() async {
    final url = Uri.parse('$baseUrl/notifications/check-expiry');

    await http.post(url, headers: {'Content-Type': 'application/json'});
  }

  static Future<void> sendJoinRequest(int fridgeId, int userId) async {
    await http.post(
      Uri.parse(
        "$baseUrl/FridgeJoinRequest/send?fridgeId=$fridgeId&userId=$userId",
      ),
    );
  }

  static Future<List> getRequests(int fridgeId) async {
    var res = await http.get(
      Uri.parse("$baseUrl/FridgeJoinRequest/get/$fridgeId"),
    );

    return jsonDecode(res.body);
  }

  static Future<void> handleRequest(int requestId, String action) async {
    await http.post(
      Uri.parse(
        "$baseUrl/FridgeJoinRequest/handle?requestId=$requestId&action=$action",
      ),
    );
  }

  static Future startCooking({
    required int fridgeId,
    required int recipeId,
    required int persons,
    required int userId,
    required String userName,
  }) async {
    final body = {
      "FridgeId": fridgeId,
      "RecipeId": recipeId,
      "Persons": persons,
      "UserId": userId,
      "UserName": userName,
    };

    print("BODY = ${jsonEncode(body)}");

    final res = await http.post(
      Uri.parse("$baseUrl/recipes/start-cooking"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    print("STATUS = ${res.statusCode}");
    print("RESPONSE = ${res.body}");

    if (res.statusCode != 200) {
      throw Exception("Failed");
    }

    return jsonDecode(res.body);
  }

  // ================= SEND RECIPE REQUEST =================
  static Future sendRecipeRequest({
    required int fridgeId,
    required int recipeId,
    required int userId,
    required String userName,
    required int targetUserId,
    required String recipeName,
  }) async {
    final body = {
      "fridgeId": fridgeId,
      "recipeId": recipeId,
      "userId": userId,
      "userName": userName,
      "targetUserId": targetUserId,
      "recipeName": recipeName,
    };

    print("BODY = ${jsonEncode(body)}");

    final res = await http.post(
      Uri.parse("$baseUrl/Notifications/send-recipe-request"),

      headers: {"Content-Type": "application/json"},

      body: jsonEncode(body),
    );

    print("STATUS = ${res.statusCode}");
    print("RESPONSE = ${res.body}");

    return res.body;
  }

  // ================= ACCEPT INGREDIENT (Updated) =================
  static Future<void> acceptIngredient({
    required int fridgeId,
    required int userId,
    required String ingredientName,
    required String recipeName,
  }) async {
    // Agar aapka backend '/accept-ingredient' endpoint handle kar raha hai:
    final response = await http.post(
      Uri.parse("$baseUrl/Notifications/accept-ingredient"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "fridgeId": fridgeId,
        "userId": userId,
        "ingredientName": ingredientName,
        "recipeName": recipeName,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to accept ingredient: ${response.body}");
    }
  }

  // ================= ACCEPT COOKING =================

  static Future acceptCooking({
    required int fridgeId,
    required int recipeId,
    required int userId,
    required String userName,
    required String recipeName,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/Notifications/accept-cooking"),

      headers: {"Content-Type": "application/json"},

      body: jsonEncode({
        "fridgeId": fridgeId,
        "recipeId": recipeId,
        "userId": userId,
        "userName": userName,
        "recipeName": recipeName,
      }),
    );

    return res.body;
  }

  // ================= SEND MISSING INGREDIENTS =================
  static Future<void> sendMissingIngredients({
    required int fridgeId,
    required int recipeId,
    required int userId, // ✅ ADD THIS
    required List<Map<String, dynamic>> ingredients,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/Notifications/send-missing-ingredients"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "fridgeId": fridgeId,
        "recipeId": recipeId,
        "userId": userId, // ✅ ADD THIS
        "ingredients": ingredients,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to send missing ingredients");
    }
  }

  static Future transferOwnership({
    required int fridgeId,
    required int currentOwnerId,
    required int newOwnerId,
  }) async {
    final res = await http.put(
      Uri.parse(
        "$baseUrl/FridgeUsers/make-owner?fridgeId=$fridgeId&ownerId=$currentOwnerId&newOwnerId=$newOwnerId",
      ),
    );

    if (res.statusCode != 200) {
      throw Exception("Failed to transfer ownership");
    }
  }
  // ================= CLAIM INGREDIENT =================

  static Future claimIngredient({
    required int fridgeId,
    required int recipeId,
    required int userId,
    required String userName,
    required String ingredientName,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/Notifications/claim-ingredient"),

      headers: {"Content-Type": "application/json"},

      body: jsonEncode({
        "fridgeId": fridgeId,
        "recipeId": recipeId,
        "userId": userId,
        "userName": userName,
        "ingredientName": ingredientName,
      }),
    );

    return res.body;
  }

  static Future<void> makeOwner(
    int fridgeId,
    int ownerId,
    int newOwnerId,
  ) async {
    final response = await http.put(
      Uri.parse(
        '$baseUrl/FridgeUsers/make-owner?fridgeId=$fridgeId&ownerId=$ownerId&newOwnerId=$newOwnerId',
      ),
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }

  // ================= RECIPE SELECTED =================
  static Future<void> recipeSelected({
    required int fridgeId,
    required int userId,
    required String userName,
    required String recipeName,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/Notifications/recipe-selected"),

      headers: {"Content-Type": "application/json"},

      body: jsonEncode({
        "fridgeId": fridgeId,
        "userId": userId,
        "userName": userName,
        "recipeName": recipeName,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed");
    }
  }
}
