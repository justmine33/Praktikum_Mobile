import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/profile.dart';
import '../services/auth_service.dart';
import '../providers/profile_provider.dart';
import '../providers/food_provider.dart';
import 'calculatorpage.dart';
import 'edit_profile_page.dart';
import '../page/auth/signin_page.dart';

class Profilepage extends StatelessWidget {
  const Profilepage({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = Provider.of<ProfileProvider>(context).profile;
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProfileHeader(context, profile, authService),
            const SizedBox(height: 24),

            _buildPersonalInfoCard(profile),
            const SizedBox(height: 16),

            _buildGoalActivityCard(profile),
            const SizedBox(height: 16),

            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, Profile profile, AuthService authService) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 40,
              child: Icon(Icons.person, size: 40),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    authService.userName ?? profile.name ?? "User",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (profile.age != null && profile.gender != null)
                    Text(
                      "${profile.age} tahun • ${_getGenderText(profile.gender)}",
                      style: TextStyle(
                        color: Colors.grey[600],
                      ),
                    ),
                  if (authService.userEmail != null)
                    Text(
                      authService.userEmail!,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EditProfilePage()),
              );
              },
              icon: const Icon(Icons.edit),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoCard(Profile profile) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Informasi Pribadi",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow("Nama Lengkap", profile.name ?? "Belum diisi"),
            _buildInfoRow("Umur", "${profile.age ?? '0'} tahun"),
            _buildInfoRow("Tinggi Badan", "${profile.height?.toStringAsFixed(0) ?? '0'} cm"),
            _buildInfoRow("Berat Badan", "${profile.weight?.toStringAsFixed(0) ?? '0'} kg"),
            _buildInfoRow("Gender", _getGenderText(profile.gender)),
            
            if (profile.height != null && profile.weight != null) ...[
              const SizedBox(height: 16),
              _buildBMISection(profile),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBMISection(Profile profile) {
    final bmi = profile.weight! / ((profile.height! / 100) * (profile.height! / 100));
    final bmiCategory = _getBMICategory(bmi);
    final bmiColor = _getBMIColor(bmi);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bmiColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: bmiColor),
      ),
      child: Row(
        children: [
          Icon(
            _getBMIIcon(bmi),
            color: bmiColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "BMI: ${bmi.toStringAsFixed(1)}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: bmiColor,
                  ),
                ),
                Text(
                  bmiCategory,
                  style: TextStyle(
                    color: bmiColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalActivityCard(Profile profile) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Target & Aktivitas",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow("Target Kalori", "${profile.dailyCalories?.toStringAsFixed(0) ?? '0'} kkal"),
            _buildInfoRow("Goal", _getGoalText(profile.goal)),
            _buildInfoRow("Level Aktivitas", _getActivityLevelText(profile.activityLevel)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EditProfilePage()),
              );
            },
            child: const Text("Edit Profil"),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const Calculatorpage()),
              );
            },
            child: const Text("Hitung Ulang Kalori"),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              _showLogoutDialog(context, authService);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
            child: const Text("Keluar"),
          ),
        ),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context, AuthService authService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              authService.logout();
              final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
              final foodProvider = Provider.of<FoodProvider>(context, listen: false);
              profileProvider.clearCurrentUser();
              foodProvider.clearCurrentUser();
              
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const SignInPage()),
                (Route<dynamic> route) => false, // Hapus semua halaman sebelumnya
              );
            },
            child: const Text(
              'Keluar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _getGenderText(Gender? gender) {
    return gender == Gender.male ? "Laki-laki" : 
           gender == Gender.female ? "Perempuan" : "Belum diisi";
  }

  String _getGoalText(Goal? goal) {
    return goal == Goal.loseWeight 
        ? "Menurunkan Berat Badan" 
        : goal == Goal.gainWeight
            ? "Menambah Berat Badan"
            : goal == Goal.maintainWeight
                ? "Menjaga Berat Badan"
                : "Belum diatur";
  }

  String _getActivityLevelText(ActivityLevel? level) {
    return level == ActivityLevel.sedentary ? "Sedentary"
        : level == ActivityLevel.lightlyActive ? "Lightly Active"
        : level == ActivityLevel.moderatelyActive ? "Moderately Active"
        : level == ActivityLevel.veryActive ? "Very Active"
        : level == ActivityLevel.extraActive ? "Extra Active"
        : "Belum diatur";
  }

  String _getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Kurus';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Gemuk';
    return 'Obesitas';
  }

  Color _getBMIColor(double bmi) {
    if (bmi < 18.5) return Colors.orange;
    if (bmi < 25) return Colors.green;
    if (bmi < 30) return Colors.orange;
    return Colors.red;
  }

  IconData _getBMIIcon(double bmi) {
    if (bmi < 18.5) return Icons.trending_down;
    if (bmi < 25) return Icons.check_circle;
    if (bmi < 30) return Icons.warning;
    return Icons.error;
  }
}