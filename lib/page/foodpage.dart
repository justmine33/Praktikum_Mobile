import 'package:flutter/material.dart';
import '../models/food.dart';

class Foodpage extends StatefulWidget {
  const Foodpage({super.key});

  @override
  State<Foodpage> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<Foodpage> {
  final List<Food> _foods = const [
    Food(id: "1", name: "Nasi Putih", calories: 204),
    Food(id: "2", name: "Ayam Goreng", calories: 246),
    Food(id: "3", name: "Telur Rebus", calories: 155),
    Food(id: "4", name: "Roti Gandum", calories: 128),
    Food(id: "5", name: "Pisang", calories: 105),
    Food(id: "6", name: "Apel", calories: 95),
  ];

  final List<FoodConsumption> _todayConsumption = const [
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

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kelola Makanan'),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Daftar Makanan"),
              Tab(text: "Hari Ini"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Food List
            _buildFoodList(),
            // Tab 2: Today's Consumption
            _buildTodayConsumption(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildFoodList() {
    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: "Cari makanan...",
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        // Food List
        Expanded(
          child: ListView.builder(
            itemCount: _foods.length,
            itemBuilder: (context, index) {
              final food = _foods[index];
              return ListTile(
                leading: const Icon(Icons.restaurant),
                title: Text(food.name),
                subtitle: Text("${food.calories} kkal"),
                trailing: IconButton(
                  icon: const Icon(Icons.add_circle),
                  onPressed: () {},
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTodayConsumption() {
    final totalCalories = _todayConsumption.fold(0, (sum, food) => sum + food.calories);

    return Column(
      children: [
        // Summary Card
        Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem("Total", "$totalCalories kkal"),
                _buildSummaryItem("Items", "${_todayConsumption.length}"),
              ],
            ),
          ),
        ),
        // Consumption List
        Expanded(
          child: _todayConsumption.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.fastfood_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text("Belum ada makanan hari ini"),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _todayConsumption.length,
                  itemBuilder: (context, index) {
                    final consumption = _todayConsumption[index];
                    return ListTile(
                      leading: const Icon(Icons.check_circle, color: Colors.green),
                      title: Text(consumption.foodName),
                      subtitle: Text("${consumption.calories} kkal • ${_formatTime(consumption.consumedAt)}"),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () {},
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value) {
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
          style: const TextStyle(
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  String _formatTime(String dateTimeString) {
    return dateTimeString.substring(11, 16);
  }
}