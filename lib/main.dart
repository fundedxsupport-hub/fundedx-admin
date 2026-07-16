import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/users_screen.dart';
import 'screens/admin_sections.dart';
import 'widgets/sidebar.dart';
import 'screens/admin_login.dart';
import 'services/admin_auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AdminLoginScreen(),
    );
  }
}

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int selectedIndex = 0;
  bool authReady = false;
  String? authError;

  @override
  void initState() {
    super.initState();
    _ensureAdminAuth();
  }

  Future<void> _ensureAdminAuth() async {
    try {
      await AdminAuthService.ensureSignedIn();
      if (!mounted) return;
      setState(() {
        authReady = true;
        authError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        authReady = false;
        authError = e.toString();
      });
    }
  }

  final List<Widget> screens = [
    UsersScreen(),
    FirestoreListScreen(
      title: 'Challenge Trade Status',
      collection: 'challenge_trades',
      fields: ['email', 'symbol', 'side', 'price', 'status', 'profitLoss'],
      emptyText: 'No challenge trades',
    ),
    FirestoreListScreen(
      title: 'Plans',
      collection: 'plan_purchases',
      fields: ['email', 'planName', 'amount', 'status'],
      emptyText: 'No plan purchases',
    ),
    BackendCapitalScreen(accountType: 'challenge'),
    SupportAdminScreen(),
    ReferralAdminScreen(),
    ActivationRequestsScreen(),
    BackendApiListScreen(
      title: 'Real Trade Status',
      path: '/admin/trades?account_type=real',
      fields: ['client_id', 'symbol', 'side', 'amount', 'execution_status', 'broker_order_id'],
      emptyText: 'No real trades',
    ),
    FirestoreListScreen(
      title: 'Withdrawal Requests',
      collection: 'withdrawal_requests',
      fields: ['email', 'accountType', 'requestedAmount', 'platformCut', 'payoutAmount', 'status'],
      emptyText: 'No withdrawal requests',
    ),
    BackendCapitalScreen(accountType: 'real'),
  ];

  void changeScreen(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!authReady) {
      return Scaffold(
        backgroundColor: const Color(0xff1e293b),
        body: Center(
          child: authError == null
              ? const CircularProgressIndicator(color: Colors.white)
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        authError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _ensureAdminAuth,
                        child: const Text('Retry Firebase Login'),
                      ),
                    ],
                  ),
                ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xff1e293b),
      body: Row(
        children: [
          Sidebar(onItemSelected: changeScreen),
          Expanded(
            child: screens[selectedIndex],
          )
        ],
      ),
    );
  }
}
