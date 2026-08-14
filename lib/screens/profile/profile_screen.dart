import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _firestoreService = FirestoreService();
  UserModel? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final user = await _firestoreService.getUser(uid);
    if (mounted) setState(() {
      _user = user;
      _loading = false;
    });
  }

  Future<void> _logout() async {
    await context.read<AppAuthProvider>().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _user == null
              ? const Center(child: Text('Could not load profile'))
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 44,
                        backgroundColor: AppColors.primaryBlue.withOpacity(0.15),
                        backgroundImage:
                            _user!.photoUrl.isNotEmpty ? NetworkImage(_user!.photoUrl) : null,
                        child: _user!.photoUrl.isEmpty
                            ? Text(
                                _user!.name.isNotEmpty ? _user!.name[0].toUpperCase() : '?',
                                style: const TextStyle(fontSize: 32, color: AppColors.primaryBlue),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(_user!.name,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                    Center(
                      child: Text(_user!.email,
                          style: const TextStyle(color: AppColors.textGrey)),
                    ),
                    const SizedBox(height: 24),
                    _InfoTile(icon: Icons.school_outlined, label: 'Class / Subject', value: _user!.classOrSubject),
                    _InfoTile(icon: Icons.info_outline, label: 'Bio', value: _user!.bio.isEmpty ? 'No bio yet' : _user!.bio),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout, color: Colors.red),
                        label: const Text('Log out', style: TextStyle(color: Colors.red)),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryBlue),
      title: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
      subtitle: Text(value, style: const TextStyle(fontSize: 15)),
    );
  }
}
