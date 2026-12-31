bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

DateTime _parseDateTime(dynamic value, {DateTime? fallback}) {
  if (value is String && value.isNotEmpty) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  return fallback ?? DateTime.now();
}

DateTime? _parseNullableDateTime(dynamic value) {
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}

enum TransactionType {
  pengeluaran,
  pemasukan,
  transfer;

  String get label {
    switch (this) {
      case TransactionType.pengeluaran:
        return 'Pengeluaran';
      case TransactionType.pemasukan:
        return 'Pemasukan';
      case TransactionType.transfer:
        return 'Transfer';
    }
  }

  String get jsonValue => name;

  static TransactionType fromJson(String? value) {
    for (final item in TransactionType.values) {
      if (item.name == value) return item;
    }
    return TransactionType.pengeluaran;
  }
}

enum DebtType {
  utang,
  piutang;

  String get label {
    switch (this) {
      case DebtType.utang:
        return 'Utang';
      case DebtType.piutang:
        return 'Piutang';
    }
  }

  String get jsonValue => name;

  static DebtType fromJson(String? value) {
    for (final item in DebtType.values) {
      if (item.name == value) return item;
    }
    return DebtType.utang;
  }
}

class Wallet {
  final String id;
  final String name;
  final int balance;
  final String iconName;
  final int colorValue;
  final bool isShared;
  final List<String> members;
  final DateTime createdAt;

  const Wallet({
    required this.id,
    required this.name,
    required this.balance,
    this.iconName = 'account_balance_wallet',
    this.colorValue = 0xFF0B3D2E,
    this.isShared = true,
    this.members = const <String>['Ayah', 'Ibu'],
    required this.createdAt,
  });

