import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food.dart';
import '../providers/food_provider.dart';

class Foodpage extends StatefulWidget {
  const Foodpage({super.key});

  @override
  State<Foodpage> createState() => _FoodpageState();
}

class _FoodpageState extends State<Foodpage> {
  final TextEditingController _searchController = TextEditingController();
  List<Food> _filteredFoods = [];

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final foodProvider = Provider.of<FoodProvider>(context, listen: false);
    _filteredFoods = foodProvider.foods;
  }

  void _filterFoods(String query) {
    final foodProvider = Provider.of<FoodProvider>(context, listen: false);
    
    setState(() {
      if (query.isEmpty) {
        _filteredFoods = foodProvider.foods;
      } else {
        _filteredFoods = foodProvider.foods
            .where((food) =>
                food.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _addFoodToToday(Food food) {
    final foodProvider = Provider.of<FoodProvider>(context, listen: false);
    foodProvider.addFoodConsumption(food);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${food.name} ditambahkan ke hari ini'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _removeFoodFromToday(String consumptionId, String foodName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Makanan'),
        content: Text('Hapus $foodName dari daftar hari ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              final foodProvider = Provider.of<FoodProvider>(context, listen: false);
              foodProvider.removeFoodConsumption(consumptionId);
              Navigator.pop(context);
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$foodName dihapus'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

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
            _buildFoodList(),
            _buildTodayConsumption(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showAddFoodDialog,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildFoodList() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: "Cari makanan...",
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _filterFoods('');
                      },
                    )
                  : null,
            ),
            onChanged: _filterFoods,
          ),
        ),
        Expanded(
          child: _filteredFoods.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text("Tidak ada makanan yang ditemukan"),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _filteredFoods.length,
                  itemBuilder: (context, index) {
                    final food = _filteredFoods[index];
                    return _buildFoodListItem(food);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFoodListItem(Food food) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.restaurant, color: Colors.blue[700]),
        ),
        title: Text(
          food.name,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text("${food.calories} kkal"),
        trailing: ElevatedButton.icon(
          onPressed: () => _addFoodToToday(food),
          icon: const Icon(Icons.add, size: 16),
          label: const Text("Tambah"),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ),
    );
  }

  Widget _buildTodayConsumption() {
    return Consumer<FoodProvider>(
      builder: (context, foodProvider, child) {
        final todayConsumption = foodProvider.todayConsumption;
        final totalCalories = foodProvider.totalCaloriesToday;

        return Column(
          children: [
            // Summary Card
            Card(
              margin: const EdgeInsets.all(16),
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryItem("Total Kalori", "$totalCalories kkal"),
                    _buildSummaryItem("Jumlah Item", "${todayConsumption.length}"),
                    _buildSummaryItem(
                      "Rata-rata",
                      todayConsumption.isEmpty 
                          ? "0 kkal" 
                          : "${(totalCalories / todayConsumption.length).toStringAsFixed(0)} kkal",
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: todayConsumption.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.fastfood_outlined, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text("Belum ada makanan hari ini"),
                          SizedBox(height: 8),
                          Text(
                            "Tap + untuk menambah makanan",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: todayConsumption.length,
                      itemBuilder: (context, index) {
                        final consumption = todayConsumption[index];
                        return _buildConsumptionItem(consumption);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildConsumptionItem(FoodConsumption consumption) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.check_circle, color: Colors.green[700]),
        ),
        title: Text(
          consumption.foodName,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("${consumption.calories} kkal"),
            Text(
              _formatTime(consumption.consumedAt),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => _removeFoodFromToday(consumption.id, consumption.foodName),
        ),
      ),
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

  void _showAddFoodDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Makanan Baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Nama Makanan'),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(labelText: 'Kalori'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  String _formatTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final consumptionDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

      String timeString = "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
      
      if (consumptionDate == today) {
        return "Hari ini $timeString";
      } else {
        return "${dateTime.day}/${dateTime.month} $timeString";
      }
    } catch (e) {
      return dateTimeString.substring(11, 16);
    }
  }
}