import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/fundedx_api.dart';

String _formatReferralTime(dynamic value) {
  DateTime? dt;
  if (value is Timestamp) {
    dt = value.toDate().toLocal();
  } else if (value is String && value.trim().isNotEmpty) {
    dt = DateTime.tryParse(value)?.toLocal();
  }
  if (dt == null) return '-';
  final d = dt.day.toString().padLeft(2, '0');
  final mo = dt.month.toString().padLeft(2, '0');
  final y = dt.year;
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '$d/$mo/$y $h:$m';
}

Widget _referralInfoTile(String label, String value, {double width = 200}) {
  return SizedBox(
    width: width,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        SelectableText(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ],
    ),
  );
}

class FirestoreListScreen extends StatelessWidget {
  final String title;
  final String collection;
  final List<String> fields;
  final String emptyText;
  final Query<Map<String, dynamic>> Function(
    CollectionReference<Map<String, dynamic>> ref,
  )?
  queryBuilder;

  const FirestoreListScreen({
    super.key,
    required this.title,
    required this.collection,
    required this.fields,
    required this.emptyText,
    this.queryBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance.collection(collection);
    final query =
        queryBuilder?.call(ref) ?? ref.orderBy('createdAt', descending: true);

    return AdminPageShell(
      title: title,
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: query.snapshots(),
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
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return Center(
              child: Text(
                emptyText,
                style: const TextStyle(color: Colors.white70),
              ),
            );
          }
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final data = docs[index].data();
              return AdminDataCard(data: data, fields: fields);
            },
          );
        },
      ),
    );
  }
}

class CapitalScreen extends StatefulWidget {
  final String accountType;

  const CapitalScreen({super.key, required this.accountType});

  @override
  State<CapitalScreen> createState() => _CapitalScreenState();
}

class _CapitalScreenState extends State<CapitalScreen> {
  final userIdController = TextEditingController();
  final amountController = TextEditingController();

  bool get isReal => widget.accountType == 'real';

