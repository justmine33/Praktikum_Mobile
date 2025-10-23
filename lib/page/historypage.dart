import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food.dart';
import '../providers/food_provider.dart';

class Historypage extends StatefulWidget {
  const Historypage({super.key});

  @override
  State<Historypage> createState() => _HistorypageState();
}

class _HistorypageState extends State<Historypage> {
  String _selectedFilter = 'semua';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Makanan'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'semua',
                child: Text('Semua Waktu'),
              ),
              const PopupMenuItem(
                value: 'minggu',
                child: Text('1 Minggu Terakhir'),
              ),
              const PopupMenuItem(
                value: 'bulan',
                child: Text('1 Bulan Terakhir'),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<FoodProvider>(
        builder: (context, foodProvider, child) {
          final historyData = _getFilteredHistory(foodProvider.todayConsumption);
          final dates = historyData.keys.toList()..sort((a, b) => b.compareTo(a));

          return dates.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: [
                    _buildTotalSummary(historyData),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: dates.length,
                        itemBuilder: (context, index) {
                          final date = dates[index];
                          final consumptions = historyData[date]!;
                          return _buildDateCard(date, consumptions);
                        },
                      ),
                    ),
                  ],
                );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_toggle_off,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          const Text(
            "Belum Ada Riwayat",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Riwayat makanan akan muncul di sini",
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              
            },
            icon: const Icon(Icons.restaurant),
            label: const Text('Tambah Makanan Pertama'),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalSummary(Map<String, List<FoodConsumption>> historyData) {
    final totalDays = historyData.length;
    final totalItems = historyData.values.fold(0, (sum, list) => sum + list.length);
    final totalCalories = historyData.values.fold(0, (sum, list) {
      return sum + list.fold(0, (daySum, food) => daySum + food.calories);
    });
    final averageCalories = totalDays > 0 ? totalCalories ~/ totalDays : 0;

    return Card(
      margin: const EdgeInsets.all(16),
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryItem("$totalDays", "Hari"),
            _buildSummaryItem("$totalItems", "Makanan"),
            _buildSummaryItem("$totalCalories", "Total Kal"),
            _buildSummaryItem("$averageCalories", "Rata-rata/Hari"),
          ],
        ),
      ),
    );
  }

  Widget _buildDateCard(String date, List<FoodConsumption> consumptions) {
    final totalCalories = consumptions.fold(0, (sum, food) => sum + food.calories);
    final dateTime = DateTime.parse(date);
    final mealCount = _countMeals(consumptions);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatDate(date),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getDayName(dateTime),
                      style: TextStyle(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getCaloriesColor(totalCalories),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    "$totalCalories kkal",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                _buildMealSummaryItem("Sarapan", mealCount['breakfast']!),
                _buildMealSummaryItem("Makan Siang", mealCount['lunch']!),
                _buildMealSummaryItem("Makan Malam", mealCount['dinner']!),
                _buildMealSummaryItem("Cemilan", mealCount['snack']!),
              ],
            ),
            const SizedBox(height: 12),
            
            ...consumptions.map((consumption) => _buildHistoryItem(consumption)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(FoodConsumption consumption) {
    final mealType = _getMealType(consumption.consumedAt);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getMealTypeColor(mealType),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              mealType,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  consumption.foodName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "${consumption.calories} kkal • ${_formatDetailedTime(consumption.consumedAt)}",
                  style: TextStyle(
                    color: Colors.grey[600],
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

  Widget _buildSummaryItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.blue,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildMealSummaryItem(String meal, int count) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _getMealTypeColor(meal.toLowerCase()),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _abbreviateMeal(meal),
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Map<String, List<FoodConsumption>> _getFilteredHistory(List<FoodConsumption> allConsumptions) {
    final now = DateTime.now();
    final Map<String, List<FoodConsumption>> groupedData = {};

    for (final consumption in allConsumptions) {
      try {
        final consumedAt = DateTime.parse(consumption.consumedAt);
        final dateKey = "${consumedAt.year}-${consumedAt.month.toString().padLeft(2, '0')}-${consumedAt.day.toString().padLeft(2, '0')}";
        
        if (_shouldIncludeDate(consumedAt, now)) {
          if (!groupedData.containsKey(dateKey)) {
            groupedData[dateKey] = [];
          }
          groupedData[dateKey]!.add(consumption);
        }
      } catch (e) {
        continue;
      }
    }

    for (final date in groupedData.keys) {
      groupedData[date]!.sort((a, b) => a.consumedAt.compareTo(b.consumedAt));
    }

    return groupedData;
  }

  bool _shouldIncludeDate(DateTime consumedAt, DateTime now) {
    switch (_selectedFilter) {
      case 'minggu':
        final weekAgo = now.subtract(const Duration(days: 7));
        return consumedAt.isAfter(weekAgo);
      case 'bulan':
        final monthAgo = now.subtract(const Duration(days: 30));
        return consumedAt.isAfter(monthAgo);
      case 'semua':
      default:
        return true;
    }
  }

  Map<String, int> _countMeals(List<FoodConsumption> consumptions) {
    final counts = {'breakfast': 0, 'lunch': 0, 'dinner': 0, 'snack': 0};
    
    for (final consumption in consumptions) {
      final mealType = _getMealType(consumption.consumedAt);
      switch (mealType) {
        case 'Sarapan':
          counts['breakfast'] = counts['breakfast']! + 1;
          break;
        case 'M. Siang':
          counts['lunch'] = counts['lunch']! + 1;
          break;
        case 'M. Malam':
          counts['dinner'] = counts['dinner']! + 1;
          break;
        case 'Cemilan':
          counts['snack'] = counts['snack']! + 1;
          break;
      }
    }
    
    return counts;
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
    return switch (mealType.toLowerCase()) {
      'sarapan' => Colors.orange,
      'm. siang' => Colors.green,
      'm. malam' => Colors.purple,
      'cemilan' => Colors.blue,
      _ => Colors.grey,
    };
  }

  Color _getCaloriesColor(int calories) {
    if (calories < 1200) return Colors.blue;
    if (calories < 1800) return Colors.green;
    if (calories < 2500) return Colors.orange;
    return Colors.red;
  }

  String _formatDate(String dateString) {
    final date = DateTime.parse(dateString);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final inputDate = DateTime(date.year, date.month, date.day);

    if (inputDate == today) {
      return "Hari Ini";
    } else if (inputDate == yesterday) {
      return "Kemarin";
    } else {
      return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
    }
  }

  String _getDayName(DateTime date) {
    final days = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
    return days[date.weekday % 7];
  }

  String _formatDetailedTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return dateTimeString.substring(11, 16);
    }
  }

  String _abbreviateMeal(String meal) {
    return switch (meal) {
      'Sarapan' => 'Srp',
      'Makan Siang' => 'Siang',
      'Makan Malam' => 'Malam',
      'Cemilan' => 'Cemil',
      _ => meal,
    };
  }
}