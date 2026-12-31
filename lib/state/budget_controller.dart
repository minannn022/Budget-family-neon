// FILE: lib/state/budget_controller.dart

import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/storage.dart';

class BudgetController extends ChangeNotifier {
  BudgetController([StorageService? storage])
      : _storage = storage ?? StorageService();

  final StorageService _storage;
  BudgetAppData? _data;
  bool isLoading = true;

  BudgetAppData get data {
    final d = _data;
    if (d == null) {
      return const BudgetAppData(
        wallets: <Wallet>[],
        pockets: <Pocket>[],
        transactions: <Transaction>[],
        savingsGoals: <SavingsGoal>[],
        debts: <Debt>[],
      );
    }
    return d;
  }

  List<Wallet> get wallets => data.wallets;
  List<Pocket> get pockets => data.pockets;

  List<Transaction> get transactions {
    final list = List<Transaction>.from(data.transactions);
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<SavingsGoal> get savingsGoals => data.savingsGoals;
  List<Debt> get debts => data.debts;
  List<String> get familyMembers => data.familyMembers;
  String get activeMember => data.activeMember;

  int get totalBalance => wallets.fold(0, (sum, w) => sum + w.balance);
  int get totalPocketBalance => pockets.fold(0, (sum, p) => sum + p.balance);

  // ─── Load ───────────────────────────────────────────────────────────

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    _data = await _storage.loadData();
    isLoading = false;
    notifyListeners();
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  // ─── Lookup helpers ─────────────────────────────────────────────────

  Wallet? walletById(String id) {
    for (final w in wallets) {
      if (w.id == id) return w;
    }
    return null;
  }

  Pocket? pocketById(String id) {
    for (final p in pockets) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Pocket> pocketsOfWallet(String walletId) =>
      pockets.where((p) => p.walletId == walletId).toList();

  List<Transaction> transactionsOfMonth(DateTime month) {
    return data.transactions
        .where((t) => t.date.year == month.year && t.date.month == month.month)
        .toList();
  }

  int totalPengeluaranBulan([DateTime? month]) {
    final m = month ?? DateTime.now();
    return transactionsOfMonth(m)
        .where((t) => t.isExpense)
        .fold(0, (sum, t) => sum + t.amount);
  }

  int totalPemasukanBulan([DateTime? month]) {
    final m = month ?? DateTime.now();
    return transactionsOfMonth(m)
        .where((t) => t.isIncome)
        .fold(0, (sum, t) => sum + t.amount);
  }

  // ─── Internal balance helpers ───────────────────────────────────────

  List<Wallet> _adjustWallet(List<Wallet> list, String id, int delta) {
    return list.map((w) {
      if (w.id == id) return w.copyWith(balance: w.balance + delta);
      return w;
    }).toList();
  }

  List<Pocket> _adjustPocket(List<Pocket> list, String id, int delta) {
    return list.map((p) {
      if (p.id == id) return p.copyWith(balance: p.balance + delta);
      return p;
    }).toList();
  }

  ({List<Wallet> wallets, List<Pocket> pockets}) _applyTxEffect(
    List<Wallet> wallets,
    List<Pocket> pockets,
    Transaction tx,
    bool reverse,
  ) {
    final sign = reverse ? -1 : 1;
    var w = wallets;
    var p = pockets;

    switch (tx.type) {
      case TransactionType.pengeluaran:
        w = _adjustWallet(w, tx.walletId, -tx.amount * sign);
        if (tx.pocketId != null) {
          p = _adjustPocket(p, tx.pocketId!, -tx.amount * sign);
        }
        break;
      case TransactionType.pemasukan:
        w = _adjustWallet(w, tx.walletId, tx.amount * sign);
        if (tx.pocketId != null) {
          p = _adjustPocket(p, tx.pocketId!, tx.amount * sign);
        }
        break;
      case TransactionType.transfer:
        // Sumber
        if (tx.pocketId != null) {
          p = _adjustPocket(p, tx.pocketId!, -tx.amount * sign);
        } else {
          w = _adjustWallet(w, tx.walletId, -tx.amount * sign);
        }
        // Tujuan
        if (tx.targetPocketId != null) {
          p = _adjustPocket(p, tx.targetPocketId!, tx.amount * sign);
        } else if (tx.targetWalletId != null) {
          w = _adjustWallet(w, tx.targetWalletId!, tx.amount * sign);
        }
        break;
    }

    return (wallets: w, pockets: p);
  }

  Transaction? _findTransaction(String id) {
    for (final t in data.transactions) {
      if (t.id == id) return t;
    }
    return null;
  }

  SavingsGoal? _findGoal(String id) {
    for (final g in savingsGoals) {
      if (g.id == id) return g;
    }
    return null;
  }

  Future<void> _commit(BudgetAppData newData) async {
    _data = newData;
    await _storage.saveData(newData);
    notifyListeners();
  }

  // ─── Wallet CRUD ───────────────────────────────────────────────────

  Future<void> addWallet(
    String name,
    int balance,
    String iconName,
    int colorValue,
  ) async {
    final wallet = Wallet(
      id: _newId(),
      name: name,
      balance: balance,
      iconName: iconName,
      colorValue: colorValue,
      createdAt: DateTime.now(),
    );
    await _commit(data.copyWith(wallets: <Wallet>[...wallets, wallet]));
  }

  Future<void> updateWallet(Wallet wallet) async {
    await _commit(data.copyWith(
      wallets: wallets.map((w) => w.id == wallet.id ? wallet : w).toList(),
    ));
  }

  Future<void> deleteWallet(String id) async {
    await _commit(data.copyWith(
      wallets: wallets.where((w) => w.id != id).toList(),
      pockets: pockets.where((p) => p.walletId != id).toList(),
    ));
  }

  // ─── Pocket CRUD ───────────────────────────────────────────────────

  Future<void> addPocket({
    required String walletId,
    required String name,
    required int balance,
    required int monthlyBudget,
    String iconName = 'shopping_basket',
    int colorValue = 0xFF0B3D2E,
    bool isQuickAdd = true,
  }) async {
    final pocket = Pocket(
      id: _newId(),
      walletId: walletId,
      name: name,
      balance: balance,
      monthlyBudget: monthlyBudget,
      iconName: iconName,
      colorValue: colorValue,
      isQuickAdd: isQuickAdd,
      createdAt: DateTime.now(),
    );
    await _commit(data.copyWith(pockets: <Pocket>[...pockets, pocket]));
  }

  Future<void> updatePocket(Pocket pocket) async {
    await _commit(data.copyWith(
      pockets: pockets.map((p) => p.id == pocket.id ? pocket : p).toList(),
    ));
  }

  Future<void> deletePocket(String id) async {
    await _commit(data.copyWith(
      pockets: pockets.where((p) => p.id != id).toList(),
    ));
  }

  // ─── Transaction CRUD ──────────────────────────────────────────────

  Future<void> addTransaction({
    required TransactionType type,
    required int amount,
    required String walletId,
    String? pocketId,
    String? targetWalletId,
    String? targetPocketId,
    required String category,
    String note = '',
    String memberName = 'Ibu',
    DateTime? date,
  }) async {
    final tx = Transaction(
      id: _newId(),
      type: type,
      amount: amount,
      walletId: walletId,
      pocketId: pocketId,
      targetWalletId: targetWalletId,
      targetPocketId: targetPocketId,
      category: category,
      note: note,
      memberName: memberName,
      date: date ?? DateTime.now(),
    );

    var wallets = List<Wallet>.from(this.wallets);
    var pockets = List<Pocket>.from(this.pockets);
    final r = _applyTxEffect(wallets, pockets, tx, false);

    await _commit(data.copyWith(
      wallets: r.wallets,
      pockets: r.pockets,
      transactions: <Transaction>[...data.transactions, tx],
    ));
  }

  Future<void> deleteTransaction(String id) async {
    final tx = _findTransaction(id);
    if (tx == null) return;

    var wallets = List<Wallet>.from(this.wallets);
    var pockets = List<Pocket>.from(this.pockets);
    final r = _applyTxEffect(wallets, pockets, tx, true);

    await _commit(data.copyWith(
      wallets: r.wallets,
      pockets: r.pockets,
      transactions: data.transactions.where((t) => t.id != id).toList(),
    ));
  }

  Future<void> updateTransaction(Transaction oldTx, Transaction newTx) async {
    final updated = newTx.copyWith(id: oldTx.id);

    var wallets = List<Wallet>.from(this.wallets);
    var pockets = List<Pocket>.from(this.pockets);
    var r = _applyTxEffect(wallets, pockets, oldTx, true);
    r = _applyTxEffect(r.wallets, r.pockets, updated, false);

    await _commit(data.copyWith(
      wallets: r.wallets,
      pockets: r.pockets,
      transactions: data.transactions
          .map((t) => t.id == oldTx.id ? updated : t)
          .toList(),
    ));
  }

  // ─── Savings Goal CRUD ─────────────────────────────────────────────

  Future<void> addSavingsGoal({
    required String title,
    required int targetAmount,
    int currentAmount = 0,
    String? walletId,
    DateTime? targetDate,
    String iconName = 'savings',
    int colorValue = 0xFF0B3D2E,
    String note = '',
  }) async {
    final goal = SavingsGoal(
      id: _newId(),
      title: title,
      targetAmount: targetAmount,
      currentAmount: currentAmount,
      walletId: walletId,
      targetDate: targetDate,
      iconName: iconName,
      colorValue: colorValue,
      note: note,
      createdAt: DateTime.now(),
    );
    await _commit(
        data.copyWith(savingsGoals: <SavingsGoal>[...savingsGoals, goal]));
  }

  Future<void> updateSavingsGoal(SavingsGoal goal) async {
    await _commit(data.copyWith(
      savingsGoals:
          savingsGoals.map((g) => g.id == goal.id ? goal : g).toList(),
    ));
  }

  Future<void> deleteSavingsGoal(String id) async {
    await _commit(data.copyWith(
      savingsGoals: savingsGoals.where((g) => g.id != id).toList(),
    ));
  }

  Future<void> depositSavings(
    String goalId,
    int amount, {
    String? walletId,
  }) async {
    final goal = _findGoal(goalId);
    if (goal == null) return;

    var wallets = List<Wallet>.from(this.wallets);
    if (walletId != null) {
      wallets = _adjustWallet(wallets, walletId, -amount);
    }
    final goals = savingsGoals.map((g) {
      if (g.id == goalId) {
        return g.copyWith(currentAmount: g.currentAmount + amount);
      }
      return g;
    }).toList();

    await _commit(data.copyWith(wallets: wallets, savingsGoals: goals));
  }

  Future<void> withdrawSavings(
    String goalId,
    int amount, {
    String? walletId,
  }) async {
    final goal = _findGoal(goalId);
    if (goal == null) return;

    int actual = amount;
    if (actual < 0) actual = 0;
    if (actual > goal.currentAmount) actual = goal.currentAmount;

    var wallets = List<Wallet>.from(this.wallets);
    if (walletId != null) {
      wallets = _adjustWallet(wallets, walletId, actual);
    }
    final goals = savingsGoals.map((g) {
      if (g.id == goalId) {
        return g.copyWith(currentAmount: g.currentAmount - actual);
      }
      return g;
    }).toList();

    await _commit(data.copyWith(wallets: wallets, savingsGoals: goals));
  }

  // ─── Debt CRUD ─────────────────────────────────────────────────────

  Future<void> addDebt({
    required DebtType type,
    required String personName,
    required int totalAmount,
    int paidAmount = 0,
    DateTime? dueDate,
    String note = '',
    bool isSettled = false,
  }) async {
    final debt = Debt(
      id: _newId(),
      type: type,
      personName: personName,
      totalAmount: totalAmount,
      paidAmount: paidAmount,
      createdAt: DateTime.now(),
      dueDate: dueDate,
      note: note,
      isSettled: isSettled,
    );
    await _commit(data.copyWith(debts: <Debt>[...debts, debt]));
  }

  Future<void> updateDebt(Debt debt) async {
    await _commit(data.copyWith(
      debts: debts.map((d) => d.id == debt.id ? debt : d).toList(),
    ));
  }

  Future<void> deleteDebt(String id) async {
    await _commit(data.copyWith(
      debts: debts.where((d) => d.id != id).toList(),
    ));
  }

  Future<void> payDebt(String debtId, int amount) async {
    final newDebts = debts.map((d) {
      if (d.id == debtId) {
        final newPaid = d.paidAmount + amount;
        final settled = newPaid >= d.totalAmount;
        return d.copyWith(
          paidAmount: settled ? d.totalAmount : newPaid,
          isSettled: settled,
        );
      }
      return d;
    }).toList();

    await _commit(data.copyWith(debts: newDebts));
  }

  // ─── Family ────────────────────────────────────────────────────────

  Future<void> setActiveMember(String name) async {
    await _commit(data.copyWith(activeMember: name));
  }

  Future<void> addFamilyMember(String name) async {
    if (familyMembers.contains(name)) return;
    await _commit(
        data.copyWith(familyMembers: <String>[...familyMembers, name]));
  }
}
