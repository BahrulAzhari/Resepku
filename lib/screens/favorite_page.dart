import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/database_service.dart';
import 'meal_detail_page.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  List<Meal> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _isLoading = true;
    });

    final favorites =
    await DatabaseService.instance.getFavorites();

    if (!mounted) return;

    setState(() {
      _favorites = favorites;
      _isLoading = false;
    });
  }

  Future<void> _openDetail(Meal meal) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MealDetailPage(mealId: meal.id),
      ),
    );

    _loadFavorites();
  }

  Future<void> _removeFavorite(Meal meal) async {
    await DatabaseService.instance.removeFavorite(meal.id);

    if (!mounted) return;

    await _loadFavorites();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${meal.name} dihapus dari Favorite.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favorite',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF27845C),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : _favorites.isEmpty
          ? const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 70,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada resep Favorite.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _loadFavorites,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _favorites.length,
          itemBuilder: (context, index) {
            final meal = _favorites[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.all(10),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    meal.image,
                    width: 75,
                    height: 75,
                    fit: BoxFit.cover,
                    errorBuilder: (
                        context,
                        error,
                        stackTrace,
                        ) {
                      return Container(
                        width: 75,
                        height: 75,
                        color: Colors.black12,
                        child: const Icon(
                          Icons.restaurant,
                        ),
                      );
                    },
                  ),
                ),
                title: Text(
                  meal.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${meal.category} • ${meal.area}',
                ),
                trailing: IconButton(
                  onPressed: () {
                    _removeFavorite(meal);
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
                onTap: () => _openDetail(meal),
              ),
            );
          },
        ),
      ),
    );
  }
}
