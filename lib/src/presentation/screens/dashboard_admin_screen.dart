import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:laundry_admin/src/core/constants/app_colors.dart';
import 'package:laundry_admin/src/presentation/controllers/device_controller.dart';
import 'package:laundry_admin/src/presentation/controllers/revenue_controller.dart';
import 'package:laundry_admin/src/presentation/controllers/service_controller.dart';
import 'package:laundry_admin/src/presentation/controllers/user_controller.dart';
import 'package:laundry_admin/src/presentation/controllers/order_controller.dart';
import 'package:laundry_admin/src/features/admin_session.dart';

class DashboardAdminScreen extends StatefulWidget {
  const DashboardAdminScreen({super.key});

  @override
  State<DashboardAdminScreen> createState() => _DashboardAdminScreenState();
}

class _DashboardAdminScreenState extends State<DashboardAdminScreen> {
  final DeviceController _deviceController = DeviceController();
  final RevenueController _revenueController = RevenueController();
  final ServiceController _serviceController = ServiceController();
  final UserController _userController = UserController();
  final OrderController _orderController = OrderController();

  bool _isLoading = true;
  final String myFont = 'Pacifico';
  String _timeFilter = "Ngày";

  double _totalRevenue = 0;
  int _orderCount = 0;
  int _userCount = 0;
  int _userActive = 0;
  int _userLocked = 0;
  Map<String, List<int>> _deviceStats = {"máy giặt": [0, 0], "máy sấy": [0, 0], "giặt hấp": [0, 0]};
  // List<dynamic> _recentFeedbacks = [];
  List<dynamic> _services = [];
  List<FlSpot> _revenueSpots = [];

