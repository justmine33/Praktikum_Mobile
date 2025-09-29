import 'package:flutter/material.dart';
import '../models/food.dart';

class Historypage extends StatelessWidget {
  Historypage({super.key});

  final Map<String, List<FoodConsumption>> _historyData = {
    "2024-01-15": [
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
    ],
    "2024-01-14": [
      FoodConsumption(
        id: "3",
        foodId: "1",
        foodName: "Nasi Putih",
        calories: 204,
        consumedAt: "2024-01-14T08:00:00",
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final dates = _historyData.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Makanan'),
      ),
      body: dates.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("Belum ada riwayat"),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: dates.length,
              itemBuilder: (context, index) {
                final date = dates[index];
                final consumptions = _historyData[date]!;
                final totalCalories = consumptions.fold(0, (sum, food) => sum + food.calories);

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Date Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDate(date),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "$totalCalories kkal",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Food Items
                        ...consumptions.map((consumption) => _buildHistoryItem(consumption)).toList(),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildHistoryItem(FoodConsumption consumption) {
    return ListTile(
      leading: const Icon(Icons.restaurant, color: Colors.blue),
      title: Text(consumption.foodName),
      subtitle: Text("${consumption.calories} kkal"),
      trailing: Text(_formatTime(consumption.consumedAt)),
    );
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
      return "${date.day}/${date.month}/${date.year}";
    }
  }

  String _formatTime(String dateTimeString) {
    return dateTimeString.substring(11, 16);
  }
}