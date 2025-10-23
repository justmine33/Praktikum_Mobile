import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/profile.dart';
import '../providers/profile_provider.dart';
import '../services/auth_service.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _caloriesController;

  late Gender _gender;
  late ActivityLevel _activityLevel;
  late Goal _goal;

  @override
  void initState() {
    super.initState();
    final profile = Provider.of<ProfileProvider>(context, listen: false).profile;
    final authService = Provider.of<AuthService>(context, listen: false);
    
    _nameController = TextEditingController(text: authService.userName ?? profile.name);
    _ageController = TextEditingController(text: profile.age?.toString() ?? '');
    _heightController = TextEditingController(text: profile.height?.toString() ?? '');
    _weightController = TextEditingController(text: profile.weight?.toString() ?? '');
    _caloriesController = TextEditingController(text: profile.dailyCalories?.toString() ?? '2000');
    
    _gender = profile.gender ?? Gender.female;
    _activityLevel = profile.activityLevel ?? ActivityLevel.lightlyActive;
    _goal = profile.goal ?? Goal.maintainWeight;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      final newProfile = Profile(
        name: _nameController.text.isNotEmpty ? _nameController.text : null,
        age: _ageController.text.isNotEmpty ? int.tryParse(_ageController.text) : null,
        height: _heightController.text.isNotEmpty ? double.tryParse(_heightController.text) : null,
        weight: _weightController.text.isNotEmpty ? double.tryParse(_weightController.text) : null,
        gender: _gender,
        dailyCalories: _caloriesController.text.isNotEmpty ? double.tryParse(_caloriesController.text) : 2000,
        activityLevel: _activityLevel,
        goal: _goal,
      );

      Provider.of<ProfileProvider>(context, listen: false).updateProfile(newProfile);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui!'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildPersonalInfoSection(),
              const SizedBox(height: 16),
              _buildGoalsSection(),
              const SizedBox(height: 24),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalInfoSection() {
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
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Nama Lengkap",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _ageController,
                    decoration: const InputDecoration(
                      labelText: "Umur (tahun)",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.cake),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        final age = int.tryParse(value);
                        if (age == null || age < 10 || age > 100) {
                          return 'Umur harus antara 10-100';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _heightController,
                    decoration: const InputDecoration(
                      labelText: "Tinggi (cm)",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.height),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        final height = double.tryParse(value);
                        if (height == null || height < 100 || height > 250) {
                          return 'Tinggi harus antara 100-250 cm';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _weightController,
                    decoration: const InputDecoration(
                      labelText: "Berat (kg)",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.monitor_weight),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        final weight = double.tryParse(value);
                        if (weight == null || weight < 30 || weight > 300) {
                          return 'Berat harus antara 30-300 kg';
                        }
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              "Jenis Kelamin",
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildGenderCard(
                    "Laki-laki",
                    Gender.male,
                    Icons.male,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildGenderCard(
                    "Perempuan", 
                    Gender.female,
                    Icons.female,
                    Colors.pink,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderCard(String label, Gender gender, IconData icon, Color color) {
    return Card(
      color: _gender == gender ? color.withOpacity(0.1) : Colors.white,
      elevation: _gender == gender ? 2 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: _gender == gender ? color : Colors.grey[300]!,
          width: _gender == gender ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _gender = gender;
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: _gender == gender ? FontWeight.bold : FontWeight.normal,
                  color: _gender == gender ? color : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoalsSection() {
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
            TextFormField(
              controller: _caloriesController,
              decoration: const InputDecoration(
                labelText: "Target Kalori Harian",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.local_fire_department),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Target kalori harus diisi';
                }
                final calories = double.tryParse(value);
                if (calories == null || calories < 1000 || calories > 5000) {
                  return 'Target kalori harus antara 1000-5000 kkal';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const Text("Level Aktivitas"),
            ...ActivityLevel.values.map((level) {
              return RadioListTile<ActivityLevel>(
                title: Text(_getActivityLevelText(level)),
                value: level,
                groupValue: _activityLevel,
                onChanged: (value) {
                  setState(() {
                    _activityLevel = value!;
                  });
                },
              );
            }),
            const SizedBox(height: 16),
            const Text("Target Goal"),
            ...Goal.values.map((goal) {
              return RadioListTile<Goal>(
                title: Text(_getGoalText(goal)),
                value: goal,
                groupValue: _goal,
                onChanged: (value) {
                  setState(() {
                    _goal = value!;
                  });
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveProfile,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        child: const Text(
          "Simpan Perubahan",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  String _getActivityLevelText(ActivityLevel level) {
    return switch (level) {
      ActivityLevel.sedentary => "Sedentary (Minim Aktivitas)",
      ActivityLevel.lightlyActive => "Lightly Active (Aktif Ringan)",
      ActivityLevel.moderatelyActive => "Moderately Active (Aktif Sedang)", 
      ActivityLevel.veryActive => "Very Active (Sangat Aktif)",
      ActivityLevel.extraActive => "Extra Active (Ekstra Aktif)",
    };
  }

  String _getGoalText(Goal goal) {
    return switch (goal) {
      Goal.loseWeight => "Menurunkan Berat Badan",
      Goal.maintainWeight => "Menjaga Berat Badan", 
      Goal.gainWeight => "Menambah Berat Badan",
    };
  }
}