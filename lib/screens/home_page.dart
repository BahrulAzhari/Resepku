import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/meal_service.dart';
import 'meal_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MealService _service = MealService();

  final TextEditingController _searchController =
  TextEditingController();

  String _selectedCategory = 'All';
  String _searchQuery = '';

  late Future<List<Meal>> _mealsFuture;
  late Future<List<String>> _categoriesFuture;

  @override
  void initState() {
    super.initState();

    _categoriesFuture = _service.getCategories();
    _mealsFuture = _service.searchMeals('chicken');
  }

  // Mengambil resep sesuai kategori dan pencarian.
  Future<List<Meal>> _loadMeals() async {
    List<Meal> meals;

    if (_selectedCategory == 'All') {
      final query = _searchQuery.isEmpty
          ? 'chicken'
          : _searchQuery;

      meals = await _service.searchMeals(query);
    } else {
      meals = await _service.filterMealsByCategory(
        _selectedCategory,
      );

      // Jika pengguna memasukkan kata pencarian,
      // hasil kategori disaring berdasarkan nama resep.
      if (_searchQuery.isNotEmpty) {
        meals = meals.where((meal) {
          return meal.name
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
        }).toList();
      }
    }

    return meals;
  }

  // Memilih kategori.
  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _mealsFuture = _loadMeals();
    });
  }

  // Melakukan pencarian.
  void _searchMeals() {
    final query = _searchController.text.trim();

    if (query.isEmpty && _selectedCategory == 'All') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Masukkan nama makanan terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _searchQuery = query;
      _mealsFuture = _loadMeals();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF27845C),
        foregroundColor: Colors.white,
        title: const Text(
          'ResepKu',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Header aplikasi.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF27845C),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mau masak apa hari ini?',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Temukan inspirasi resep favoritmu.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          // Kolom pencarian.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _searchMeals(),
              decoration: InputDecoration(
                hintText: 'Cari resep, misalnya pasta...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: _searchMeals,
                  icon: const Icon(Icons.arrow_forward),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Daftar kategori.
          SizedBox(
            height: 48,
            child: FutureBuilder<List<String>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    ),
                  );
                }

                final categories = snapshot.data ?? [];

                return ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  children: [
                    _buildCategoryChip('All'),
                    ...categories.map(
                          (category) =>
                          _buildCategoryChip(category),
                    ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // Daftar resep.
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _mealsFuture,
              builder: (context, snapshot) {
                // Loading.
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // Error.
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wifi_off,
                            size: 48,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Gagal memuat resep.',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _mealsFuture = _loadMeals();
                              });
                            },
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final meals = snapshot.data ?? [];

                // Jika resep tidak ditemukan.
                if (meals.isEmpty) {
                  return const Center(
                    child: Text(
                      'Resep tidak ditemukan. Coba kata lain.',
                    ),
                  );
                }

                final title = _searchQuery.isNotEmpty
                    ? 'Hasil pencarian "$_searchQuery"'
                    : _selectedCategory == 'All'
                    ? 'Rekomendasi resep'
                    : 'Kategori $_selectedCategory';

                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    16,
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: 12,
                      ),
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    ...meals.map(
                          (meal) => Card(
                        margin: const EdgeInsets.only(
                          bottom: 14,
                        ),
                        clipBehavior: Clip.antiAlias,
                        elevation: 2,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MealDetailPage(
                                  mealId: meal.id,
                                ),
                              ),
                            );
                          },
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Image.network(
                                meal.image,
                                height: 190,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (
                                    context,
                                    error,
                                    stackTrace,
                                    ) {
                                  return Container(
                                    height: 190,
                                    color: Colors.black12,
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.restaurant,
                                      size: 50,
                                    ),
                                  );
                                },
                              ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      meal.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight:
                                        FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${meal.category} • ${meal.area}',
                                      style: TextStyle(
                                        color:
                                        Colors.grey.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    const Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Lihat resep',
                                          style: TextStyle(
                                            color: Color(0xFF27845C),
                                            fontWeight:
                                            FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(width: 4),
                                        Icon(
                                          Icons.arrow_forward,
                                          size: 16,
                                          color: Color(0xFF27845C),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Tampilan tombol kategori.
  Widget _buildCategoryChip(String category) {
    final isSelected = _selectedCategory == category;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(category),
        selected: isSelected,
        selectedColor: const Color(0xFF27845C),
        backgroundColor: Colors.grey.shade200,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: FontWeight.w500,
        ),
        onSelected: (_) => _selectCategory(category),
      ),
    );
  }
}
