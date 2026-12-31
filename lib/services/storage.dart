import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class StorageService {
  static const String _dataKey = 'budget_family_neon_data_v1';
  static const String _initializedKey = 'budget_family_neon_initialized_v1';

  const StorageService();

  Future<BudgetAppData> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_dataKey);
    final isInitialized = prefs.getBool(_initializedKey) ?? false;

    if (raw != null && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final parsed = BudgetAppData.fromJson(decoded);
          if (!parsed.isEmpty || isInitialized) {
            return parsed;
          }
        }
      } catch (_) {
        // Jika data korup, pulihkan dengan data contoh awal.
      }
    }

    final seed = createSeedData();
    await saveData(seed);
    return seed;
  }

  Future<bool> saveData(BudgetAppData data) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(data.toJson());
    final saved = await prefs.setString(_dataKey, encoded);
    await prefs.setBool(_initializedKey, true);
    return saved;
  }

  Future<BudgetAppData> resetToSeedData() async {
    final seed = createSeedData();
    await saveData(seed);
    return seed;
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_dataKey);
    await prefs.remove(_initializedKey);
  }

  Future<String> exportAsJson(BudgetAppData data) async {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(data.toJson());
  }

  Future<BudgetAppData?> importFromJson(String rawJson) async {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return null;
      final parsed = BudgetAppData.fromJson(decoded);
      await saveData(parsed);
      return parsed;
    } catch (_) {
      return null;
    }
  }

  static BudgetAppData createSeedData() {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1, 9, 0);

    final wallets = <Wallet>[
      Wallet(
        id: 'w_keluarga',
        name: 'Dompet Keluarga',
        balance: 9850000,
        iconName: 'account_balance_wallet',
        colorValue: 0xFF0B3D2E,
        isShared: true,
        members: const <String>['Ayah', 'Ibu'],
        createdAt: monthStart,
      ),
      Wallet(
        id: 'w_rekening',
        name: 'Rekening Bersama BCA',
        balance: 26400000,
        iconName: 'account_balance',
        colorValue: 0xFF145A43,
        isShared: true,
        members: const <String>['Ayah', 'Ibu'],
        createdAt: monthStart,
      ),
      Wallet(
        id: 'w_tunai',
        name: 'Kas Tunai Rumah',
        balance: 1630000,
        iconName: 'payments',
        colorValue: 0xFFC9A227,
        isShared: true,
        members: const <String>['Ayah', 'Ibu'],
        createdAt: monthStart,
      ),
    ];

    final pockets = <Pocket>[
      Pocket(
        id: 'p_dapur',
        walletId: 'w_keluarga',
        name: 'Belanja Dapur',
        balance: 2615000,
        monthlyBudget: 4000000,
        iconName: 'shopping_basket',
        colorValue: 0xFF0B3D2E,
        isQuickAdd: true,
        createdAt: monthStart,
      ),
      Pocket(
        id: 'p_tagihan',
        walletId: 'w_keluarga',
        name: 'Listrik & Tagihan',
        balance: 1350000,
        monthlyBudget: 2500000,
        iconName: 'bolt',
        colorValue: 0xFFC9A227,
        isQuickAdd: true,
        createdAt: monthStart,
      ),
      Pocket(
        id: 'p_anak',
        walletId: 'w_keluarga',
        name: 'Pendidikan Anak',
        balance: 2200000,
        monthlyBudget: 3000000,
        iconName: 'school',
        colorValue: 0xFF1B6B50,
        isQuickAdd: true,
        createdAt: monthStart,
      ),
      Pocket(
        id: 'p_transport',
        walletId: 'w_tunai',
        name: 'Transport & Bensin',
        balance: 950000,
        monthlyBudget: 1500000,
        iconName: 'directions_car',
        colorValue: 0xFF2D6A4F,
        isQuickAdd: true,
        createdAt: monthStart,
      ),
      Pocket(
        id: 'p_makan',
        walletId: 'w_tunai',
        name: 'Makan Luar & Kopi',
        balance: 680000,
        monthlyBudget: 1200000,
        iconName: 'restaurant',
        colorValue: 0xFFB08A1E,
        isQuickAdd: true,
        createdAt: monthStart,
      ),
      Pocket(
        id: 'p_sehat',
        walletId: 'w_rekening',
        name: 'Kesehatan & Obat',
        balance: 1250000,
        monthlyBudget: 1500000,
        iconName: 'medical_services',
        colorValue: 0xFF1E5141,
        isQuickAdd: true,
        createdAt: monthStart,
      ),
    ];

    final transactions = <Transaction>[
      Transaction(
        id: 'tx_1',
        type: TransactionType.pemasukan,
        amount: 14500000,
        walletId: 'w_rekening',
        category: 'Gaji Bulanan',
        note: 'Gaji bulanan Ayah',
        memberName: 'Ayah',
        date: now.subtract(const Duration(days: 6, hours: 3)),
      ),
      Transaction(
        id: 'tx_2',
        type: TransactionType.pemasukan,
        amount: 9500000,
        walletId: 'w_rekening',
        category: 'Gaji Bulanan',
        note: 'Gaji bulanan Ibu',
        memberName: 'Ibu',
        date: now.subtract(const Duration(days: 6, hours: 1)),
      ),
      Transaction(
        id: 'tx_3',
        type: TransactionType.transfer,
        amount: 10000000,
        walletId: 'w_rekening',
        targetWalletId: 'w_keluarga',
        category: 'Alokasi Bulanan',
        note: 'Isi saldo Dompet Keluarga',
        memberName: 'Ayah',
        date: now.subtract(const Duration(days: 5, hours: 2)),
      ),
      Transaction(
        id: 'tx_4',
        type: TransactionType.pengeluaran,
        amount: 1150000,
        walletId: 'w_keluarga',
        pocketId: 'p_tagihan',
        category: 'Listrik & Tagihan',
        note: 'Token listrik & internet rumah',
        memberName: 'Ayah',
        date: now.subtract(const Duration(days: 4, hours: 4)),
      ),
      Transaction(
        id: 'tx_5',
        type: TransactionType.pengeluaran,
        amount: 800000,
        walletId: 'w_keluarga',
        pocketId: 'p_anak',
        category: 'Pendidikan Anak',
        note: 'Biaya les bulanan',
        memberName: 'Ibu',
        date: now.subtract(const Duration(days: 3, hours: 5)),
      ),
      Transaction(
        id: 'tx_6',
        type: TransactionType.pengeluaran,
        amount: 485000,
        walletId: 'w_keluarga',
        pocketId: 'p_dapur',
        category: 'Belanja Dapur',
        note: 'Sayur, buah, dan lauk mingguan',
        memberName: 'Ibu',
        date: now.subtract(const Duration(days: 2, hours: 2)),
      ),
      Transaction(
        id: 'tx_7',
        type: TransactionType.pengeluaran,
        amount: 350000,
        walletId: 'w_tunai',
        pocketId: 'p_transport',
        category: 'Transport & Bensin',
        note: 'Isi bensin penuh',
        memberName: 'Ayah',
        date: now.subtract(const Duration(days: 1, hours: 6)),
      ),
      Transaction(
        id: 'tx_8',
        type: TransactionType.pengeluaran,
        amount: 320000,
        walletId: 'w_tunai',
        pocketId: 'p_makan',
        category: 'Makan Luar & Kopi',
        note: 'Makan malam keluarga akhir pekan',
        memberName: 'Ayah',
        date: now.subtract(const Duration(hours: 18)),
      ),
      Transaction(
        id: 'tx_9',
        type: TransactionType.pengeluaran,
        amount: 250000,
        walletId: 'w_rekening',
        pocketId: 'p_sehat',
        category: 'Kesehatan & Obat',
        note: 'Vitamin anak & apotek',
        memberName: 'Ibu',
        date: now.subtract(const Duration(hours: 4)),
      ),
    ];

    final savingsGoals = <SavingsGoal>[
      SavingsGoal(
        id: 'sg_darurat',
        title: 'Dana Darurat Keluarga',
        targetAmount: 60000000,
        currentAmount: 38500000,
        walletId: 'w_rekening',
        targetDate: DateTime(now.year + 1, 6, 30),
        iconName: 'shield',
        colorValue: 0xFF0B3D2E,
        note: 'Target 6 bulan biaya hidup keluarga',
        createdAt: monthStart,
      ),
      SavingsGoal(
        id: 'sg_liburan',
        title: 'Liburan Keluarga Akhir Tahun',
        targetAmount: 15000000,
        currentAmount: 9250000,
        walletId: 'w_rekening',
        targetDate: DateTime(now.year, 12, 20),
        iconName: 'flight',
        colorValue: 0xFFC9A227,
        note: 'Tiket, penginapan, dan kuliner',
        createdAt: monthStart,
      ),
      SavingsGoal(
        id: 'sg_sekolah',
        title: 'Dana Pendidikan Anak',
        targetAmount: 25000000,
        currentAmount: 14000000,
        walletId: 'w_keluarga',
        targetDate: DateTime(now.year + 1, 7, 1),
        iconName: 'school',
        colorValue: 0xFF145A43,
        note: 'Persiapan biaya masuk tahun ajaran baru',
        createdAt: monthStart,
      ),
    ];

    final debts = <Debt>[
      Debt(
        id: 'd_utang_1',
        type: DebtType.utang,
        personName: 'Pak Hendra (Renovasi Dapur)',
        totalAmount: 8000000,
        paidAmount: 5000000,
        createdAt: now.subtract(const Duration(days: 60)),
        dueDate: now.add(const Duration(days: 45)),
        note: 'Sisa 3 kali cicilan per bulan',
        isSettled: false,
      ),
      Debt(
        id: 'd_piutang_1',
        type: DebtType.piutang,
        personName: 'Mas Dimas',
        totalAmount: 3500000,
        paidAmount: 1500000,
        createdAt: now.subtract(const Duration(days: 30)),
        dueDate: now.add(const Duration(days: 20)),
        note: 'Pinjaman modal usaha sementara',
        isSettled: false,
      ),
      Debt(
        id: 'd_piutang_2',
        type: DebtType.piutang,
        personName: 'Bu Sari',
        totalAmount: 750000,
        paidAmount: 750000,
        createdAt: now.subtract(const Duration(days: 25)),
        dueDate: now.subtract(const Duration(days: 5)),
        note: 'Talangan konsumsi arisan komplek',
        isSettled: true,
      ),
    ];

    return BudgetAppData(
      wallets: wallets,
      pockets: pockets,
      transactions: transactions,
      savingsGoals: savingsGoals,
      debts: debts,
      familyMembers: const <String>['Ayah', 'Ibu'],
      activeMember: 'Ibu',
    );
  }
}