  Wallet copyWith({
    String? id,
    String? name,
    int? balance,
    String? iconName,
    int? colorValue,
    bool? isShared,
    List<String>? members,
    DateTime? createdAt,
  }) {
    return Wallet(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      iconName: iconName ?? this.iconName,
      colorValue: colorValue ?? this.colorValue,
      isShared: isShared ?? this.isShared,
      members: members ?? List<String>.from(this.members),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'balance': balance,
      'iconName': iconName,
      'colorValue': colorValue,
      'isShared': isShared,
      'members': members,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Wallet.fromJson(Map<String, dynamic> json) {
    final rawMembers = json['members'] as List<dynamic>?;
    return Wallet(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Dompet',
      balance: _parseInt(json['balance']),
      iconName: json['iconName'] as String? ?? 'account_balance_wallet',
      colorValue: _parseInt(json['colorValue'], fallback: 0xFF0B3D2E),
      isShared: json['isShared'] as bool? ?? true,
      members: rawMembers == null
          ? const <String>['Ayah', 'Ibu']
          : rawMembers.map((e) => e.toString()).toList(),
      createdAt: _parseDateTime(json['createdAt']),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Wallet &&
        other.id == id &&
        other.name == name &&
        other.balance == balance &&
        other.iconName == iconName &&
        other.colorValue == colorValue &&
        other.isShared == isShared &&
        _listEquals(other.members, members) &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        balance,
        iconName,
        colorValue,
        isShared,
        Object.hashAll(members),
        createdAt,
      );
}

class Pocket {
  final String id;
  final String walletId;
  final String name;
  final int balance;
  final int monthlyBudget;
  final String iconName;
  final int colorValue;
  final bool isQuickAdd;
  final DateTime createdAt;

  const Pocket({
    required this.id,
    required this.walletId,
    required this.name,
    required this.balance,
    required this.monthlyBudget,
    this.iconName = 'shopping_basket',
    this.colorValue = 0xFF0B3D2E,
    this.isQuickAdd = true,
    required this.createdAt,
  });

  double get remainingRatio {
    if (monthlyBudget <= 0) return 0.0;
    return (balance / monthlyBudget).clamp(0.0, 1.0);
  }

  int get spentFromBudget {
    if (monthlyBudget <= 0) return 0;
    final used = monthlyBudget - balance;
    return used < 0 ? 0 : used;
  }

  bool get isLowBalance => monthlyBudget > 0 && remainingRatio <= 0.2;

  bool get isOverBudget => balance < 0;

  Pocket copyWith({
    String? id,
    String? walletId,
    String? name,
    int? balance,
    int? monthlyBudget,
    String? iconName,
    int? colorValue,
    bool? isQuickAdd,
    DateTime? createdAt,
  }) {
    return Pocket(
      id: id ?? this.id,
      walletId: walletId ?? this.walletId,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      iconName: iconName ?? this.iconName,
      colorValue: colorValue ?? this.colorValue,
      isQuickAdd: isQuickAdd ?? this.isQuickAdd,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'walletId': walletId,
      'name': name,
      'balance': balance,
      'monthlyBudget': monthlyBudget,
      'iconName': iconName,
      'colorValue': colorValue,
      'isQuickAdd': isQuickAdd,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Pocket.fromJson(Map<String, dynamic> json) {
    return Pocket(
      id: json['id'] as String? ?? '',
      walletId: json['walletId'] as String? ?? '',
      name: json['name'] as String? ?? 'Kantong',
      balance: _parseInt(json['balance']),
      monthlyBudget: _parseInt(json['monthlyBudget']),
      iconName: json['iconName'] as String? ?? 'shopping_basket',
      colorValue: _parseInt(json['colorValue'], fallback: 0xFF0B3D2E),
      isQuickAdd: json['isQuickAdd'] as bool? ?? true,
      createdAt: _parseDateTime(json['createdAt']),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Pocket &&
        other.id == id &&
        other.walletId == walletId &&
        other.name == name &&
        other.balance == balance &&
        other.monthlyBudget == monthlyBudget &&
        other.iconName == iconName &&
        other.colorValue == colorValue &&
        other.isQuickAdd == isQuickAdd &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        walletId,
        name,
        balance,
        monthlyBudget,
        iconName,
        colorValue,
        isQuickAdd,
        createdAt,
      );
}

class Transaction {
  final String id;
  final TransactionType type;
  final int amount;
  final String walletId;
  final String? pocketId;
  final String? targetWalletId;
  final String? targetPocketId;
  final String category;
  final String note;
  final String memberName;
  final DateTime date;

  const Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.walletId,
    this.pocketId,
    this.targetWalletId,
    this.targetPocketId,
    required this.category,
    this.note = '',
    this.memberName = 'Ibu',
    required this.date,
  });

  bool get isExpense => type == TransactionType.pengeluaran;
  bool get isIncome => type == TransactionType.pemasukan;
  bool get isTransfer => type == TransactionType.transfer;

  Transaction copyWith({
    String? id,
    TransactionType? type,
    int? amount,
    String? walletId,
    String? pocketId,
    bool clearPocketId = false,
    String? targetWalletId,
    bool clearTargetWalletId = false,
    String? targetPocketId,
    bool clearTargetPocketId = false,
    String? category,
    String? note,
    String? memberName,
    DateTime? date,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      walletId: walletId ?? this.walletId,
      pocketId: clearPocketId ? null : (pocketId ?? this.pocketId),
      targetWalletId:
          clearTargetWalletId ? null : (targetWalletId ?? this.targetWalletId),
      targetPocketId:
          clearTargetPocketId ? null : (targetPocketId ?? this.targetPocketId),
      category: category ?? this.category,
      note: note ?? this.note,
      memberName: memberName ?? this.memberName,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.jsonValue,
      'amount': amount,
      'walletId': walletId,
      'pocketId': pocketId,
      'targetWalletId': targetWalletId,
      'targetPocketId': targetPocketId,
      'category': category,
      'note': note,
      'memberName': memberName,
      'date': date.toIso8601String(),
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String? ?? '',
      type: TransactionType.fromJson(json['type'] as String?),
      amount: _parseInt(json['amount']),
      walletId: json['walletId'] as String? ?? '',
      pocketId: json['pocketId'] as String?,
      targetWalletId: json['targetWalletId'] as String?,
      targetPocketId: json['targetPocketId'] as String?,
      category: json['category'] as String? ?? 'Umum',
      note: json['note'] as String? ?? '',
      memberName: json['memberName'] as String? ?? 'Ibu',
      date: _parseDateTime(json['date']),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Transaction &&
        other.id == id &&
        other.type == type &&
        other.amount == amount &&
        other.walletId == walletId &&
        other.pocketId == pocketId &&
        other.targetWalletId == targetWalletId &&
        other.targetPocketId == targetPocketId &&
        other.category == category &&
        other.note == note &&
        other.memberName == memberName &&
        other.date == date;
  }

  @override
  int get hashCode => Object.hash(
        id,
        type,
        amount,
        walletId,
        pocketId,
        targetWalletId,
        targetPocketId,
        category,
        note,
        memberName,
        date,
      );
}

class SavingsGoal {
  final String id;
  final String title;
  final int targetAmount;
  final int currentAmount;
  final String? walletId;
  final DateTime? targetDate;
  final String iconName;
  final int colorValue;
  final String note;
  final DateTime createdAt;

  const SavingsGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    this.walletId,
    this.targetDate,
    this.iconName = 'savings',
    this.colorValue = 0xFF0B3D2E,
    this.note = '',
    required this.createdAt,
  });

  double get progress {
    if (targetAmount <= 0) return 0.0;
    return (currentAmount / targetAmount).clamp(0.0, 1.0);
  }

  int get remainingAmount {
    final diff = targetAmount - currentAmount;
    return diff <= 0 ? 0 : diff;
  }

  bool get isCompleted => targetAmount > 0 && currentAmount >= targetAmount;

  SavingsGoal copyWith({
    String? id,
    String? title,
    int? targetAmount,
    int? currentAmount,
    String? walletId,
    bool clearWalletId = false,
    DateTime? targetDate,
    bool clearTargetDate = false,
    String? iconName,
    int? colorValue,
    String? note,
    DateTime? createdAt,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      walletId: clearWalletId ? null : (walletId ?? this.walletId),
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      iconName: iconName ?? this.iconName,
      colorValue: colorValue ?? this.colorValue,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'walletId': walletId,
      'targetDate': targetDate?.toIso8601String(),
      'iconName': iconName,
      'colorValue': colorValue,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    return SavingsGoal(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Tabungan Tujuan',
      targetAmount: _parseInt(json['targetAmount']),
      currentAmount: _parseInt(json['currentAmount']),
      walletId: json['walletId'] as String?,
      targetDate: _parseNullableDateTime(json['targetDate']),
      iconName: json['iconName'] as String? ?? 'savings',
      colorValue: _parseInt(json['colorValue'], fallback: 0xFF0B3D2E),
      note: json['note'] as String? ?? '',
      createdAt: _parseDateTime(json['createdAt']),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SavingsGoal &&
        other.id == id &&
        other.title == title &&
        other.targetAmount == targetAmount &&
        other.currentAmount == currentAmount &&
        other.walletId == walletId &&
        other.targetDate == targetDate &&
        other.iconName == iconName &&
        other.colorValue == colorValue &&
        other.note == note &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        targetAmount,
        currentAmount,
        walletId,
        targetDate,
        iconName,
        colorValue,
        note,
        createdAt,
      );
}

class Debt {
  final String id;
  final DebtType type;
  final String personName;
  final int totalAmount;
  final int paidAmount;
  final DateTime createdAt;
  final DateTime? dueDate;
  final String note;
  final bool isSettled;

  const Debt({
    required this.id,
    required this.type,
    required this.personName,
    required this.totalAmount,
    this.paidAmount = 0,
    required this.createdAt,
    this.dueDate,
    this.note = '',
    this.isSettled = false,
  });

  int get remainingAmount {
    if (isSettled) return 0;
    final diff = totalAmount - paidAmount;
    return diff <= 0 ? 0 : diff;
  }

  double get progress {
    if (totalAmount <= 0) return isSettled ? 1.0 : 0.0;
    if (isSettled) return 1.0;
    return (paidAmount / totalAmount).clamp(0.0, 1.0);
  }

  bool get isOverdue {
    if (isSettled || dueDate == null) return false;
    return dueDate!.isBefore(DateTime.now());
  }

  Debt copyWith({
    String? id,
    DebtType? type,
    String? personName,
    int? totalAmount,
    int? paidAmount,
    DateTime? createdAt,
    DateTime? dueDate,
    bool clearDueDate = false,
    String? note,
    bool? isSettled,
  }) {
    return Debt(
      id: id ?? this.id,
      type: type ?? this.type,
      personName: personName ?? this.personName,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      createdAt: createdAt ?? this.createdAt,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      note: note ?? this.note,
      isSettled: isSettled ?? this.isSettled,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.jsonValue,
      'personName': personName,
      'totalAmount': totalAmount,
      'paidAmount': paidAmount,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'note': note,
      'isSettled': isSettled,
    };
  }

  factory Debt.fromJson(Map<String, dynamic> json) {
    return Debt(
      id: json['id'] as String? ?? '',
      type: DebtType.fromJson(json['type'] as String?),
      personName: json['personName'] as String? ?? '',
      totalAmount: _parseInt(json['totalAmount']),
      paidAmount: _parseInt(json['paidAmount']),
      createdAt: _parseDateTime(json['createdAt']),
      dueDate: _parseNullableDateTime(json['dueDate']),
      note: json['note'] as String? ?? '',
      isSettled: json['isSettled'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Debt &&
        other.id == id &&
        other.type == type &&
        other.personName == personName &&
        other.totalAmount == totalAmount &&
        other.paidAmount == paidAmount &&
        other.createdAt == createdAt &&
        other.dueDate == dueDate &&
        other.note == note &&
        other.isSettled == isSettled;
  }

  @override
  int get hashCode => Object.hash(
        id,
        type,
        personName,
        totalAmount,
        paidAmount,
        createdAt,
        dueDate,
        note,
        isSettled,
      );
}

class BudgetAppData {
  final List<Wallet> wallets;
  final List<Pocket> pockets;
  final List<Transaction> transactions;
  final List<SavingsGoal> savingsGoals;
  final List<Debt> debts;
  final List<String> familyMembers;
  final String activeMember;

  const BudgetAppData({
    required this.wallets,
    required this.pockets,
    required this.transactions,
    required this.savingsGoals,
    required this.debts,
    this.familyMembers = const <String>['Ayah', 'Ibu'],
    this.activeMember = 'Ibu',
  });

  bool get isEmpty =>
      wallets.isEmpty &&
      pockets.isEmpty &&
      transactions.isEmpty &&
      savingsGoals.isEmpty &&
      debts.isEmpty;

  BudgetAppData copyWith({
    List<Wallet>? wallets,
    List<Pocket>? pockets,
    List<Transaction>? transactions,
    List<SavingsGoal>? savingsGoals,
    List<Debt>? debts,
    List<String>? familyMembers,
    String? activeMember,
  }) {
    return BudgetAppData(
      wallets: wallets ?? List<Wallet>.from(this.wallets),
      pockets: pockets ?? List<Pocket>.from(this.pockets),
      transactions: transactions ?? List<Transaction>.from(this.transactions),
      savingsGoals: savingsGoals ?? List<SavingsGoal>.from(this.savingsGoals),
      debts: debts ?? List<Debt>.from(this.debts),
      familyMembers: familyMembers ?? List<String>.from(this.familyMembers),
      activeMember: activeMember ?? this.activeMember,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'wallets': wallets.map((w) => w.toJson()).toList(),
      'pockets': pockets.map((p) => p.toJson()).toList(),
      'transactions': transactions.map((t) => t.toJson()).toList(),
      'savingsGoals': savingsGoals.map((s) => s.toJson()).toList(),
      'debts': debts.map((d) => d.toJson()).toList(),
      'familyMembers': familyMembers,
      'activeMember': activeMember,
    };
  }

  factory BudgetAppData.fromJson(Map<String, dynamic> json) {
    final rawWallets = json['wallets'] as List<dynamic>? ?? const <dynamic>[];
    final rawPockets = json['pockets'] as List<dynamic>? ?? const <dynamic>[];
    final rawTransactions =
        json['transactions'] as List<dynamic>? ?? const <dynamic>[];
    final rawSavings =
        json['savingsGoals'] as List<dynamic>? ?? const <dynamic>[];
    final rawDebts = json['debts'] as List<dynamic>? ?? const <dynamic>[];
    final rawMembers = json['familyMembers'] as List<dynamic>?;

    final members = rawMembers == null || rawMembers.isEmpty
        ? const <String>['Ayah', 'Ibu']
        : rawMembers.map((e) => e.toString()).toList();

    final savedActive = json['activeMember'] as String?;
    final resolvedActive =
        (savedActive != null && members.contains(savedActive))
            ? savedActive
            : members.first;

    return BudgetAppData(
      wallets: rawWallets
          .whereType<Map<String,dynamic>>()
          .map(Wallet.fromJson)
          .toList(),
      pockets: rawPockets
          .whereType<Map<String,dynamic>>()
          .map(Pocket.fromJson)
          .toList(),
      transactions: rawTransactions
          .whereType<Map<String,dynamic>>()
          .map(Transaction.fromJson)
          .toList(),
      savingsGoals: rawSavings
          .whereType<Map<String,dynamic>>()
          .map(SavingsGoal.fromJson)
          .toList(),
      debts: rawDebts
          .whereType<Map<String,dynamic>>()
          .map(Debt.fromJson)
          .toList(),
      familyMembers: members,
      activeMember: resolvedActive,
    );
  }
}