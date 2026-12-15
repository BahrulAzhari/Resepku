import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _name = 'Pengguna ResepKu';
  String _email = 'pengguna@email.com';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // Mengambil data profil dari penyimpanan lokal.
  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _name = prefs.getString('profile_name') ?? 'Pengguna ResepKu';
      _email = prefs.getString('profile_email') ?? 'pengguna@email.com';
      _isLoading = false;
    });
  }

  // Menampilkan form untuk mengedit profil.
  Future<void> _editProfile() async {
    final nameController = TextEditingController(text: _name);
    final emailController = TextEditingController(text: _email);

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profil'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty ||
                    emailController.text.trim().isEmpty) {
                  return;
                }

                Navigator.pop(dialogContext, true);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      final newName = nameController.text.trim();
      final newEmail = emailController.text.trim();

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('profile_name', newName);
      await prefs.setString('profile_email', newEmail);

      if (!mounted) {
        nameController.dispose();
        emailController.dispose();
        return;
      }

      setState(() {
        _name = newName;
        _email = newEmail;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui.'),
        ),
      );
    }

    nameController.dispose();
    emailController.dispose();
  }

  // Menampilkan informasi aplikasi.
  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'ResepKu',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.restaurant_menu,
        size: 40,
        color: Color(0xFF27845C),
      ),
      children: const [
        Text(
          'ResepKu adalah aplikasi untuk mencari resep makanan, '
              'menyimpan resep favorit, dan mengatur jadwal memasak.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF27845C),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 16),

          // Avatar dan informasi pengguna.
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: Color(0xFFE1F1E8),
                  child: Icon(
                    Icons.person,
                    size: 55,
                    color: Color(0xFF27845C),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _name,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 5),
                Text(
                  _email,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 10),
                const Chip(
                  avatar: Icon(
                    Icons.restaurant,
                    size: 17,
                    color: Color(0xFF27845C),
                  ),
                  label: Text('Pengguna ResepKu'),
                  backgroundColor: Color(0xFFE1F1E8),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            'Profil Saya',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.edit_outlined,
                color: Color(0xFF27845C),
              ),
              title: const Text('Edit Profil'),
              subtitle: const Text('Ubah nama dan email pengguna'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _editProfile,
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Tentang Aplikasi',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.restaurant_menu,
                    color: Color(0xFF27845C),
                  ),
                  title: const Text('Tentang ResepKu'),
                  subtitle: const Text('Informasi aplikasi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _showAbout,
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(
                    Icons.info_outline,
                    color: Color(0xFF27845C),
                  ),
                  title: Text('Versi Aplikasi'),
                  trailing: Text('1.0.0'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Center(
            child: Text(
              'ResepKu - Temukan Inspirasi Masakanmu',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
