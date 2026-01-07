import 'package:hive_flutter/hive_flutter.dart';

class DatabaseHelper {
  // Use static boxes so all helper instances share the same opened boxes
  static late Box habitsBox;
  static late Box categoriesBox;
  static late Box dailyLogsBox;
  static late Box homeDataBox;
  static late Box analysisDataBox;

  static bool _initialized = false;

  // Initialize database on app start
  Future<void> init() async {
    if (_initialized) {
      // Ensure late vars are wired to the already-open boxes
      habitsBox = Hive.box('habits');
      categoriesBox = Hive.box('categories');
      dailyLogsBox = Hive.box('daily_logs');
      homeDataBox = Hive.box('home_data');
      analysisDataBox = Hive.box('analysis_data');
      return;
    }

    await Hive.initFlutter();
    habitsBox = await Hive.openBox('habits');
    categoriesBox = await Hive.openBox('categories');
    dailyLogsBox = await Hive.openBox('daily_logs');
    homeDataBox = await Hive.openBox('home_data');
    analysisDataBox = await Hive.openBox('analysis_data');
    _initialized = true;
  }

  // ============ HABITS ============

  Future<void> saveHabit(Map<String, dynamic> habit) async {
    habitsBox.put(habit['id'], habit);
  }

  Future<List<Map<String, dynamic>>> getAllHabits() async {
    List<Map<String, dynamic>> habits = [];
    for (var value in habitsBox.values) {
      habits.add(Map<String, dynamic>.from(value));
    }
    return habits;
  }

  Future<Map<String, dynamic>?> getHabitById(String id) async {
    var habit = habitsBox.get(id);
    if (habit != null) {
      return Map<String, dynamic>.from(habit);
    }
    return null;
  }

  Future<void> deleteHabit(String id) async {
    habitsBox.delete(id);
    
    // Also delete all logs for this habit
    List<String> logsToDelete = [];
    for (var key in dailyLogsBox.keys) {
      var log = dailyLogsBox.get(key);
      if (log['habitId'] == id) {
        logsToDelete.add(key);
      }
    }
    
    for (var key in logsToDelete) {
      dailyLogsBox.delete(key);
    }
  }

  // ============ CATEGORIES ============

  Future<void> saveCategory(Map<String, dynamic> category) async {
    categoriesBox.put(category['id'], category);
  }

  Future<List<Map<String, dynamic>>> getAllCategories() async {
    List<Map<String, dynamic>> categories = [];
    for (var value in categoriesBox.values) {
      categories.add(Map<String, dynamic>.from(value));
    }
    return categories;
  }

  Future<Map<String, dynamic>?> getCategoryById(String id) async {
    var category = categoriesBox.get(id);
    if (category != null) {
      return Map<String, dynamic>.from(category);
    }
    return null;
  }

  Future<void> deleteCategory(String id) async {
    categoriesBox.delete(id);
  }

  // ============ DAILY LOGS ============

  Future<void> saveDailyLog(Map<String, dynamic> log) async {
    dailyLogsBox.put(log['id'], log);
  }

  Future<List<Map<String, dynamic>>> getAllDailyLogs() async {
    List<Map<String, dynamic>> logs = [];
    for (var value in dailyLogsBox.values) {
      logs.add(Map<String, dynamic>.from(value));
    }
    return logs;
  }

  Future<List<Map<String, dynamic>>> getDailyLogsForHabit(String habitId) async {
    List<Map<String, dynamic>> logs = [];
    for (var value in dailyLogsBox.values) {
      if (value['habitId'] == habitId) {
        logs.add(Map<String, dynamic>.from(value));
      }
    }
    return logs;
  }

  Future<List<Map<String, dynamic>>> getDailyLogsForDate(DateTime date) async {
    List<Map<String, dynamic>> logs = [];
    String dateString = DateTime(date.year, date.month, date.day).toIso8601String().split('T').first;
    
    for (var value in dailyLogsBox.values) {
      String logDate = value['date'].toString().split('T').first;
      if (logDate == dateString) {
        logs.add(Map<String, dynamic>.from(value));
      }
    }
    return logs;
  }

