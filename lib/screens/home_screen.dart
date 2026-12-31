import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../state/budget_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_registry.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatefulWidget {
  final BudgetController controller;
  final VoidCallback onOpenWallets;
  final VoidCallback onOpenSavings;
  final VoidCallback onOpenReport;
  final VoidCallback onOpenDebts;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenWallets,
    required this.onOpenSavings,
    required this.onOpenReport,
    required this.onOpenDebts,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _hideBalance = false;

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return "Selamat Pagi";
    if (hour < 16) return "Selamat Siang";
    if (hour < 19) return "Selamat Sore";
    return "Selamat Malam";
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final totalBalance = ctrl.totalBalance;
        final incomeBulan = ctrl.totalPemasukanBulan(null);
        final expenseBulan = ctrl.totalPengeluaranBulan(null);
        final activeMember = ctrl.activeMember ?? "Pengguna";
        final recentTx = ctrl.transactions.take(5).toList();
        final pockets = ctrl.pockets;
        final savings = ctrl.savingsGoals.where((g) => !g.isCompleted).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_getGreeting(), style: TextStyle(color: AppColors.inkSecondary, fontSize: 16)),
                        Text(activeMember, style: TextStyle(color: AppColors.ink, fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ).animate().fade().slideX(begin: -0.2),
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.emerald,
                      child: Text(activeMember[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ).animate().fade().scale(),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.emerald, Color(0xFF00897B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [BoxShadow(color: AppColors.emerald.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total Saldo", style: TextStyle(color: Colors.white70, fontSize: 16)),
                          GestureDetector(
                            onTap: () => setState(() => _hideBalance = !_hideBalance),
                            child: Icon(_hideBalance ? Icons.visibility_off : Icons.visibility, color: Colors.white70, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _hideBalance ? "••••••••" : formatRupiah(totalBalance),
                            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          const Text("👛", style: TextStyle(fontSize: 40)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          _balanceSummary("Masuk", incomeBulan, AppColors.income),
                          const SizedBox(width: 16),
                          _balanceSummary("Keluar", expenseBulan, AppColors.expense),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.centerRight,
                        child: BlackPillButton(
                          label: "Lihat Dompet",
                          onPressed: widget.onOpenWallets,
                          showArrow: true,
                        ),
                      ),
                    ],
                  ),
                ).animate().fade().slideY(begin: 0.2),
                const SizedBox(height: 32),
                SectionHeader(
                  title: "Kantong Belanja",
                  actionLabel: "Lihat Semua",
                  onActionTap: widget.onOpenWallets,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 130,
                  child: pockets.isEmpty 
                    ? EmptyState(emoji: "📂", title: "Belum ada kantong", message: "Mulai pisahkan uangmu sekarang", buttonLabel: "Buat Kantong", onButtonTap: widget.onOpenWallets)
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.zero,
                        itemCount: pockets.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 16),
                        itemBuilder: (context, i) {
                          final p = pockets[i];
                          return Container(
                            width: 160,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.ink.withOpacity(0.05))),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    IconTile(iconName: p.iconName, colorValue: p.colorValue, size: 40, iconSize: 20),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, overflow: TextOverflow.ellipsis))),
                                  ],
                                ),
                                const Spacer(),
                                Text(formatRupiahSingkat(p.balance), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                ProgressBarAnimated(progress: p.remainingRatio, color: p.isOverBudget ? AppColors.warning : Color(p.colorValue), height: 6),
                                if (p.isLowBalance) const Text("Saldo Menipis!", style: TextStyle(color: AppColors.warning, fontSize: 10, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ).animate().fade().slideX(begin: 0.2, delay: Duration(milliseconds: i * 100));
                        },
                      ),
                ),
                const SizedBox(height: 32),
                SectionHeader(title: "Tabungan Terdekat", actionLabel: "Detail", onActionTap: widget.onOpenSavings),
                const SizedBox(height: 16),
                savings.isEmpty 
                  ? EmptyState(emoji: "🎯", title: "Tidak ada target", message: "Wujudkan impianmu dengan menabung", buttonLabel: "Tambah Goal", onButtonTap: widget.onOpenSavings)
                  : AppCard(
                      color: AppColors.surface,
                      padding: const EdgeInsets.all(20),
                      child: Builder(builder: (context) {
                        final g = savings.first;
                        return Column(
                          children: [
                            Row(
                              children: [
                                IconTile(iconName: g.iconName, colorValue: g.colorValue, size: 48, iconSize: 24),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(g.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                      Text("Sisa ${formatRupiahSingkat(g.remainingAmount)} lagi", style: TextStyle(color: AppColors.inkSecondary)),
                                    ],
                                  ),
                                ),
                                ChipPilihan(label: "On Progress", isSelected: true, onTap: () {}, icon: Icons.trending_up),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ProgressBarAnimated(progress: g.progress, color: Color(g.colorValue), height: 10),
                          ],
                        );
                      }),
                    ).animate().fade().slideY(begin: 0.2),
                const SizedBox(height: 32),
                SectionHeader(title: "Transaksi Terakhir", actionLabel: "Riwayat", onActionTap: widget.onOpenReport),
                const SizedBox(height: 16),
                recentTx.isEmpty 
                  ? EmptyState(emoji: "💸", title: "Belum ada transaksi", message: "Catat pengeluaran pertamamu", buttonLabel: "Tambah", onButtonTap: widget.onOpenReport)
                  : Column(
                      children: recentTx.asMap().entries.map((e) {
                        final index = e.key;
                        final tx = e.value;
                        return GestureDetector(
                          onTap: () => _showTxDetail(context, ctrl, tx),
                          child: TransactionRow(transaction: tx),
                        ).animate().fade().slideX(begin: 0.2, delay: Duration(milliseconds: index * 100));
                      }).toList(),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _balanceSummary(String label, int amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        Text(formatRupiahSingkat(amount), style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showTxDetail(BuildContext context, BudgetController ctrl, Transaction tx) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(32))),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, color: Colors.grey[300], margin: const EdgeInsets.only(bottom: 24)),
            Text("Detail Transaksi", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _detailRow("Kategori", tx.category),
            _detailRow("Jumlah", formatRupiah(tx.amount)),
            _detailRow("Tanggal", formatTanggal(tx.date)),
            _detailRow("Catatan", tx.note ?? "-"),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: BlackPillButton(
                label: "Hapus Transaksi",
                onPressed: () {
                  ctrl.deleteTransaction(tx.id);
                  Navigator.pop(context);
                },
                icon: Icons.delete_outline,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.inkSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
