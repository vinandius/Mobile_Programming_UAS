import 'package:flutter_riverpod/flutter_riverpod.dart';

enum TransactionType { income, expense, transfer }

class TransFilterState {
  final Set<TransactionType> types;
  final Set<String> accountIds;

  const TransFilterState({this.types = const {}, this.accountIds = const {}});

  bool get isActive => types.isNotEmpty || accountIds.isNotEmpty;

  TransFilterState copyWith({
    Set<TransactionType>? types,
    Set<String>? accountIds,
  }) {
    return TransFilterState(
      types: types ?? this.types,
      accountIds: accountIds ?? this.accountIds,
    );
  }

  bool matches({
    required TransactionType type,
    required String? accountId,
    required String? fromAccountId,
    required String? toAccountId,
  }) {
    if (types.isNotEmpty && !types.contains(type)) {
      return false;
    }

    if (accountIds.isNotEmpty) {
      if (type == TransactionType.transfer) {
        final matchFrom =
            fromAccountId != null && accountIds.contains(fromAccountId);
        final matchTo = toAccountId != null && accountIds.contains(toAccountId);
        if (!matchFrom && !matchTo) return false;
      } else {
        if (accountId == null || !accountIds.contains(accountId)) {
          return false;
        }
      }
    }

    return true;
  }
}

class TransFilterNotifier extends Notifier<TransFilterState> {
  @override
  TransFilterState build() => const TransFilterState();

  void applyFilter(TransFilterState newState) {
    state = newState;
  }

  void reset() {
    state = const TransFilterState();
  }
}

final transFilterProvider =
    NotifierProvider<TransFilterNotifier, TransFilterState>(
      TransFilterNotifier.new,
    );
