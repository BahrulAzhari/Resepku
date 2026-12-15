import 'package:flutter/material.dart';

import '../services/database_service.dart';
import 'meal_detail_page.dart';
import '../services/notification_service.dart';

class MealPlannerPage extends StatefulWidget {
  const MealPlannerPage({super.key});

  @override
  State<MealPlannerPage> createState() => _MealPlannerPageState();
}

class _MealPlannerPageState extends State<MealPlannerPage> {
  List<Map<String, dynamic>> _plans = [];
  bool _isLoading = true;

  final TextEditingController _notesController =
  TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  // Mengambil jadwal dari SQLite
  Future<void> _loadPlans() async {
    final plans = await DatabaseService.instance.getMealPlans();

    if (!mounted) return;

    setState(() {
      _plans = plans;
      _isLoading = false;
    });
  }

  // Format tanggal menjadi DD-MM-YYYY
  String _formatDate(String date) {
    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) return date;

    return '${parsedDate.day.toString().padLeft(2, '0')}-'
        '${parsedDate.month.toString().padLeft(2, '0')}-'
        '${parsedDate.year}';
  }

  // Menampilkan form tambah atau edit jadwal
  Future<void> _showPlanForm({
    Map<String, dynamic>? plan,
  }) async {
    final isEditing = plan != null;

    final favorites =
    await DatabaseService.instance.getFavorites();

    if (!mounted) return;

    if (!isEditing && favorites.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Simpan resep ke Favorite terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    _notesController.text =
        plan?['notes'] as String? ?? '';

    final currentDate = plan != null
        ? DateTime.tryParse(plan['plan_date'] as String) ??
        DateTime.now()
        : DateTime.now();

    final timeParts = (plan?['plan_time'] as String? ?? '08:00')
        .split(':');

    DateTime selectedDate = currentDate;

    TimeOfDay selectedTime = TimeOfDay(
      hour: int.tryParse(timeParts[0]) ?? 8,
      minute: timeParts.length > 1
          ? int.tryParse(timeParts[1]) ?? 0
          : 0,
    );

    String? selectedMealId = isEditing
        ? plan['meal_id'] as String
        : favorites.first.id;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final selectedMeal = favorites.where(
                  (meal) => meal.id == selectedMealId,
            ).firstOrNull;

            return AlertDialog(
              title: Text(
                isEditing ? 'Edit Jadwal' : 'Tambah Jadwal',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Resep',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (isEditing)
                      Text(
                        plan['meal_name'] as String,
                        style: const TextStyle(fontSize: 15),
                      )
                    else
                      DropdownButtonFormField<String>(
                        initialValue: selectedMealId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        items: favorites.map((meal) {
                          return DropdownMenuItem(
                            value: meal.id,
                            child: Text(
                              meal.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedMealId = value;
                          });
                        },
                      ),

                    const SizedBox(height: 18),

                    const Text(
                      'Tanggal Memasak',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );

                        if (picked != null) {
                          setDialogState(() {
                            selectedDate = picked;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        _formatDate(
                          selectedDate.toIso8601String().split('T')[0],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Jam Memasak',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: dialogContext,
                          initialTime: selectedTime,
                        );

                        if (picked != null) {
                          setDialogState(() {
                            selectedTime = picked;
                          });
                        }
                      },
                      icon: const Icon(Icons.access_time),
                      label: Text(
                        selectedTime.format(dialogContext),
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Catatan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: Siapkan bahan terlebih dahulu',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final date =
                        '${selectedDate.year}-'
                        '${selectedDate.month.toString().padLeft(2, '0')}-'
                        '${selectedDate.day.toString().padLeft(2, '0')}';

                    final time =
                        '${selectedTime.hour.toString().padLeft(2, '0')}:'
                        '${selectedTime.minute.toString().padLeft(2, '0')}';

                    if (isEditing) {
                      final planId = plan['id'] as int;
                      final status = plan['status'] as String? ?? 'Belum dimasak';

                      await DatabaseService.instance.updateMealPlan(
                        id: planId,
                        planDate: date,
                        planTime: time,
                        notes: _notesController.text.trim(),
                        status: status,
                      );

                      // Batalkan notifikasi lama.
                      await NotificationService.instance.cancelNotification(planId);

                      // Jadwalkan ulang jika belum selesai.
                      if (status != 'Sudah dimasak') {
                        await NotificationService.instance.scheduleNotification(
                          id: planId,
                          mealName: plan['meal_name'] as String,
                          planDate: date,
                          planTime: time,
                        );
                      }
                    } else if (selectedMeal != null) {
                      final planId = await DatabaseService.instance.addMealPlan(
                        mealId: selectedMeal.id,
                        mealName: selectedMeal.name,
                        mealImage: selectedMeal.image,
                        planDate: date,
                        planTime: time,
                        notes: _notesController.text.trim(),
                      );

                      // Buat notifikasi untuk jadwal baru.
                      await NotificationService.instance.scheduleNotification(
                        id: planId,
                        mealName: selectedMeal.name,
                        planDate: date,
                        planTime: time,
                      );
                    }
                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: Text(
                    isEditing ? 'Simpan' : 'Tambah',
                  ),
                ),
              ],
            );
          },
        );
      },
    );


    if (result == true) {
      _loadPlans();
    }
  }

  // Mengubah status jadwal
  Future<void> _toggleStatus(
      Map<String, dynamic> plan,
      ) async {
    final currentStatus = plan['status'] as String? ??
        'Belum dimasak';

    final newStatus = currentStatus == 'Sudah dimasak'
        ? 'Belum dimasak'
        : 'Sudah dimasak';

    await DatabaseService.instance.updateMealPlan(
      id: plan['id'] as int,
      planDate: plan['plan_date'] as String,
      planTime: plan['plan_time'] as String,
      notes: plan['notes'] as String? ?? '',
      status: newStatus,
    );

    final planId = plan['id'] as int;

    if (newStatus == 'Sudah dimasak') {
      // Batalkan pengingat jika sudah selesai dimasak.
      await NotificationService.instance.cancelNotification(planId);
    } else {
      // Aktifkan kembali pengingat jika status dikembalikan.
      await NotificationService.instance.scheduleNotification(
        id: planId,
        mealName: plan['meal_name'] as String,
        planDate: plan['plan_date'] as String,
        planTime: plan['plan_time'] as String,
      );
    }

    _loadPlans();
  }

  // Menghapus jadwal
  Future<void> _deletePlan(
      Map<String, dynamic> plan,
      ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Jadwal'),
          content: Text(
            'Hapus jadwal ${plan['meal_name']}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Hapus',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      final planId = plan['id'] as int;

      // Batalkan notifikasi.
      await NotificationService.instance.cancelNotification(planId);

      // Hapus jadwal dari SQLite.
      await DatabaseService.instance.deleteMealPlan(planId);

      _loadPlans();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jadwal berhasil dihapus.'),
        ),
      );
    }
  }

  // Membuka detail resep
  Future<void> _openDetail(
      Map<String, dynamic> plan,
      ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MealDetailPage(
          mealId: plan['meal_id'] as String,
        ),
      ),
    );

    _loadPlans();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Meal Planner',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF27845C),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : _plans.isEmpty
          ? const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month,
              size: 70,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada jadwal memasak.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Tekan tombol + untuk menambahkan jadwal.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _loadPlans,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _plans.length,
          itemBuilder: (context, index) {
            final plan = _plans[index];

            final isDone =
                plan['status'] == 'Sudah dimasak';

            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        plan['meal_image'] as String? ?? '',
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
                      plan['meal_name'] as String,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tanggal: ${_formatDate(plan['plan_date'] as String)}',
                          ),
                          Text(
                            'Jam: ${plan['plan_time']}',
                          ),
                          Text(
                            'Status: ${plan['status']}',
                            style: TextStyle(
                              color: isDone
                                  ? Colors.green
                                  : Colors.orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    onTap: () => _openDetail(plan),
                  ),
                  if ((plan['notes'] as String? ?? '')
                      .isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        12, 0, 12, 8,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Catatan: ${plan['notes']}',
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  const Divider(height: 1),
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceAround,
                    children: [
                      TextButton.icon(
                        onPressed: () => _toggleStatus(plan),
                        icon: Icon(
                          isDone
                              ? Icons.undo
                              : Icons.check_circle_outline,
                        ),
                        label: Text(
                          isDone ? 'Belum selesai' : 'Selesai',
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit jadwal',
                        onPressed: () {
                          _showPlanForm(plan: plan);
                        },
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Hapus jadwal',
                        onPressed: () => _deletePlan(plan),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPlanForm(),
        backgroundColor: const Color(0xFF27845C),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
