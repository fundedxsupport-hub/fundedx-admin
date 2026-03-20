import 'package:flutter/material.dart';
import '../widgets/dashboard_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xff1e293b),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text(
            "Dashboard",
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Wrap(
            spacing: 20,
            runSpacing: 20,
            children: const [

              DashboardCard(
                title: "Total Users",
                value: "0",
                icon: Icons.people,
                color: Colors.blue,
              ),

              DashboardCard(
                title: "Active Plans",
                value: "0",
                icon: Icons.workspace_premium,
                color: Colors.green,
              ),

              DashboardCard(
                title: "Pending Payments",
                value: "0",
                icon: Icons.payment,
                color: Colors.orange,
              ),

              DashboardCard(
                title: "Withdraw Requests",
                value: "0",
                icon: Icons.account_balance_wallet,
                color: Colors.red,
              ),

              DashboardCard(
                title: "Total Revenue",
                value: "₹0",
                icon: Icons.currency_rupee,
                color: Colors.purple,
              ),
            ],
          )
        ],
      ),
    );
  }
}