import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:laundry_admin/src/core/constants/app_colors.dart';
import 'package:laundry_admin/src/presentation/controllers/admin_controller.dart';
import 'package:laundry_admin/src/presentation/controllers/inventory_controller.dart';
import 'package:laundry_admin/src/features/admin_session.dart';

class InventoryAdminScreen extends StatefulWidget {
  const InventoryAdminScreen({super.key});

  @override
  State<InventoryAdminScreen> createState() => _InventoryAdminScreenState();
}

class _InventoryAdminScreenState extends State<InventoryAdminScreen> with SingleTickerProviderStateMixin {
  final String myFont = 'Pacifico';
  late TabController _tabController;
  
  final AdminController _adminController = AdminController();
  final InventoryController _inventoryController = InventoryController();

  List<dynamic> _allInventory = [];
  String _searchKeyword = ""; 
  bool _isLoading = true;
  
  String _headerSlogan1 = "đong đầy từng giọt xà bông,";
  String _headerSlogan2 = "lo cho admin chẳng thiếu thứ chi";
  String _adminAvatar = "";
  String _headerSlogan = "Quản lý kho vật tư";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadInitialData();
  }

  // Hàm đếm số lượng vật tư theo loại
  int _getCount(String category) {
    if (category == "Tất cả") return _allInventory.length;
    return _allInventory.where((item) => item['category'] == category).length;
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    try {
      _fetchAdminInfo();
      await _fetchInventory();
    } catch (e) {
      debugPrint("Lỗi tải dữ liệu kho: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _fetchAdminInfo() {
    final session = AdminSession();
    if (session.adminData != null) {
      setState(() {
        _adminAvatar = session.avatar;
        _headerSlogan = session.getSlogan('invoice_management');
      });
    }
  }

  Future<void> _fetchInventory() async {
    try {
      final responseBody = await _inventoryController.getInventory();
      final List<dynamic> data = json.decode(responseBody);
      if (mounted) {
        setState(() {
          _allInventory = data;
        });
      }
    } catch (e) {
      debugPrint("Lỗi Inventory API: $e");
    }
  }

  void _showAddInventoryPopup() {
    final nameController = TextEditingController();
    final stockController = TextEditingController();
    final totalController = TextEditingController();
    final unitController = TextEditingController();
    final sloganController = TextEditingController();
    final brandController = TextEditingController();
    String selectedCategory = "Hóa chất";

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setPopupState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Thêm vật tư mới", style: TextStyle(fontFamily: myFont, color: AppColors.primary, fontSize: 18)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildPopupField(nameController, "Tên vật tư", Icons.inventory_2_outlined),
                _buildPopupField(brandController, "Thương hiệu", Icons.branding_watermark_outlined),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: "Loại vật tư",
                      prefixIcon: const Icon(Icons.category_outlined, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: ["Hóa chất", "Vật tư"].map((String value) {
                      return DropdownMenuItem<String>(value: value, child: Text(value));
                    }).toList(),
                    onChanged: (newValue) {
                      setPopupState(() => selectedCategory = newValue!);
                    },
                  ),
                ),
                Row(
                  children: [
                    Expanded(child: _buildPopupField(stockController, "Hiện có", Icons.numbers, isNumber: true)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildPopupField(totalController, "Tổng định mức", Icons.numbers, isNumber: true)),
                  ],
                ),
                _buildPopupField(unitController, "Đơn vị", Icons.ad_units_outlined),
                _buildPopupField(sloganController, "Slogan/Mô tả", Icons.auto_awesome_rounded),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy", style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty) return;
                final Map<String, dynamic> newData = {
                  "name": nameController.text,
                  "category": selectedCategory,
                  "stock": double.tryParse(stockController.text) ?? 0.0,
                  "total": double.tryParse(totalController.text) ?? 0.0,
                  "unit": unitController.text,
                  "brand": brandController.text,
                  "slogan": sloganController.text,
                };
                final success = await _inventoryController.addInventory(json.encode(newData));
                if (success && mounted) {
                  Navigator.pop(context);
                  _loadInitialData();
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text("Thêm ngay", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopupField(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: TextField(
          onChanged: (value) {
            setState(() {
              _searchKeyword = value.toLowerCase();
            });
          },
          style: TextStyle(fontFamily: myFont, fontSize: 14),
          decoration: InputDecoration(
            hintText: "Tìm kiếm vật tư...",
            hintStyle: TextStyle(fontFamily: myFont, color: Colors.grey[400], fontSize: 13),
            prefixIcon: Icon(Icons.search, color: AppColors.primary),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_headerSlogan1, style: TextStyle(fontSize: 13, fontFamily: myFont, color: AppColors.primary)),
            if (_headerSlogan2.isNotEmpty)
              Text(_headerSlogan2, style: TextStyle(fontSize: 13, fontFamily: myFont, color: AppColors.primary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, size: 26, color: AppColors.primary),
            onPressed: _showAddInventoryPopup, 
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          labelStyle: TextStyle(fontFamily: myFont, fontSize: 13),
          indicatorColor: AppColors.primary,
          indicatorSize: TabBarIndicatorSize.label,
          // CẬP NHẬT: Thêm số lượng vào label của Tab
          tabs: [
            Tab(text: "Tất cả (${_getCount("Tất cả")})"),
            Tab(text: "Hóa chất (${_getCount("Hóa chất")})"),
            Tab(text: "Vật tư (${_getCount("Vật tư")})"),
          ],
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              _buildSearchBox(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildInventoryList("Tất cả"),
                    _buildInventoryList("Hóa chất"),
                    _buildInventoryList("Vật tư"),
                  ],
                ),
              ),
            ],
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddInventoryPopup,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text("Thêm vật tư", style: TextStyle(fontFamily: myFont, color: Colors.white)),
      ),
    );
  }

  Widget _buildInventoryList(String category) {
    final filteredList = _allInventory.where((item) {
      final nameMatches = (item['name'] ?? "").toString().toLowerCase().contains(_searchKeyword);
      final categoryMatches = category == "Tất cả" || item['category'] == category;
      return nameMatches && categoryMatches;
    }).toList();

    if (filteredList.isEmpty) {
      return Center(child: Text("Không tìm thấy vật tư", style: TextStyle(fontFamily: myFont, color: Colors.grey)));
    }

    return RefreshIndicator(
      onRefresh: _loadInitialData,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        itemCount: filteredList.length,
        itemBuilder: (context, index) {
          final item = filteredList[index];
          double stock = double.tryParse(item['stock'].toString()) ?? 0.0;
          double total = double.tryParse(item['total'].toString()) ?? 1.0;
          double percent = (stock / total).clamp(0.0, 1.0);
          bool isLow = percent < 0.3;
          Color statusColor = isLow ? Colors.redAccent : AppColors.primary;
          String itemSlogan = item['slogan'] ?? "Chưa có mô tả cho sản phẩm này";

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isLow ? Colors.redAccent.withOpacity(0.3) : Colors.grey.shade100),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item['name'] ?? "Không tên", 
                        style: TextStyle(fontFamily: myFont, fontSize: 15),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text("$stock / $total ${item['unit'] ?? ''}",
                      style: TextStyle(fontFamily: myFont, fontSize: 12, color: statusColor)),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 10,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: statusColor.withOpacity(0.7), size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        itemSlogan, 
                        style: TextStyle(
                          color: isLow ? Colors.redAccent.withOpacity(0.8) : Colors.grey[600], 
                          fontSize: 11, 
                          fontStyle: FontStyle.italic,
                          fontFamily: myFont
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}