// Enum untuk gender
enum Gender { male, female }

// Enum untuk activity level
enum ActivityLevel {
  sedentary,
  lightlyActive,
  moderatelyActive,
  veryActive,
  extraActive,
}

// Enum untuk goal
enum Goal { loseWeight, maintainWeight, gainWeight }

class Profile {
  final String? name;
  final int? age;
  final double? height;
  final double? weight;
  final Gender? gender;
  final double? dailyCalories;
  final ActivityLevel? activityLevel;
  final Goal? goal;

  const Profile({
    this.name,
    this.age,
    this.height,
    this.weight,
    this.gender,
    this.dailyCalories,
    this.activityLevel,
    this.goal,
  });

}