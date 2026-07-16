import 'package:flutter/material.dart';

class Sidebar extends StatelessWidget {
  final Function(int) onItemSelected;

  const Sidebar({super.key, required this.onItemSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: const Color(0xff0f172a),
      child: SafeArea(
        child: Scrollbar(
          thumbVisibility: true,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [

              const SizedBox(height: 24),

              const Text(
                "FundedX Admin",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              sectionTitle("Challenge Account"),
              navItem(Icons.people, "Users", 0),
              navItem(Icons.show_chart, "Trade Status", 1),
              navItem(Icons.card_membership, "Plans", 2),
              navItem(Icons.account_balance_wallet, "Virtual Capital", 3),
              navItem(Icons.support_agent, "Support", 4),
              navItem(Icons.group_add, "Referral", 5),

              const SizedBox(height: 16),
              sectionTitle("Real Account"),
              navItem(Icons.verified_user, "Activation Requests", 6),
              navItem(Icons.timeline, "Trade Status", 7),
              navItem(Icons.payments, "Withdrawal Requests", 8),
              navItem(Icons.savings, "Real Capital", 9),
            ],
          ),
        ),
      ),
    );
  }

  Widget sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String title, int index) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: Colors.white),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: () => onItemSelected(index),
    );
  }
}
