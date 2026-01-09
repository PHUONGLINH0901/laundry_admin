import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:laundry_admin/src/core/constants/app_colors.dart';
import 'package:laundry_admin/src/presentation/controllers/user_controller.dart';
import 'package:laundry_admin/src/features/admin_session.dart';

class UsersAdminScreen extends StatefulWidget {
  const UsersAdminScreen({super.key});

  @override
  State<UsersAdminScreen> createState() => _UsersAdminScreenState();
}

class _UsersAdminScreenState extends State<UsersAdminScreen> {
  final String myFont = 'Pacifico';
  String _selectedFilter = "Tất cả";
  final UserController _userController = UserController();
  List<dynamic> _allUsers = []; 
  List<dynamic> _filteredUsers = []; 
  bool _isLoading = true;
  String _adminAvatar = "";
  String _titleSlogan = "Khách hàng là người trả lương";

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  // Lấy số lượng user theo từng loại để hiển thị trên Chip
  int _getUserCount(String filter) {
    if (filter == "Tất cả") return _allUsers.length;
    String dbType = filter == "Customer" ? "Khách Hàng" : filter;
    return _allUsers.where((u) => u['user_type'].toString().toLowerCase() == dbType.toLowerCase()).length;
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    try {
      _fetchAdminInfo(); 
      await _fetchUsers(); 
    } catch (e) {
      debugPrint("Lỗi load data: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _fetchAdminInfo() {
    final session = AdminSession(); 
    if (session.adminData != null) {
      setState(() {
        _adminAvatar = session.avatar;
        _titleSlogan = session.getSlogan('users_management');
      });
    }
  }

  Future<void> _fetchUsers() async {
    try {
      final responseBody = await _userController.getAllUsers();
      final List<dynamic> data = json.decode(responseBody);
      setState(() {
        _allUsers = data;
        _filterLogic(_selectedFilter);
      });
    } catch (e) { 
      debugPrint("Lỗi User API: $e"); 
    }
  }

  void _filterLogic(String filterName) {
    setState(() {
      _selectedFilter = filterName;
      if (filterName == "Tất cả") {
        _filteredUsers = _allUsers;
      } else {
        String dbValue = filterName == "Customer" ? "Khách Hàng" : filterName;
        _filteredUsers = _allUsers.where((user) => 
          user['user_type'].toString().toLowerCase() == dbValue.toLowerCase()
        ).toList();
      }
    });
  }

  // CẬP NHẬT: Sửa hàm thêm user để gửi đủ trường name, email, password cho Backend
  void _showAddUserPopup() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final logoController = TextEditingController();
    String selectedType = "Khách Hàng";

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setPopupState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Thêm thành viên mới", style: TextStyle(fontFamily: myFont, color: AppColors.primary)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildPopupField(nameController, "Tên người dùng", Icons.person_outline),
                _buildPopupField(phoneController, "Số điện thoại", Icons.phone_android_outlined, isNumber: true),
                _buildPopupField(logoController, "Link ảnh đại diện (URL)", Icons.link_rounded),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: InputDecoration(
                    labelText: "Loại tài khoản",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: ["Khách Hàng", "Shipper", "Admin"].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setPopupState(() => selectedType = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: const StadiumBorder()),
              onPressed: () async {
                // Gửi Map khớp với Schema và Middleware (validateUserData)
                final Map<String, dynamic> userData = {
                  "name": nameController.text, // Bắt buộc cho middleware
                  "email": "${phoneController.text}@laundry.com", // Bắt buộc cho middleware
                  "password": "user@123", // Bắt buộc cho middleware
                  "user_name": nameController.text,
                  "phone_number": phoneController.text,
                  "user_logo_url": logoController.text,
                  "user_type": selectedType,
                  "account_status": "active",
                  "order_count": 0
                };
                
                bool success = await _userController.addUser(userData);
                if (success && mounted) {
                  Navigator.pop(context);
                  _loadInitialData();
                } else {
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lỗi: Kiểm tra lại thông tin")));
                }
              }, 
              child: const Text("Tạo ngay", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }

  // CẬP NHẬT: Sửa hàm cập nhật để dùng đúng ID từ MongoDB (_id)
  void _showEditUserPopup(Map<String, dynamic> user) {
    final nameController = TextEditingController(text: user['user_name']);
    final phoneController = TextEditingController(text: user['phone_number']);
    final logoController = TextEditingController(text: user['user_logo_url']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Sửa: ${user['user_name']}", style: TextStyle(fontFamily: myFont)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildPopupField(nameController, "Tên hiển thị", Icons.edit),
            _buildPopupField(phoneController, "SĐT", Icons.phone, isNumber: true),
            _buildPopupField(logoController, "Link ảnh", Icons.image),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              final Map<String, dynamic> updatedData = {
                "user_name": nameController.text,
                "phone_number": phoneController.text,
                "user_logo_url": logoController.text,
              };
              
              // Truyền _id để Backend dùng findByIdAndUpdate
              bool success = await _userController.updateUser(user['_id'], updatedData);
              if (success && mounted) {
                Navigator.pop(context);
                _loadInitialData();
              }
            },
            child: const Text("Cập nhật"),
          )
        ],
      ),
    );
  }

  Widget _buildPopupField(TextEditingController ctrl, String label, IconData icon, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(12),
          child: CircleAvatar(
            backgroundImage: NetworkImage(_adminAvatar.isNotEmpty ? _adminAvatar : 'https://i.pinimg.com/736x/df/e9/f6/dfe9f6d3c7d53a1cecd2f622f7197442.jpg'),
          ),
        ),
        title: Text(_titleSlogan, style: TextStyle(fontFamily: myFont, color: AppColors.primary, fontSize: 16)),
        actions: [
          IconButton(onPressed: _showAddUserPopup, icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 28)),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : Column(
            children: [
              _buildQuickStats(),
              _buildSearchBar(),
              _buildFilterChips(), 
              Expanded(child: RefreshIndicator(onRefresh: _loadInitialData, child: _buildUserList())),
            ],
          ),
    );
  }

  Widget _buildQuickStats() {
    int total = _allUsers.length;
    int blocked = _allUsers.where((u) => u['account_status'] == 'blocked').length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          _statCard("Thành viên", "$total", Icons.groups_rounded, Colors.blue),
          const SizedBox(width: 12),
          _statCard("Bị khóa", "$blocked", Icons.gpp_bad_rounded, Colors.red),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: color.withOpacity(0.1), radius: 18, child: Icon(icon, color: color, size: 20)),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 10, color: Colors.grey[600], fontFamily: myFont)),
              Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, fontFamily: myFont, color: color)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        onChanged: (value) {
          setState(() {
            _filteredUsers = _allUsers.where((user) => 
              user['user_name'].toString().toLowerCase().contains(value.toLowerCase()) ||
              user['phone_number'].toString().contains(value)
            ).toList();
          });
        },
        decoration: InputDecoration(
          hintText: "Tìm theo tên hoặc SĐT...",
          prefixIcon: const Icon(Icons.search_rounded),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    List<String> filters = ["Tất cả", "Customer", "Shipper", "Admin"];
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          bool isSelected = _selectedFilter == filters[index];
          int count = _getUserCount(filters[index]);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: Text("${filters[index]} ($count)", style: TextStyle(fontFamily: myFont, fontSize: 11)),
              selected: isSelected,
              onSelected: (bool value) => _filterLogic(filters[index]),
              selectedColor: AppColors.primary.withOpacity(0.2),
              checkmarkColor: AppColors.primary,
              backgroundColor: Colors.white,
              shape: StadiumBorder(side: BorderSide(color: isSelected ? AppColors.primary : Colors.grey.shade200)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserList() {
    return ListView.builder(
      itemCount: _filteredUsers.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final user = _filteredUsers[index];
        bool isBlocked = user['account_status'] == "blocked";
        bool isAdmin = user['user_type']?.toString().toLowerCase() == "admin";

        return Card(
          color: Colors.white,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: CircleAvatar(
              radius: 25,
              backgroundImage: (user['user_logo_url'] != null && user['user_logo_url'] != "") 
                  ? NetworkImage(user['user_logo_url']) 
                  : null,
              child: (user['user_logo_url'] == null || user['user_logo_url'] == "") 
                  ? Text(user['user_name']?[0] ?? "?") 
                  : null,
            ),
            title: Text(user['user_name'] ?? "Không tên", style: TextStyle(fontWeight: FontWeight.bold, fontFamily: myFont)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user['phone_number'] ?? "N/A", style: TextStyle(fontSize: 12, fontFamily: myFont)),
                if (isBlocked) 
                  const Text("Tài khoản đã bị khóa", style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold)),
              ],
            ),
            trailing: Icon(isAdmin ? Icons.shield_rounded : Icons.chevron_right_rounded, color: isAdmin ? Colors.amber : Colors.grey),
            onTap: () => _showUserDetailModal(user),
          ),
        );
      },
    );
  }

  void _showUserDetailModal(Map<String, dynamic> user) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Quản lý: ${user['user_name']}", style: TextStyle(fontFamily: myFont, fontSize: 18)),
            const SizedBox(height: 20),
            _actionTile(Icons.edit_note_rounded, "Sửa thông tin", Colors.blue, () {
              Navigator.pop(context);
              _showEditUserPopup(user);
            }),
            _actionTile(Icons.history_rounded, "Lịch sử giặt ủi", Colors.green, () {
              Navigator.pop(context);
            }),
            _actionTile(Icons.phone_enabled_rounded, "Gọi: ${user['phone_number']}", Colors.orange, () {
              Navigator.pop(context);
            }),
            _actionTile(
              Icons.block_flipped, 
              user['account_status'] == "blocked" ? "Mở khóa tài khoản" : "Khóa tài khoản", 
              Colors.red, 
              () async {
                Navigator.pop(context);
                // Gửi cập nhật trạng thái qua ID
                bool success = await _userController.updateUser(user['_id'], {
                  "account_status": user['account_status'] == "blocked" ? "active" : "blocked"
                });
                if (success) _loadInitialData();
              }
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _actionTile(IconData icon, String title, Color color, VoidCallback tap) {
    return ListTile(
      leading: CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
      title: Text(title, style: TextStyle(fontFamily: myFont, fontSize: 14)),
      onTap: tap,
    );
  }
}