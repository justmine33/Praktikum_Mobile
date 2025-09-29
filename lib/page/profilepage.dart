import 'package:flutter/material.dart';
import '../models/profile.dart';

class Profilepage extends StatelessWidget {
  const Profilepage({super.key});

  final Profile _profile = const Profile(
    name: "Putri Jasmine",
    age: 20,
    height: 153,
    weight: 58,
    gender: Gender.female,
    dailyCalories: 2500,
    activityLevel: ActivityLevel.lightlyActive,
    goal: Goal.loseWeight,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Header
            _buildProfileHeader(),
            const SizedBox(height: 24),

            // Personal Info Card
            _buildPersonalInfoCard(),
            const SizedBox(height: 16),

            // Goal & Activity Card
            _buildGoalActivityCard(),
            const SizedBox(height: 16),

            // Actions
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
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
                    _profile.name ?? "Nama belum diisi",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.edit),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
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
            _buildInfoRow("Nama Lengkap", _profile.name ?? "Belum diisi"),
            _buildInfoRow("Umur", "${_profile.age ?? '0'} tahun"),
            _buildInfoRow("Tinggi Badan", "${_profile.height?.toStringAsFixed(0) ?? '0'} cm"),
            _buildInfoRow("Berat Badan", "${_profile.weight?.toStringAsFixed(0) ?? '0'} kg"),
            _buildInfoRow("Gender", _getGenderText(_profile.gender)),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalActivityCard() {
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
            _buildInfoRow("Target Kalori", "${_profile.dailyCalories?.toStringAsFixed(0) ?? '0'} kkal"),
            _buildInfoRow("Goal", _getGoalText(_profile.goal)),
            _buildInfoRow("Level Aktivitas", _getActivityLevelText(_profile.activityLevel)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {},
            child: const Text("Edit Profil"),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {},
            child: const Text("Hitung Ulang Kalori"),
          ),
        ),
      ],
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
    return gender == Gender.male ? "Laki-laki" : "Perempuan";
  }

  String _getGoalText(Goal? goal) {
    return goal == Goal.loseWeight 
        ? "Menurunkan Berat Badan" 
        : goal == Goal.gainWeight
            ? "Menambah Berat Badan"
            : "Menjaga Berat Badan";
  }

  String _getActivityLevelText(ActivityLevel? level) {
    return level == ActivityLevel.sedentary ? "Sedentary"
        : level == ActivityLevel.lightlyActive ? "Lightly Active"
        : level == ActivityLevel.moderatelyActive ? "Moderately Active"
        : level == ActivityLevel.veryActive ? "Very Active"
        : "Extra Active";
  }
}