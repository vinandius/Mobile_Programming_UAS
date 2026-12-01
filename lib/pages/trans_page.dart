import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/month_provider.dart';
import '../widgets/month_selector.dart';
import '../widgets/year_selector.dart';
import '../widgets/summary_row.dart';
import 'add_transaction_page.dart';
import '../widgets/calendar_tab.dart';
import '../widgets/daily_tab.dart';
import '../widgets/monthly_tab.dart';
import '../widgets/note_tab.dart';
import '../widgets/total_tab.dart';

class TransPage extends ConsumerStatefulWidget {
  const TransPage({super.key});

  @override
  ConsumerState<TransPage> createState() => _TransPageState();
}

class _TransPageState extends ConsumerState<TransPage> {
  int _selectedTab = 0;

  static const _tabLabels = ['Daily', 'Calendar', 'Month', 'Total', 'Note'];

  static const _tabs = [
    DailyTab(),
    CalendarTab(),
    MonthlyTab(showYearHeader: false),
    TotalTab(),
    NoteTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(monthlySummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: _selectedTab == 2 ? const YearSelector() : const MonthSelector(),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  for (int i = 0; i < _tabLabels.length; i++)
                    ButtonSegment<int>(
                      value: i,
                      label: Text(
                        _tabLabels[i],
                        style: TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                selected: {_selectedTab},
                onSelectionChanged: (s) =>
                    setState(() => _selectedTab = s.first),
              ),
            ),
          ),
          SummaryRow(summary: summary),
          SizedBox(height: 8),
          Expanded(
            child: IndexedStack(index: _selectedTab, children: _tabs),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xFF00897B),
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
