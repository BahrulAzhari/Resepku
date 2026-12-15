import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../models/meal.dart';
import '../services/database_service.dart';

class MyRecipesPage extends StatefulWidget {
  const MyRecipesPage({super.key});

  @override
  State<MyRecipesPage> createState() => _MyRecipesPageState();
}

class _MyRecipesPageState extends State<MyRecipesPage> {
  final DatabaseService _database = DatabaseService.instance;

  late Future<List<Meal>> _recipesFuture;

  @override
  void initState() {
    super.initState();
    _refreshRecipes();
  }

  void _refreshRecipes() {
    _recipesFuture = _database.getMyRecipes();
  }

  Future<String> _saveImage(XFile image) async {
    final directory = await getApplicationDocumentsDirectory();
    final imageDirectory = Directory(
      p.join(directory.path, 'recipe_images'),
    );

    if (!await imageDirectory.exists()) {
      await imageDirectory.create(recursive: true);
    }

    final extension = p.extension(image.path);
    final fileName =
        'recipe_${DateTime.now().microsecondsSinceEpoch}$extension';

    final savedImage = await File(image.path).copy(
      p.join(imageDirectory.path, fileName),
    );

    return savedImage.path;
  }

  Future<void> _deleteImage(String imagePath) async {
    if (imagePath.isEmpty) return;

    // Hanya hapus foto yang berada di folder milik aplikasi.
    final directory = await getApplicationDocumentsDirectory();
    final imageDirectory = p.join(
      directory.path,
      'recipe_images',
    );

    final normalizedPath = p.normalize(imagePath);
    final normalizedDirectory = p.normalize(imageDirectory);

    if (p.isWithin(normalizedDirectory, normalizedPath)) {
      final file = File(normalizedPath);

      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<void> _openRecipeForm({Meal? recipe}) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => RecipeFormSheet(
        recipe: recipe,
        saveImage: _saveImage,
      ),
    );

    if (result == true && mounted) {
      setState(_refreshRecipes);
    }
  }

  Future<void> _deleteRecipe(Meal recipe) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Resep?'),
        content: Text(
          'Apakah kamu yakin ingin menghapus "${recipe.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await _database.deleteMyRecipe(recipe.id);
    await _deleteImage(recipe.image);

    if (!mounted) return;

    setState(_refreshRecipes);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Resep berhasil dihapus.'),
      ),
    );
  }

  void _showRecipeDetail(Meal recipe) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => RecipeDetailSheet(recipe: recipe),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Resep Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF27845C),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openRecipeForm(),
        backgroundColor: const Color(0xFF27845C),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Resep'),
      ),
      body: FutureBuilder<List<Meal>>(
        future: _recipesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Gagal memuat resep.'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(_refreshRecipes);
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final recipes = snapshot.data ?? [];

          if (recipes.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 75,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Belum Ada Resep',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tambahkan resep makanan buatanmu sendiri.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => _openRecipeForm(),
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah Resep'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final recipe = recipes[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _showRecipeDetail(recipe),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _recipeImage(recipe.image),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    recipe.name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${recipe.category} • ${recipe.area}',
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _openRecipeForm(recipe: recipe);
                                } else if (value == 'delete') {
                                  _deleteRecipe(recipe);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit Resep'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Hapus Resep'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _recipeImage(String imagePath) {
    final file = File(imagePath);

    return Image.file(
      file,
      height: 190,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 190,
          width: double.infinity,
          color: Colors.black12,
          alignment: Alignment.center,
          child: const Icon(
            Icons.restaurant,
            size: 50,
          ),
        );
      },
    );
  }
}

// ========================================
// FORM TAMBAH DAN EDIT RESEP
// ========================================

class RecipeFormSheet extends StatefulWidget {
  final Meal? recipe;
  final Future<String> Function(XFile image) saveImage;

  const RecipeFormSheet({
    super.key,
    this.recipe,
    required this.saveImage,
  });

  @override
  State<RecipeFormSheet> createState() => _RecipeFormSheetState();
}

