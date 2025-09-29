class Food {
  final String id;
  final String name;
  final int calories;

  const Food({
    required this.id,
    required this.name,
    required this.calories,
  });
}

class FoodConsumption {
  final String id;
  final String foodId;
  final String foodName;
  final int calories;
  final String consumedAt;

  const FoodConsumption({
    required this.id,
    required this.foodId,
    required this.foodName,
    required this.calories,
    required this.consumedAt,
  });
}