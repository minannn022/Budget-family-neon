import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../state/budget_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_registry.dart';
import '../widgets/common_widgets.dart';

class SavingsScreen extends StatelessWidget {
  final BudgetController controller;
  const SavingsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Tabungan Goal", style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.bold)),
        centerTitle: false,
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: "Target Tabungan",
                  actionLabel: "Tambah",
                  onActionTap: () => _showAddGoalSheet(context),
                ),
                const SizedBox(height: 16),
                if (controller.savingsGoals.isEmpty)
                  EmptyState(
                    emoji: "🎯",
                    title: "Belum ada goal",
                    message: "Mulai menabung untuk impianmu sekarang!",
                    buttonLabel: "Buat Goal",
                    onButtonTap: () => _showAddGoalSheet(context),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.savingsGoals.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final goal = controller.savingsGoals[index];
                      return _SavingsCard(controller: controller, goal: goal);
                    },
                  ),
                const SizedBox(height: 120),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAddGoalSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddGoalSheet(controller: controller),
    );
  }
}

class _SavingsCard extends StatelessWidget {
  final BudgetController controller;
  final SavingsGoal goal;

  const _SavingsCard({required this.controller, required this.goal});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.surface,
      onTap: () => _showActionSheet(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(
                iconName: goal.iconName,
                colorValue: goal.colorValue,
                size: 50,
                iconSize: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.ink)),
                    Text(formatTanggal(goal.targetDate ?? DateTime.now()), style: TextStyle(fontSize: 12, color: AppColors.inkSecondary)),
                  ],
                ),
              ),
              ChipPilihan(
                label: goal.isCompleted ? "Selesai" : "Berjalan",
                isSelected: goal.isCompleted,
                onTap: () {},
                icon: null,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatRupiah(goal.currentAmount), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.emerald)),
              Text("${(goal.progress * 100).toInt()}%", style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.inkSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          ProgressBarAnimated(
            progress: goal.progress,
            color: Color(goal.colorValue),
            height: 10,
          ),
          const SizedBox(height: 12),
          Text("Sisa: ${formatRupiah(goal.remainingAmount)}", style: TextStyle(fontSize: 13, color: AppColors.inkSecondary)),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.2);
  }

  void _showActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _TransactionGoalSheet(controller: controller, goal: goal),
    );
  }
}

class _TransactionGoalSheet extends StatefulWidget {
  final BudgetController controller;
  final SavingsGoal goal;
  const _TransactionGoalSheet({required this.controller, required this.goal});

  @override
  State<_TransactionGoalSheet> createState() => _TransactionGoalSheetState();
}

class _TransactionGoalSheetState extends State<_TransactionGoalSheet> {
  int amount = 0;
  bool isDeposit = true;
  String? selectedWalletId;

  void _handleConfirm() {
    final val = amount;
    if (val <= 0) return;

    if (isDeposit) {
      widget.controller.depositSavings(widget.goal.id, val, walletId: selectedWalletId);
    } else {
      widget.controller.withdrawSavings(widget.goal.id, val, walletId: selectedWalletId);
    }
    
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Transaksi Berhasil! 🎯")));
    Future.delayed(const Duration(milliseconds: 800), () => Navigator.pop(context));
  }

  @override
  Widget build(BuildContext context) {
    final wallets = widget.controller.wallets;
    return Container(
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Kelola ${widget.goal.title}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink)),
              IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close, color: AppColors.inkSecondary)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ChipPilihan(
                  label: "Setor",
                  isSelected: isDeposit,
                  onTap: () => setState(() => isDeposit = true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ChipPilihan(
                  label: "Tarik",
                  isSelected: !isDeposit,
                  onTap: () => setState(() => isDeposit = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: wallets.length,
              itemBuilder: (context, i) {
                final w = wallets[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChipPilihan(
                    label: w.name,
                    isSelected: selectedWalletId == w.id,
                    onTap: () => setState(() => selectedWalletId = w.id),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [50000, 100000, 250000, 500000].map((v) {
              return ChipPilihan(
                label: formatRupiahSingkat(v),
                isSelected: amount == v,
                onTap: () => setState(() => amount = v),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          AmountKeypad(
            value: amount,
            onChanged: (v) => setState(() => amount = v),
            showDisplay: false,
          ),
          const SizedBox(height: 20),
          BlackPillButton(
            label: isDeposit ? "Setor Tabungan" : "Tarik Tabungan",
            onPressed: selectedWalletId == null ? null : _handleConfirm,
            showArrow: true,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _AddGoalSheet extends StatefulWidget {
  final BudgetController controller;
  const _AddGoalSheet({required this.controller});

  @override
  State<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends State<_AddGoalSheet> {
  final TextEditingController _titleCtrl = TextEditingController();
  int _targetAmount = 0;
  DateTime _date = DateTime.now().add(const Duration(days: 30));
  String? _walletId;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Buat Goal Baru", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ink)),
          const SizedBox(height: 20),
          TextField(
            controller: _titleCtrl,
            decoration: InputDecoration(
              labelText: "Nama Impian",
              labelStyle: TextStyle(color: AppColors.inkSecondary),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.emerald)),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Text("Target Nominal", style: TextStyle(color: AppColors.inkSecondary)),
          AmountKeypad(
            value: _targetAmount,
            onChanged: (v) => setState(() => _targetAmount = v),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.controller.wallets.length,
              itemBuilder: (context, i) {
                final w = widget.controller.wallets[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChipPilihan(
                    label: w.name,
                    isSelected: _walletId == w.id,
                    onTap: () => setState(() => _walletId = w.id),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          BlackPillButton(
            label: "Simpan Goal",
            onPressed: () {
              if (_titleCtrl.text.isEmpty || _walletId == null) return;
              widget.controller.addSavingsGoal(
                title: _titleCtrl.text,
                targetAmount: _targetAmount,
                currentAmount: 0,
                walletId: _walletId,
                targetDate: _date,
                iconName: 'savings',
                colorValue: 0xFF0B3D2E,
                note: '',
              );
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
