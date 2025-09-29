import 'package:flutter/material.dart';
import '../models/profile.dart';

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
                  child: const Text("Hitung Kalori"),
                ),
              ),
              const SizedBox(height: 24),

              // Results
              if (_calculatedCalories != null) _buildResultsSection(),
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
              decoration: const InputDecoration(
                labelText: "Nama",
                border: OutlineInputBorder(),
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
                      labelText: "Umur",
                      border: OutlineInputBorder(),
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
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) => _weight = double.tryParse(value) ?? _weight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text("Gender"),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<Gender>(
                    title: const Text("Laki-laki"),
                    value: Gender.male,
                    groupValue: _gender,
                    onChanged: (value) {
                      setState(() {
                        _gender = value!;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<Gender>(
                    title: const Text("Perempuan"),
                    value: Gender.female,
                    groupValue: _gender,
                    onChanged: (value) {
                      setState(() {
                        _gender = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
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
            const SizedBox(height: 12),
            ...ActivityLevel.values.map((level) {
              return RadioListTile<ActivityLevel>(
                title: Text(_getActivityLevelDescription(level)),
                value: level,
                groupValue: _activityLevel,
                onChanged: (value) {
                  setState(() {
                    _activityLevel = value!;
                  });
                },
              );
            }).toList(),
          ],
        ),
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
            const SizedBox(height: 12),
            ...Goal.values.map((goal) {
              return RadioListTile<Goal>(
                title: Text(_getGoalDescription(goal)),
                value: goal,
                groupValue: _goal,
                onChanged: (value) {
                  setState(() {
                    _goal = value!;
                  });
                },
              );
            }).toList(),
          ],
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
            const Text(
              "Hasil Perhitungan",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Kebutuhan Kalori Harian: ${_calculatedCalories!.toStringAsFixed(0)} kkal",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getRecommendation(_goal, _calculatedCalories!),
              style: TextStyle(
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _calculateCalories() {
    // Simple calculation based on BMR formula
    double bmr = _gender == Gender.male
        ? 88.362 + (13.397 * _weight) + (4.799 * _height) - (5.677 * _age)
        : 447.593 + (9.247 * _weight) + (3.098 * _height) - (4.330 * _age);

    double tdee = bmr * _getActivityMultiplier(_activityLevel);
    
    setState(() {
      _calculatedCalories = _calculateWithGoal(tdee, _goal);
    });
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

  String _getActivityLevelDescription(ActivityLevel level) {
    return switch (level) {
      ActivityLevel.sedentary => "Sedentary (little or no exercise)",
      ActivityLevel.lightlyActive => "Lightly Active (light exercise 1-3 days/week)",
      ActivityLevel.moderatelyActive => "Moderately Active (moderate exercise 3-5 days/week)",
      ActivityLevel.veryActive => "Very Active (hard exercise 6-7 days/week)",
      ActivityLevel.extraActive => "Extra Active (very hard exercise & physical job)",
    };
  }

  String _getGoalDescription(Goal goal) {
    return switch (goal) {
      Goal.loseWeight => "Menurunkan Berat Badan",
      Goal.maintainWeight => "Menjaga Berat Badan",
      Goal.gainWeight => "Menambah Berat Badan",
    };
  }

  String _getRecommendation(Goal goal, double calories) {
    return switch (goal) {
      Goal.loseWeight => "Untuk menurunkan berat badan, konsumsi sekitar ${calories.toStringAsFixed(0)} kkal/hari.",
      Goal.maintainWeight => "Untuk menjaga berat badan, konsumsi sekitar ${calories.toStringAsFixed(0)} kkal/hari.",
      Goal.gainWeight => "Untuk menambah berat badan, konsumsi sekitar ${calories.toStringAsFixed(0)} kkal/hari.",
    };
  }
}