import 'dart:async';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../products/screens/product_list_screen.dart';
import '../../orders/screens/order_list_screen.dart';
import '../../customers/screens/customer_list_screen.dart';
import '../../products/services/recommendation_service.dart';
import '../../products/screens/product_details_screen.dart';
import '../../gamification/services/gamification_service.dart';
import '../../gamification/widgets/achievement_popup.dart';
import '../../gamification/screens/achievements_screen.dart';
import '../../community/screens/community_screen.dart';

import '../../products/services/product_service.dart';
import '../../auth/screens/merchant_login_screen.dart';

class MerchantDashboardScreen extends StatefulWidget {
  const MerchantDashboardScreen({super.key});

  @override
  State<MerchantDashboardScreen> createState() =>
      _MerchantDashboardScreenState();
}

class _MerchantDashboardScreenState extends State<MerchantDashboardScreen> {
  int _selectedIndex = 0;
  final GamificationService _gamificationService = GamificationService();
  final ProductService _productService = ProductService();
  Timer? _recommendationTimer;

  // Mock Data for Charts
  final List<double> weeklySales = [1200, 1500, 1100, 1800, 2000, 2500, 3000];
  final Map<String, double> topProducts = {
    'Product A': 150,
    'Product B': 120,
    'Product C': 90,
    'Product D': 60,
  };

  @override
  void initState() {
    super.initState();
    _productService.init();
    // Simulate checking for recommendations every 15 seconds
    _recommendationTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      _checkForRecommendations();
    });

    // Listen for gamification unlocks
    _gamificationService.unlockStream.listen((message) {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AchievementPopup(
            message: message,
            onDismiss: () => Navigator.of(context).pop(),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _recommendationTimer?.cancel();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const MerchantLoginScreen()),
                (route) => false,
              );
            },
            child: const Text('خروج', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _checkForRecommendations() async {
    final products = _productService.products;
    if (products.isEmpty) return;

    final service = RecommendationService();
    final recommendation = await service.checkForNewRecommendation(products);

    if (recommendation != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('توصية جديدة: ${recommendation.name}'),
          action: SnackBarAction(
            label: 'عرض',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailsScreen(
                    product: recommendation,
                    allProducts: products,
                  ),
                ),
              );
            },
          ),
          duration: const Duration(seconds: 5),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildDashboardHome(ThemeData theme) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Premium Header Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [theme.colorScheme.primary, theme.colorScheme.tertiary],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أهلاً بك،',
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'متجر الأزياء',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.storefront,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Compact Quick Stats in Header
                Row(
                  children: [
                    _buildHeaderStat(
                      'Products',
                      '${_productService.products.length}',
                      Icons.inventory_2,
                    ),
                    const SizedBox(width: 16),
                    _buildHeaderStat('Orders', '12', Icons.shopping_bag),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sales Overview',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildSalesChart(theme),
                const SizedBox(height: 32),
                Text(
                  'Top Products',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTopProductsChart(theme),
                const SizedBox(height: 80), // Bottom padding for FAB
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderStat(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Pages for the bottom navigation
    final List<Widget> pages = [
      _buildDashboardHome(theme),
      const CommunityScreen(),
      const AchievementsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0
              ? 'Merchant Dashboard'
              : _selectedIndex == 1
              ? 'Community Hub'
              : 'Achievements',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outlined),
            selectedIcon: Icon(Icons.people),
            label: 'Community',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Rewards',
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                // Show bottom sheet with management options
                showModalBottomSheet(
                  context: context,
                  builder: (ctx) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.inventory_2),
                        title: const Text('إدارة المنتجات'),
                        onTap: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProductListScreen(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.list_alt),
                        title: const Text('إدارة الطلبات'),
                        onTap: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const OrderListScreen(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.people),
                        title: const Text('إدارة العملاء'),
                        onTap: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CustomerListScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
              label: const Text('القائمة'),
              icon: const Icon(Icons.menu),
            )
          : null, // No generic FAB for other tabs for now (Community has its own inside)
    );
  }

  Widget _buildSalesChart(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final gridColor = isDark ? Colors.white10 : Colors.black12;
    final textColor = isDark ? Colors.white54 : Colors.black54;

    return Card(
      child: Container(
        height: 300,
        padding: const EdgeInsets.fromLTRB(16, 24, 24, 16),
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (value) =>
                  FlLine(color: gridColor, strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const days = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'أ'];
                    if (value.toInt() >= 0 && value.toInt() < days.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          days[value.toInt()],
                          style: TextStyle(color: textColor, fontSize: 12),
                        ),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            minX: 0,
            maxX: 6,
            minY: 0,
            maxY: 3500,
            lineBarsData: [
              LineChartBarData(
                spots: weeklySales
                    .asMap()
                    .entries
                    .map((e) => FlSpot(e.key.toDouble(), e.value))
                    .toList(),
                isCurved: true,
                color: theme.colorScheme.primary,
                barWidth: 4,
                isStrokeCapRound: true,
                dotData: FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: theme.colorScheme.primary.withValues(alpha: 0.15),
                ),
              ),
            ],
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((LineBarSpot touchedSpot) {
                    return LineTooltipItem(
                      '\$${touchedSpot.y.toInt()}',
                      TextStyle(color: theme.colorScheme.onSurface),
                    );
                  }).toList();
                },
              ),
              touchCallback:
                  (FlTouchEvent event, LineTouchResponse? touchResponse) {
                    if (event is FlTapUpEvent &&
                        touchResponse?.lineBarSpots != null) {
                      final value = touchResponse!.lineBarSpots!.first.y;
                      final index = touchResponse.lineBarSpots!.first.x.toInt();
                      const days = [
                        'Monday',
                        'Tuesday',
                        'Wednesday',
                        'Thursday',
                        'Friday',
                        'Saturday',
                        'Sunday',
                      ];
                      _showDetailsPopup(
                        context,
                        'Sales Details',
                        '${days[index]}: \$${value.toInt()}',
                      );
                    }
                  },
              handleBuiltInTouches: true,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopProductsChart(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white54 : Colors.black54;

    return Card(
      child: Container(
        height: 300,
        padding: const EdgeInsets.all(24),
        child: BarChart(
          BarChartData(
            gridData: FlGridData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final keys = topProducts.keys.toList();
                    if (value.toInt() >= 0 && value.toInt() < keys.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          keys[value.toInt()].split(' ').last,
                          style: TextStyle(color: textColor, fontSize: 12),
                        ),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: topProducts.entries.toList().asMap().entries.map((
              entry,
            ) {
              final index = entry.key;
              final value = entry.value.value;
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: value,
                    color: theme.colorScheme.secondary,
                    width: 16,
                    borderRadius: BorderRadius.circular(8),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: 200,
                      color: theme.colorScheme.secondary.withValues(alpha: 0.1),
                    ),
                  ),
                ],
              );
            }).toList(),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    '${rod.toY.toInt()} Units',
                    TextStyle(color: theme.colorScheme.onSurface),
                  );
                },
              ),
              touchCallback:
                  (FlTouchEvent event, BarTouchResponse? touchResponse) {
                    if (event is FlTapUpEvent && touchResponse?.spot != null) {
                      final index = touchResponse!.spot!.touchedBarGroupIndex;
                      final entry = topProducts.entries.toList()[index];
                      _showDetailsPopup(
                        context,
                        'Product Details',
                        '${entry.key}\nSold: ${entry.value.toInt()} units',
                      );
                    }
                  },
            ),
          ),
        ),
      ),
    );
  }

  void _showDetailsPopup(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
