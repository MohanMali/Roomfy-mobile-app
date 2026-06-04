import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const RoomifyApp());
}

/* ==========================================================================
   THEME CONFIGURATION & ENTRY POINT
   ========================================================================== */

class RoomifyApp extends StatefulWidget {
  const RoomifyApp({Key? key}) : super(key: key);

  @override
  State<RoomifyApp> createState() => _RoomifyAppState();
}

class _RoomifyAppState extends State<RoomifyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Roomify',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      // Elegant Cream Light Mode Theme
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.amber,
        scaffoldBackgroundColor: const Color(0xFFFAF6F0),
        cardColor: Colors.white,
        dividerColor: const Color(0xFFE6DFD5),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            fontFamily: 'Outfit',
            fontWeight: FontWeight.bold,
            color: Color(0xFF3C3630),
          ),
          bodyLarge: TextStyle(fontFamily: 'Inter', color: Color(0xFF5E544A)),
          bodyMedium: TextStyle(fontFamily: 'Inter', color: Color(0xFF8E8275)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF3ECE2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 2),
          ),
        ),
      ),
      // Futuristic Dark Mode Theme
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFF070913),
        cardColor: const Color(0xFF0D1020),
        dividerColor: const Color(0xFF27272A),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            fontFamily: 'Outfit',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          bodyLarge: TextStyle(fontFamily: 'Inter', color: Color(0xFFF3F4F6)),
          bodyMedium: TextStyle(fontFamily: 'Inter', color: Color(0xFF9CA3AF)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF141932),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.indigo, width: 2),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

/* ==========================================================================
   APP SPLASH SCREEN (APP OPENING ANIMATION)
   ========================================================================== */

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _controller.forward();

    // Navigate to LoginScreen after 2.5 seconds with a smooth transition
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                LoginScreen(
                  toggleTheme: () {},
                  isDark: Theme.of(context).brightness == Brightness.dark,
                ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  var fade = FadeTransition(opacity: animation, child: child);
                  return ScaleTransition(
                    scale: Tween<double>(begin: 0.96, end: 1.0).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeInOut,
                      ),
                    ),
                    child: fade,
                  );
                },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF070913)
          : const Color(0xFFFAF6F0),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Opacity(
                      opacity: _fadeAnimation.value,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF6366F1,
                              ).withOpacity(isDark ? 0.4 : 0.25),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.home_work_rounded,
                          color: Colors.white,
                          size: 46,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnimation.value,
                    child: Column(
                      children: [
                        Text(
                          'Roomify',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF3C3630),
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Unified Smart Room Portal',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            color: isDark
                                ? const Color(0xFF9CA3AF)
                                : const Color(0xFF8E8275),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 48),
              // Subtly animated loading linear bar at bottom
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnimation.value,
                    child: SizedBox(
                      width: 140,
                      height: 4,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          backgroundColor: isDark
                              ? Colors.white.withOpacity(0.08)
                              : Colors.black.withOpacity(0.05),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF6366F1),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ==========================================================================
   MOCK SYSTEM DATABASE & STATE
   ========================================================================== */

class MemberModel {
  String id;
  String fullname;
  String mobile;
  String fatherMobile;
  String aadhar;
  String email;
  String address;
  double deposit;
  String joindate;
  String status;
  String username;
  String password;
  String roomNumber;
  String avatarUrl;
  String aadharDocName;
  String aadharDocData;
  List<Map<String, dynamic>> rentHistory;
  List<Map<String, dynamic>> billHistory;

  MemberModel({
    required this.id,
    required this.fullname,
    required this.mobile,
    required this.fatherMobile,
    required this.aadhar,
    required this.email,
    required this.address,
    required this.deposit,
    required this.joindate,
    this.status = 'pending',
    this.username = '',
    this.password = '',
    this.roomNumber = '',
    this.avatarUrl = '',
    this.aadharDocName = 'Aadhaar_Document.pdf',
    this.aadharDocData = '',
    List<Map<String, dynamic>>? rentHistory,
    List<Map<String, dynamic>>? billHistory,
  }) : this.rentHistory = rentHistory ?? [],
       this.billHistory = billHistory ?? [];

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    return MemberModel(
      id: json['id']?.toString() ?? '',
      fullname: json['fullname']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      fatherMobile: json['fatherMobile']?.toString() ?? '',
      aadhar: json['aadhar']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      deposit: (json['deposit'] as num?)?.toDouble() ?? 0,
      joindate: json['joindate']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      username: json['username']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      roomNumber: json['roomNumber']?.toString() ?? '',
      avatarUrl: json['avatarUrl']?.toString() ?? '',
      aadharDocName: json['aadharDocName']?.toString() ?? 'Aadhaar_Document.pdf',
      aadharDocData: json['aadharDocData']?.toString() ?? '',
      rentHistory: List<Map<String, dynamic>>.from(json['rentHistory'] ?? const []),
      billHistory: List<Map<String, dynamic>>.from(json['billHistory'] ?? const []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullname': fullname,
      'mobile': mobile,
      'fatherMobile': fatherMobile,
      'aadhar': aadhar,
      'email': email,
      'address': address,
      'deposit': deposit,
      'joindate': joindate,
      'status': status,
      'username': username,
      'password': password,
      'roomNumber': roomNumber,
      'avatarUrl': avatarUrl,
      'aadharDocName': aadharDocName,
      'aadharDocData': aadharDocData,
      'rentHistory': rentHistory,
      'billHistory': billHistory,
    };
  }
}

// Global In-Memory Simulated Database
List<MemberModel> pendingRequests = [];
List<MemberModel> activeMembers = [];

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String timestamp;
  final String type;
  bool read;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.type,
    this.read = false,
  });
}

class BillModel {
  final String id;
  final String month;
  final double amount;
  final String docName;
  final String docData;
  final String timestamp;
  String status; // 'pending', 'paid'

  BillModel({
    required this.id,
    required this.month,
    required this.amount,
    required this.docName,
    required this.docData,
    required this.timestamp,
    this.status = 'pending',
  });

  factory BillModel.fromJson(Map<String, dynamic> json) {
    return BillModel(
      id: json['id']?.toString() ?? '',
      month: json['month']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      docName: json['docName']?.toString() ?? '',
      docData: json['docData']?.toString() ?? '',
      timestamp: json['timestamp']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'month': month,
      'amount': amount,
      'docName': docName,
      'docData': docData,
      'timestamp': timestamp,
      'status': status,
    };
  }
}

// Global In-Memory Lists for Notifications and Bills
List<NotificationModel> globalNotifications = [];

List<BillModel> globalBills = [];

final ValueNotifier<int> notificationCountNotifier = ValueNotifier<int>(0);

String adminUsername = 'admin';
String adminPassword = 'admin';
String adminMobile = '9999999999';

