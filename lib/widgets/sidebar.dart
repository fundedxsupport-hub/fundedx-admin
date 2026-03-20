import 'package:flutter/material.dart';

class Sidebar extends StatelessWidget {
  final Function(int) onItemSelected;

  const Sidebar({super.key, required this.onItemSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: const Color(0xff0f172a),
      child: Column(
        children: [

          const SizedBox(height: 40),

          const Text(
            "FundedX Admin",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 30),

          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.white),
            title: const Text("Dashboard",
                style: TextStyle(color: Colors.white)),
            onTap: () => onItemSelected(0),
          ),

          ListTile(
            leading: const Icon(Icons.people, color: Colors.white),
            title: const Text("Users",
                style: TextStyle(color: Colors.white)),
            onTap: () => onItemSelected(1),
          ),

          ListTile(
            leading: const Icon(Icons.payment, color: Colors.white),
            title: const Text("Payments",
                style: TextStyle(color: Colors.white)),
            onTap: () => onItemSelected(2),
          ),

          ListTile(
            leading: const Icon(Icons.account_balance_wallet,
                color: Colors.white),
            title: const Text("Withdraw",
                style: TextStyle(color: Colors.white)),
            onTap: () => onItemSelected(3),
          ),
        ],
      ),
    );
  }
}