  Future<void> deleteDailyLog(String id) async {
    dailyLogsBox.delete(id);
  }

  // ============ HOME DATA ============

  Future<void> saveHomeData(Map<String, dynamic> homeData) async {
    homeDataBox.put(homeData['id'], homeData);
  }

  Future<Map<String, dynamic>?> getHomeData(String id) async {
    var data = homeDataBox.get(id);
    if (data != null) {
      return Map<String, dynamic>.from(data);
    }
    return null;
  }

  Future<void> deleteHomeData(String id) async {
    homeDataBox.delete(id);
  }

  // ============ ANALYSIS DATA ============

  Future<void> saveAnalysisData(Map<String, dynamic> data) async {
    analysisDataBox.put(data['id'], data);
  }

  Future<Map<String, dynamic>?> getAnalysisData(String id) async {
    var data = analysisDataBox.get(id);
    if (data != null) {
      return Map<String, dynamic>.from(data);
    }
    return null;
  }

  Future<void> deleteAnalysisData(String id) async {
    analysisDataBox.delete(id);
  }

  // ============ CLEAR DATABASE ============

  Future<void> clearAllData() async {
    await habitsBox.clear();
    await categoriesBox.clear();
    await dailyLogsBox.clear();
    await homeDataBox.clear();
    await analysisDataBox.clear();
  }

  // ============ BACKWARD COMPATIBILITY (old method names) ============

  // Habits - old names
  Future<void> insertHabit(Map<String, dynamic> habit) async {
    await saveHabit(habit);
  }

  Future<List<Map<String, dynamic>>> getHabitMapList() async {
    return await getAllHabits();
  }

  Future<void> updateHabit(Map<String, dynamic> habit) async {
    await saveHabit(habit);
  }

  // Categories - old names
  Future<void> insertCategory(Map<String, dynamic> category) async {
    await saveCategory(category);
  }

  Future<List<Map<String, dynamic>>> getCategoryMapList() async {
    return await getAllCategories();
  }

  Future<void> updateCategory(Map<String, dynamic> category) async {
    await saveCategory(category);
  }

  // Daily Logs - old names
  Future<void> insertDailyLog(Map<String, dynamic> log) async {
    await saveDailyLog(log);
  }

  Future<List<Map<String, dynamic>>> getDailyLogs(String habitId) async {
    return await getDailyLogsForHabit(habitId);
  }

  // Home Data - old names
  Future<void> insertHomeData(Map<String, dynamic> homeData) async {
    await saveHomeData(homeData);
  }

  Future<void> insertCategoryActivity(Map<String, dynamic> category) async {
    homeDataBox.put(category['id'], category);
  }

  Future<List<Map<String, dynamic>>> getCategoryActivities(String homeDataId) async {
    List<Map<String, dynamic>> activities = [];
    for (var value in homeDataBox.values) {
      if (value['homeDataId'] == homeDataId) {
        activities.add(Map<String, dynamic>.from(value));
      }
    }
    return activities;
  }

  // Analysis Data - old names
  Future<void> insertAnalysisData(Map<String, dynamic> data) async {
    await saveAnalysisData(data);
  }

  Future<void> insertStreakItem(Map<String, dynamic> streak) async {
    analysisDataBox.put(streak['id'], streak);
  }

  Future<List<Map<String, dynamic>>> getStreakItems(String analysisDataId) async {
    List<Map<String, dynamic>> items = [];
    for (var value in analysisDataBox.values) {
      if (value['analysisDataId'] == analysisDataId) {
        items.add(Map<String, dynamic>.from(value));
      }
    }
    return items;
  }

  Future<void> insertAnalysisCategoryItem(Map<String, dynamic> category) async {
    analysisDataBox.put(category['id'], category);
  }

  Future<List<Map<String, dynamic>>> getAnalysisCategoryItems(String analysisDataId) async {
    List<Map<String, dynamic>> items = [];
    for (var value in analysisDataBox.values) {
      if (value['analysisDataId'] == analysisDataId) {
        items.add(Map<String, dynamic>.from(value));
      }
    }
    return items;
  }

  Future<void> deleteEverything() async {
    await clearAllData();
  }
}
