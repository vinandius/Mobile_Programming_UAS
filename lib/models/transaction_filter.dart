class TransactionFilter {
  final String? type;
  final int? accountId;
  final String? category;
  final String keyword;

  const TransactionFilter({
    this.type,
    this.accountId,
    this.category,
    this.keyword = '',
  });

  TransactionFilter copyWith({
    String? type,
    int? accountId,
    String? category,
    String? keyword,
    bool clearType = false,
    bool clearAccount = false,
    bool clearCategory = false,
  }) {
    return TransactionFilter(
      type: clearType ? null : type ?? this.type,
      accountId: clearAccount ? null : accountId ?? this.accountId,
      category: clearCategory ? null : category ?? this.category,
      keyword: keyword ?? this.keyword,
    );
  }
}
