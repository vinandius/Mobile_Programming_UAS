import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/accounts.dart';
import '../providers/account_provider.dart';
import '../utils/helpers.dart';
import 'account_detail_page.dart';
import 'add_account_page.dart';

class AccountsPage extends ConsumerWidget {
  const AccountsPage({super.key});

  static const _groups = ['Cash', 'Account', 'Card'];

  IconData _iconFor(String group) {
    switch (group) {
      case 'Cash':
        return Icons.payments_outlined;
      case 'Card':
        return Icons.credit_card;
      default:
        return Icons.account_balance_outlined;
    }
  }

  void _openForm(BuildContext context, {Accounts? existing}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddAccountPage(existing: existing)),
    );
  }

  Widget _cell(String label, int value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.black),
          ),
          const SizedBox(height: 4),
          Text(
            formatRupiah(value),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _groupHeader(String group, int total) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              group,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatRupiah(total),
            style: TextStyle(
              fontSize: 12,
              color: total < 0 ? expenseColor : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, Accounts a, int balance) {
    final primary = Theme.of(context).colorScheme.primary;

    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16),
      tileColor: Colors.white,
      leading: CircleAvatar(
        backgroundColor: primary.withValues(alpha: 0.12),
        child: Icon(_iconFor(a.group), color: primary),
      ),
      title: Text(a.name),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatRupiah(balance),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: balance < 0 ? expenseColor : Colors.black87,
            ),
          ),
        ],
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AccountDetailPage(accountId: a.id!),
          ),
        );
      },
    );
  }

  Widget _sectionCard(
    BuildContext context,
    String group,
    List<Accounts> accounts,
    Map<int, int> balances,
  ) {
    final items = accounts.where((a) => a.group == group).toList();
    final total = items.fold<int>(0, (s, a) => s + (balances[a.id] ?? 0));

    return Card(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _groupHeader(group, total),
            const Divider(height: 1),
            for (int i = 0; i < items.length; i++) ...[
              _tile(context, items[i], balances[items[i].id] ?? 0),
              if (i < items.length - 1) const Divider(height: 1),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountProvider);
    final balances = ref.watch(accountBalancesProvider);

    var assets = 0;
    var liabilities = 0;
    for (final b in balances.values) {
      if (b >= 0) {
        assets += b;
      } else {
        liabilities += b;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add account',
            onPressed: () => _openForm(context),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: accountsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Failed to load accounts: $e'),
          ),
        ),
        data: (accounts) {
          final groupNames = <String>{
            ..._groups,
            ...accounts.map((a) => a.group),
          };

          final visibleGroups = [
            for (final g in groupNames)
              if (accounts.any((a) => a.group == g)) g,
          ];

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Card(
                  color: Colors.white,
                  margin: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 12,
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          _cell('Assets', assets, incomeColor),
                          const VerticalDivider(width: 1),
                          _cell('Liabilities', liabilities, expenseColor),
                          const VerticalDivider(width: 1),
                          _cell('Total', assets + liabilities, Colors.black87),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: accounts.isEmpty
                    ? const Center(child: Text('No accounts yet'))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        child: Column(
                          children: [
                            for (int i = 0; i < visibleGroups.length; i++) ...[
                              _sectionCard(
                                context,
                                visibleGroups[i],
                                accounts,
                                balances,
                              ),
                              if (i < visibleGroups.length - 1)
                                const SizedBox(height: 12),
                            ],
                          ],
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _section(
    BuildContext context,
    String group,
    List<Accounts> accounts,
    Map<int, int> balances,
  ) {
    final items = accounts.where((a) => a.group == group).toList();
    if (items.isEmpty) return [];

    final total = items.fold<int>(0, (s, a) => s + (balances[a.id] ?? 0));

    return [
      Card(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.symmetric(horizontal: 4),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              _groupHeader(group, total),
              Divider(height: 1),
              for (int i = 0; i < items.length; i++) ...[
                _tile(context, items[i], balances[items[i].id] ?? 0),
                if (i < items.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      ),
    ];
  }
}
