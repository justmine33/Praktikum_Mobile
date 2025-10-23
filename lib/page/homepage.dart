import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/profile.dart';
import '../models/food.dart';
import '../providers/profile_provider.dart';
import '../providers/food_provider.dart';
import 'foodpage.dart';

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  double _getTotalCaloriesConsumed(List<FoodConsumption> todayFoods) {
    return todayFoods.fold(0, (sum, food) => sum + food.calories);
  }

  double _getProgressPercentage(Profile profile, double totalCaloriesConsumed) {
    return profile.dailyCalories != null
        ? (totalCaloriesConsumed / profile.dailyCalories!) * 100
        : 0;
  }

  double _getRemainingCalories(Profile profile, double totalCaloriesConsumed) {
    return (profile.dailyCalories ?? 0) - totalCaloriesConsumed;
  }

  @override
  Widget build(BuildContext context) {
    final profile = Provider.of<ProfileProvider>(context).profile;
    final todayFoods = Provider.of<FoodProvider>(context).todayConsumption;

    // Panggil getter methods
    final totalCaloriesConsumed = _getTotalCaloriesConsumed(todayFoods);
    final progressPercentage = _getProgressPercentage(
      profile,
      totalCaloriesConsumed,
    );
    final remainingCalories = _getRemainingCalories(
      profile,
      totalCaloriesConsumed,
    );

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeHeader(profile),
            const SizedBox(height: 24),

            _buildProgressCard(
              profile,
              totalCaloriesConsumed,
              progressPercentage,
              remainingCalories,
            ),
            const SizedBox(height: 24),

            _buildTodaysFood(context, todayFoods),
            const SizedBox(height: 24),

            _buildQuickStats(profile, totalCaloriesConsumed, remainingCalories),

            _buildHealthTips(progressPercentage, remainingCalories),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const Foodpage()),
          );
        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }


  Widget _buildWelcomeHeader(Profile profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Halo, ${profile.name ?? 'User'}!",
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          "Mari lacak kalori harian Anda",
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
        const SizedBox(height: 8),
        _buildBMISection(profile),
      ],
    );
  }

  Widget _buildBMISection(Profile profile) {
    if (profile.height == null || profile.weight == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.info, color: Colors.grey, size: 16),
            SizedBox(width: 6),
            Text(
              "Lengkapi profil untuk melihat BMI",
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    final bmi =
        profile.weight! / ((profile.height! / 100) * (profile.height! / 100));
    final bmiCategory = _getBMICategory(bmi);
    final bmiColor = _getBMIColor(bmi);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bmiColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: bmiColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getBMIIcon(bmi), color: bmiColor, size: 16),
          const SizedBox(width: 6),
          Text(
            "BMI: ${bmi.toStringAsFixed(1)} ($bmiCategory)",
            style: TextStyle(
              color: bmiColor,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(
    Profile profile,
    double totalCaloriesConsumed,
    double progressPercentage,
    double remainingCalories,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Progress Hari Ini",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getProgressColor(progressPercentage),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${progressPercentage.toStringAsFixed(1)}%",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Stack(
              children: [
                LinearProgressIndicator(
                  value: 1.0,
                  backgroundColor: Colors.grey[200],
                  color: Colors.grey[300],
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                ),
                LinearProgressIndicator(
                  value: progressPercentage / 100,
                  backgroundColor: Colors.transparent,
                  color: _getProgressColor(progressPercentage),
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${totalCaloriesConsumed.toStringAsFixed(0)} kkal",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      "Dikonsumsi",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "${profile.dailyCalories?.toStringAsFixed(0) ?? '0'} kkal",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      "Target",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (remainingCalories > 0)
              Text(
                "Sisa ${remainingCalories.toStringAsFixed(0)} kkal untuk hari ini",
                style: TextStyle(color: Colors.green[600], fontSize: 12),
              )
            else if (remainingCalories < 0)
              Text(
                "Melebihi target ${(remainingCalories * -1).toStringAsFixed(0)} kkal",
                style: const TextStyle(color: Colors.red, fontSize: 12),
              )
            else
              Text(
                "Target tercapai!",
                style: TextStyle(color: Colors.blue[600], fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaysFood(
    BuildContext context,
    List<FoodConsumption> todayFoods,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  "Makanan Hari Ini",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "${todayFoods.length} items",
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (todayFoods.isEmpty)
              _buildEmptyFoodState(context)
            else
              Column(
                children: todayFoods
                    .map((food) => _buildFoodItem(food))
                    .toList(),
              ),
            const SizedBox(height: 8),
            if (todayFoods.isNotEmpty)
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Foodpage()),
                    );
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text("Tambah Makanan Lain"),
                  style: TextButton.styleFrom(foregroundColor: Colors.blue),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyFoodState(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const Foodpage()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: const Column(
          children: [
            Icon(Icons.fastfood_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              "Belum ada makanan yang dicatat",
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 4),
            Text(
              "Tap untuk menambah makanan pertama",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodItem(FoodConsumption food) {
    final mealType = _getMealType(food.consumedAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getMealTypeColor(mealType),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getMealTypeIcon(mealType),
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.foodName,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _getMealTypeColor(mealType).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        mealType,
                        style: TextStyle(
                          color: _getMealTypeColor(mealType),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${food.calories} kkal",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            _formatTime(food.consumedAt),
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(
    Profile profile,
    double totalCaloriesConsumed,
    double remainingCalories,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Statistik Cepat",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  "Target",
                  "${profile.dailyCalories?.toStringAsFixed(0) ?? '0'} kkal",
                  Icons.flag,
                  Colors.blue,
                ),
                _buildStatItem(
                  "Dikonsumsi",
                  "${totalCaloriesConsumed.toStringAsFixed(0)} kkal",
                  Icons.restaurant,
                  Colors.green,
                ),
                _buildStatItem(
                  "Sisa",
                  "${remainingCalories.toStringAsFixed(0)} kkal",
                  Icons.track_changes,
                  remainingCalories >= 0 ? Colors.orange : Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }

  Widget _buildHealthTips(double progressPercentage, double remainingCalories) {
    final tips = _getHealthTips(progressPercentage, remainingCalories);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.health_and_safety, color: Colors.green),
                const SizedBox(width: 8),
                const Text(
                  "Tips Kesehatan",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...tips.map((tip) => _buildTipItem(tip)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTipItem(String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, color: Colors.green[400], size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: TextStyle(color: Colors.grey[700], fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getHealthTips(
    double progressPercentage,
    double remainingCalories,
  ) {
    if (progressPercentage > 100) {
      return [
        "Anda telah melebihi target kalori hari ini",
        "Coba tingkatkan aktivitas fisik untuk membakar kalori ekstra",
        "Perbanyak konsumsi air putih",
        "Pilih makanan tinggi protein untuk makan berikutnya",
      ];
    } else if (progressPercentage >= 80) {
      return [
        "Target kalori hampir tercapai!",
        "Pertimbangkan makanan ringan yang sehat",
        "Tetap jaga hidrasi dengan minum air yang cukup",
        "Siapkan rencana makan untuk besok",
      ];
    } else {
      return [
        "Jangan lupa untuk makan teratur",
        "Kombinasikan karbohidrat, protein, dan lemak sehat",
        "Minum 8 gelas air per hari",
        "Lakukan aktivitas fisik ringan 30 menit sehari",
      ];
    }
  }

  Color _getProgressColor(double progressPercentage) {
    if (progressPercentage >= 100) return Colors.red;
    if (progressPercentage >= 80) return Colors.orange;
    return Colors.blue;
  }

  String _getMealType(String consumedAt) {
    try {
      final time = DateTime.parse(consumedAt);
      final hour = time.hour;

      if (hour >= 5 && hour < 11) return 'Sarapan';
      if (hour >= 11 && hour < 15) return 'M. Siang';
      if (hour >= 15 && hour < 21) return 'M. Malam';
      return 'Cemilan';
    } catch (e) {
      return 'Cemilan';
    }
  }

  Color _getMealTypeColor(String mealType) {
    return switch (mealType) {
      'Sarapan' => Colors.orange,
      'M. Siang' => Colors.green,
      'M. Malam' => Colors.purple,
      'Cemilan' => Colors.blue,
      _ => Colors.grey,
    };
  }

  IconData _getMealTypeIcon(String mealType) {
    return switch (mealType) {
      'Sarapan' => Icons.breakfast_dining,
      'M. Siang' => Icons.lunch_dining,
      'M. Malam' => Icons.dinner_dining,
      'Cemilan' => Icons.coffee,
      _ => Icons.restaurant,
    };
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

  String _formatTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return dateTimeString.substring(11, 16);
    }
  }
}
