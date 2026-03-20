import 'package:flutter/material.dart';

import 'screens/dashboard_screen.dart';
import 'screens/users_screen.dart';
import 'screens/payments_screen.dart';
import 'screens/withdraw_screen.dart';
import 'widgets/sidebar.dart';
import 'screens/admin_login.dart';

void main() {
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

  final List<Widget> screens = [
    DashboardScreen(),
    UsersScreen(),
    PaymentsScreen(),
    WithdrawScreen(),
  ];

  void changeScreen(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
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