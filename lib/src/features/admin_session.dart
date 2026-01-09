class AdminSession {
  static final AdminSession _instance = AdminSession._internal();
  factory AdminSession() => _instance;
  AdminSession._internal();

  /// Raw admin data từ backend
  Map<String, dynamic>? adminData;
  String? token;

  /// ================== BASIC ==================
  bool get isLoggedIn => adminData != null;

  void clear() {
    adminData = null;
  }

  /// ================== PROFILE ==================
  String get avatar {
    return adminData?['admin_picture_url']
        ?? adminData?['avatar']
        ?? "https://i.pinimg.com/736x/df/e9/f6/dfe9f6d3c7d53a1cecd2f622f7197442.jpg";
  }

  String get fullName {
    return adminData?['fullname']
        ?? adminData?['fullName']
        ?? adminData?['name']
        ?? "Admin";
  }

  String get adminName {
    return adminData?['adminname']
        ?? adminData?['username']
        ?? "admin";
  }

  String get role {
    return adminData?['role'] ?? "admin";
  }

  /// ================== SLOGAN / MODULE ==================
  /// UI đang gọi: getSlogan("dashboard") / getSlogan("orders")
  /// Backend hiện tại KHÔNG trả module → phải safe
  String getSlogan(String module) {
    try {
      if (adminData == null) return "Laundry Management";

      final moduleData = adminData![module];

      if (moduleData is Map<String, dynamic>) {
        return moduleData['slogan'] ?? "Laundry Management";
      }

      return "Laundry Management";
    } catch (_) {
      return "Laundry Management";
    }
  }

  /// ================== DEBUG ==================
  void debug() {
    print("ADMIN SESSION => $adminData");
  }
}
