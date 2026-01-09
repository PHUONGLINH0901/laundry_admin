
import 'package:flutter/material.dart';
import 'package:laundry_admin/src/core/constants/app_colors.dart';
import 'package:laundry_admin/src/presentation/controllers/order_controller.dart';
import 'package:laundry_admin/src/presentation/controllers/admin_controller.dart';
import 'package:laundry_admin/src/features/admin_session.dart';

class OrdersAdminScreen extends StatefulWidget {
  const OrdersAdminScreen({super.key});

  @override
  State<OrdersAdminScreen> createState() => _OrdersAdminScreenState();
}

class _OrdersAdminScreenState extends State<OrdersAdminScreen> {
  int _selectedFilterIndex = 0;
  final String myFont = 'Pacifico';

  final OrderController _orderController = OrderController();
  final AdminController _adminController = AdminController();

  List<dynamic> _allOrders = [];
  List<dynamic> _filteredOrders = [];

  String _titleSlogan = "Laundry make money";
  String _adminAvatar = "";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    try {
      _fetchAdminInfo();
      await _fetchOrders();
    } catch (e) {
      debugPrint("Error loading data: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _fetchAdminInfo() {
    final session = AdminSession();
    if (session.adminData != null) {
      setState(() {
        _adminAvatar = session.avatar;
        _titleSlogan = session.getSlogan('orders');
      });
    }
  }

  Future<void> _fetchOrders() async {
    try {
      // ✅ ĐÃ LÀ LIST → DÙNG TRỰC TIẾP
      final List<dynamic> data =
      await _orderController.getAllOrders();

      if (mounted) {
        setState(() {
          _allOrders = data;
          _applyCurrentFilter();
        });
      }
    } catch (e) {
      debugPrint("Order API Error: $e");
    }
  }


  void _applyCurrentFilter() {
    final List<String> labels = ['Tất cả', 'Chờ xử lý', 'Đang giặt', 'Đang sấy', 'Đã xong'];
    String currentLabel = labels[_selectedFilterIndex];
    if (currentLabel == 'Tất cả') {
      _filteredOrders = _allOrders;
    } else {
      _filteredOrders = _allOrders.where((o) => o['status'].toString() == currentLabel).toList();
    }
  }

  void _filterOrders(int index, String label) {
    setState(() {
      _selectedFilterIndex = index;
      _applyCurrentFilter();
    });
  }

  int _getCountByStatus(String label) {
    if (label == 'Tất cả') return _allOrders.length;
    return _allOrders.where((o) => o['status'].toString() == label).length;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Đã xong': return Colors.green;
      case 'Đang giặt': return Colors.blue;
      case 'Đang sấy': return Colors.amber;
      case 'Chờ xử lý': return Colors.orange;
      default: return Colors.grey;
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showCreateOrderPopup() {
    final nameCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    final servCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Tạo đơn hàng mới", style: TextStyle(fontFamily: myFont, color: AppColors.primary)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPopupField(nameCtrl, "Tên khách hàng", Icons.person),
              _buildPopupField(addrCtrl, "Địa chỉ", Icons.location_on),
              _buildPopupField(servCtrl, "Dịch vụ", Icons.local_laundry_service),
              _buildPopupField(priceCtrl, "Giá tiền", Icons.payments, isNum: true),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () async {
              if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty) return;

              final success = await _orderController.createOrder({
                "order_id": DateTime.now().millisecondsSinceEpoch.toString().substring(8),
                "customer_name": nameCtrl.text,
                "customer_address": addrCtrl.text,
                "service_name": servCtrl.text,
                "price": priceCtrl.text,
                "status": "Chờ xử lý"
              });

              if (success && mounted) {
                Navigator.pop(context);
                _showSnackBar("Đã tạo đơn hàng thành công");
                _loadInitialData();
              }
            },
            child: const Text("Xác nhận", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  Widget _buildPopupField(TextEditingController ctrl, String hint, IconData icon, {bool isNum = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: ctrl,
        keyboardType: isNum ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: hint,
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  void _showUpdateStatusPopup(Map<String, dynamic> order) {
    final List<String> statuses = ['Chờ xử lý', 'Đang giặt', 'Đang sấy', 'Đã xong'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Cập nhật trạng thái", style: TextStyle(fontFamily: myFont, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: statuses.map((status) {
            bool isCurrent = order['status'] == status;
            return ListTile(
              title: Text(status, style: TextStyle(color: isCurrent ? AppColors.primary : Colors.black, fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal)),
              trailing: isCurrent ? Icon(Icons.check_circle, color: AppColors.primary) : null,
              onTap: () async {
                Navigator.pop(context);
                final String actualId = order['_id']?.toString() ?? order['id']?.toString() ?? "";

                if (actualId.isEmpty) {
                  _showSnackBar("Lỗi: Không tìm thấy ID đơn hàng", isError: true);
                  return;
                }

                final success = await _orderController.updateOrderStatus(actualId, status);
                if (success && mounted) {
                  _showSnackBar("Đã cập nhật trạng thái");
                  _loadInitialData();
                } else {
                  _showSnackBar("Cập nhật thất bại", isError: true);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showInvoicePopup(Map<String, dynamic> order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Center(child: Text("HÓA ĐƠN THANH TOÁN", style: TextStyle(fontFamily: myFont, color: AppColors.primary, fontSize: 18))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Text("#${order['_id']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
            const Divider(height: 30),
            _buildRowInvoice("Khách hàng:", order['customer_name']),
            _buildRowInvoice("Dịch vụ:", order['service']),
            _buildRowInvoice("Địa chỉ:", order['address']),
            const Divider(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("TỔNG TIỀN:", style: TextStyle(fontWeight: FontWeight.bold)),
                Text(order['total']?.toString() ?? "0đ", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Đóng")),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text("In hóa đơn", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  Widget _buildRowInvoice(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(width: 8),
          Expanded(child: Text(value ?? "N/A", style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13), textAlign: TextAlign.right)),
        ],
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
              radius: 20,
              backgroundImage: NetworkImage(_adminAvatar.isNotEmpty
                  ? _adminAvatar
                  : 'https://i.pinimg.com/736x/df/e9/f6/dfe9f6d3c7d53a1cecd2f622f7197442.jpg'),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(_titleSlogan, style: TextStyle(fontFamily: myFont, fontSize: 15, color: AppColors.primary, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          IconButton(onPressed: _showCreateOrderPopup, icon: Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 26)),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBox(),
          _buildFilterList(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredOrders.isEmpty
                    ? Center(child: Text("Không tìm thấy đơn hàng nào", style: TextStyle(fontFamily: myFont, color: Colors.grey)))
                    : RefreshIndicator(
                        onRefresh: _loadInitialData,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: _filteredOrders.length,
                          itemBuilder: (context, index) => _buildOrderCard(_filteredOrders[index]),
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateOrderPopup,
        backgroundColor: AppColors.textPrimary,
        label: Text("Tạo đơn", style: TextStyle(fontFamily: myFont, color: Colors.white)),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
        child: TextField(
          style: const TextStyle(fontSize: 14),
          onChanged: (value) {
            setState(() {
              _filteredOrders = _allOrders.where((o) =>
                o['customer_name'].toString().toLowerCase().contains(value.toLowerCase()) ||
                o['order_id'].toString().toLowerCase().contains(value.toLowerCase())
              ).toList();
            });
          },
          decoration: InputDecoration(
            hintText: "Tìm tên khách, mã đơn...",
            hintStyle: TextStyle(fontFamily: myFont, color: Colors.grey[400], fontSize: 12),
            prefixIcon: Icon(Icons.search, color: AppColors.primary),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterList() {
    final List<String> labels = ['Tất cả', 'Chờ xử lý', 'Đang giặt', 'Đang sấy', 'Đã xong'];
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: labels.length,
        itemBuilder: (context, index) {
          bool isSelected = _selectedFilterIndex == index;
          String label = labels[index];
          int count = _getCountByStatus(label);
          return GestureDetector(
            onTap: () => _filterOrders(index, label),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withOpacity(0.1)),
              ),
              child: Center(child: Text("$label ($count)", style: TextStyle(fontFamily: myFont, color: isSelected ? Colors.white : AppColors.primary, fontSize: 12))),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final status = order['status'] ?? 'N/A';
    final statusColor = _getStatusColor(status);

    // ===== SAFE DATA =====
    final user = order['userId'];
    final customerName =
    user != null && user is Map ? user['fullName'] ?? 'Khách hàng' : 'Khách hàng';

    final address = order['address'] ?? 'Không có địa chỉ';
    final service = order['service'] ?? 'Dịch vụ';
    final total = order['total']?.toString() ?? '0đ';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ===== HEADER =====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Mã đơn: #${order['_id']}",
                style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                      fontSize: 10,
                      color: statusColor,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          /// ===== CUSTOMER NAME (FROM USER) =====
          Text(
            order['customer']?['fullName'] ?? "Khách hàng",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 6),

          /// ===== ADDRESS =====
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  address,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const Divider(height: 24),

          /// ===== SERVICE & TOTAL =====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(service, style: const TextStyle(fontSize: 13)),
              Text(
                total,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          /// ===== ACTIONS =====
          Row(
            children: [
              _buildQuickAction(Icons.map_outlined, "Chỉ đường", Colors.blue, () {}),
              const SizedBox(width: 8),
              _buildQuickAction(
                Icons.print_outlined,
                "Hóa đơn",
                Colors.grey,
                    () => _showInvoicePopup(order),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () => _showUpdateStatusPopup(order),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Cập nhật",
                  style: TextStyle(fontSize: 11, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _buildQuickAction(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(color: color.withOpacity(0.05), borderRadius: BorderRadius.circular(8)),
        child: Row(children: [Icon(icon, size: 14, color: color), const SizedBox(width: 4), Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold))]),
      ),
    );
  }
}