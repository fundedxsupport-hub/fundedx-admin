import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/fundedx_api.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xff1e293b),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Clients",
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      snapshot.error.toString(),
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final users = snapshot.data!.docs;
                if (users.isEmpty) {
                  return const Center(
                    child: Text(
                      "No clients found",
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 360,
                    mainAxisExtent: 190,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    return ClientCard(userDoc: users[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ClientCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> userDoc;

  const ClientCard({super.key, required this.userDoc});

  @override
  Widget build(BuildContext context) {
    final data = userDoc.data();
    final name = textValue(data['name'], 'Unnamed Client');
    final email = textValue(data['email'], 'No email');
    final mobile = textValue(data['mobile'], 'No mobile');
    final status = textValue(data['realAccountStatus'], 'not_requested');
    final connected = data['backendConnected'] == true;

    return InkWell(
      onTap: () => showDialog(
        context: context,
        builder: (_) => ClientDetailsDialog(userId: userDoc.id),
      ),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xff0f172a),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: statusColor(status).withValues(alpha: 0.7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(
                  Icons.open_in_new,
                  color: Colors.white.withValues(alpha: 0.7),
                  size: 18,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(email, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 4),
            Text(mobile, style: const TextStyle(color: Colors.white70)),
            const Spacer(),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                statusChip(status),
                smallChip(
                  connected ? 'Backend Connected' : 'Backend Off',
                  connected ? Colors.green : Colors.blueGrey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ClientDetailsDialog extends StatefulWidget {
  final String userId;

  const ClientDetailsDialog({super.key, required this.userId});

  @override
  State<ClientDetailsDialog> createState() => _ClientDetailsDialogState();
}

class _ClientDetailsDialogState extends State<ClientDetailsDialog> {
  final TextEditingController stopLossController = TextEditingController();
  final TextEditingController maxLossController = TextEditingController();
  final TextEditingController maxDrawdownController = TextEditingController();
  final TextEditingController dailyLossController = TextEditingController();
  final TextEditingController maxPositionController = TextEditingController();

  @override
  void dispose() {
    stopLossController.dispose();
    maxLossController.dispose();
    maxDrawdownController.dispose();
    dailyLossController.dispose();
    maxPositionController.dispose();
    super.dispose();
  }

  Future<void> updateAccount(String status, bool connected) async {
    final firestore = FirebaseFirestore.instance;
    await firestore.collection('users').doc(widget.userId).set({
      'realAccountStatus': status,
      'backendConnected': connected,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await firestore.collection('activation_requests').doc(widget.userId).set({
      'userId': widget.userId,
      'status': status == 'active' ? 'approved' : status,
      'backendConnected': connected,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> setStopLoss() async {
    final value = double.tryParse(stopLossController.text.trim());
    if (value == null) {
      showMessage('Enter valid stop loss');
      return;
    }

    await FirebaseFirestore.instance.collection('admin_controls').add({
      'userId': widget.userId,
      'type': 'stop_loss',
      'stopLoss': value,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });

    stopLossController.clear();
    showMessage('Stop loss control sent');
  }

  Future<void> saveRiskProfile(Map<String, dynamic> data) async {
    final backendIdText = data['backendUserId']?.toString().trim() ?? '';
    final clientIdText = data['clientId']?.toString().trim() ?? '';
    final backendId = backendIdText.isNotEmpty
        ? backendIdText
        : (clientIdText.isNotEmpty ? clientIdText : widget.userId);

    final body = <String, dynamic>{'user_id': backendId};
    final maxLoss = double.tryParse(maxLossController.text.trim());
    final maxDrawdown = double.tryParse(maxDrawdownController.text.trim());
    final dailyLoss = double.tryParse(dailyLossController.text.trim());
    final maxPosition = int.tryParse(maxPositionController.text.trim());

    if (maxLoss != null) body['max_loss_limit'] = maxLoss;
    if (maxDrawdown != null) body['max_drawdown_limit'] = maxDrawdown;
    if (dailyLoss != null) body['daily_loss_limit'] = dailyLoss;
    if (maxPosition != null) body['max_position_size'] = maxPosition;
    if (body.length == 1) {
      showMessage('Enter at least one risk value');
      return;
    }

    await FundedXApi.postJson('/admin/risk', body);
    showMessage('Risk profile updated');
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920, maxHeight: 720),
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(widget.userId)
              .snapshots(),
          builder: (context, snapshot) {
            final data = snapshot.data?.data() ?? {};
            final name = textValue(data['name'], 'Unnamed Client');
            final status = textValue(
              data['realAccountStatus'],
              'not_requested',
            );
            final connected = data['backendConnected'] == true;

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      statusChip(status),
                      smallChip(
                        connected ? 'Backend Connected' : 'Backend Off',
                        connected ? Colors.green : Colors.blueGrey,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: clientInfoPanel(data)),
                        const SizedBox(width: 16),
                        Expanded(child: controlsPanel(data)),
                        const SizedBox(width: 16),
                        Expanded(child: tradesPanel()),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget clientInfoPanel(Map<String, dynamic> data) {
    final clientId = textValue(data['clientId'], widget.userId);
    final rows = {
      'Client ID': clientId,
      'Email': textValue(data['email'], '-'),
      'Mobile': textValue(data['mobile'], '-'),
      'Gender': textValue(data['gender'], '-'),
      'DOB': textValue(data['dob'], '-'),
      'State': textValue(data['state'], '-'),
      'District': textValue(data['district'], '-'),
      'Pincode': textValue(data['pincode'], '-'),
      'Address': textValue(data['address'], '-'),
    };

    return panel(
      title: 'Client Details',
      child: ListView(
        children: rows.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.key,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(entry.value, style: const TextStyle(fontSize: 14)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget controlsPanel(Map<String, dynamic> data) {
    return panel(
      title: 'Account Controls',
      child: ListView(
        children: [
          ElevatedButton.icon(
            onPressed: () => updateAccount('active', true),
            icon: const Icon(Icons.check_circle),
            label: const Text('Approve & Connect Backend'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => updateAccount('rejected', false),
            icon: const Icon(Icons.cancel),
            label: const Text('Reject Request'),
          ),
          const Divider(height: 30),
          TextField(
            controller: stopLossController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Stop loss',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: setStopLoss,
            icon: const Icon(Icons.security),
            label: const Text('Send Stop Loss Control'),
          ),
          const Divider(height: 30),
          TextField(
            controller: maxLossController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Max loss limit',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: maxDrawdownController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Max drawdown limit',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: dailyLossController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Daily loss limit',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: maxPositionController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Max position size',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () => saveRiskProfile(data),
            icon: const Icon(Icons.tune),
            label: const Text('Save Risk Profile'),
          ),
        ],
      ),
    );
  }

  Widget tradesPanel() {
    return panel(
      title: 'Live Trades',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('trades')
            .where('userId', isEqualTo: widget.userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final trades = snapshot.data!.docs;
          if (trades.isEmpty) {
            return const Center(child: Text('No trades yet'));
          }

          return ListView.separated(
            itemCount: trades.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final trade = trades[index].data();
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${textValue(trade['side'], '-')} ${textValue(trade['symbol'], '-')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'Price: ${textValue(trade['price'], '-')} | Status: ${textValue(trade['status'], '-')}',
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget panel({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xfff8fafc),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xffdbe3ef)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(child: child),
        ],
      ),
    );
  }
}

String textValue(dynamic value, String fallback) {
  if (value == null) return fallback;
  final text = value.toString();
  if (text.trim().isEmpty) return fallback;
  return text;
}

Color statusColor(String status) {
  if (status == 'active') return Colors.green;
  if (status == 'pending') return Colors.orange;
  if (status == 'rejected') return Colors.red;
  return Colors.blueGrey;
}

Widget statusChip(String status) {
  final label = switch (status) {
    'active' => 'Active',
    'pending' => 'Pending',
    'rejected' => 'Rejected',
    _ => 'Not Requested',
  };
  return smallChip(label, statusColor(status));
}

Widget smallChip(String label, Color color) {
  return Chip(
    label: Text(label),
    backgroundColor: color.withValues(alpha: 0.12),
    labelStyle: TextStyle(color: color, fontWeight: FontWeight.w700),
    side: BorderSide(color: color.withValues(alpha: 0.4)),
  );
}