class RoomifyApi {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  static Future<dynamic> _request(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 8);
    try {
      final uri = Uri.parse('$baseUrl$path');
      final request = await client.openUrl(method, uri);
      request.headers.contentType = ContentType.json;
      if (body != null) {
        request.write(jsonEncode(body));
      }
      final response = await request.close();
      final text = await utf8.decoder.bind(response).join();
      final payload = text.isEmpty ? <String, dynamic>{} : jsonDecode(text);
      if (response.statusCode >= 400) {
        throw Exception(payload['error']?.toString() ?? 'Server error');
      }
      return payload;
    } finally {
      client.close(force: true);
    }
  }

  static Future<void> loadState() async {
    final data = await _request('GET', '/admin/state') as Map<String, dynamic>;
    final admin = data['admin'] as Map<String, dynamic>?;
    if (admin != null) {
      adminUsername = admin['username']?.toString() ?? adminUsername;
      adminPassword = admin['password']?.toString() ?? adminPassword;
      adminMobile = admin['mobile']?.toString() ?? adminMobile;
    }
    pendingRequests = (data['pendingRequests'] as List? ?? [])
        .map((item) => MemberModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    activeMembers = (data['activeMembers'] as List? ?? [])
        .map((item) => MemberModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    globalBills = (data['bills'] as List? ?? [])
        .map((item) => BillModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    globalNotifications = (data['notifications'] as List? ?? [])
        .map(
          (item) {
            final map = Map<String, dynamic>.from(item);
            return NotificationModel(
              id: map['id']?.toString() ?? '',
              title: map['title']?.toString() ?? '',
              body: map['body']?.toString() ?? '',
              timestamp: map['created_at']?.toString() ?? '',
              type: map['type']?.toString() ?? 'system',
              read: map['read'] == 1,
            );
          },
        )
        .toList();
    notificationCountNotifier.value = globalNotifications.where((n) => !n.read).length;
  }

  static Future<Map<String, dynamic>> login(String username, String password) async {
    return Map<String, dynamic>.from(
      await _request('POST', '/auth/login', {'username': username, 'password': password}),
    );
  }

  static Future<Map<String, dynamic>> checkMobile(String mobile) async {
    return Map<String, dynamic>.from(
      await _request('POST', '/auth/mobile', {'mobile': mobile}),
    );
  }

  static Future<void> createRequest(MemberModel member) async {
    await _request('POST', '/requests', member.toJson());
    await loadState();
  }

  static Future<void> updateAdminSettings(String username, String password, String mobile) async {
    await _request('POST', '/admin/settings', {
      'username': username,
      'password': password,
      'mobile': mobile,
    });
    await loadState();
  }

  static Future<void> approveRequest(String id) async {
    await _request('POST', '/admin/requests/$id/approve');
    await loadState();
  }

  static Future<void> rejectRequest(String id) async {
    await _request('POST', '/admin/requests/$id/reject');
    await loadState();
  }

  static Future<void> setMemberStatus(String id, String status) async {
    await _request('POST', '/admin/members/$id/status', {'status': status});
    await loadState();
  }

  static Future<void> createBill(BillModel bill) async {
    await _request('POST', '/admin/bills', bill.toJson());
    await loadState();
  }

  static Future<void> deleteBill(String id) async {
    await _request('DELETE', '/admin/bills/$id');
    await loadState();
  }

  static Future<void> payBill(String memberId, String billId) async {
    await _request('POST', '/members/$memberId/bills/$billId/pay');
    await loadState();
  }
}

void dispatchFlutterNotification(String title, String body, String type) {
  globalNotifications.insert(
    0,
    NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      timestamp:
          '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}, ${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second}',
      type: type,
      read: false,
    ),
  );
  notificationCountNotifier.value = globalNotifications
      .where((n) => !n.read)
      .length;
}

/* ==========================================================================
   AADHAR PHONE AUTO-FORMATTER INPUT FILTER
   ========================================================================== */

class AadharInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Remove all non-digits
    final text = newValue.text.replaceAll(RegExp(r'\D'), '');

    // Limit to 12 digits max
    final cleanText = text.substring(0, text.length > 12 ? 12 : text.length);

    var formatted = '';
    for (var i = 0; i < cleanText.length; i++) {
      if (i > 0 && i % 4 == 0) {
        formatted += '-'; // insert hyphen every 4 digits
      }
      formatted += cleanText[i];
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/* ==========================================================================
   VIEW 1: UNIFIED LOGIN SCREEN
   ========================================================================== */

class LoginScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDark;
  const LoginScreen({Key? key, required this.toggleTheme, required this.isDark})
    : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _mobileController = TextEditingController();
  final _otpController = TextEditingController();
  String? _errorMessage;
  bool _obscurePassword = true;
  bool _useOtpLogin = false;
  bool _otpSent = false;
  bool _isLoading = false;
  String? _simulatedOtp;
  String? _otpLoginRole;
  MemberModel? _otpLoginMember;

  @override
  void initState() {
    super.initState();
    RoomifyApi.loadState().then((_) {
      if (mounted) setState(() {});
    }).catchError((_) {});
  }

  Future<void> _sendSimulatedOtp() async {
    setState(() {
      _errorMessage = null;
    });
    final mob = _mobileController.text.trim();
    if (mob.length != 10) {
      setState(() {
        _errorMessage = '❌ Mobile number must be exactly 10 digits.';
      });
      return;
    }

    Map<String, dynamic> loginData;
    try {
      setState(() => _isLoading = true);
      loginData = await RoomifyApi.checkMobile(mob);
    } catch (error) {
      setState(() {
        _errorMessage = '❌ ${error.toString().replaceFirst('Exception: ', '')}';
        _isLoading = false;
      });
      return;
    }

    // Generate simulated OTP
    final randOtp = '${1000 + DateTime.now().millisecond % 9000}';
    setState(() {
      _simulatedOtp = randOtp;
      _otpSent = true;
      _otpLoginRole = loginData['role']?.toString();
      _otpLoginMember = loginData['member'] == null
          ? null
          : MemberModel.fromJson(Map<String, dynamic>.from(loginData['member']));
      _isLoading = false;
    });

    // Show simulated OTP dialog popup immediately
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.sms, color: Color(0xFF6366F1)),
            SizedBox(width: 8),
            Text('SMS Simulator'),
          ],
        ),
        content: Text(
          'Simulated SMS sent to $mob:\n\n"$randOtp is your Roomify verification OTP code."',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'OK',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _handleOtpLogin() {
    final mob = _mobileController.text.trim();
    final entered = _otpController.text.trim();
    setState(() {
      _errorMessage = null;
    });

    if (entered != _simulatedOtp) {
      setState(() {
        _errorMessage = '❌ Invalid OTP code. Please try again.';
      });
      return;
    }

    if (_otpLoginRole == 'admin') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AdminDashboardScreen(
            toggleTheme: widget.toggleTheme,
            isDark: widget.isDark,
          ),
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🔓 Admin Access Granted via OTP')),
      );
      // Reset state on success
      setState(() {
        _otpSent = false;
        _simulatedOtp = null;
        _mobileController.clear();
        _otpController.clear();
      });
      return;
    }

    final matchedMember = _otpLoginMember;

    if (matchedMember != null && matchedMember.id.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MemberDashboardScreen(
            member: matchedMember,
            toggleTheme: widget.toggleTheme,
            isDark: widget.isDark,
          ),
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('🔓 Welcome back, ${matchedMember.fullname}!')),
      );
      // Reset state on success
      setState(() {
        _otpSent = false;
        _simulatedOtp = null;
        _mobileController.clear();
        _otpController.clear();
      });
    }
  }

  Future<void> _handleLogin() async {
    setState(() {
      _errorMessage = null;
    });

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    Map<String, dynamic> loginData;
    try {
      setState(() => _isLoading = true);
      loginData = await RoomifyApi.login(username, password);
      await RoomifyApi.loadState();
    } catch (error) {
      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
      return;
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (loginData['role'] == 'admin') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AdminDashboardScreen(
            toggleTheme: widget.toggleTheme,
            isDark: widget.isDark,
          ),
        ),
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('🔓 Admin Access Granted')));
      return;
    }

    final matchedMember = loginData['member'] == null
        ? null
        : MemberModel.fromJson(Map<String, dynamic>.from(loginData['member']));

    if (matchedMember != null && matchedMember.id.isNotEmpty) {
      if (matchedMember.status == 'deactivated') {
        setState(() {
          _errorMessage =
              '❌ Account has been deactivated. Please contact the administrator.';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '⚠️ This account has been deactivated. Please contact admin.',
            ),
          ),
        );
        return;
      }
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MemberDashboardScreen(
            member: matchedMember,
            toggleTheme: widget.toggleTheme,
            isDark: widget.isDark,
          ),
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('🔓 Welcome back, ${matchedMember.fullname}!')),
      );
      return;
    }

    setState(() => _errorMessage = 'Invalid username or password credentials.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.home_work_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Roomify',
                style: theme.textTheme.titleLarge?.copyWith(fontSize: 28),
              ),
              Text(
                'Unified Smart Room Portal',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 40),
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ),
              // Tab Switcher Selector
              Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[900] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _useOtpLogin = false;
                          _errorMessage = null;
                        }),
                        child: Container(
                          decoration: BoxDecoration(
                            color: !_useOtpLogin
                                ? (isDark ? Colors.indigo[900] : Colors.white)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          child: Text(
                            'Password Login',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: !_useOtpLogin
                                  ? const Color(0xFF6366F1)
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _useOtpLogin = true;
                          _errorMessage = null;
                        }),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _useOtpLogin
                                ? (isDark ? Colors.indigo[900] : Colors.white)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          child: Text(
                            'Mobile & OTP',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _useOtpLogin
                                  ? const Color(0xFF6366F1)
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (!_useOtpLogin) ...[
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username / Admin ID',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required field' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required field' : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: const Color(0xFF6366F1),
                    ),
                    onPressed: _isLoading ? null : _handleLogin,
                    child: Text(
                      _isLoading ? 'Connecting...' : 'Sign In',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ] else ...[
                TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  enabled: !_otpSent,
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    prefixIcon: Icon(Icons.phone),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 16),
                if (_otpSent) ...[
                  TextFormField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    decoration: const InputDecoration(
                      labelText: 'Enter 4-digit OTP',
                      prefixIcon: Icon(Icons.sms),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: Colors.green,
                      ),
                      onPressed: _handleOtpLogin,
                      child: const Text(
                        'Verify & Login',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _otpSent = false;
                        _simulatedOtp = null;
                        _otpController.clear();
                      });
                    },
                    child: const Text(
                      'Change Mobile Number',
                      style: TextStyle(color: Color(0xFF6366F1)),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: const Color(0xFF6366F1),
                      ),
                      onPressed: _isLoading ? null : _sendSimulatedOtp,
                      child: const Text(
                        'Send Simulated OTP',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('New room member? ', style: theme.textTheme.bodyMedium),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SignUpStep1Screen(
                            toggleTheme: widget.toggleTheme,
                            isDark: widget.isDark,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'Register Here',
                      style: TextStyle(
                        color: Color(0xFF6366F1),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ==========================================================================
   VIEW 2: MEMBER REGISTRATION - STEP 1 (Basic Details)
   ========================================================================== */

class SignUpStep1Screen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDark;
  const SignUpStep1Screen({
    Key? key,
    required this.toggleTheme,
    required this.isDark,
  }) : super(key: key);

  @override
  State<SignUpStep1Screen> createState() => _SignUpStep1ScreenState();
}

class _SignUpStep1ScreenState extends State<SignUpStep1Screen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _fatherMobileCtrl = TextEditingController();
  final _aadharCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  String _aadharDocName = '';
  String _aadharDocData = '';

  void _proceedToStep2() {
    if (_aadharDocName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Please attach your Aadhaar Card Document first!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    if (_formKey.currentState!.validate()) {
      final tempMember = MemberModel(
        id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
        fullname: _nameCtrl.text.trim(),
        mobile: _mobileCtrl.text.trim(),
        fatherMobile: _fatherMobileCtrl.text.trim(),
        aadhar: _aadharCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        deposit: 0,
        joindate: '',
        aadharDocName: _aadharDocName,
        aadharDocData: _aadharDocData,
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SignUpStep2Screen(
            tempMember: tempMember,
            toggleTheme: widget.toggleTheme,
            isDark: widget.isDark,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sign Up (Step 1 of 2)',
          style: TextStyle(fontFamily: 'Outfit'),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: theme.iconTheme,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                ],
                decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Full Name (Letters Only) ',
                      style: TextStyle(
                        color: theme.textTheme.bodyMedium?.color ?? Colors.grey,
                        fontFamily: 'Outfit',
                      ),
                      children: const [
                        TextSpan(
                          text: '*',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty)
                    return 'Full Name is required';
                  if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(val))
                    return 'Letters and spaces only';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _mobileCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Mobile Number (10 Digits) ',
                      style: TextStyle(
                        color: theme.textTheme.bodyMedium?.color ?? Colors.grey,
                        fontFamily: 'Outfit',
                      ),
                      children: const [
                        TextSpan(
                          text: '*',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Mobile is required';
                  if (val.length != 10) return 'Exactly 10 digits required';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fatherMobileCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: "Father's Mobile No (Alternate) ",
                      style: TextStyle(
                        color: theme.textTheme.bodyMedium?.color ?? Colors.grey,
                        fontFamily: 'Outfit',
                      ),
                      children: const [
                        TextSpan(
                          text: '*',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty)
                    return "Father's Mobile is required";
                  if (val.length != 10) return 'Exactly 10 digits required';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _aadharCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [AadharInputFormatter()],
                decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Aadhar Number (xxxx-xxxx-xxxx) ',
                      style: TextStyle(
                        color: theme.textTheme.bodyMedium?.color ?? Colors.grey,
                        fontFamily: 'Outfit',
                      ),
                      children: const [
                        TextSpan(
                          text: '*',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Aadhar is required';
                  if (!RegExp(r'^\d{4}-\d{4}-\d{4}$').hasMatch(val))
                    return 'Must match xxxx-xxxx-xxxx format';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address (Optional)',
                ),
                validator: (val) {
                  if (val != null &&
                      val.isNotEmpty &&
                      !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(val)) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Permanent Address ',
                      style: TextStyle(
                        color: theme.textTheme.bodyMedium?.color ?? Colors.grey,
                        fontFamily: 'Outfit',
                      ),
                      children: const [
                        TextSpan(
                          text: '*',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Address is required';
                  if (val.length < 5) return 'Minimum 5 characters required';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickSimulatedDocument,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 18,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: theme.cardColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _aadharDocName.isNotEmpty
                          ? const Color(0xFF10B981)
                          : theme.dividerColor,
                      style: BorderStyle.solid,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _aadharDocName.isNotEmpty
                              ? const Color(0xFF10B981).withOpacity(0.1)
                              : theme.primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _aadharDocName.isNotEmpty
                              ? Icons.check_circle
                              : Icons.cloud_upload_rounded,
                          color: _aadharDocName.isNotEmpty
                              ? const Color(0xFF10B981)
                              : theme.primaryColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                text: _aadharDocName.isNotEmpty
                                    ? 'Aadhaar Card Attached'
                                    : 'Attach Aadhaar Card Document ',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _aadharDocName.isNotEmpty
                                      ? const Color(0xFF10B981)
                                      : theme.textTheme.bodyLarge?.color,
                                  fontSize: 14,
                                  fontFamily: 'Outfit',
                                ),
                                children: [
                                  if (_aadharDocName.isEmpty)
                                    const TextSpan(
                                      text: '*',
                                      style: TextStyle(
                                        color: Colors.redAccent,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              _aadharDocName.isNotEmpty
                                  ? _aadharDocName
                                  : 'Tap to choose image/PDF',
                              style: TextStyle(
                                color: theme.textTheme.bodyMedium?.color
                                    ?.withOpacity(0.7),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_aadharDocName.isNotEmpty)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_rounded,
                            color: Colors.redAccent,
                          ),
                          onPressed: () {
                            setState(() {
                              _aadharDocName = '';
                              _aadharDocData = '';
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: const Color(0xFF6366F1),
                  ),
                  onPressed: _proceedToStep2,
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pickSimulatedDocument() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Simulated Document Attachment Picker',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Outfit',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose a mock Aadhaar document to attach to your room request.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.picture_as_pdf, color: Colors.blue),
                ),
                title: const Text('aadhar_card_scan.pdf'),
                subtitle: const Text('PDF Document • 1.2 MB'),
                onTap: () {
                  setState(() {
                    _aadharDocName = 'aadhar_card_scan.pdf';
                    _aadharDocData = 'pdf_data_url';
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('📄 Attached aadhar_card_scan.pdf'),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.image, color: Colors.orange),
                ),
                title: const Text('aadhar_front_photo.png'),
                subtitle: const Text('Image PNG • 840 KB'),
                onTap: () {
                  setState(() {
                    _aadharDocName = 'aadhar_front_photo.png';
                    _aadharDocData = 'image_data_url';
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('📸 Attached aadhar_front_photo.png'),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

/* ==========================================================================
   VIEW 3: MEMBER REGISTRATION - STEP 2 (Financial Info)
   ========================================================================== */

class SignUpStep2Screen extends StatefulWidget {
  final MemberModel tempMember;
  final VoidCallback toggleTheme;
  final bool isDark;
  const SignUpStep2Screen({
    Key? key,
    required this.tempMember,
    required this.toggleTheme,
    required this.isDark,
  }) : super(key: key);

  @override
  State<SignUpStep2Screen> createState() => _SignUpStep2ScreenState();
}

class _SignUpStep2ScreenState extends State<SignUpStep2Screen> {
  final _formKey = GlobalKey<FormState>();
  final _depositCtrl = TextEditingController();
  final _joinDateCtrl = TextEditingController();
  bool _agreed = false;
  bool _isSubmitting = false;

  Future<void> _selectJoinDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDatePickerMode: DatePickerMode.year,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: const Color(0xFF6366F1), // indigo matching the theme
              onPrimary: Colors.white,
              surface: Theme.of(context).cardColor,
              onSurface:
                  Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final formatted =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}";
      setState(() {
        _joinDateCtrl.text = formatted;
      });
    }
  }

  Future<void> _submitApplication() async {
    if (_formKey.currentState!.validate() && _agreed) {
      widget.tempMember.deposit = double.parse(_depositCtrl.text);
      widget.tempMember.joindate = _joinDateCtrl.text;

      try {
        setState(() => _isSubmitting = true);
        await RoomifyApi.createRequest(widget.tempMember);
        dispatchFlutterNotification(
          '👤 New Registration Request',
          '${widget.tempMember.fullname} requested registration for ${widget.tempMember.joindate}.',
          'request',
        );
      } catch (error) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Server error: ${error.toString().replaceFirst('Exception: ', '')}')),
        );
        return;
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => PendingReviewScreen(
            request: widget.tempMember,
            toggleTheme: widget.toggleTheme,
            isDark: widget.isDark,
          ),
        ),
        (route) => route.isFirst,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('📢 Signup request uploaded to server!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sign Up (Step 2 of 2)',
          style: TextStyle(fontFamily: 'Outfit'),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: theme.iconTheme,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _depositCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Security Deposit Paid (₹) ',
                      style: TextStyle(
                        color: theme.textTheme.bodyMedium?.color ?? Colors.grey,
                        fontFamily: 'Outfit',
                      ),
                      children: const [
                        TextSpan(
                          text: '*',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Deposit is required';
                  if (double.tryParse(val) == null || double.parse(val) < 0)
                    return 'Enter a valid amount';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _joinDateCtrl,
                readOnly: true,
                onTap: () => _selectJoinDate(context),
                decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Month of Joining ',
                      style: TextStyle(
                        color: theme.textTheme.bodyMedium?.color ?? Colors.grey,
                        fontFamily: 'Outfit',
                      ),
                      children: const [
                        TextSpan(
                          text: '*',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                validator: (val) => val == null || val.isEmpty
                    ? 'Joining month is required'
                    : null,
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _agreed,
                    onChanged: (val) => setState(() => _agreed = val ?? false),
                  ),
                  const Expanded(
                    child: Text(
                      'I certify that all the provided personal, financial, and contact information is accurate and true.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: const Color(0xFF6366F1),
                  ),
                  onPressed: _agreed && !_isSubmitting ? _submitApplication : null,
                  child: Text(
                    _isSubmitting ? 'Submitting...' : 'Submit Application',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ==========================================================================
   VIEW 4: APPLICATION PENDING REVIEW SCREEN
   ========================================================================== */

class PendingReviewScreen extends StatelessWidget {
  final MemberModel request;
  final VoidCallback toggleTheme;
  final bool isDark;
  const PendingReviewScreen({
    Key? key,
    required this.request,
    required this.toggleTheme,
    required this.isDark,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.hourglass_empty_rounded,
                size: 70,
                color: Colors.amber,
              ),
              const SizedBox(height: 16),
              Text(
                'Application Submitted',
                style: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your room registration has been successfully submitted. Please wait for administrative approval to gain portal access.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 30),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('Applicant'),
                        subtitle: Text(request.fullname),
                      ),
                      const Divider(),
                      ListTile(
                        title: const Text('Mobile Contact'),
                        subtitle: Text(request.mobile),
                      ),
                      const Divider(),
                      ListTile(
                        title: const Text("Father's Mobile"),
                        subtitle: Text(request.fatherMobile),
                      ),
                      const Divider(),
                      ListTile(
                        title: const Text('Security Deposit'),
                        subtitle: Text('₹${request.deposit}'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () =>
                      Navigator.popUntil(context, (route) => route.isFirst),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  label: const Text(
                    'Return to Login',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ==========================================================================
   VIEW 5: ADMIN DASHBOARD SECURE PANEL
   ========================================================================== */

class AdminDashboardScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDark;
  const AdminDashboardScreen({
    Key? key,
    required this.toggleTheme,
    required this.isDark,
  }) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    RoomifyApi.loadState().then((_) {
      if (mounted) setState(() {});
    }).catchError((_) {});
  }

  String _calculateOldestMemberName() {
    final approved = activeMembers
        .where((m) => m.status == 'approved')
        .toList();
    if (approved.isEmpty) return 'N/A';
    approved.sort((a, b) => a.joindate.compareTo(b.joindate));
    return approved.first.fullname.split(' ')[0]; // first name
  }

  Future<void> _confirmAdminLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Yes, log out'),
          ),
        ],
      ),
    );

    if (shouldLogout == true && mounted) {
      Navigator.of(this.context).popUntil((route) => route.isFirst);
    }
  }

  void _showAdminProfileDialog(BuildContext context) {
    final userCtrl = TextEditingController(text: adminUsername);
    final passCtrl = TextEditingController(text: adminPassword);
    final mobCtrl = TextEditingController(text: adminMobile);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final cardBg = isDark
            ? const Color(0xFF0D1020)
            : const Color(0xFFFDFBF7);
        final borderCol = isDark
            ? const Color(0xFF141932)
            : const Color(0xFFE6DFD5);
        final titleCol = isDark ? Colors.white : const Color(0xFF3C3630);

        return Dialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: borderCol),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Change Admin Settings',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          color: titleCol,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: titleCol.withOpacity(0.6),
                          size: 20,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: userCtrl,
                    style: TextStyle(color: titleCol),
                    decoration: InputDecoration(
                      labelText: 'Admin Username',
                      labelStyle: TextStyle(color: titleCol.withOpacity(0.7)),
                      prefixIcon: Icon(
                        Icons.person,
                        color: titleCol.withOpacity(0.6),
                      ),
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required field' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: passCtrl,
                    obscureText: true,
                    style: TextStyle(color: titleCol),
                    decoration: InputDecoration(
                      labelText: 'Admin Password',
                      labelStyle: TextStyle(color: titleCol.withOpacity(0.7)),
                      prefixIcon: Icon(
                        Icons.lock,
                        color: titleCol.withOpacity(0.6),
                      ),
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required field' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: mobCtrl,
                    style: TextStyle(color: titleCol),
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: InputDecoration(
                      labelText: 'Admin Mobile (for OTP login)',
                      counterText: '',
                      labelStyle: TextStyle(color: titleCol.withOpacity(0.7)),
                      prefixIcon: Icon(
                        Icons.phone,
                        color: titleCol.withOpacity(0.6),
                      ),
                    ),
                    validator: (val) => val == null || val.length != 10
                        ? 'Must be exactly 10 digits'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: const Color(0xFF8B5CF6),
                      ),
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          try {
                            await RoomifyApi.updateAdminSettings(
                              userCtrl.text.trim(),
                              passCtrl.text.trim(),
                              mobCtrl.text.trim(),
                            );
                          } catch (error) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Server error: ${error.toString().replaceFirst('Exception: ', '')}')),
                            );
                            return;
                          }
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                '👑 Admin credentials and mobile updated successfully!',
                              ),
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'Update Settings',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _viewAadharDocDialog(BuildContext context, MemberModel req) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF0D1020),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF141932)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'AADHAAR DOCUMENT VIEW',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        color: Colors.indigoAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white70,
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(color: Color(0xFF141932)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF070913),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF10B981),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: const Color(0xFF141932),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 30,
                              color: Colors.white54,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  req.fullname,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Unique Identification Authority of India',
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 8,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  'Aadhar No: ${req.aadhar}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Government of India',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                          Row(
                            children: const [
                              Icon(
                                Icons.verified,
                                color: Color(0xFF10B981),
                                size: 12,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'VERIFIED STATUS',
                                style: TextStyle(
                                  color: Color(0xFF10B981),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'File name: ${req.aadharDocName}',
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
                const Text(
                  'File format: PDF/Image Scan (Verified)',
                  style: TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _viewNotificationsDialog(BuildContext context) {
    // Mark all as read
    for (var n in globalNotifications) {
      n.read = true;
    }
    notificationCountNotifier.value = 0;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final theme = Theme.of(context);
            final isDark = theme.brightness == Brightness.dark;
            final cardBg = isDark
                ? const Color(0xFF0D1020)
                : const Color(0xFFFDFBF7);
            final borderCol = isDark
                ? const Color(0xFF141932)
                : const Color(0xFFE6DFD5);
            final titleCol = isDark ? Colors.white : const Color(0xFF3C3630);

            return Dialog(
              backgroundColor: cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: borderCol),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'SYSTEM NOTIFICATIONS',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            color: isDark
                                ? Colors.indigoAccent
                                : const Color(0xFF8B5CF6),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.close,
                            color: isDark
                                ? Colors.white70
                                : const Color(0xFF8E8275),
                            size: 20,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    globalNotifications.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24.0),
                            child: Center(
                              child: Text(
                                'No notifications yet.',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white54
                                      : const Color(0xFF8E8275),
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          )
                        : SizedBox(
                            height: 250,
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: globalNotifications.length,
                              itemBuilder: (context, index) {
                                final notif = globalNotifications[index];
                                IconData icon = Icons.notifications;
                                Color iconColor = Colors.grey;
                                if (notif.type == 'request') {
                                  icon = Icons.folder_shared;
                                  iconColor = Colors.orange;
                                } else if (notif.type == 'bill') {
                                  icon = Icons.flash_on;
                                  iconColor = Colors.yellow;
                                } else if (notif.type == 'status') {
                                  icon = Icons.check_circle;
                                  iconColor = Colors.green;
                                } else if (notif.type == 'deactivate') {
                                  icon = Icons.block;
                                  iconColor = Colors.red;
                                }

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF070913)
                                        : const Color(0xFFFAF6EE),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: borderCol),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(icon, color: iconColor, size: 16),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              notif.title,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                                color: titleCol,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              notif.body,
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: isDark
                                                    ? Colors.white70
                                                    : const Color(0xFF5C564F),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              notif.timestamp,
                                              style: const TextStyle(
                                                fontSize: 8,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            globalNotifications.clear();
                          });
                          notificationCountNotifier.value = 0;
                        },
                        child: const Text(
                          'Clear All',
                          style: TextStyle(color: Colors.red, fontSize: 11),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  final TextEditingController _billMonthController = TextEditingController(
    text: 'June 2026',
  );
  final TextEditingController _billAmountController = TextEditingController();
  String _attachedProofName = 'No proof attached';
  String _attachedProofData = '';

  Widget _buildIssueBillWidget(BuildContext context, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF0D1020) : const Color(0xFFFDFBF7);
    final borderCol = isDark
        ? const Color(0xFF141932)
        : const Color(0xFFE6DFD5);
    final titleCol = isDark ? Colors.white : const Color(0xFF3C3630);

    return StatefulBuilder(
      builder: (context, setState) {
        return Card(
          color: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: borderCol),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.flash_on, color: Colors.amber, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Issue Utility Light Bill',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: titleCol,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Generate utility bill notification for all approved members with an attached receipt photo/doc.',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Billing Month',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 38,
                            child: TextField(
                              controller: _billMonthController,
                              style: TextStyle(fontSize: 11, color: titleCol),
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                hintText: 'e.g. June 2026',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Amount (₹)',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 38,
                            child: TextField(
                              controller: _billAmountController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(fontSize: 11, color: titleCol),
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                hintText: 'e.g. 750',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Bill Document / Photo',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _attachedProofName = 'Electricity_Receipt_June.png';
                          _attachedProofData = 'data:image/png;base64,';
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Mock receipt document attached successfully!',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.attach_file,
                        size: 12,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Attach Proof',
                        style: TextStyle(fontSize: 10, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B5CF6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _attachedProofName,
                        style: TextStyle(
                          fontSize: 10,
                          color: _attachedProofName == 'No proof attached'
                              ? Colors.grey
                              : Colors.green,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () async {
                      final monthVal = _billMonthController.text.trim();
                      final amountVal = _billAmountController.text.trim();
                      if (monthVal.isEmpty || amountVal.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please enter a billing month and amount.',
                            ),
                          ),
                        );
                        return;
                      }

                      final double amount = double.tryParse(amountVal) ?? 0;
                      if (amount <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Amount must be positive.'),
                          ),
                        );
                        return;
                      }

                      final bill = BillModel(
                        id: 'bill_${DateTime.now().millisecondsSinceEpoch}',
                        month: monthVal,
                        amount: amount,
                        docName: _attachedProofName == 'No proof attached'
                            ? 'Electricity_Receipt_$monthVal.png'
                            : _attachedProofName,
                        docData: _attachedProofData,
                        timestamp: DateTime.now().toString(),
                      );
                      try {
                        await RoomifyApi.createBill(bill);
                        if (mounted) this.setState(() {});
                      } catch (error) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Server error: ${error.toString().replaceFirst('Exception: ', '')}')),
                        );
                        return;
                      }

                      // Notify members
                      dispatchFlutterNotification(
                        '⚡ Utility Bill Generated',
                        'Electricity bill of ₹$amountVal has been issued for $monthVal.',
                        'bill',
                      );

                      // Reset fields
                      setState(() {
                        _billAmountController.clear();
                        _attachedProofName = 'No proof attached';
                        _attachedProofData = '';
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '⚡ Electricity bill issued for $monthVal!',
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigoAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Generate & Notify Members',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGeneratedBillsWidget(BuildContext context, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF0D1020) : const Color(0xFFFDFBF7);
    final borderCol = isDark
        ? const Color(0xFF141932)
        : const Color(0xFFE6DFD5);
    final titleCol = isDark ? Colors.white : const Color(0xFF3C3630);

    return Card(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderCol),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.receipt_long,
                  color: Colors.indigoAccent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Generated Light Bills',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: titleCol,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Review or delete utility light bills issued to members.',
              style: TextStyle(fontSize: 10, color: Colors.grey, height: 1.3),
            ),
            const SizedBox(height: 12),
            if (globalBills.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Text(
                    'No light bills generated yet.',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              )
            else
              ...globalBills.map((bill) {
                final isPaid = bill.status == 'paid';
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF141932)
                        : const Color(0xFFF3ECE2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderCol),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  bill.month,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: titleCol,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  bill.docName,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 10,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '₹${bill.amount.toInt()}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isPaid ? titleCol : Colors.redAccent,
                                ),
                              ),
                              Text(
                                isPaid ? 'Paid' : 'Pending',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isPaid
                                      ? Colors.green
                                      : Colors.redAccent,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () =>
                                _viewAdminBillDialog(context, bill),
                            icon: const Icon(Icons.visibility, size: 14),
                            label: const Text(
                              'View',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                          const SizedBox(width: 6),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.redAccent),
                            ),
                            onPressed: () => _confirmDeleteBill(context, bill),
                            icon: const Icon(
                              Icons.delete_rounded,
                              size: 14,
                              color: Colors.redAccent,
                            ),
                            label: const Text(
                              'Delete',
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  void _viewAdminBillDialog(BuildContext context, BillModel bill) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(bill.month),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Amount: ₹${bill.amount.toInt()}'),
            Text('Status: ${bill.status == 'paid' ? 'Paid' : 'Pending'}'),
            Text('Document: ${bill.docName}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteBill(BuildContext context, BillModel bill) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete light bill?'),
        content: Text(
          'Delete the ${bill.month} light bill of ₹${bill.amount.toInt()}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Yes, delete',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete == true && mounted) {
      try {
        await RoomifyApi.deleteBill(bill.id);
        if (!mounted) return;
        setState(() {});
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(this.context).showSnackBar(
          SnackBar(content: Text('Server error: ${error.toString().replaceFirst('Exception: ', '')}')),
        );
        return;
      }
      dispatchFlutterNotification(
        'Utility Bill Deleted',
        '${bill.month} light bill was removed by admin.',
        'status',
      );
      ScaffoldMessenger.of(this.context).showSnackBar(
        SnackBar(content: Text('${bill.month} light bill deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final approvedCount = activeMembers
        .where((m) => m.status == 'approved')
        .length;
    final deactivatedCount = activeMembers
        .where((m) => m.status == 'deactivated')
        .length;
    final totalDeposit = activeMembers
        .where((m) => m.status == 'approved')
        .fold<double>(0, (sum, m) => sum + m.deposit);
    final rentThisMonth = approvedCount * 5000;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const CircleAvatar(
              backgroundColor: Colors.white24,
              child: Icon(Icons.person, color: Colors.white, size: 20),
            ),
            onPressed: () {
              _showAdminProfileDialog(context);
            },
          ),
          title: const Text(
            'Admin Console',
            style: TextStyle(fontFamily: 'Outfit'),
          ),
          backgroundColor: const Color(0xFF8B5CF6),
          bottom: TabBar(
            tabs: [
              const Tab(icon: Icon(Icons.dashboard), text: 'Dashboard'),
              const Tab(icon: Icon(Icons.people), text: 'Members'),
              Tab(
                icon: Badge(
                  isLabelVisible: pendingRequests.isNotEmpty,
                  label: Text('${pendingRequests.length}'),
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.pending_actions),
                ),
                text: 'Requests',
              ),
            ],
          ),
          actions: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications, color: Colors.white),
                  onPressed: () {
                    _viewNotificationsDialog(context);
                  },
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: ValueListenableBuilder<int>(
                    valueListenable: notificationCountNotifier,
                    builder: (context, count, child) {
                      return count > 0
                          ? Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 14,
                                minHeight: 14,
                              ),
                              child: Text(
                                '$count',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _confirmAdminLogout(context),
            ),
          ],
        ),
        body: TabBarView(
          children: [
            // Tab 1: Executive KPI Dashboard Module
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Operational metrics overview',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.8,
                    children: [
                      _buildStat('Active', approvedCount.toString()),
                      _buildStat('Pending', pendingRequests.length.toString()),
                      _buildStat('Deposit', '₹${totalDeposit.toInt()}'),
                      _buildStat('Rent This Month', '₹$rentThisMonth'),
                      _buildStat('Oldest Member', _calculateOldestMemberName()),
                      _buildStat('Past Members', deactivatedCount.toString()),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: theme.dividerColor),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.analytics,
                                color: Colors.indigoAccent,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Executive Report Summary',
                                style: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: theme.textTheme.titleLarge?.color,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'System operations are fully functional. All registration documents, lease receipts, and deactivation toggles are synchronized in real-time.',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.textTheme.bodyMedium?.color,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text(
                                'Database Sync: ONLINE',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                              Text(
                                'Security Protocol: ACTIVE',
                                style: TextStyle(
                                  color: Color(0xFF8B5CF6),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildIssueBillWidget(context, theme),
                  const SizedBox(height: 16),
                  _buildGeneratedBillsWidget(context, theme),
                ],
              ),
            ),

            // Tab 2: Active Members List
            activeMembers.isEmpty
                ? const Center(child: Text('No active room members.'))
                : ListView.builder(
                    itemCount: activeMembers.length,
                    itemBuilder: (context, index) {
                      final mem = activeMembers[index];
                      final bool isDeactivated = mem.status == 'deactivated';
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        color: isDeactivated
                            ? theme.cardColor.withValues(alpha: 0.5)
                            : theme.cardColor,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Column(
                            children: [
                              ListTile(
                                leading: CircleAvatar(
                                  backgroundImage: mem.avatarUrl.isNotEmpty
                                      ? NetworkImage(mem.avatarUrl)
                                      : null,
                                  child: mem.avatarUrl.isEmpty
                                      ? const Icon(Icons.person)
                                      : null,
                                ),
                                title: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      mem.fullname,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        isDeactivated
                                            ? 'Deactivated'
                                            : mem.roomNumber,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      backgroundColor: isDeactivated
                                          ? Colors.redAccent.withValues(
                                              alpha: 0.3,
                                            )
                                          : const Color(
                                              0xFF10B981,
                                            ).withValues(alpha: 0.3),
                                      padding: EdgeInsets.zero,
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Mobile: ${mem.mobile} | Email: ${mem.email.isNotEmpty ? mem.email : "N/A"}',
                                    ),
                                    Text(
                                      'Aadhaar Document: ${mem.aadharDocName}',
                                    ),
                                    Text(
                                      'User: ${mem.username} | Pass: ${mem.password}',
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                  right: 16.0,
                                  bottom: 8.0,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton.icon(
                                      icon: const Icon(
                                        Icons.document_scanner,
                                        size: 14,
                                      ),
                                      label: const Text(
                                        'View Doc',
                                        style: TextStyle(fontSize: 11),
                                      ),
                                      onPressed: () =>
                                          _viewAadharDocDialog(context, mem),
                                    ),
                                    const SizedBox(width: 8),
                                    isDeactivated
                                        ? OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                color: Color(0xFF10B981),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 4,
                                                  ),
                                            ),
                                            icon: const Icon(
                                              Icons.lock_open,
                                              size: 14,
                                              color: Color(0xFF10B981),
                                            ),
                                            label: const Text(
                                              'Reactivate',
                                              style: TextStyle(
                                                color: Color(0xFF10B981),
                                                fontSize: 11,
                                              ),
                                            ),
                                            onPressed: () async {
                                              try {
                                                await RoomifyApi.setMemberStatus(mem.id, 'approved');
                                                if (!mounted) return;
                                                setState(() {});
                                              } catch (error) {
                                                if (!mounted) return;
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text('Server error: ${error.toString().replaceFirst('Exception: ', '')}')),
                                                );
                                                return;
                                              }
                                              dispatchFlutterNotification(
                                                '🟢 Member Reactivated',
                                                'Resident ${mem.fullname} account has been reactivated.',
                                                'status',
                                              );
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    '🟢 Reactivated ${mem.fullname}',
                                                  ),
                                                ),
                                              );
                                            },
                                          )
                                        : OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                color: Colors.red,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 4,
                                                  ),
                                              textStyle: const TextStyle(
                                                fontSize: 11,
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.lock_clock,
                                              size: 14,
                                              color: Colors.red,
                                            ),
                                            label: const Text(
                                              'Deactivate',
                                              style: TextStyle(
                                                color: Colors.red,
                                                fontSize: 11,
                                              ),
                                            ),
                                            onPressed: () async {
                                              try {
                                                await RoomifyApi.setMemberStatus(mem.id, 'deactivated');
                                                if (!mounted) return;
                                                setState(() {});
                                              } catch (error) {
                                                if (!mounted) return;
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text('Server error: ${error.toString().replaceFirst('Exception: ', '')}')),
                                                );
                                                return;
                                              }
                                              dispatchFlutterNotification(
                                                '🔴 Member Deactivated',
                                                'Resident ${mem.fullname} account has been deactivated.',
                                                'deactivate',
                                              );
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    '🔴 Deactivated ${mem.fullname}',
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // Tab 3: Requests List
            pendingRequests.isEmpty
                ? const Center(child: Text('No pending registration requests.'))
                : ListView.builder(
                    itemCount: pendingRequests.length,
                    itemBuilder: (context, index) {
                      final req = pendingRequests[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    req.fullname,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const Chip(
                                    label: Text(
                                      'Reviewing',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                      ),
                                    ),
                                    backgroundColor: Colors.amber,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Mobile: ${req.mobile} • Father Mobile: ${req.fatherMobile}',
                              ),
                              Text('Aadhar: ${req.aadhar}'),
                              Text(
                                'Email: ${req.email.isNotEmpty ? req.email : "N/A"}',
                              ),
                              Text('Address: ${req.address}'),
                              Text(
                                'Deposit: ₹${req.deposit} • Join Date: ${req.joindate}',
                              ),
                              Text('Attached Document: ${req.aadharDocName}'),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    icon: const Icon(
                                      Icons.document_scanner,
                                      size: 14,
                                    ),
                                    label: const Text(
                                      'View Doc',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                    onPressed: () =>
                                        _viewAadharDocDialog(context, req),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                    icon: const Icon(
                                      Icons.check,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                    label: const Text(
                                      'Approve',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    onPressed: () => _approveMember(req),
                                  ),
                                  const SizedBox(width: 8),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Colors.red),
                                    ),
                                    icon: const Icon(
                                      Icons.close,
                                      size: 16,
                                      color: Colors.red,
                                    ),
                                    label: const Text(
                                      'Reject',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                    onPressed: () => _rejectMember(req),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0D1020) : const Color(0xFFF3ECE2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.indigoAccent,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 8,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Future<void> _approveMember(MemberModel req) async {
    try {
      await RoomifyApi.approveRequest(req.id);
      if (!mounted) return;
      setState(() {});
      final updated = activeMembers.firstWhere((m) => m.id == req.id, orElse: () => req);
      dispatchFlutterNotification(
        '🟢 Member Approved',
        '${updated.fullname} has been approved and assigned ${updated.roomNumber}.',
        'status',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '🟢 Approved ${updated.fullname}! Credentials: ${updated.username} / ${updated.password}',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Server error: ${error.toString().replaceFirst('Exception: ', '')}')),
      );
    }
  }

  Future<void> _rejectMember(MemberModel req) async {
    try {
      await RoomifyApi.rejectRequest(req.id);
      if (mounted) setState(() {});
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Server error: ${error.toString().replaceFirst('Exception: ', '')}')),
      );
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('🔴 Rejected ${req.fullname}')));
  }
}

/* ==========================================================================
   VIEW 6: MEMBER PORTAL PERSONAL DASHBOARD
   ========================================================================== */

class MemberDashboardScreen extends StatefulWidget {
  final MemberModel member;
  final VoidCallback toggleTheme;
  final bool isDark;
  const MemberDashboardScreen({
    Key? key,
    required this.member,
    required this.toggleTheme,
    required this.isDark,
  }) : super(key: key);

  @override
  State<MemberDashboardScreen> createState() => _MemberDashboardScreenState();
}

class _MemberDashboardScreenState extends State<MemberDashboardScreen> {
  @override
  void initState() {
    super.initState();
    RoomifyApi.loadState().then((_) {
      if (!mounted) return;
      final updated = activeMembers.firstWhere(
        (m) => m.id == widget.member.id,
        orElse: () => widget.member,
      );
      widget.member.billHistory = updated.billHistory;
      setState(() {});
    }).catchError((_) {});
  }

  Future<void> _confirmMemberLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Yes, log out'),
          ),
        ],
      ),
    );

    if (shouldLogout == true && mounted) {
      Navigator.of(this.context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final m = widget.member;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Member Dashboard',
          style: TextStyle(fontFamily: 'Outfit'),
        ),
        backgroundColor: const Color(0xFF6366F1),
        actions: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications, color: Colors.white),
                onPressed: () {
                  _viewNotificationsDialog(context);
                },
              ),
              Positioned(
                right: 8,
                top: 8,
                child: ValueListenableBuilder<int>(
                  valueListenable: notificationCountNotifier,
                  builder: (context, count, child) {
                    return count > 0
                        ? Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 14,
                              minHeight: 14,
                            ),
                            child: Text(
                              '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmMemberLogout(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditProfileScreen(member: m),
                  ),
                );
                setState(() {}); // refresh page
              },
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: m.avatarUrl.isNotEmpty
                        ? NetworkImage(m.avatarUrl)
                        : null,
                    child: m.avatarUrl.isEmpty
                        ? const Icon(Icons.person, size: 30)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome Back,',
                          style: theme.textTheme.bodyMedium,
                        ),
                        Row(
                          children: [
                            Text(
                              m.fullname,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontSize: 22,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.edit,
                              size: 16,
                              color: Color(0xFF6366F1),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          const Text(
                            'Your Room',
                            style: TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            m.roomNumber,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Color(0xFF6366F1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          const Text(
                            'Deposit Held',
                            style: TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '₹${m.deposit.toInt()}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          const Text(
                            'Rent Paid',
                            style: TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '₹${m.rentHistory.fold(0.0, (double sum, item) => sum + (item['amount'] as double)).toInt()}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.indigo,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildMemberUtilityBillsWidget(context, theme),
            const SizedBox(height: 20),
            const Text(
              'Profile Information',
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildRow(
                      'Email Address',
                      m.email.isNotEmpty ? m.email : 'N/A',
                    ),
                    const Divider(),
                    _buildRow('Mobile Number', m.mobile),
                    const Divider(),
                    _buildRow("Father's Mobile", m.fatherMobile),
                    const Divider(),
                    _buildRow('Aadhar Number', m.aadhar),
                    const Divider(),
                    _buildRow('Aadhaar Document', m.aadharDocName),
                    const Divider(),
                    _buildRow('Joining Date', m.joindate),
                    const Divider(),
                    _buildRow('Permanent Address', m.address),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Rent Payment History',
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            m.rentHistory.isEmpty
                ? const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No rent payment records yet.',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ),
                  )
                : Card(
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: m.rentHistory.length,
                      separatorBuilder: (context, idx) =>
                          const Divider(height: 1),
                      itemBuilder: (context, idx) {
                        final item = m.rentHistory[idx];
                        return ListTile(
                          title: Text(
                            item['month'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'TxID: ${item['txId'] ?? ''}\nPaid on ${item['date'] ?? ''}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          trailing: Text(
                            '₹${(item['amount'] as double).toInt()}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                              fontSize: 16,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
            const SizedBox(height: 20),
            const Text(
              'Utility Bill Payment History',
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            m.billHistory.isEmpty
                ? const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No utility bills paid yet.',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ),
                  )
                : Card(
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: m.billHistory.length,
                      separatorBuilder: (context, idx) =>
                          const Divider(height: 1),
                      itemBuilder: (context, idx) {
                        final item = m.billHistory[idx];
                        return ListTile(
                          title: Text(
                            item['month'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'TxID: ${item['txId'] ?? ''}\nPaid on ${item['date'] ?? ''}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          trailing: Text(
                            '₹${(item['amount'] as double).toInt()}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                              fontSize: 16,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit, color: Colors.white),
                label: const Text(
                  'Edit Account Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                ),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditProfileScreen(member: m),
                    ),
                  );
                  setState(() {}); // refresh page
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _viewNotificationsDialog(BuildContext context) {
    for (var n in globalNotifications) {
      n.read = true;
    }
    notificationCountNotifier.value = 0;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final theme = Theme.of(context);
            final isDark = theme.brightness == Brightness.dark;
            final cardBg = isDark
                ? const Color(0xFF0D1020)
                : const Color(0xFFFDFBF7);
            final borderCol = isDark
                ? const Color(0xFF141932)
                : const Color(0xFFE6DFD5);
            final titleCol = isDark ? Colors.white : const Color(0xFF3C3630);

            return Dialog(
              backgroundColor: cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: borderCol),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'SYSTEM NOTIFICATIONS',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            color: isDark
                                ? Colors.indigoAccent
                                : const Color(0xFF6366F1),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.close,
                            color: isDark
                                ? Colors.white70
                                : const Color(0xFF8E8275),
                            size: 20,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    globalNotifications.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24.0),
                            child: Center(
                              child: Text(
                                'No notifications yet.',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white54
                                      : const Color(0xFF8E8275),
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          )
                        : SizedBox(
                            height: 250,
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: globalNotifications.length,
                              itemBuilder: (context, index) {
                                final notif = globalNotifications[index];
                                IconData icon = Icons.notifications;
                                Color iconColor = Colors.grey;
                                if (notif.type == 'request') {
                                  icon = Icons.folder_shared;
                                  iconColor = Colors.orange;
                                } else if (notif.type == 'bill') {
                                  icon = Icons.flash_on;
                                  iconColor = Colors.yellow;
                                } else if (notif.type == 'status') {
                                  icon = Icons.check_circle;
                                  iconColor = Colors.green;
                                } else if (notif.type == 'deactivate') {
                                  icon = Icons.block;
                                  iconColor = Colors.red;
                                }

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF070913)
                                        : const Color(0xFFFAF6EE),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: borderCol),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(icon, color: iconColor, size: 16),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              notif.title,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                                color: titleCol,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              notif.body,
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: isDark
                                                    ? Colors.white70
                                                    : const Color(0xFF5C564F),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              notif.timestamp,
                                              style: const TextStyle(
                                                fontSize: 8,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            globalNotifications.clear();
                          });
                          notificationCountNotifier.value = 0;
                        },
                        child: const Text(
                          'Clear All',
                          style: TextStyle(color: Colors.red, fontSize: 11),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMemberUtilityBillsWidget(BuildContext context, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF0D1020) : const Color(0xFFFDFBF7);
    final borderCol = isDark
        ? const Color(0xFF141932)
        : const Color(0xFFE6DFD5);
    final titleCol = isDark ? Colors.white : const Color(0xFF3C3630);

    return StatefulBuilder(
      builder: (context, setState) {
        return Card(
          color: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: borderCol),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.flash_on, color: Colors.amber, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Utility Electricity Bills',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: titleCol,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                globalBills.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          'No utility electricity bills generated yet.',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: globalBills.length,
                        itemBuilder: (context, index) {
                          final bill = globalBills[index];
                          final bool isPaid = bill.status == 'paid';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF070913)
                                  : const Color(0xFFFAF6EE),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: borderCol),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          bill.month,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: titleCol,
                                          ),
                                        ),
                                        const Text(
                                          'Electricity Utility Bill',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '₹${bill.amount.toInt()}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: isPaid
                                                ? titleCol
                                                : Colors.red,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isPaid
                                                ? Colors.green.withValues(
                                                    alpha: 0.15,
                                                  )
                                                : Colors.red.withValues(
                                                    alpha: 0.15,
                                                  ),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Text(
                                            isPaid ? 'Paid' : 'Pending',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: isPaid
                                                  ? Colors.green
                                                  : Colors.red,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        _viewInvoiceReceiptDialog(
                                          context,
                                          bill,
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.receipt_long,
                                        size: 12,
                                        color: Colors.white,
                                      ),
                                      label: const Text(
                                        'View Invoice',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF6366F1,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (!isPaid)
                                      ElevatedButton.icon(
                                        onPressed: () async {
                                          try {
                                            await RoomifyApi.payBill(widget.member.id, bill.id);
                                            if (!mounted) return;
                                            final updated = activeMembers.firstWhere(
                                              (m) => m.id == widget.member.id,
                                              orElse: () => widget.member,
                                            );
                                            widget.member.billHistory = updated.billHistory;
                                            this.setState(() {});
                                          } catch (error) {
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Server error: ${error.toString().replaceFirst('Exception: ', '')}')),
                                            );
                                            return;
                                          }
                                          dispatchFlutterNotification(
                                            '⚡ Utility Bill Paid',
                                            '${widget.member.fullname} paid utility bill of ₹${bill.amount.toInt()} for ${bill.month}.',
                                            'status',
                                          );
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Payment of ₹${bill.amount.toInt()} successful!',
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.payment,
                                          size: 12,
                                          color: Colors.white,
                                        ),
                                        label: const Text(
                                          'Pay',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.white,
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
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
              ],
            ),
          ),
        );
      },
    );
  }

  void _viewInvoiceReceiptDialog(BuildContext context, BillModel bill) {
    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        return Dialog(
          backgroundColor: isDark
              ? const Color(0xFF0D1020)
              : const Color(0xFFFDFBF7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isDark ? const Color(0xFF141932) : const Color(0xFFE6DFD5),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'ELECTRICITY INVOICE',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        color: Colors.indigoAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blueAccent, width: 2),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.flash_on, color: Colors.amber, size: 40),
                      const SizedBox(height: 8),
                      const Text(
                        'ELECTRICITY BOARD OF PUNE',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const Text(
                        'Consumer Category: Domestic Domestic Cycle',
                        style: TextStyle(color: Colors.grey, fontSize: 9),
                      ),
                      const Divider(color: Colors.black12, height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Billing Month:',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            bill.month,
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Resident Name:',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            widget.member.fullname,
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Room Assigned:',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            widget.member.roomNumber,
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.black12, height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'TOTAL DUE AMOUNT:',
                            style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '₹${bill.amount.toInt()}',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: bill.status == 'paid'
                              ? Colors.green.withValues(alpha: 0.1)
                              : Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          bill.status == 'paid'
                              ? 'PAID & ACKNOWLEDGED'
                              : 'PAYMENT DUE ON 15TH',
                          style: TextStyle(
                            color: bill.status == 'paid'
                                ? Colors.green
                                : Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'File: ${bill.docName}',
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/* ==========================================================================
   VIEW 7: EDIT PROFILE SCREEN (Preset Avatars & Credentials)
   ========================================================================== */

class EditProfileScreen extends StatefulWidget {
  final MemberModel member;
  const EditProfileScreen({Key? key, required this.member}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _userCtrl;
  late TextEditingController _passCtrl;
  late TextEditingController _mobileCtrl;
  late String _currentAvatar;

  final List<String> _presets = [
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=100&auto=format&fit=crop&q=60&ixlib=rb-4.0.3',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100&auto=format&fit=crop&q=60&ixlib=rb-4.0.3',
    'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=100&auto=format&fit=crop&q=60&ixlib=rb-4.0.3',
    'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=100&auto=format&fit=crop&q=60&ixlib=rb-4.0.3',
  ];

  @override
  void initState() {
    super.initState();
    _userCtrl = TextEditingController(text: widget.member.username);
    _passCtrl = TextEditingController(text: widget.member.password);
    _mobileCtrl = TextEditingController(text: widget.member.mobile);
    _currentAvatar = widget.member.avatarUrl;
  }

  void _saveEdits() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        widget.member.username = _userCtrl.text.trim();
        widget.member.password = _passCtrl.text.trim();
        widget.member.mobile = _mobileCtrl.text.trim();
        widget.member.avatarUrl = _currentAvatar;
      });

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('👤 Profile preferences synchronized successfully!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Account Settings',
          style: TextStyle(fontFamily: 'Outfit'),
        ),
        backgroundColor: const Color(0xFF6366F1),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundImage: _currentAvatar.isNotEmpty
                    ? NetworkImage(_currentAvatar)
                    : null,
                child: _currentAvatar.isEmpty
                    ? const Icon(Icons.person, size: 40)
                    : null,
              ),
              const SizedBox(height: 16),
              const Text(
                'Choose Preset Profile Avatar',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  itemCount: _presets.length,
                  itemBuilder: (context, index) {
                    final url = _presets[index];
                    final isSelected = _currentAvatar == url;
                    return GestureDetector(
                      onTap: () => setState(() => _currentAvatar = url),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? Colors.indigo
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: CircleAvatar(
                          backgroundImage: NetworkImage(url),
                          radius: 25,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 30),
              TextFormField(
                controller: _userCtrl,
                decoration: const InputDecoration(
                  labelText: 'Customize Username',
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Username is required';
                  if (val.length < 3) return 'Minimum 3 characters required';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Customize Password',
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Password is required';
                  if (val.length < 4) return 'Minimum 4 characters required';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _mobileCtrl,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: 'Customize Mobile Number',
                  counterText: '',
                ),
                validator: (val) {
                  if (val == null || val.isEmpty)
                    return 'Mobile number is required';
                  if (val.length != 10) return 'Must be exactly 10 digits';
                  return null;
                },
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                  ),
                  onPressed: _saveEdits,
                  child: const Text(
                    'Save Changes',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