class _RecipeFormSheetState extends State<RecipeFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _nameController = TextEditingController();
  final _areaController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _instructionsController = TextEditingController();

  String _category = 'Miscellaneous';
  String? _imagePath;
  XFile? _selectedImage;
  bool _saving = false;

  final List<String> _categories = [
    'Beef',
    'Chicken',
    'Dessert',
    'Lamb',
    'Miscellaneous',
    'Pasta',
    'Pork',
    'Seafood',
    'Side',
    'Starter',
    'Vegan',
    'Vegetarian',
    'Breakfast',
    'Goat',
  ];

  bool get _isEditing => widget.recipe != null;

  @override
  void initState() {
    super.initState();

    final recipe = widget.recipe;

    if (recipe != null) {
      _nameController.text = recipe.name;
      _areaController.text =
      recipe.area == '-' ? '' : recipe.area;
      _ingredientsController.text =
          recipe.ingredients.join('\n');
      _instructionsController.text = recipe.instructions;
      _category = _categories.contains(recipe.category)
          ? recipe.category
          : 'Miscellaneous';
      _imagePath = recipe.image;
    }
  }

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image != null && mounted) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih foto: $e')),
      );
    }
  }

  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imagePath == null && _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih foto makanan terlebih dahulu.'),
        ),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    String? newImagePath;

    try {
      if (_selectedImage != null) {
        newImagePath = await widget.saveImage(_selectedImage!);
      }

      final recipe = Meal(
        id: widget.recipe?.id ??
            'custom_${DateTime.now().microsecondsSinceEpoch}',
        name: _nameController.text.trim(),
        image: newImagePath ?? _imagePath!,
        category: _category,
        area: _areaController.text.trim().isEmpty
            ? '-'
            : _areaController.text.trim(),
        instructions: _instructionsController.text.trim(),
        ingredients: _ingredientsController.text
            .split('\n')
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList(),
      );

      if (_isEditing) {
        await DatabaseService.instance.updateMyRecipe(recipe);
      } else {
        await DatabaseService.instance.addMyRecipe(recipe);
      }

      if (!mounted) return;

      Navigator.pop(context, true);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Resep berhasil diperbarui.'
                : 'Resep berhasil ditambahkan.',
          ),
        ),
      );
    } catch (e) {
      if (newImagePath != null) {
        try {
          await File(newImagePath).delete();
        } catch (_) {}
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan resep: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _ingredientsController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imageToShow = _selectedImage?.path ?? _imagePath;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing ? 'Edit Resep' : 'Tambah Resep Baru',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Pilih foto.
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 190,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: imageToShow == null
                      ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 45,
                        color: Color(0xFF27845C),
                      ),
                      SizedBox(height: 8),
                      Text('Pilih Foto dari Galeri'),
                    ],
                  )
                      : Image.file(
                    File(imageToShow),
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (_, _, _) {
                      return const Center(
                        child: Icon(Icons.broken_image),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 18),

              _buildTextField(
                controller: _nameController,
                label: 'Nama Makanan',
                hint: 'Contoh: Nasi Goreng Spesial',
              ),

              const SizedBox(height: 14),

              const Text(
                'Kategori',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _category = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 14),

              _buildTextField(
                controller: _areaController,
                label: 'Asal Makanan',
                hint: 'Contoh: Indonesia',
                required: false,
              ),

              const SizedBox(height: 14),

              _buildTextField(
                controller: _ingredientsController,
                label: 'Bahan-bahan',
                hint: 'Masukkan satu bahan per baris',
                maxLines: 5,
              ),

              const SizedBox(height: 14),

              _buildTextField(
                controller: _instructionsController,
                label: 'Langkah Memasak',
                hint: 'Tuliskan langkah memasak...',
                maxLines: 7,
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _saveRecipe,
                  icon: _saving
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.save),
                  label: Text(
                    _saving ? 'Menyimpan...' : 'Simpan Resep',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF27845C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
          ),
          validator: (value) {
            if (required &&
                (value == null || value.trim().isEmpty)) {
              return '$label wajib diisi.';
            }
            return null;
          },
        ),
      ],
    );
  }
}

// ========================================
// DETAIL RESEP BUATAN SENDIRI
// ========================================

class RecipeDetailSheet extends StatelessWidget {
  final Meal recipe;

  const RecipeDetailSheet({
    super.key,
    required this.recipe,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.file(
            File(recipe.image),
            width: double.infinity,
            height: 240,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) {
              return Container(
                height: 240,
                color: Colors.black12,
                child: const Icon(
                  Icons.restaurant,
                  size: 60,
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${recipe.category} • ${recipe.area}',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 24),

                const Text(
                  'Bahan-bahan',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),

                ...recipe.ingredients.map(
                      (ingredient) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.circle,
                          size: 8,
                          color: Color(0xFF27845C),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(ingredient)),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Langkah Memasak',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),

                Text(
                  recipe.instructions,
                  style: const TextStyle(height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
