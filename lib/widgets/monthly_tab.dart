import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/month_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/helpers.dart';
import '../../utils/tx_helpers.dart';

class MonthlyTab extends ConsumerStatefulWidget {
  final int? accountId;
  final bool showYearHeader;

  const MonthlyTab({super.key, this.accountId, this.showYearHeader = true});

  @override
  ConsumerState<MonthlyTab> createState() => _MonthlyTabState();
}

class _MonthlyTabState extends ConsumerState<MonthlyTab> {
  int? _expandedMonth;

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(selectedMonthProvider);
    final all = ref.watch(transactionProvider).value ?? [];

    final accountTxs = forAccount(all, widget.accountId);
    final yearly = yearlySummaries(accountTxs, month.year);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
      child: Card(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  ListView.separated(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: 12,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final s = yearly[i];
                      final isExpanded = _expandedMonth == i;

                      final monthTxs = accountTxs
                          .where(
                            (t) =>
                                t.date.year == month.year &&
                                t.date.month == i + 1,
                          )
                          .toList();

                      final days =
                          monthTxs.map((t) => t.date.day).toSet().toList()
                            ..sort((a, b) => b.compareTo(a));

                      return Column(
                        children: [
                          ListTile(
                            tileColor: Colors.white,
                            title: Text(monthsName[i]),
                            subtitle: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: formatRupiah(s.income),
                                    style: const TextStyle(color: incomeColor),
                                  ),
                                  const TextSpan(text: '   '),
                                  TextSpan(
                                    text: formatRupiah(s.expense),
                                    style: const TextStyle(color: expenseColor),
                                  ),
                                ],
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  formatRupiah(s.balance),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: s.balance < 0
                                        ? expenseColor
                                        : Colors.black87,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  isExpanded
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                  color: Colors.grey,
                                ),
                              ],
                            ),
                            onTap: () {
                              setState(() {
                                _expandedMonth = isExpanded ? null : i;
                              });
                            },
                          ),
                          if (isExpanded)
                            Container(
                              color: Colors.grey.shade50,
                              child: days.isEmpty
                                  ? const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      child: Center(
                                        child: Text(
                                          'No transactions',
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Column(
                                      children: [
                                        for (
                                          int d = 0;
                                          d < days.length;
                                          d++
                                        ) ...[
                                          const Divider(height: 1),
                                          _DateRow(
                                            label:
                                                '${days[d]} ${monthsName[i]}',
                                            summary: summarize(
                                              monthTxs.where(
                                                (t) => t.date.day == days[d],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                            ),
                        ],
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
  }
}

class _DateRow extends StatelessWidget {
  final String label;
  final Summary summary;

  const _DateRow({required this.label, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 10, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    style: const TextStyle(fontSize: 12),
                    children: [
                      TextSpan(
                        text: formatRupiah(summary.income),
                        style: const TextStyle(color: incomeColor),
                      ),
                      TextSpan(
                        text: formatRupiah(summary.expense),
                        style: const TextStyle(color: expenseColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatRupiah(summary.balance),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: summary.balance < 0 ? expenseColor : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
