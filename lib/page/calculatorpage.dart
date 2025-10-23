import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/profile.dart';
import '../providers/profile_provider.dart';

class Calculatorpage extends StatefulWidget {
  const Calculatorpage({super.key});

  @override
  State<Calculatorpage> createState() => _CalculatorpageState();
}

class _CalculatorpageState extends State<Calculatorpage> {
  final _formKey = GlobalKey<FormState>();
  
  String _name = "";
  int _age = 25;
  double _height = 170;
  double _weight = 70;
  Gender _gender = Gender.male;
  ActivityLevel _activityLevel = ActivityLevel.moderatelyActive;
  Goal _goal = Goal.maintainWeight;
  
  double? _calculatedCalories;
  bool _isCalculated = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  void _loadProfileData() {
    final profile = Provider.of<ProfileProvider>(context, listen: false).profile;
    
    setState(() {
      _name = profile.name ?? "";
      _age = profile.age ?? 25;
      _height = profile.height ?? 170;
      _weight = profile.weight ?? 70;
      _gender = profile.gender ?? Gender.male;
      _activityLevel = profile.activityLevel ?? ActivityLevel.moderatelyActive;
      _goal = profile.goal ?? Goal.maintainWeight;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalkulator Kalori'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Hitung Kebutuhan Kalori Harian",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Hasil perhitungan akan langsung tersimpan ke profil Anda",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),

              // Personal Info
              _buildPersonalInfoSection(),
              const SizedBox(height: 16),

              // Activity Level
              _buildActivityLevelSection(),
              const SizedBox(height: 16),

              // Goal
              _buildGoalSection(),
              const SizedBox(height: 24),

              // Calculate Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _calculateCalories,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    "Hitung Kalori Harian",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Results
              if (_isCalculated) _buildResultsSection(),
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
              initialValue: _name,
              decoration: const InputDecoration(
                labelText: "Nama",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              onChanged: (value) => _name = value,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: _age.toString(),
                    decoration: const InputDecoration(
                      labelText: "Umur (tahun)",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.cake),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) => _age = int.tryParse(value) ?? _age,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: _height.toString(),
                    decoration: const InputDecoration(
                      labelText: "Tinggi (cm)",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.height),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) => _height = double.tryParse(value) ?? _height,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: _weight.toString(),
                    decoration: const InputDecoration(
                      labelText: "Berat (kg)",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.monitor_weight),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) => _weight = double.tryParse(value) ?? _weight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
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

  Widget _buildActivityLevelSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Level Aktivitas",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Pilih tingkat aktivitas fisik Anda",
              style: TextStyle(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            ...ActivityLevel.values.map((level) {
              return _buildActivityLevelTile(level);
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityLevelTile(ActivityLevel level) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: _activityLevel == level ? Colors.blue[50] : Colors.white,
      elevation: _activityLevel == level ? 2 : 0,
      child: RadioListTile<ActivityLevel>(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getActivityLevelTitle(level),
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: _activityLevel == level ? Colors.blue : Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _getActivityLevelDescription(level),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        value: level,
        groupValue: _activityLevel,
        onChanged: (value) {
          setState(() {
            _activityLevel = value!;
          });
        },
        controlAffinity: ListTileControlAffinity.trailing,
      ),
    );
  }

  Widget _buildGoalSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Target Goal",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Apa tujuan kesehatan Anda?",
              style: TextStyle(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildGoalCard(
                    "Turun Berat",
                    Goal.loseWeight,
                    Icons.trending_down,
                    Colors.red,
                    "Kurangi 500 kkal/hari",
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildGoalCard(
                    "Jaga Berat",
                    Goal.maintainWeight,
                    Icons.trending_flat,
                    Colors.green,
                    "Pertahankan berat",
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildGoalCard(
                    "Naik Berat", 
                    Goal.gainWeight,
                    Icons.trending_up,
                    Colors.orange,
                    "Tambah 500 kkal/hari",
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard(String label, Goal goal, IconData icon, Color color, String subtitle) {
    return Card(
      color: _goal == goal ? color.withOpacity(0.1) : Colors.white,
      elevation: _goal == goal ? 2 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: _goal == goal ? color : Colors.grey[300]!,
          width: _goal == goal ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _goal = goal;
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
                  fontWeight: _goal == goal ? FontWeight.bold : FontWeight.normal,
                  color: _goal == goal ? color : Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 10,
                  color: _goal == goal ? color : Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsSection() {
    return Card(
      elevation: 2,
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calculate, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  "Hasil Perhitungan",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue),
              ),
              child: Column(
                children: [
                  Text(
                    "Kebutuhan Kalori Harian",
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "${_calculatedCalories!.toStringAsFixed(0)} kkal",
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            Text(
              _getRecommendation(_goal, _calculatedCalories!),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveToProfile,
                icon: const Icon(Icons.save),
                label: const Text("Simpan ke Profil"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _calculateCalories() {
    if (_formKey.currentState!.validate()) {
      double bmr = _gender == Gender.male
          ? (10 * _weight) + (6.25 * _height) - (5 * _age) + 5
          : (10 * _weight) + (6.25 * _height) - (5 * _age) - 161;

      double tdee = bmr * _getActivityMultiplier(_activityLevel);
      
      setState(() {
        _calculatedCalories = _calculateWithGoal(tdee, _goal);
        _isCalculated = true;
      });
    }
  }

  void _saveToProfile() {
    if (_calculatedCalories != null) {
      final newProfile = Profile(
        name: _name,
        age: _age,
        height: _height,
        weight: _weight,
        gender: _gender,
        dailyCalories: _calculatedCalories,
        activityLevel: _activityLevel,
        goal: _goal,
      );

      Provider.of<ProfileProvider>(context, listen: false).updateProfile(newProfile);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profil berhasil diperbarui dengan hasil kalkulator!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pop(context);
      });
    }
  }

  double _getActivityMultiplier(ActivityLevel level) {
    return switch (level) {
      ActivityLevel.sedentary => 1.2,
      ActivityLevel.lightlyActive => 1.375,
      ActivityLevel.moderatelyActive => 1.55,
      ActivityLevel.veryActive => 1.725,
      ActivityLevel.extraActive => 1.9,
    };
  }

  double _calculateWithGoal(double tdee, Goal goal) {
    return switch (goal) {
      Goal.loseWeight => tdee - 500,
      Goal.maintainWeight => tdee,
      Goal.gainWeight => tdee + 500,
    };
  }

  String _getActivityLevelTitle(ActivityLevel level) {
    return switch (level) {
      ActivityLevel.sedentary => "Sedentary",
      ActivityLevel.lightlyActive => "Lightly Active", 
      ActivityLevel.moderatelyActive => "Moderately Active",
      ActivityLevel.veryActive => "Very Active",
      ActivityLevel.extraActive => "Extra Active",
    };
  }

  String _getActivityLevelDescription(ActivityLevel level) {
    return switch (level) {
      ActivityLevel.sedentary => "Little or no exercise",
      ActivityLevel.lightlyActive => "Light exercise 1-3 days/week",
      ActivityLevel.moderatelyActive => "Moderate exercise 3-5 days/week",
      ActivityLevel.veryActive => "Hard exercise 6-7 days/week", 
      ActivityLevel.extraActive => "Very hard exercise & physical job",
    };
  }

  String _getRecommendation(Goal goal, double calories) {
    return switch (goal) {
      Goal.loseWeight => "Untuk menurunkan berat badan secara sehat (0.5 kg/minggu), konsumsi sekitar ${calories.toStringAsFixed(0)} kkal per hari.",
      Goal.maintainWeight => "Untuk menjaga berat badan saat ini, konsumsi sekitar ${calories.toStringAsFixed(0)} kkal per hari.",
      Goal.gainWeight => "Untuk menambah berat badan secara sehat (0.5 kg/minggu), konsumsi sekitar ${calories.toStringAsFixed(0)} kkal per hari.",
    };
  }
}