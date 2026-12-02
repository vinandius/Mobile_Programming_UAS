import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/accounts.dart';
import '../models/transaction.dart';
import 'transaction_provider.dart';

class TransFilter {
  final Set<int> excludedAccounts;
  final Set<String> excludedIncomeCategories;
  final Set<String> excludedExpenseCategories;

  const TransFilter({
    this.excludedAccounts = const {},
    this.excludedIncomeCategories = const {},
    this.excludedExpenseCategories = const {},
  });

  bool get isActive =>
      excludedAccounts.isNotEmpty ||
      excludedIncomeCategories.isNotEmpty ||
      excludedExpenseCategories.isNotEmpty;

  TransFilter copyWith({
    Set<int>? excludedAccounts,
    Set<String>? excludedIncomeCategories,
    Set<String>? excludedExpenseCategories,
  }) {
    return TransFilter(
      excludedAccounts: excludedAccounts ?? this.excludedAccounts,
      excludedIncomeCategories:
          excludedIncomeCategories ?? this.excludedIncomeCategories,
      excludedExpenseCategories:
          excludedExpenseCategories ?? this.excludedExpenseCategories,
    );
  }

  bool accountAllowed(int id) => !excludedAccounts.contains(id);

  bool categoryAllowed(String type, String category) {
    if (type == 'income') return !excludedIncomeCategories.contains(category);
    if (type == 'expense') return !excludedExpenseCategories.contains(category);
    return true;
  }

  bool allows(Transaction t) {
    if (t.type == 'transfer') {
      final to = t.toAccountId;
      return accountAllowed(t.accountId) || (to != null && accountAllowed(to));
    }
    return accountAllowed(t.accountId) && categoryAllowed(t.type, t.category);
  }

  TransFilter toggleAccount(int id) {
    final next = {...excludedAccounts};
    if (!next.add(id)) next.remove(id);
    return copyWith(excludedAccounts: next);
  }

  TransFilter toggleCategory(String type, String name) {
    if (type == 'income') {
      final next = {...excludedIncomeCategories};
      if (!next.add(name)) next.remove(name);
      return copyWith(excludedIncomeCategories: next);
    }
    final next = {...excludedExpenseCategories};
    if (!next.add(name)) next.remove(name);
    return copyWith(excludedExpenseCategories: next);
  }
}

class TransFilterNotifier extends Notifier<TransFilter> {
  @override
  TransFilter build() => const TransFilter();

  void apply(TransFilter filter) => state = filter;
  void clear() => state = const TransFilter();
}

final transFilterProvider = NotifierProvider<TransFilterNotifier, TransFilter>(
  TransFilterNotifier.new,
);

final filteredTransactionsProvider = Provider<AsyncValue<List<Transaction>>>((
  ref,
) {
  final all = ref.watch(transactionProvider);
  final filter = ref.watch(transFilterProvider);
  if (!filter.isActive) return all;
  return all.whenData((list) => list.where(filter.allows).toList());
});

String describeAccounts(TransFilter f, List<Accounts> accounts) {
  if (accounts.isEmpty) return '';
  final names = [
    for (final a in accounts)
      if (f.accountAllowed(a.id!)) a.name,
  ];
  if (names.length == accounts.length) return 'All accounts';
  if (names.isEmpty) return 'No account selected';
  return names.join(', ');
}

String describeFilter(TransFilter f, List<Accounts> accounts) {
  final parts = <String>[];
  if (f.excludedAccounts.isNotEmpty) parts.add(describeAccounts(f, accounts));
  if (f.excludedIncomeCategories.isNotEmpty ||
      f.excludedExpenseCategories.isNotEmpty) {
    parts.add('Categories filtered');
  }
  return parts.join(' • ');
}
