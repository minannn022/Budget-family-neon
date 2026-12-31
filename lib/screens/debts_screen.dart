import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../state/budget_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_registry.dart';
import '../widgets/common_widgets.dart';

class DebtsScreen extends StatelessWidget {
  final BudgetController controller;

  const DebtsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: "Hutang & Piutang",
                    actionLabel: "Tambah",
                    onActionTap: () => _showAddDebtSheet(context),
                  ),
                  const SizedBox(height: 24),
                  _buildSummaryCards(),
                  const SizedBox(height: 32),
                  Text(
                    "Daftar Catatan",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDebtList(context),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: Colors.black,
            onPressed: () => _showAddDebtSheet(context),
            label: const Text("Tambah", style: TextStyle(color: Colors.white)),
            icon: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildSummaryCards() {
    final debts = controller.debts.where((d) => !d.isSettled).toList();
    final totalUtang = debts
        .where((d) => d.type == DebtType.utang)
        .fold(0, (sum, item) => sum + item.remainingAmount);
    final totalPiutang = debts
        .where((d) => d.type == DebtType.piutang)
        .fold(0, (sum, item) => sum + item.remainingAmount);

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _SummaryCard(
          label: "Total Utang",
          amount: totalUtang,
          color: AppColors.expense,
          icon: Icons.arrow_outward,
        ),
        _SummaryCard(
          label: "Total Piutang",
          amount: totalPiutang,
          color: AppColors.income,
          icon: Icons.arrow_downward,
        ),
      ],
    );
  }

  Widget _buildDebtList(BuildContext context) {
    final list = controller.debts;
    if (list.isEmpty) {
      return EmptyState(
        emoji: "💸",
        title: "Belum ada catatan",
        message: "Semua urusan keuanganmu bersih!",
        buttonLabel: "Tambah Catatan",
        onButtonTap: () => _showAddDebtSheet(context),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final debt = list[index];
        return AppCard(
          padding: const EdgeInsets.all(16),
          color: AppColors.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    debt.personName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                  ChipPilihan(
                    label: debt.type == DebtType.utang ? "Utang" : "Piutang",
                    isSelected: true,
                    onTap: () {},
                    icon: debt.type == DebtType.utang ? Icons.arrow_upward : Icons.arrow_downward,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _DebtDetail(label: "Total", value: formatRupiah(debt.totalAmount)),
                  _DebtDetail(label: "Dibayar", value: formatRupiah(debt.paidAmount)),
                  _DebtDetail(
                    label: "Sisa",
                    value: formatRupiah(debt.remainingAmount),
                    highlight: !debt.isSettled,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ProgressBarAnimated(
                  progress: debt.progress,
                  color: debt.isSettled ? AppColors.emerald : (debt.type == DebtType.utang ? AppColors.expense : AppColors.income),
                  height: 8,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Jatuh tempo: ${formatTanggal(debt.dueDate ?? DateTime.now())}",
                    style: TextStyle(
                      fontSize: 12,
                      color: debt.isOverdue && !debt.isSettled ? AppColors.warning : AppColors.inkSecondary,
                      fontWeight: debt.isOverdue && !debt.isSettled ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  if (!debt.isSettled)
                    BlackPillButton(
                      label: "Bayar/Tagih",
                      onPressed: () => _showPaymentSheet(context, debt),
                    ),
                  if (debt.isSettled)
                    Text(
                      "LUNAS",
                      style: TextStyle(
                        color: AppColors.emerald,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ).animate().fade().slideX();
      },
    );
  }

  void _showAddDebtSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: formatTanggal(DateTime.now()));
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          DebtType selectedType = DebtType.utang;
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Tambah Catatan", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.ink)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    ChipPilihan(
                      label: "Utang",
                      isSelected: selectedType == DebtType.utang,
                      onTap: () => setState(() => selectedType = DebtType.utang),
                    ),
                    const SizedBox(width: 12),
                    ChipPilihan(
                      label: "Piutang",
                      isSelected: selectedType == DebtType.piutang,
                      onTap: () => setState(() => selectedType = DebtType.piutang),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: "Nama Orang", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Total Nominal", border: OutlineInputBorder(), prefixText: "Rp "),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: dateCtrl,
                  decoration: const InputDecoration(labelText: "Tanggal Jatuh Tempo", border: OutlineInputBorder(), suffixIcon: Icon(Icons.calendar_today)),
                  readOnly: true,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: BlackPillButton(
                    label: "Simpan Catatan",
                    onPressed: () {
                      controller.addDebt(
                        type: selectedType,
                        personName: nameCtrl.text,
                        totalAmount: int.tryParse(amountCtrl.text.replaceAll(RegExp(r'[^0-9]'),'')) ?? 0,
                        paidAmount: 0,
                        dueDate: DateTime.now(),
                        note: "",
                      );
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showPaymentSheet(BuildContext context, Debt debt) {
    int amountVal = 0;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 24),
              Text("Pembayaran ${debt.personName}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChipPilihan(
                    label: "Cicil",
                    isSelected: true,
                    onTap: () {},
                  ),
                  const SizedBox(width: 12),
                  BlackPillButton(
                    label: "Lunasi Semua",
                    onPressed: () {
                      controller.payDebt(debt.id, debt.remainingAmount.toInt());
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 32),
              AmountKeypad(
                value: amountVal,
                onChanged: (val) => setState(() => amountVal = val),
                showDisplay: true,
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  child: BlackPillButton(
                    label: "Konfirmasi Pembayaran",
                    onPressed: () {
                      controller.payDebt(debt.id, amountVal);
                      Navigator.pop(context);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final int amount;
  final Color color;
  final IconData icon;

  const _SummaryCard({required this.label, required this.amount, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: color,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          Text(
            formatRupiah(amount),
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ).animate().fadeIn().scale();
  }
}

class _DebtDetail extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _DebtDetail({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: AppColors.inkSecondary)),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: highlight ? AppColors.ink : AppColors.ink,
          ),
        ),
      ],
    );
  }
}
