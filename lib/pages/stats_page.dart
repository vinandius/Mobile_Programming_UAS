import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/stats_provider.dart';
import '../utils/category_stats.dart';
import '../utils/helpers.dart';
import '../widgets/period_selector.dart';
import '../widgets/piechart_label.dart';
import '../widgets/statsmode_selector.dart';

class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  String _type = 'income';

  Future<void> _pickRange() async {
    final current = ref.read(statsPeriodProvider).range;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: current,
    );

    if (picked != null) {
      ref.read(statsPeriodProvider.notifier).setCustomRange(picked);
    }
  }

  Future<void> _selectMode(StatsMode mode) async {
    if (mode == StatsMode.period) {
      await _pickRange();
      return;
    }
    ref.read(statsPeriodProvider.notifier).setMode(mode);
  }

  @override
  Widget build(BuildContext context) {
    final txs = ref.watch(statsTransactionsProvider);
    final stats = categoryStats(txs, _type);
    final total = stats.fold<int>(0, (a, s) => a + s.total);
    final period = ref.watch(statsPeriodProvider);

    return Scaffold(
      appBar: AppBar(
        title: PeriodSelector(onPickRange: _pickRange),
        actions: [
          StatsmodeSelector(value: period.mode, onChanged: _selectMode),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 'income', label: Text('Income')),
                  ButtonSegment(value: 'expense', label: Text('Expense')),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
            ),
          ),
          Expanded(
            child: stats.isEmpty
                ? Center(child: Text('No data found'))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      Center(
                        child: Text(
                          'Total:  ${formatRupiah(total)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      PiechartLabel(stats: stats),
                      const SizedBox(height: 8),
                      Card(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              for (int s = 0; s < stats.length; s++)
                                Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 56,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 6,
                                            ),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: colorForCategory(
                                                stats[s].category,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              stats[s].percent < 1
                                                  ? '<1%'
                                                  : '${stats[s].percent.round()}%',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Expanded(
                                            child: Text(stats[s].category),
                                          ),
                                          Text(
                                            formatRupiah(stats[s].total),
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (s != stats.length - 1)
                                      Divider(height: 5),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