  @override
  void dispose() {
    userIdController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> addCapital() async {
    final userId = userIdController.text.trim();
    final amount = double.tryParse(amountController.text.trim());
    if (userId.isEmpty || amount == null || amount <= 0) {
      showMessage('Enter client id and valid amount');
      return;
    }

    final capitalKey = isReal ? 'realCapital' : 'challengeCapital';
    await FirebaseFirestore.instance.collection('users').doc(userId).set({
      capitalKey: FieldValue.increment(amount),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await FirebaseFirestore.instance.collection('capital_logs').add({
      'userId': userId,
      'accountType': widget.accountType,
      'amount': amount,
      'type': 'credit',
      'createdAt': FieldValue.serverTimestamp(),
    });

    amountController.clear();
    showMessage('Capital added');
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageShell(
      title: isReal ? 'Real Capital' : 'Virtual Capital',
      child: ListView(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: panelDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Provide Capital',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: userIdController,
                  style: const TextStyle(color: Colors.white),
                  decoration: inputDecoration('Client ID / Firebase UID'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: inputDecoration('Amount'),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: addCapital,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Capital'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 420,
            child: FirestoreListScreen(
              title: 'Capital Logs',
              collection: 'capital_logs',
              fields: const ['userId', 'accountType', 'amount', 'type'],
              emptyText: 'No capital logs',
              queryBuilder: (ref) =>
                  ref.where('accountType', isEqualTo: widget.accountType),
            ),
          ),
        ],
      ),
    );
  }
}

class ActivationRequestsScreen extends StatelessWidget {
  const ActivationRequestsScreen({super.key});

  Future<void> updateRequest(
    String userId,
    String status,
    bool connected,
  ) async {
    final firestore = FirebaseFirestore.instance;
    await firestore.collection('users').doc(userId).set({
      'realAccountStatus': status,
      'backendConnected': connected,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await firestore.collection('activation_requests').doc(userId).set({
      'userId': userId,
      'status': status == 'active' ? 'approved' : status,
      'backendConnected': connected,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageShell(
      title: 'Account Activation Requests',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('activation_requests')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final requests = snapshot.data!.docs;
          if (requests.isEmpty) {
            return const Center(
              child: Text(
                'No activation requests',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }
          return ListView.separated(
            itemCount: requests.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final doc = requests[index];
              final data = doc.data();
              final status = data['status']?.toString() ?? 'pending';
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: panelDecoration(),
                child: Row(
                  children: [
                    Expanded(
                      child: AdminDataCard(
                        data: {
                          'email': data['email'],
                          'status': status,
                          'backendConnected': data['backendConnected'],
                          'userId': doc.id,
                        },
                        fields: const [
                          'email',
                          'status',
                          'backendConnected',
                          'userId',
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () => updateRequest(doc.id, 'active', true),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => updateRequest(doc.id, 'rejected', false),
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class BackendApiListScreen extends StatelessWidget {
  final String title;
  final String path;
  final List<String> fields;
  final String emptyText;

  const BackendApiListScreen({
    super.key,
    required this.title,
    required this.path,
    required this.fields,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    return AdminPageShell(
      title: title,
      child: FutureBuilder<List<dynamic>>(
        future: FundedXApi.getList(path),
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
          final rows = snapshot.data!;
          if (rows.isEmpty) {
            return Center(
              child: Text(
                emptyText,
                style: const TextStyle(color: Colors.white70),
              ),
            );
          }
          return ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              return AdminDataCard(
                data: Map<String, dynamic>.from(rows[index] as Map),
                fields: fields,
              );
            },
          );
        },
      ),
    );
  }
}

class BackendCapitalScreen extends StatefulWidget {
  final String accountType;

  const BackendCapitalScreen({super.key, required this.accountType});

  @override
  State<BackendCapitalScreen> createState() => _BackendCapitalScreenState();
}

class _BackendCapitalScreenState extends State<BackendCapitalScreen> {
  final userIdController = TextEditingController();
  final amountController = TextEditingController();
  bool loading = false;
  String historyFilter = '';

  bool get isReal => widget.accountType == 'real';

  @override
  void initState() {
    super.initState();
    userIdController.addListener(() {
      final next = userIdController.text.trim();
      if (next != historyFilter) {
        setState(() => historyFilter = next);
      }
    });
  }

  @override
  void dispose() {
    userIdController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> updateCapital({required bool add}) async {
    final inputId = userIdController.text.trim();
    final amount = double.tryParse(amountController.text.trim());
    if (inputId.isEmpty || amount == null || amount <= 0) {
      showMessage('Enter client id and valid amount');
      return;
    }
    setState(() => loading = true);
    try {
      final users = FirebaseFirestore.instance.collection('users');
      var userDoc = await users.doc(inputId).get();

      if (!userDoc.exists) {
        final byClientId = await users
            .where('clientId', isEqualTo: inputId)
            .limit(1)
            .get();
        if (byClientId.docs.isNotEmpty) {
          userDoc = byClientId.docs.first;
        }
      }

      if (!userDoc.exists) {
        showMessage('Client ID not found');
        return;
      }

      final capitalKey = isReal ? 'realCapital' : 'challengeCapital';
      final userData = userDoc.data() ?? {};
      final backendIdText = userData['backendUserId']?.toString().trim() ?? '';
      final clientIdText = userData['clientId']?.toString().trim() ?? '';
      final backendUserId = backendIdText.isNotEmpty
          ? backendIdText
          : (clientIdText.isNotEmpty ? clientIdText : userDoc.id);
      final currentWallet = await FundedXApi.getJson(
        isReal
            ? '/wallet/real/$backendUserId'
            : '/wallet/challenge/$backendUserId',
      ).catchError((_) => <String, dynamic>{});
      final backendCurrent =
          ((isReal
                      ? currentWallet['real_capital']
                      : currentWallet['virtual_capital'])
                  as num?)
              ?.toDouble();
      final currentCapital =
          backendCurrent ?? (userData[capitalKey] as num?)?.toDouble() ?? 0;
      if (!add && currentCapital < amount) {
        showMessage('Insufficient wallet balance');
        return;
      }
      final delta = add ? amount : -amount;
      final newCapital = currentCapital + delta;
      final backendWallet = await FundedXApi.postJson(
        isReal ? '/admin/wallet/real' : '/admin/wallet/challenge',
        {
          'user_id': backendUserId,
          'amount': newCapital,
          'note': add ? 'Admin capital credit' : 'Admin capital debit',
        },
      );

      final backendCapital = isReal
          ? ((backendWallet['real_capital'] as num?)?.toDouble() ?? newCapital)
          : ((backendWallet['virtual_capital'] as num?)?.toDouble() ??
                newCapital);
      final backendBalance =
          (backendWallet['balance'] as num?)?.toDouble() ?? backendCapital;
      final backendAvailable =
          (backendWallet['available_balance'] as num?)?.toDouble() ??
          backendBalance;
      final backendProfit =
          (backendWallet['profit'] as num?)?.toDouble() ?? 0.0;
      final backendLoss = (backendWallet['loss'] as num?)?.toDouble() ?? 0.0;

      await users.doc(userDoc.id).set({
        capitalKey: backendCapital,
        if (isReal) ...{
          'realBalance': backendBalance,
          'realAvailableBalance': backendAvailable,
          'realProfit': backendProfit,
          'realLoss': backendLoss,
        } else ...{
          'challengeProfit': backendProfit,
          'challengeLoss': backendLoss,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await FirebaseFirestore.instance.collection('capital_logs').add({
        'userId': userDoc.id,
        'clientId': userData['clientId']?.toString() ?? inputId,
        'email': userData['email']?.toString() ?? '',
        'name': userData['name']?.toString() ?? '',
        'accountType': widget.accountType,
        'amount': amount,
        'type': add ? 'credit' : 'debit',
        'balanceBefore': currentCapital,
        'balanceAfter': backendCapital,
        'source': 'admin_panel',
        'createdAt': FieldValue.serverTimestamp(),
      });

      showMessage(
        add
            ? (isReal ? 'Real capital added' : 'Challenge wallet added')
            : (isReal ? 'Real capital reduced' : 'Challenge wallet reduced'),
      );
      amountController.clear();
    } catch (e) {
      showMessage(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String formatTime(dynamic value) {
    if (value is Timestamp) {
      final dt = value.toDate();
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year.toString();
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      return '$day-$month-$year $hour:$minute';
    }
    return '-';
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageShell(
      title: isReal ? 'Real Capital' : 'Virtual Capital',
      child: ListView(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: panelDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isReal ? 'Set Real Capital' : 'Set Challenge Wallet',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: userIdController,
                  style: const TextStyle(color: Colors.white),
                  decoration: inputDecoration('User ID / Client ID'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: inputDecoration('Amount'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: loading
                          ? null
                          : () => updateCapital(add: true),
                      icon: const Icon(Icons.add),
                      label: Text(loading ? 'Updating...' : 'Add Amount'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: loading
                          ? null
                          : () => updateCapital(add: false),
                      icon: const Icon(Icons.remove),
                      label: const Text('Remove Amount'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: panelDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isReal ? 'Real Capital History' : 'Challenge Wallet History',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('capital_logs')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      );
                    }

                    final filter = historyFilter.trim();
                    final logs =
                        snapshot.data!.docs.map((doc) => doc.data()).where((
                          data,
                        ) {
                          if (data['accountType'] != widget.accountType) {
                            return false;
                          }
                          if (filter.isEmpty) return true;
                          return data['clientId']?.toString() == filter ||
                              data['userId']?.toString() == filter;
                        }).toList()..sort((a, b) {
                          final ta = a['createdAt'] as Timestamp?;
                          final tb = b['createdAt'] as Timestamp?;
                          if (ta == null && tb == null) return 0;
                          if (ta == null) return 1;
                          if (tb == null) return -1;
                          return tb.compareTo(ta);
                        });

                    if (logs.isEmpty) {
                      return const Text(
                        'No history found',
                        style: TextStyle(color: Colors.white70),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: logs.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final data = logs[index];
                        final type = data['type']?.toString() ?? '-';
                        final isCredit = type == 'credit';
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xff1e293b),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Wrap(
                            spacing: 18,
                            runSpacing: 8,
                            children: [
                              _historyField('Client ID', data['clientId']),
                              _historyField('Name', data['name']),
                              _historyField(
                                'Type',
                                isCredit ? 'Added' : 'Removed',
                              ),
                              _historyField(
                                'Amount',
                                'Rs. ${data['amount'] ?? 0}',
                              ),
                              _historyField(
                                'Before',
                                'Rs. ${data['balanceBefore'] ?? '-'}',
                              ),
                              _historyField(
                                'After',
                                'Rs. ${data['balanceAfter'] ?? '-'}',
                              ),
                              _historyField(
                                'Date & Time',
                                formatTime(data['createdAt']),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyField(String label, dynamic value) {
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value?.toString().isNotEmpty == true ? value.toString() : '-',
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class SupportAdminScreen extends StatefulWidget {
  const SupportAdminScreen({super.key});

  @override
  State<SupportAdminScreen> createState() => _SupportAdminScreenState();
}

class _SupportAdminScreenState extends State<SupportAdminScreen> {
  String? selectedUserId;
  final replyController = TextEditingController();

  @override
  void dispose() {
    replyController.dispose();
    super.dispose();
  }

  Future<void> sendReply() async {
    final userId = selectedUserId;
    final message = replyController.text.trim();
    if (userId == null || message.isEmpty) return;

    final ticketRef = FirebaseFirestore.instance
        .collection('support_tickets')
        .doc(userId);
    final ticketSnapshot = await ticketRef.get();
    final complaintId = ticketSnapshot.data()?['complaintId']?.toString();
    if (complaintId != null && complaintId.isNotEmpty) {
      try {
        await FundedXApi.postJson('/admin/support/$complaintId/reply', {
          'message': message,
        });
      } catch (_) {}
    }
    await ticketRef.collection('messages').add({
      'sender': 'admin',
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await ticketRef.set({
      'status': 'replied',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    replyController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageShell(
      title: 'Support',
      child: Row(
        children: [
          SizedBox(
            width: 320,
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('support_tickets')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final tickets = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: tickets.length,
                  itemBuilder: (context, index) {
                    final data = tickets[index].data();
                    return Card(
                      child: ListTile(
                        selected: selectedUserId == tickets[index].id,
                        title: Text(
                          data['complaintId']?.toString() ??
                              data['email']?.toString() ??
                              tickets[index].id,
                        ),
                        subtitle: Text(
                          '${data['userName']?.toString() ?? data['email']?.toString() ?? tickets[index].id} | ${data['status']?.toString() ?? 'open'}',
                        ),
                        onTap: () =>
                            setState(() => selectedUserId = tickets[index].id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: selectedUserId == null
                ? const Center(
                    child: Text(
                      'Select a support ticket',
                      style: TextStyle(color: Colors.white70),
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child:
                            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                              stream: FirebaseFirestore.instance
                                  .collection('support_tickets')
                                  .doc(selectedUserId)
                                  .collection('messages')
                                  .orderBy('createdAt')
                                  .snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                final messages = snapshot.data!.docs;
                                return ListView.builder(
                                  itemCount: messages.length,
                                  itemBuilder: (context, index) {
                                    final data = messages[index].data();
                                    final sender =
                                        data['sender']?.toString() ?? '';
                                    return Align(
                                      alignment: sender == 'admin'
                                          ? Alignment.centerRight
                                          : Alignment.centerLeft,
                                      child: Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: sender == 'admin'
                                              ? Colors.blue
                                              : Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          data['message']?.toString() ?? '',
                                          style: TextStyle(
                                            color: sender == 'admin'
                                                ? Colors.white
                                                : Colors.black87,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: replyController,
                              decoration: const InputDecoration(
                                fillColor: Colors.white,
                                filled: true,
                                hintText: 'Reply',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            onPressed: sendReply,
                            icon: const Icon(Icons.send),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class ReferralAdminScreen extends StatefulWidget {
  const ReferralAdminScreen({super.key});

  @override
  State<ReferralAdminScreen> createState() => _ReferralAdminScreenState();
}

class _ReferralAdminScreenState extends State<ReferralAdminScreen> {
  final rewardController = TextEditingController();
  final searchController = TextEditingController();
  bool loading = true;
  bool saving = false;
  String statusFilter = 'all';
  String error = '';
  double currentReward = 400;
  List<Map<String, dynamic>> referrals = [];

  @override
  void initState() {
    super.initState();
    searchController.addListener(() => setState(() {}));
    loadData();
  }

  @override
  void dispose() {
    rewardController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    if (mounted) {
      setState(() {
        loading = true;
        error = '';
      });
    }
    try {
      final settings = await FundedXApi.getJson('/admin/referral-settings');
      final rows = await FundedXApi.getList('/admin/referrals');
      if (!mounted) return;
      setState(() {
        currentReward = moneyValue(settings['reward_amount'], fallback: 400);
        referrals = rows
            .whereType<Map>()
            .map((row) => Map<String, dynamic>.from(row))
            .toList();
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> updateRewardAmount() async {
    final amount = double.tryParse(rewardController.text.trim());
    if (amount == null || amount < 0) {
      showMessage('Valid reward amount enter karo');
      return;
    }
    setState(() => saving = true);
    try {
      final response = await FundedXApi.postJson('/admin/referral-settings', {
        'reward_amount': amount,
      });
      if (!mounted) return;
      setState(() => currentReward = moneyValue(response['reward_amount']));
      rewardController.clear();
      showMessage('Referral reward amount updated');
    } catch (e) {
      showMessage(e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> markRewardPaid(String referralId) async {
    try {
      await FundedXApi.postJson(
        '/admin/referrals/$referralId/payment?paid=true',
        {},
      );
      showMessage('Reward paid');
      await loadData();
    } catch (e) {
      showMessage(e.toString());
    }
  }

  Future<void> reverseReward(String referralId) async {
    try {
      await FundedXApi.postJson('/admin/referrals/$referralId/reverse', {});
      showMessage('Reward reversed');
      await loadData();
    } catch (e) {
      showMessage(e.toString());
    }
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  double moneyValue(dynamic value, {double fallback = 0}) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  String money(dynamic value) {
    final amount = moneyValue(value);
    return amount % 1 == 0
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
  }

  String textValue(
    Map<String, dynamic> data,
    String key, {
    String fallback = '-',
  }) {
    final value = data[key]?.toString().trim() ?? '';
    return value.isEmpty ? fallback : value;
  }

  List<Map<String, dynamic>> get visibleReferrals {
    final q = searchController.text.trim().toLowerCase();
    return referrals.where((row) {
      final status = textValue(
        row,
        'reward_status',
        fallback: 'pending',
      ).toLowerCase();
      final payment = textValue(
        row,
        'payment_status',
        fallback: 'pending',
      ).toLowerCase();
      if (statusFilter != 'all' &&
          status != statusFilter &&
          payment != statusFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      final haystack = [
        row['referral_code'],
        row['referrer_name'],
        row['referrer_client_id'],
        row['referrer_email'],
        row['referred_name'],
        row['referred_client_id'],
        row['referred_email'],
      ].map((v) => v?.toString().toLowerCase() ?? '').join(' ');
      return haystack.contains(q);
    }).toList();
  }

  int countByStatus(String status) {
    return referrals.where((row) {
      final reward = textValue(
        row,
        'reward_status',
        fallback: 'pending',
      ).toLowerCase();
      final payment = textValue(
        row,
        'payment_status',
        fallback: 'pending',
      ).toLowerCase();
      return reward == status || payment == status;
    }).length;
  }

  double get paidAmountTotal {
    return referrals
        .where((row) {
          final reward = textValue(
            row,
            'reward_status',
            fallback: 'pending',
          ).toLowerCase();
          final payment = textValue(
            row,
            'payment_status',
            fallback: 'pending',
          ).toLowerCase();
          return reward == 'paid' || payment == 'paid';
        })
        .fold<double>(
          0,
          (total, row) => total + moneyValue(row['reward_amount']),
        );
  }

  Widget settingsPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: panelDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Current reward: Rs. ${money(currentReward)} per successful referral',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(
            width: 190,
            child: TextField(
              controller: rewardController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: inputDecoration('New reward amount'),
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: saving ? null : updateRewardAmount,
            icon: const Icon(Icons.save),
            label: Text(saving ? 'Saving...' : 'Update'),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: loading ? null : loadData,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  Widget statCard(String label, String value, IconData icon, Color color) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(14),
      decoration: panelDecoration(),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget statsPanel() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        statCard(
          'Total',
          referrals.length.toString(),
          Icons.group,
          Colors.blueAccent,
        ),
        statCard(
          'Pending',
          countByStatus('pending').toString(),
          Icons.hourglass_bottom,
          Colors.orangeAccent,
        ),
        statCard(
          'Paid',
          countByStatus('paid').toString(),
          Icons.verified,
          Colors.greenAccent,
        ),
        statCard(
          'Reversed',
          countByStatus('reversed').toString(),
          Icons.undo,
          Colors.redAccent,
        ),
        statCard(
          'Paid Amount',
          'Rs. ${money(paidAmountTotal)}',
          Icons.currency_rupee,
          Colors.tealAccent,
        ),
      ],
    );
  }

  Widget filtersPanel() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: searchController,
            style: const TextStyle(color: Colors.white),
            decoration: inputDecoration('Search referral / client / email'),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 190,
          child: DropdownButtonFormField<String>(
            initialValue: statusFilter,
            dropdownColor: const Color(0xff111827),
            style: const TextStyle(color: Colors.white),
            decoration: inputDecoration('Status'),
            items: const [
              DropdownMenuItem(value: 'all', child: Text('All')),
              DropdownMenuItem(value: 'pending', child: Text('Pending')),
              DropdownMenuItem(value: 'paid', child: Text('Paid')),
              DropdownMenuItem(value: 'reversed', child: Text('Reversed')),
            ],
            onChanged: (value) => setState(() => statusFilter = value ?? 'all'),
          ),
        ),
      ],
    );
  }

  Widget referralCard(Map<String, dynamic> data) {
    final referralId = textValue(data, 'referral_id', fallback: '');
    final rewardStatus = textValue(data, 'reward_status', fallback: 'pending');
    final paymentStatus = textValue(
      data,
      'payment_status',
      fallback: 'pending',
    );
    final paid = rewardStatus == 'paid' || paymentStatus == 'paid';
    final reversed = rewardStatus == 'reversed';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: panelDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 18,
              runSpacing: 10,
              children: [
                _referralInfoTile(
                  'Code',
                  textValue(data, 'referral_code'),
                  width: 130,
                ),
                _referralInfoTile(
                  'Referrer',
                  '${textValue(data, 'referrer_name')} (${textValue(data, 'referrer_client_id')})',
                  width: 260,
                ),
                _referralInfoTile(
                  'Referred',
                  '${textValue(data, 'referred_name')} (${textValue(data, 'referred_client_id')})',
                  width: 260,
                ),
                _referralInfoTile(
                  'Referred Email',
                  textValue(data, 'referred_email'),
                  width: 260,
                ),
                _referralInfoTile(
                  'Plan Amount',
                  'Rs. ${money(data['plan_amount'])}',
                  width: 150,
                ),
                _referralInfoTile(
                  'Reward',
                  'Rs. ${money(data['reward_amount'])}',
                  width: 150,
                ),
                _referralInfoTile('Payment', paymentStatus, width: 130),
                _referralInfoTile('Reward Status', rewardStatus, width: 150),
                _referralInfoTile(
                  'Created',
                  _formatReferralTime(data['date_time']),
                  width: 180,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (!paid && !reversed && referralId.isNotEmpty)
            ElevatedButton.icon(
              onPressed: () => markRewardPaid(referralId),
              icon: const Icon(Icons.check),
              label: const Text('Pay Reward'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          if (paid && referralId.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => reverseReward(referralId),
              icon: const Icon(Icons.undo),
              label: const Text('Reverse'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageShell(
      title: 'Referral',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          settingsPanel(),
          const SizedBox(height: 14),
          statsPanel(),
          const SizedBox(height: 14),
          filtersPanel(),
          const SizedBox(height: 14),
          Expanded(
            child: Builder(
              builder: (context) {
                if (loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (error.isNotEmpty) {
                  return Center(
                    child: Text(
                      error,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  );
                }
                final rows = visibleReferrals;
                if (rows.isEmpty) {
                  return const Center(
                    child: Text(
                      'No referrals',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: rows.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) => referralCard(rows[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AdminPageShell extends StatelessWidget {
  final String title;
  final Widget child;

  const AdminPageShell({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xff1e293b),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class AdminDataCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final List<String> fields;

  const AdminDataCard({super.key, required this.data, required this.fields});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: panelDecoration(),
      child: Wrap(
        spacing: 18,
        runSpacing: 10,
        children: fields.map((field) {
          return SizedBox(
            width: 220,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  field,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  data[field]?.toString() ?? '-',
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

BoxDecoration panelDecoration() {
  return BoxDecoration(
    color: const Color(0xff0f172a),
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: const Color(0xff334155)),
  );
}

InputDecoration inputDecoration(String label) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.white70),
    enabledBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: Colors.white24),
    ),
    focusedBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: Colors.blue),
    ),
  );
}