  String _headerSlogan = "Xin chào Admin!";
  String _adminAvatar = "";

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    _fetchAdminInfo();
    await _fetchDashboardData();
    if (mounted) setState(() => _isLoading = false);
  }

  void _fetchAdminInfo() {
    final session = AdminSession();
    if (session.adminData != null) {
      setState(() {
        _adminAvatar = session.avatar;
        _headerSlogan = session.getSlogan('dashboard');
      });
    }
  }

  Future<void> _fetchDashboardData() async {
    try {
      final results = await Future.wait([
        _deviceController.getAllDevices(),
        // _revenueController.getTotalRevenues(),
        _serviceController.getAllServices(),
        _userController.getAllUsers(),
        _orderController.getAllOrders(),
      ]);

      final List<dynamic> devices = json.decode(results[0]);
      // final List<dynamic> revenues = json.decode(results[1]);
      final List<dynamic> services = json.decode(results[2]);
      final List<dynamic> users = json.decode(results[3]);
      final List<dynamic> orders = json.decode(results[4]);

      setState(() {
        // _totalRevenue = revenues.fold(0.0, (sum, item) => sum + (item['total_revenue'] ?? 0).toDouble());
        // _revenueSpots = revenues.asMap().entries.map((e) {
        //   return FlSpot(e.key.toDouble(), (e.value['total_revenue'] ?? 0).toDouble() / 1000000);
        // }).toList();


        _deviceStats = {
          "máy giặt": [0, 0],
          "máy sấy": [0, 0],
          "giặt hấp": [0, 0],
        };

        for (final d in devices) {
          final type = d['device_type']?.toString().trim().toLowerCase();
          final status = d['status']?.toString().toLowerCase();

          if (!_deviceStats.containsKey(type)) continue;

          _deviceStats[type]![1]++; // tổng máy

          if (status == 'online') {
            _deviceStats[type]![0]++; // máy đang chạy
          }
        }




        // _recentFeedbacks = [];
        // for (var u in users) {
        //   if (u['feedback'] != null && u['feedback'] is List) {
        //     for (var fb in u['feedback']) {
        //       _recentFeedbacks.add({
        //         'name': u['user_name'],
        //         'avatar': u['user_logo_url'] ?? "",
        //         'comment': fb['comment'],
        //         'rating': fb['rating']
        //       });
        //     }
        //   }
        // }

        // _services = services;
        _userCount = users.length;
        _userActive = users.where((u) => u['account_status'].toString().toLowerCase() == 'active').length;
        _userLocked = users.where((u) => u['account_status'].toString().toLowerCase() == 'lock').length;
        _orderCount = orders.length;
      });
    } catch (e) {
      debugPrint("Dashboard Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _loadInitialData,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildWeatherHeader(),
                  const SizedBox(height: 20),
                  _buildMachineStatus(),
                  const SizedBox(height: 24),
                  _buildQuickStats(),
                  const SizedBox(height: 24),
                  _buildSectionHeader("Phân tích doanh thu", true),
                  ChartWrapper(
                      title: "Đơn vị: Triệu VNĐ",
                      chartType: ChartType.line,
                      data: _revenueSpots),
                  _buildSectionHeader("Trạng thái tài khoản", false),

                  ChartWrapper(
                      title: "Tính theo chiết khấu",
                      chartType: ChartType.pie,
                      data: _services),
                  // _buildSectionHeader("Phản hồi gần đây", false),
                  // _buildRecentReviews(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title, bool hasFilter) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          if (hasFilter)
            Row(
              children: ["Ngày", "Tuần", "Tháng"].map((filter) {
                bool isSelected = _timeFilter == filter;
                return GestureDetector(
                  onTap: () => setState(() => _timeFilter = filter),
                  child: Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                    ),
                    child: Text(filter,
                        style: TextStyle(
                            fontSize: 10,
                            color: isSelected ? Colors.white : AppColors.primary)),
                  ),
                );
              }).toList(),
            )
        ],
      ),
    );
  }

  Widget _reviewItem(String user, String comment, String avatar) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)]),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundImage: avatar.isNotEmpty ? NetworkImage(avatar) : null,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: avatar.isEmpty
                ? Text(user[0], style: TextStyle(color: AppColors.primary))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text(comment,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildRecentReviews() {
  //   if (_recentFeedbacks.isEmpty) return const Center(child: Text("Chưa có phản hồi nào"));
  //   return Column(
  //     children: _recentFeedbacks
  //         .take(3)
  //         .map((fb) => _reviewItem(fb['name'], fb['comment'], fb['avatar']))
  //         .toList(),
  //   );
  // }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.primary,
      elevation: 0,
      toolbarHeight: 90,
      leadingWidth: 70,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: Center(
          child: CircleAvatar(
            radius: 22,
            backgroundImage: NetworkImage(_adminAvatar.isNotEmpty
                ? _adminAvatar
                : 'https://i.pinimg.com/736x/df/e9/f6/dfe9f6d3c7d53a1cecd2f622f7197442.jpg'),
          ),
        ),
      ),
      titleSpacing: 0,
      title: Text(_headerSlogan,
          style: TextStyle(fontSize: 14, fontFamily: myFont, color: AppColors.primary)),
      actions: [
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded, size: 28),
              onPressed: () {},
            ),
            Positioned(
              right: 12,
              top: 25,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
              ),
            )
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildWeatherHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("Hôm nay, rực rỡ nắng vàng",
                style: TextStyle(color: Colors.white70, fontSize: 12)),
            SizedBox(height: 4),
            Text("Làm việc thôi nào!",
                style: TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          Icon(Icons.wb_sunny_rounded, color: Colors.orangeAccent, size: 40),
        ],
      ),
    );
  }

  Widget _buildMachineStatus() {
    return Row(children: [
      _machineItem("Máy giặt", "${_deviceStats['máy giặt']![0]}/${_deviceStats['máy giặt']![1]}",
          Colors.green, Icons.local_laundry_service),
      const SizedBox(width: 8),
      _machineItem("Máy sấy", "${_deviceStats['máy sấy']![0]}/${_deviceStats['máy sấy']![1]}",
          Colors.orange, Icons.waves),
      const SizedBox(width: 8),
      _machineItem("Giặt hấp", "${_deviceStats['giặt hấp']![0]}/${_deviceStats['giặt hấp']![1]}",
          Colors.blue, Icons.auto_awesome),
    ]);
  }

  Widget _machineItem(String title, String status, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey[200]!)),
        child: Column(children: [
          Icon(icon, color: color, size: 18),
          Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          Text(status,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.bold, color: color, fontFamily: myFont)),
        ]),
      ),
    );
  }

  Widget _buildQuickStats() {
    String revenueFormatted = _totalRevenue >= 1000000
        ? "${(_totalRevenue / 1000000).toStringAsFixed(1)}M"
        : "${(_totalRevenue / 1000).toStringAsFixed(0)}K";
    return Row(children: [
      _statItem("Doanh Thu", revenueFormatted, AppColors.primary, Icons.monetization_on_rounded),
      const SizedBox(width: 8),
      _statItem("Đơn Hàng", _orderCount.toString(), AppColors.textPrimary, Icons.local_mall_rounded),
      const SizedBox(width: 8),
      _statItem("Người dùng", _userCount.toString(), Colors.orange, Icons.people_alt_rounded),
    ]);
  }

  Widget _statItem(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration:
            BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
        child: Column(children: [
          Icon(icon, color: color, size: 20),
          Text(title, style: TextStyle(fontSize: 10, color: color)),
          Text(value,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: color, fontFamily: myFont)),
        ]),
      ),
    );
  }
}

