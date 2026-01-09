import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:laundry_admin/src/core/constants/app_colors.dart';
import 'package:laundry_admin/src/presentation/controllers/service_controller.dart';
import 'package:laundry_admin/src/presentation/controllers/admin_controller.dart';
import 'package:laundry_admin/src/features/admin_session.dart';

class ServicesAdminScreen extends StatefulWidget {
  const ServicesAdminScreen({super.key});

  @override
  State<ServicesAdminScreen> createState() => _ServicesAdminScreenState();
}

class _ServicesAdminScreenState extends State<ServicesAdminScreen> {
  final String myFont = 'Pacifico';
  final ServiceController _serviceController = ServiceController();
  final AdminController _adminController = AdminController();

  List<dynamic> _allServices = [];
  List<dynamic> _filteredServices = [];
  String _adminAvatar = "";
  String _titleSlogan = "Dịch Vụ của Tiệm Laundry";
  bool _isLoading = true;
  final List<String> _availableTags = ["hot", "giảm giá", "ưu đãi"];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    try {
      _fetchAdminInfo();
      await _fetchServices();
    } catch (e) {
      debugPrint("Lỗi khởi tạo: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _fetchAdminInfo() {
    final session = AdminSession();
    if (session.adminData != null) {
      setState(() {
        _adminAvatar = session.avatar;
        _titleSlogan = session.getSlogan('services_management');
      });
    }
  }

  Future<void> _fetchServices() async {
    try {
      final List<dynamic> data =
      await _serviceController.getAllServices();

      if (mounted) {
        setState(() {
          _allServices = data;
          _filteredServices = data;
        });
      }
    } catch (e) {
      debugPrint('Fetch services error: $e');
    }
  }


  String formatVND(dynamic amount) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0);
    return formatter.format(amount ?? 0).replaceAll(',', '.');
  }

  void _runFilter(String enteredKeyword) {
    List<dynamic> results = [];
    if (enteredKeyword.isEmpty) {
      results = _allServices;
    } else {
      results = _allServices
          .where((service) => service["service_name"]
              .toString()
              .toLowerCase()
              .contains(enteredKeyword.toLowerCase()))
          .toList();
    }
    setState(() {
      _filteredServices = results;
    });
  }

  void _showAddServiceDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Thêm Dịch Vụ mới", style: TextStyle(fontFamily: myFont)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Tên dịch vụ")),
            TextField(controller: priceController, decoration: const InputDecoration(labelText: "Giá tiền/kg"), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          ElevatedButton(
            onPressed: () async {
              final data = {
                "service_name": nameController.text,
                "service_weight": int.tryParse(priceController.text) ?? 0,
                "status": "open",
                "service_tags": ["new"]
              };
              if (await _serviceController.addService(data)) {
                Navigator.pop(context);
                _loadInitialData();
              }
            },
            child: const Text("Lưu"),
          )
        ],
      ),
    );
  }

  void _showEditPriceDialog(Map<String, dynamic> service) {
    final priceController = TextEditingController(text: service['service_weight'].toString());
    List<String> selectedTags = List<String>.from(service['service_tags'] ?? []);
    final String serviceId = service['_id'] ?? "";

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Chỉnh sửa dịch vụ", style: TextStyle(fontFamily: myFont, color: AppColors.primary)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: priceController,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: "Giá mới cho ${service['service_name']}",
                    suffixText: "đ/kg",
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                const Text("Gắn nhãn dịch vụ:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableTags.map((tag) {
                    final isSelected = selectedTags.contains(tag);
                    return FilterChip(
                      label: Text(tag, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : Colors.black87)),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      checkmarkColor: Colors.white,
                      onSelected: (bool selected) {
                        setDialogState(() {
                          if (selected) {
                            selectedTags.add(tag);
                          } else {
                            selectedTags.remove(tag);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () async {
                int? newPrice = int.tryParse(priceController.text);
                if (newPrice != null && serviceId.isNotEmpty) {
                  bool success = await _serviceController.updateServiceFull(serviceId, newPrice, selectedTags);
                  if (success) {
                    if (mounted) {
                      Navigator.pop(context);
                      _loadInitialData();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Cập nhật thành công")));
                    }
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lỗi: Không thể cập nhật dịch vụ"), backgroundColor: Colors.red));
                    }
                  }
                }
              },
              child: const Text("Cập nhật", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }

  void _showSelectionListForEdit() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text("Chọn dịch vụ chỉnh sửa", style: TextStyle(fontFamily: myFont, fontSize: 18)),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: _allServices.length,
                  itemBuilder: (context, index) {
                    final s = _allServices[index];
                    return ListTile(
                      leading: const Icon(Icons.edit_note, color: Colors.blue),
                      title: Text(s['service_name'] ?? ""),
                      trailing: Text(formatVND(s['service_weight'])),
                      onTap: () {
                        Navigator.pop(context);
                        _showEditPriceDialog(s);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage(_adminAvatar.isNotEmpty 
                  ? _adminAvatar 
                  : 'https://i.pinimg.com/736x/df/e9/f6/dfe9f6d3c7d53a1cecd2f622f7197442.jpg'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _titleSlogan,
                style: TextStyle(fontFamily: myFont, fontSize: 16, color: AppColors.primary),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _showAddServiceDialog, 
            icon: Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 26)
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator()) 
          : RefreshIndicator(
              onRefresh: _loadInitialData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildHeaderStats(),
                    _buildSearchBox(),
                    _buildStoreMapSection(), 
                    _filteredServices.isEmpty 
                      ? const Padding(padding: EdgeInsets.all(40), child: Text("Không tìm thấy dịch vụ nào"))
                      : _buildServiceGrid(),    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: _buildBottomActionSummary(),
    );
  }

  Widget _buildHeaderStats() {
    int openCount = _allServices.where((s) => s['status'] == 'open').length;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem("Đang mở", "$openCount", Colors.green),
          _statItem("Tạm đóng", "${_allServices.length - openCount}", Colors.red),
          _statItem("Tổng cộng", "${_allServices.length}", Colors.orange),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: TextStyle(fontFamily: myFont, fontSize: 18, color: color, fontWeight: FontWeight.bold)),
      ],
    );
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
          onChanged: _runFilter,
          style: TextStyle(fontFamily: myFont, fontSize: 14),
          decoration: InputDecoration(
            hintText: "Tìm loại dịch vụ...",
            hintStyle: TextStyle(fontFamily: myFont, color: Colors.grey[400], fontSize: 13),
            prefixIcon: Icon(Icons.search, color: AppColors.primary),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildStoreMapSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      width: double.infinity, height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24), 
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 8))]
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Image.network('https://global-uploads.webflow.com/60af8c708c6f35480d067652/621283668417792b21193a59_screenshot_1645380408.png', width: double.infinity, height: double.infinity, fit: BoxFit.cover),
            Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withOpacity(0.8), Colors.transparent]))),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Tiệm Laundry Q.12", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text("DT0901, Tô Ký, Quận 12, HCMC", style: TextStyle(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.82,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
      ),
      itemCount: _filteredServices.length,
      itemBuilder: (context, index) => GestureDetector(
        onTap: () => _showEditPriceDialog(_filteredServices[index]),
        child: _buildServiceCard(_filteredServices[index]),
      ),
    );
  }

  Widget _buildServiceCard(Map<String, dynamic> service) {
    String name = service['service_name'] ?? "Không tên";
    String priceString = service['service_weight'] != null ? "${formatVND(service['service_weight'])}/kg" : "Liên hệ";
    String status = service['status'] ?? "close";
    List<dynamic> tags = service['service_tags'] ?? [];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 12, right: 12,
            child: Container(
              width: 8, height: 8,
              decoration: BoxDecoration(color: status == "open" ? Colors.green : Colors.red, shape: BoxShape.circle),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
                    child: Icon(Icons.local_laundry_service_rounded, color: AppColors.primary, size: 28),
                  ),
                  const SizedBox(height: 12),
                  Text(name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(priceString, style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4, runSpacing: 4,
                    alignment: WrapAlignment.center,
                    children: tags.map((tag) {
                      Color tagColor = Colors.grey;
                      if (tag == 'hot') tagColor = Colors.red;
                      if (tag == 'giảm giá') tagColor = Colors.orange;
                      if (tag == 'ưu đãi') tagColor = Colors.blue;

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: tagColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: tagColor.withOpacity(0.3), width: 0.5)
                        ),
                        child: Text(tag.toString().toUpperCase(), style: TextStyle(fontSize: 8, color: tagColor, fontWeight: FontWeight.bold)),
                      );
                    }).toList(),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionSummary() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))]),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Quản lý dịch vụ", style: TextStyle(fontSize: 11, color: Colors.grey)),
                Text("Cập nhật bảng giá", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black)),
              ],
            ),
            ElevatedButton(
              onPressed: _showSelectionListForEdit, 
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
              child: const Text("Chỉnh sửa nhanh", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }
}