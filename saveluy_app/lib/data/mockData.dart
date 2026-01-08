import 'package:uuid/uuid.dart';
import '../models/homeData.dart';
import '../models/analysisData.dart';
import '../utils/databaseHelper.dart';

const uuid = Uuid();

class MockData {
  static final db = DatabaseHelper();
  // ==================== HOME DATA ====================
  
  static List<CategoryActivityData> getDefaultCategoryActivities() {
    return [
      CategoryActivityData(
        id: uuid.v4(),
        homeDataId: 'home_data_default',
        imagePath: 'assets/images/categories/foodNdrink.png',
        label: 'Food & Drink',
        status: 'High Activity',
        filledDots: 4,
        progress: 0.9,
        accentColorHex: '#FFE53935',
      ),
      CategoryActivityData(
        id: uuid.v4(),
        homeDataId: 'home_data_default',
        imagePath: 'assets/images/categories/A_piggy_bank.png',
        label: 'Daily Savings',
        status: 'High Activity',
        filledDots: 5,
        progress: 1,
        accentColorHex: '#FF20C997',
      ),
      CategoryActivityData(
        id: uuid.v4(),
        homeDataId: 'home_data_default',
        imagePath: 'assets/images/onlineShopping.png',
        label: 'Impulse Buying',
        status: 'Controlled',
        filledDots: 2,
        progress: 0.35,
        accentColorHex: '#FFFFB300',
      ),
    ];
  }

  /// Calculate the overall score based on actual habit completion data
  static Future<Map<String, dynamic>> calculateDynamicHomeDataParams({
    required List<Map<String, dynamic>> allHabits,
    required List<Map<String, dynamic>> allLogs,
  }) async {
    if (allHabits.isEmpty) {
      return {
        'overallScore': 0.0,
        'overallMessage': 'Start tracking habits to see your score!',
      };
    }

    // Calculate score based on last 7 days
    final now = DateTime.now();
    final last7Days = List.generate(7, (i) => 
      DateTime(now.year, now.month, now.day).subtract(Duration(days: i))
    );

    // Count completions per day
    int totalExpected = allHabits.length * 7; // habits × days
    int totalCompleted = 0;

    for (final day in last7Days) {
      final dayString = day.toIso8601String().split('T').first;
      final logsForDay = allLogs.where((log) {
        final logDate = log['date'].toString().split('T').first;
        return logDate == dayString;
      }).toList();
      
      totalCompleted += logsForDay.length;
    }

    // Calculate percentage score
    final score = totalExpected > 0 
        ? (totalCompleted / totalExpected * 100).clamp(0, 100)
        : 0.0;

    String message;
    if (score >= 80) {
      message = 'Excellent! Your habits are on track! 🎉';
    } else if (score >= 60) {
      message = 'Great! Your habits are improving.';
    } else if (score >= 40) {
      message = 'Good progress! Keep it up!';
    } else if (score >= 20) {
      message = 'You can do better! Stay consistent.';
    } else {
      message = 'Let\'s get back on track with your habits!';
    }

    return {
      'overallScore': score,
      'overallMessage': message,
    };
  }

  // ==================== ANALYSIS DATA ====================

  static List<StreakItem> getDefaultStreaks() {
    return [
      StreakItem(
        id: uuid.v4(),
        analysisDataId: 'analysis_data_default',
        imagePath: 'assets/images/coffee.png',
        title: 'Coffee Purchased Avoided',
        subtitle: 'No Coffee Today',
        streakCount: 3,
        category: 'Food & Drink',
      ),
      StreakItem(
        id: uuid.v4(),
        analysisDataId: 'analysis_data_default',
        imagePath: 'assets/images/homeCookMeal.png',
        title: 'Home Cooked Meal',
        subtitle: 'Avoided Dining Out',
        streakCount: 4,
        category: 'Food & Drink',
      ),
      StreakItem(
        id: uuid.v4(),
        analysisDataId: 'analysis_data_default',
        imagePath: 'assets/images/pigBank.png',
        title: 'Daily Savings Log',
        subtitle: 'Saved RM5 Today',
        streakCount: 5,
        category: 'Daily Savings',
      ),
      StreakItem(
        id: uuid.v4(),
        analysisDataId: 'analysis_data_default',
        imagePath: 'assets/images/onlineShopping.png',
        title: 'Online Shopping Avoided',
        subtitle: 'Avoided Impulse Buy',
        streakCount: 7,
        category: 'Impulse Buying',
      ),
      StreakItem(
        id: uuid.v4(),
        analysisDataId: 'analysis_data_default',
        imagePath: 'assets/images/snacks.png',
        title: 'Avoided Buying Snacks',
        subtitle: 'Saved on Junk Food',
        streakCount: 2,
        category: 'Food & Drink',
      ),
    ];
  }

