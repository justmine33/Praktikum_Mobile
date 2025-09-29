import 'package:flutter/material.dart';
import '../models/profile.dart';
import '../models/food.dart';

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  // Data dummy untuk demo - menggunakan const constructor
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

  final List<FoodConsumption> _todayFoods = const [
    FoodConsumption(
      id: "1",
      foodId: "1",
      foodName: "Nasi Putih",
      calories: 204,
      consumedAt: "2024-01-15T08:00:00",
    ),
    FoodConsumption(
      id: "2",
      foodId: "2",
      foodName: "Ayam Goreng",
      calories: 246,
      consumedAt: "2024-01-15T12:30:00",
    ),
  ];

  // Getter untuk total kalori
  double get _totalCaloriesConsumed {
    return _todayFoods.fold(0, (sum, food) => sum + food.calories);
  }

  // Getter untuk progress percentage
  double get _progressPercentage {
    return _profile.dailyCalories != null
        ? (_totalCaloriesConsumed / _profile.dailyCalories!) * 100
        : 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Welcome
            _buildWelcomeHeader(),
            const SizedBox(height: 24),

            // Progress Card
            _buildProgressCard(),
            const SizedBox(height: 24),

            // Today's Food
            _buildTodaysFood(),
            const SizedBox(height: 24),

            // Quick Stats
            _buildQuickStats(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Halo, ${_profile.name}!",
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Mari lacak kalori harian Anda",
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Progress Hari Ini",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _progressPercentage > 100 ? Colors.red : Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${_progressPercentage.toStringAsFixed(1)}%",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: _progressPercentage / 100,
              backgroundColor: Colors.grey[300],
              color: _progressPercentage > 100 ? Colors.red : Colors.blue,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${_totalCaloriesConsumed.toStringAsFixed(0)} kkal",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "${_profile.dailyCalories?.toStringAsFixed(0) ?? '0'} kkal",
                  style: TextStyle(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaysFood() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Makanan Hari Ini",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (_todayFoods.isEmpty)
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.fastfood_outlined, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text("Belum ada makanan yang dicatat"),
                  ],
                ),
              )
            else
              Column(
                children: _todayFoods.map((food) => _buildFoodItem(food)).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodItem(FoodConsumption food) {
    return ListTile(
      leading: const Icon(Icons.restaurant, color: Colors.blue),
      title: Text(food.foodName),
      subtitle: Text("${food.calories} kkal"),
      trailing: Text(_formatTime(food.consumedAt)),
    );
  }

  Widget _buildQuickStats() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Statistik Cepat",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem("Target", "${_profile.dailyCalories?.toStringAsFixed(0) ?? '0'} kkal"),
                _buildStatItem("Dikonsumsi", "${_totalCaloriesConsumed.toStringAsFixed(0)} kkal"),
                _buildStatItem("Sisa", "${((_profile.dailyCalories ?? 0) - _totalCaloriesConsumed).toStringAsFixed(0)} kkal"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  String _formatTime(String dateTimeString) {
    // Simple time formatting
    return dateTimeString.substring(11, 16);
  }
}