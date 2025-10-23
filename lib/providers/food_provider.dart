import 'package:flutter/foundation.dart';
import '../models/food.dart';

class FoodProvider with ChangeNotifier {
  final Map<String, List<FoodConsumption>> _userFoods = {};
  String? _currentUserId;

  final List<Food> _foods = const [
    Food(id: "1", name: "Nasi Putih", calories: 204),
    Food(id: "2", name: "Ayam Goreng", calories: 246),
    Food(id: "3", name: "Telur Rebus", calories: 155),
    Food(id: "4", name: "Roti Gandum", calories: 128),
    Food(id: "5", name: "Pisang", calories: 105),
    Food(id: "6", name: "Apel", calories: 95),
  ];

  List<Food> get foods => _foods;

  List<FoodConsumption> get todayConsumption {
    if (_currentUserId == null || !_userFoods.containsKey(_currentUserId)) {
      return [];
    }
    return _userFoods[_currentUserId!]!;
  }

  int get totalCaloriesToday {
    return todayConsumption.fold(0, (sum, food) => sum + food.calories);
  }

  void setCurrentUser(String userId) {
    _currentUserId = userId;

    if (!_userFoods.containsKey(userId)) {
      _userFoods[userId] = [];
    }
    notifyListeners();
  }

  void clearCurrentUser() {
    _currentUserId = null;
    notifyListeners();
  }

  void addFoodConsumption(Food food) {
    if (_currentUserId == null) return;
    
    final consumption = FoodConsumption(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      foodId: food.id,
      foodName: food.name,
      calories: food.calories,
      consumedAt: DateTime.now().toIso8601String(),
    );
    
    _userFoods[_currentUserId!]!.add(consumption);
    notifyListeners();
  }

  void removeFoodConsumption(String consumptionId) {
    if (_currentUserId == null) return;
    
    _userFoods[_currentUserId!]!.removeWhere((item) => item.id == consumptionId);
    notifyListeners();
  }

  List<Food> searchFoods(String query) {
    if (query.isEmpty) return _foods;
    
    return _foods
        .where((food) => food.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }


}