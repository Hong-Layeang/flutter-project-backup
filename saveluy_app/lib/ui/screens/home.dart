import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../data/repositories/homeRepository.dart';
import '../../data/mockData.dart';
import '../../models/homeData.dart';
import 'analysis.dart';
import '../../data/repositories/categoryRepository.dart';
import '../../models/category.dart';
import '../../data/repositories/habitRepository.dart';
import '../../utils/databaseHelper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _background = Color(0xFFF5F7FA);
  static const Color _primary = Color(0xFF20C997);
  
  late HomeDataRepository _homeDataRepository;
  final CategoryRepository _categoryRepo = CategoryRepository();
  final HabitRepository _habitRepo = HabitRepository();

  @override
  void initState() {
    super.initState();
    _homeDataRepository = HomeDataRepository();
  }

  Future<HomeData?> _loadHomeData() async {
    // category
    final userCategories = await _categoryRepo.getAllCategories();
    if (userCategories.isNotEmpty) {
      final habits = await _habitRepo.getAllHabits();
      final db = DatabaseHelper();
      final DateTime now = DateTime.now();
      final DateTime weekAgo = now.subtract(const Duration(days: 7));

      Future<int> _recentCountForCategory(Category c) async {
        final cname = c.name.toLowerCase();
        int count = 0;
        for (final h in habits) {
          bool match = (h.categoryId != null && h.categoryId == c.id) ||
              (h.categoryName != null && h.categoryName!.toLowerCase() == cname);

          if (!match) {
            final n = h.name.toLowerCase();
            if (cname.contains('saving')) match = n.contains('saving');
            if (!match && (cname.contains('food') || cname.contains('drink'))) {
              match = n.contains('coffee') || n.contains('meal') || n.contains('snack');
            }
            if (!match && (cname.contains('impulse') || cname.contains('shopping'))) {
              match = n.contains('online shopping');
            }
          }

          if (!match) continue;

          final logs = await db.getDailyLogs(h.id);
          for (final log in logs) {
            final d = DateTime.parse(log['date'].toString());
            if (d.isAfter(weekAgo)) count += 1;
          }
        }
        return count;
      }

      String _imageForCategory(Category c) {
        final name = c.name.toLowerCase();
        if (name.contains('saving')) return 'assets/images/categories/A_piggy_bank.png';
        if (name.contains('food') || name.contains('drink')) return 'assets/images/categories/foodNdrink.png';
        if (name.contains('impulse') || name.contains('shopping')) return 'assets/images/onlineShopping.png';
        return 'assets/images/categories/A_piggy_bank.png';
      }

      final activities = <CategoryActivityData>[];
      for (final c in userCategories) {
        final recent = await _recentCountForCategory(c);
        final progress = (recent / 7).clamp(0.0, 1.0);
        final filled = (progress * 5).round();
        activities.add(CategoryActivityData(
          id: c.id,
          homeDataId: 'home_data_default',
          imagePath: _imageForCategory(c),
          label: c.name,
          status: progress > 0.7 ? 'High Activity' : progress > 0.3 ? 'Moderate' : 'Low',
          filledDots: filled,
          progress: progress,
          accentColorHex: c.colorHex,
        ));
      }

      // Calculate dynamic score from actual habit data
      final allHabitMaps = habits.map((h) => h.toMap()).toList();
      final allLogs = await db.getAllDailyLogs();
      final params = await MockData.calculateDynamicHomeDataParams(
        allHabits: allHabitMaps,
        allLogs: allLogs,
      );
      
      return HomeData(
        id: 'home_data_default',
        overallScore: params['overallScore'],
        overallMessage: params['overallMessage'],
        categoryActivities: activities,
      );
    }

    // Fallback to stored home data if no user categories exist.
    final homeData = await _homeDataRepository.getHomeData('home_data_default');
    if (homeData == null) {
      // For fallback, also calculate dynamic score
      final habits = await _habitRepo.getAllHabits();
      final db = DatabaseHelper();
      final allHabitMaps = habits.map((h) => h.toMap()).toList();
      final allLogs = await db.getAllDailyLogs();
      final params = await MockData.calculateDynamicHomeDataParams(
        allHabits: allHabitMaps,
        allLogs: allLogs,
      );
      
      final defaultData = _homeDataRepository.createNewHomeData(
        overallScore: params['overallScore'],
        overallMessage: params['overallMessage'],
        categoryActivities: MockData.getDefaultCategoryActivities(),
      );
      await _homeDataRepository.saveHomeData(defaultData);
      return defaultData;
    }
    return homeData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/Logo.png',
              height: 60,
              fit: BoxFit.contain,
            ),
            const Text(
              'SaveLuy',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: DatabaseHelper.categoriesBox.listenable(),
        builder: (context, _, __) {
          // Rebuild when habits change
          return ValueListenableBuilder(
            valueListenable: DatabaseHelper.habitsBox.listenable(),
            builder: (context, __, ___) {
              // Rebuild when logs change
              return ValueListenableBuilder(
                valueListenable: DatabaseHelper.dailyLogsBox.listenable(),
                builder: (context, ___, ____) {
                  return FutureBuilder<HomeData?>(
                    future: _loadHomeData(),
                    builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Error loading home data'),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final homeData = snapshot.data;
          if (homeData == null) {
            return const Center(child: Text('No data available'));
          }

                      return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Overall Score Card
                _buildOverAllCard(homeData),
                const SizedBox(height: 16),

                // Category Activity Card
                _buildCategoryActivityCard(homeData),
                const SizedBox(height: 16),

                // Action Cards Row
                Row(
                  children: [
                    Expanded(child: _buildAddRecordCard(context)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildHabitAnalysisCard(context)),
                  ],
                ),
                const SizedBox(height: 80), // Space reserved for the shared tab bar
              ],
            ),
          );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildOverAllCard(HomeData homeData) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Overall Score',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            homeData.overallMessage,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Circular Progress
              SizedBox(
                width: 100,
                height: 100,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: CircularProgressIndicator(
                        value: homeData.overallScore / 100,
                        strokeWidth: 8,
                        backgroundColor: Colors.grey[200],
                        valueColor: const AlwaysStoppedAnimation<Color>(_primary),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          homeData.overallScore.toStringAsFixed(0),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: _primary,
                          ),
                        ),
                        const Text(
                          '/ 100',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Star Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primary.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.star_outline,
                  color: _primary,
                  size: 32,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryActivityCard(HomeData homeData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Category Activity',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...homeData.categoryActivities.map(
          (category) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildCategoryCard(
              imagePath: category.imagePath,
              iconColor: _hexToColor(category.accentColorHex),
              label: category.label,
              status: category.status,
              statusColor: _hexToColor(category.accentColorHex),
              filledDots: category.filledDots,
              progress: category.progress,
              accentColor: _hexToColor(category.accentColorHex),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard({
    required String imagePath,
    required Color iconColor,
    required String label,
    required String status,
    required Color statusColor,
    required int filledDots,
    required double progress,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(5, (index) => _buildDot(index < filledDots, accentColor)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddRecordCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.edit_outlined,
              color: _primary,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Add Record',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Quickly record daily actions',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHabitAnalysisCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const AnalysisScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.bar_chart_outlined,
                color: _primary,
                size: 32,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Habit Analysis',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'See your patterns and suggestions',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(bool isActive, Color color) {
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.only(left: 4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? color.withOpacity(0.16) : Colors.grey.shade200,
        border: Border.all(
          color: isActive ? color : Colors.grey.shade300,
          width: 1.2,
        ),
      ),
      child: isActive
          ? Center(
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }

  /// Convert hex color string to Color
  Color _hexToColor(String hexString) {
    hexString = hexString.replaceAll('#', '');
    if (hexString.length == 6) {
      hexString = 'FF$hexString';
    }
    return Color(int.parse(hexString, radix: 16));
  }
}