enum ChartType { line, pie, bar }

class ChartWrapper extends StatelessWidget {
  final String title;
  final ChartType chartType;
  final dynamic data;

  const ChartWrapper({super.key, required this.title, required this.chartType, required this.data});

  @override
  Widget build(BuildContext context) {
    final colorsList = [AppColors.primary, Colors.orange, Colors.blue, Colors.green, Colors.lightGreen];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: Column(
        children: [
          Align(
              alignment: Alignment.centerLeft,
              child: Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey))),
          const SizedBox(height: 20),
          SizedBox(height: 200, child: _buildChartContent(colorsList)),
          if (chartType == ChartType.bar) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _legendItem(AppColors.primary, "Trực tuyến"),
                const SizedBox(width: 20),
                _legendItem(Colors.grey[300]!, "Ngoại tuyến"),
              ],
            )
          ],
          if (chartType == ChartType.pie && (data as List).isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: (data as List).asMap().entries.map((entry) {
                return _legendItem(colorsList[entry.key % colorsList.length],
                    entry.value['service_name'] ?? "");
              }).toList(),
            )
          ]
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.black87)),
      ],
    );
  }

  Widget _buildChartContent(List<Color> colorsList) {
    if (chartType == ChartType.line) {
      final spots = data as List<FlSpot>;
      if (spots.isEmpty) return const Center(child: Text("Đang cập nhật..."));

      return LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppColors.primary, // ✅ colors -> color
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                // ✅ colors -> gradient
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withOpacity(0.15),
                    AppColors.primary.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (chartType == ChartType.bar) {
      final stats = data as List<int>;
      final double maxVal = (stats[0] == 0 && stats[1] == 0)
          ? 10
          : (stats[0] > stats[1] ? stats[0] : stats[1]).toDouble() + 2;

      return BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxVal,
          barTouchData: BarTouchData(enabled: true),

          // ✅ SideTitles -> AxisTitles(sideTitles: SideTitles(...))
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                // ✅ getTextStyles/getTitles -> getTitlesWidget
                getTitlesWidget: (value, meta) {
                  final style = const TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  );

                  String text = '';
                  if (value.toInt() == 0) text = 'ON';
                  if (value.toInt() == 1) text = 'OFF';

                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    space: 6,
                    child: Text(text, style: style),
                  );
                },
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),

          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [
                BarChartRodData(
                  // ✅ y -> toY, colors -> color
                  toY: stats[0].toDouble(),
                  color: AppColors.primary,
                  width: 30,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                )
              ],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [
                BarChartRodData(
                  toY: stats[1].toDouble(),
                  color: Colors.grey[300]!,
                  width: 30,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                )
              ],
            ),
          ],
        ),
      );
    }

    // Pie chart: phần này của bạn vẫn OK với 0.68.0
    final List<dynamic> services = data;
    if (services.isEmpty) return const Center(child: Text("Không có dữ liệu"));

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: services.asMap().entries.map((entry) {
          final double val = double.tryParse(entry.value['discount'].toString()) ?? 0;
          return PieChartSectionData(
            value: val,
            color: colorsList[entry.key % colorsList.length],
            title: '${val.toInt()}%',
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }).toList(),
      ),
    );
  }
}