  static List<CategoryItem> getDefaultCategories() {
    return [
      CategoryItem(
        id: uuid.v4(),
        analysisDataId: 'analysis_data_default',
        imagePath: 'assets/images/categories/foodNdrink.png',
        iconColorHex: '#FFF44336',
        label: 'Food & Drink',
        status: 'High Activity',
        statusColorHex: '#FFF44336',
        filledDots: 4,
        progress: 0.9,
        accentColorHex: '#FFE53935',
      ),
      CategoryItem(
        id: uuid.v4(),
        analysisDataId: 'analysis_data_default',
        imagePath: 'assets/images/categories/A_piggy_bank.png',
        iconColorHex: '#FF20C997',
        label: 'Daily Savings',
        status: 'High Activity',
        statusColorHex: '#FF20C997',
        filledDots: 5,
        progress: 1,
        accentColorHex: '#FF20C997',
      ),
      CategoryItem(
        id: uuid.v4(),
        analysisDataId: 'analysis_data_default',
        imagePath: 'assets/images/onlineShopping.png',
        iconColorHex: '#FFFFB300',
        label: 'Impulse Buying',
        status: 'Controlled',
        statusColorHex: '#FFFFB300',
        filledDots: 2,
        progress: 0.35,
        accentColorHex: '#FFFFB300',
      ),
    ];
  }

  // ==================== SAMPLE DATA FOR INITIALIZATION ====================

  static final Map<String, dynamic> categorySampleFoodAndDrink = {
    'id': 'cat_food_drink',
    'name': 'Food & Drink',
    'icon': 'food',
    'colorHex': '#FFE53935',
  };

  static final Map<String, dynamic> categorySampleDailySavings = {
    'id': 'cat_daily_savings',
    'name': 'Daily Savings',
    'icon': 'savings',
    'colorHex': '#FF20C997',
  };

  static final Map<String, dynamic> categorySampleImpulseBuying = {
    'id': 'cat_impulse_buying',
    'name': 'Impulse Buying',
    'icon': 'shopping',
    'colorHex': '#FFFFB300',
  };

  static final Map<String, dynamic> habitSampleCoffeeAvoided = {
    'id': 'habit_coffee',
    'name': 'Coffee Purchased Avoided',
    'quickLogText': 'No Coffee Today',
    'icon': 'coffee',
    'showInQuickAdd': 1,
    'categoryType': 'avoidance',
  };

  static final Map<String, dynamic> habitSampleHomeCookedMeal = {
    'id': 'habit_home_meal',
    'name': 'Home Cooked Meal',
    'quickLogText': 'Avoided Dining Out',
    'icon': 'home',
    'showInQuickAdd': 1,
    'categoryType': 'avoidance',
  };

  static final Map<String, dynamic> habitSampleDailySavings = {
    'id': 'habit_daily_savings',
    'name': 'Daily Savings Log',
    'quickLogText': 'Saved 5\$ Today',
    'icon': 'piggyBank',
    'showInQuickAdd': 1,
    'categoryType': 'saving',
  };

  static final Map<String, dynamic> habitSampleOnlineShoppingAvoided = {
    'id': 'habit_online_shopping',
    'name': 'Online Shopping Avoided',
    'quickLogText': 'Avoided Impulse Buy',
    'icon': 'shoppingCart',
    'showInQuickAdd': 1,
    'categoryType': 'avoidance',
  };

  static final Map<String, dynamic> habitSampleSnacksAvoided = {
    'id': 'habit_snacks',
    'name': 'Avoided Buying Snacks',
    'quickLogText': 'Saved on Junk Food',
    'icon': 'coffee',
    'showInQuickAdd': 1,
    'categoryType': 'avoidance',
  };

