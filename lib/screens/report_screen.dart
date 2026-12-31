import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../state/budget_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_registry.dart';
import '../widgets/common_widgets.dart';

class ReportScreen extends StatefulWidget {
  final BudgetController controller;
  const ReportScreen({super.key, required this.controller});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;
  String filterType = 'Semua';

  void _changeMonth(int delta) {
    setState(() {
      int newMonth = selectedMonth + delta;
      if (newMonth > 12) {
        selectedMonth = 1;
        selectedYear++;
      } else if (newMonth < 1) {
        selectedMonth = 12;
        selectedYear--;
      } else {
        selectedMonth = newMonth;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, child) {
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildSummaryCard(),
                const SizedBox(height: 24),
                _buildCategoryChart(),
                const SizedBox(height: 24),
                _buildFilterChips(),
                const SizedBox(height: 16),
                _buildTransactionList(),
                const SizedBox(height: 120),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 40),
          Row(
            children: [
              IconButton(
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left, color: AppColors.ink),
              ),
              Text(
                "${namaBulan(selectedMonth)} $selectedYear",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              IconButton(
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right, color: AppColors.ink),
              ),
            ],
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final now = DateTime(selectedYear, selectedMonth);
    final income = widget.controller.totalPemasukanBulan(now);
    final expense = widget.controller.totalPengeluaranBulan(now);
    final balance = income - expense;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AppCard(
        color: AppColors.emerald,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _summaryRow("Pemasukan", income, AppColors.income, Icons.arrow_upward),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: Colors.white24),
            ),
            _summaryRow("Pengeluaran", expense, AppColors.expense, Icons.arrow_downward),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: Colors.white24),
            ),
            _summaryRow("Selisih", balance, AppColors.gold, Icons.account_balance_wallet),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _summaryRow(String label, int amount, Color color, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
        Text(
          formatRupiah(amount),
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildCategoryChart() {
    final now = DateTime(selectedYear, selectedMonth);
    final transactions = widget.controller.transactionsOfMonth(now);
    final expenses = transactions.where((t) => t.isExpense).toList();

    Map<String, double> catTotals = {};
    for (var t in expenses) {
      catTotals[t.category] = (catTotals[t.category] ?? 0) + t.amount;
    }

    if (catTotals.isEmpty) return const SizedBox.shrink();

    double maxVal = catTotals.values.reduce((a, b) => a > b ? a : b);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: "Pengeluaran Kategori", actionLabel: null),
          const SizedBox(height: 16),
          ...catTotals.entries.map((entry) {
            final cat = kategoriByName(entry.key);
            double progress = entry.value / maxVal;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconTile(
                        iconName: cat?.iconName ?? 'category',
                        colorValue: cat?.colorValue ?? 0xFF1E2420,
                        size: 32,
                        iconSize: 16,
                      ),
                      const SizedBox(width: 12),
                      Text(entry.key, style: const TextStyle(color: AppColors.inkSecondary)),
                      const Spacer(),
                      Text(formatRupiahSingkat(entry.value.toInt()), 
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ProgressBarAnimated(
                    progress: progress,
                    color: cat != null ? Color(cat.colorValue) : AppColors.emerald,
                    height: 8,
                  ),
                ],
              ),
            ).animate().fadeIn().slideX(begin: -0.1);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['Semua', 'Pengeluaran', 'Pemasukan', 'Transfer'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: 40,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: filters.map((f) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChipPilihan(
              label: f,
              isSelected: filterType == f,
              onTap: () => setState(() => filterType = f),
            ),
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildTransactionList() {
    final now = DateTime(selectedYear, selectedMonth);
    final allTx = widget.controller.transactionsOfMonth(now);
    final filtered = allTx.where((t) {
      if (filterType == 'Semua') return true;
      if (filterType == 'Pengeluaran') return t.isExpense;
      if (filterType == 'Pemasukan') return t.isIncome;
      if (filterType == 'Transfer') return t.isTransfer;
      return true;
    }).toList();

    if (filtered.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: EmptyState(
          emoji: "📊",
          title: "Tidak ada transaksi",
          message: "Data untuk periode ini belum tersedia.",
          buttonLabel: null,
          onButtonTap: null,
        ),
      );
    }

    Map<String, List<Transaction>> grouped = {};
    for (var t in filtered) {
      String dateKey = t.date.toIso8601String().substring(0,10);
      grouped.putIfAbsent(dateKey, () => []).add(t);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: grouped.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  labelHariRelatif(DateTime.parse(entry.key)),
                  style: const TextStyle(color: AppColors.inkSecondary, fontWeight: FontWeight.w600),
                ),
              ),
              ...entry.value.map((t) => TransactionRow(
                transaction: t,
                onTap: () => _showDetailSheet(t),
              )),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _showDetailSheet(Transaction t) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, color: AppColors.inkSecondary, decoration: BoxDecoration(borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Text(t.category, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.ink)),
            const SizedBox(height: 8),
            Text(formatTanggalPanjang(t.date), style: const TextStyle(color: AppColors.inkSecondary)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Nominal", style: TextStyle(color: AppColors.inkSecondary)),
                Text(formatRupiah(t.amount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Catatan", style: TextStyle(color: AppColors.inkSecondary)),
                Text(t.note.isEmpty ? "-" : t.note),
              ],
            ),
            const SizedBox(height: 32),
            BlackPillButton(
              label: "Hapus Transaksi",
              icon: Icons.delete_outline,
              onPressed: () {
                widget.controller.deleteTransaction(t.id);
                Navigator.pop(context);
                setState(() {});
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
