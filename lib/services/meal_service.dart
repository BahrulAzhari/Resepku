import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';

class MealService {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  // Mengambil resep berdasarkan nama makanan.
  Future<List<Meal>> searchMeals(String query) async {
    final uri = Uri.parse(
      '$baseUrl/search.php?s=${Uri.encodeQueryComponent(query)}',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil data. Kode: ${response.statusCode}',
      );
    }

    return _parseMeals(response.body);
  }

  // Mengambil daftar kategori dari API.
  Future<List<String>> getCategories() async {
    final uri = Uri.parse('$baseUrl/list.php?c=list');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil kategori.');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic> categories = data['meals'] ?? [];

    return categories
        .map((item) => item['strCategory'].toString())
        .toList();
  }

  // Mengambil resep berdasarkan kategori.
  Future<List<Meal>> filterMealsByCategory(
      String category,
      ) async {
    final uri = Uri.parse(
      '$baseUrl/filter.php?c=${Uri.encodeQueryComponent(category)}',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil resep berdasarkan kategori.');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic> mealsJson = data['meals'] ?? [];

    return mealsJson.map((item) {
      // Endpoint filter tidak menyediakan semua detail resep.
      // Kategori ditambahkan agar informasi pada kartu tetap benar.
      final Map<String, dynamic> mealData = {
        ...item as Map<String, dynamic>,
        'strCategory': category,
      };

      return Meal.fromJson(mealData);
    }).toList();
  }

  // Mengambil detail resep berdasarkan ID.
  Future<Meal> getMealDetail(String id) async {
    final uri = Uri.parse('$baseUrl/lookup.php?i=$id');

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil detail resep.');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic> mealsJson = data['meals'] ?? [];

    if (mealsJson.isEmpty) {
      throw Exception('Detail resep tidak ditemukan.');
    }

    return Meal.fromJson(
      mealsJson.first as Map<String, dynamic>,
    );
  }

  // Mengubah respons JSON menjadi daftar Meal.
  List<Meal> _parseMeals(String responseBody) {
    final Map<String, dynamic> data = jsonDecode(responseBody);
    final List<dynamic> mealsJson = data['meals'] ?? [];

    return mealsJson
        .map(
          (item) => Meal.fromJson(
        item as Map<String, dynamic>,
      ),
    )
        .toList();
  }
}