  /// Generate sample daily logs with streak patterns
  static List<Map<String, dynamic>> generateSampleLogs() {
    final lastDay = DateTime.now().subtract(const Duration(days: 1));

    DateTime d(int daysAgoFromLastDay) =>
        lastDay.subtract(Duration(days: daysAgoFromLastDay));

    return [
      // Coffee Avoided - 3 day streak
      {'id': uuid.v4(), 'habitId': 'habit_coffee', 'date': d(2).toIso8601String(), 'notes': null, 'amount': null},
      {'id': uuid.v4(), 'habitId': 'habit_coffee', 'date': d(1).toIso8601String(), 'notes': null, 'amount': null},
      {'id': uuid.v4(), 'habitId': 'habit_coffee', 'date': d(0).toIso8601String(), 'notes': null, 'amount': null},

      // Home Cooked Meal - 4 day streak
      {'id': uuid.v4(), 'habitId': 'habit_home_meal', 'date': d(3).toIso8601String(), 'notes': 'Cooked pasta', 'amount': null},
      {'id': uuid.v4(), 'habitId': 'habit_home_meal', 'date': d(2).toIso8601String(), 'notes': null, 'amount': null},
      {'id': uuid.v4(), 'habitId': 'habit_home_meal', 'date': d(1).toIso8601String(), 'notes': null, 'amount': null},
      {'id': uuid.v4(), 'habitId': 'habit_home_meal', 'date': d(0).toIso8601String(), 'notes': null, 'amount': null},

      // Daily Savings - 7 day streak
      {'id': uuid.v4(), 'habitId': 'habit_daily_savings', 'date': d(6).toIso8601String(), 'notes': null, 'amount': 5.0},
      {'id': uuid.v4(), 'habitId': 'habit_daily_savings', 'date': d(5).toIso8601String(), 'notes': null, 'amount': 5.0},
      {'id': uuid.v4(), 'habitId': 'habit_daily_savings', 'date': d(4).toIso8601String(), 'notes': null, 'amount': 5.0},
      {'id': uuid.v4(), 'habitId': 'habit_daily_savings', 'date': d(3).toIso8601String(), 'notes': null, 'amount': 10.0},
      {'id': uuid.v4(), 'habitId': 'habit_daily_savings', 'date': d(2).toIso8601String(), 'notes': null, 'amount': 5.0},
      {'id': uuid.v4(), 'habitId': 'habit_daily_savings', 'date': d(1).toIso8601String(), 'notes': null, 'amount': 3.0},
      {'id': uuid.v4(), 'habitId': 'habit_daily_savings', 'date': d(0).toIso8601String(), 'notes': null, 'amount': 5.0},

      // Online Shopping Avoided - 7 day streak
      {'id': uuid.v4(), 'habitId': 'habit_online_shopping', 'date': d(6).toIso8601String(), 'notes': null, 'amount': null},
      {'id': uuid.v4(), 'habitId': 'habit_online_shopping', 'date': d(5).toIso8601String(), 'notes': null, 'amount': null},
      {'id': uuid.v4(), 'habitId': 'habit_online_shopping', 'date': d(4).toIso8601String(), 'notes': null, 'amount': null},
      {'id': uuid.v4(), 'habitId': 'habit_online_shopping', 'date': d(3).toIso8601String(), 'notes': null, 'amount': null},
      {'id': uuid.v4(), 'habitId': 'habit_online_shopping', 'date': d(2).toIso8601String(), 'notes': null, 'amount': null},
      {'id': uuid.v4(), 'habitId': 'habit_online_shopping', 'date': d(1).toIso8601String(), 'notes': null, 'amount': null},
      {'id': uuid.v4(), 'habitId': 'habit_online_shopping', 'date': d(0).toIso8601String(), 'notes': null, 'amount': null},

      // Snacks Avoided - 2 day streak
      {'id': uuid.v4(), 'habitId': 'habit_snacks', 'date': d(1).toIso8601String(), 'notes': null, 'amount': null},
      {'id': uuid.v4(), 'habitId': 'habit_snacks', 'date': d(0).toIso8601String(), 'notes': null, 'amount': null},
    ];
  }

  // ==================== APP INITIALIZATION ====================

  /// Initialize the app with database and sample data (only if database is empty)
  static Future<void> initializeApp() async {
    await db.init();
    
    final existingHabits = await db.getAllHabits();
    
    if (existingHabits.isNotEmpty) {
      return; // Data already exists
    }

    // First time setup - load sample data
    try {
      // Save sample categories
      await db.saveCategory(categorySampleFoodAndDrink);
      await db.saveCategory(categorySampleDailySavings);
      await db.saveCategory(categorySampleImpulseBuying);

      // Save sample habits
      await db.saveHabit(habitSampleCoffeeAvoided);
      await db.saveHabit(habitSampleHomeCookedMeal);
      await db.saveHabit(habitSampleDailySavings);
      await db.saveHabit(habitSampleOnlineShoppingAvoided);
      await db.saveHabit(habitSampleSnacksAvoided);

      // Save sample logs
      final logs = generateSampleLogs();
      for (final log in logs) {
        await db.saveDailyLog(log);
      }
    } catch (e) {
      // Silently handle initialization errors
    }
  }

  /// Reset all data and reload sample data (useful for testing)
  static Future<void> resetAndReload() async {
    await db.init();
    await db.clearAllData();
    await initializeApp();
  }
}
