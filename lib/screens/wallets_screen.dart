import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../state/budget_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_registry.dart';
import '../widgets/common_widgets.dart';

class WalletsScreen extends StatelessWidget {
  final BudgetController controller;

  const WalletsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              SectionHeader(
                title: "Dompet Saya",
                actionLabel: "Tambah Dompet",
                onActionTap: () => _showWalletForm(context, isPocket: false),
              ),
              const SizedBox(height: 16),
              _buildWalletList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Total Saldo", style: TextStyle(color: AppColors.inkSecondary, fontSize: 16)),
        Text(
          formatRupiah(controller.totalBalance),
          style: TextStyle(color: AppColors.ink, fontSize: 32, fontWeight: FontWeight.bold),
        ).animate().fade().slideX(begin: -0.2),
      ],
    );
  }

  Widget _buildWalletList() {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.wallets.isEmpty) {
          return EmptyState(
            emoji: "👛",
            title: "Belum ada dompet",
            message: "Mulai catat keuanganmu dengan membuat dompet pertama.",
            buttonLabel: "Buat Dompet",
            onButtonTap: () => _showWalletForm(context, isPocket: false),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.wallets.length,
          separatorBuilder: (_, __) => const SizedBox(height: 20),
          itemBuilder: (context, index) {
            final wallet = controller.wallets[index];
            final pockets = controller.pocketsOfWallet(wallet.id);
            return DompetCard(
              wallet: wallet,
              pockets: pockets,
              controller: controller,
            ).animate(delay: Duration(milliseconds: index * 100)).fade().slideY(begin: 0.2, curve: Curves.easeOutBack);
          },
        );
      },
    );
  }

  void _showWalletForm(BuildContext context, {required bool isPocket}) {
    String name = "";
    int amountStr = 0;
    String selectedIcon = "account_balance_wallet";
    int selectedColorInt = AppColors.emerald.value;

    final List<Map<String, dynamic>> options = [
      {"icon": "account_balance_wallet", "color": AppColors.emerald},
      {"icon": "payments", "color": AppColors.gold},
      {"icon": "savings", "color": Colors.blue},
      {"icon": "credit_card", "color": Colors.purple},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(isPocket ? "Tambah Kantong" : "Tambah Dompet", 
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.ink)),
                  const SizedBox(height: 20),
                  TextField(
                    onChanged: (v) => name = v,
                    decoration: InputDecoration(
                      hintText: "Nama ${isPocket ? 'Kantong' : 'Dompet'}",
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 100,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: options.map((opt) {
                        final color = opt["color"] as Color;
                        return ChipPilihan(
                          label: "",
                          isSelected: selectedColorInt == color.value,
                          icon: null,
                          onTap: () => setState(() {
                            selectedColorInt = color.value;
                            selectedIcon = opt["icon"] as String;
                          }),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AmountKeypad(
                    value: amountStr,
                    onChanged: (v) => setState(() => amountStr = v),
                    showDisplay: false,
                  ),
                  const SizedBox(height: 20),
                  BlackPillButton(
                    label: "Simpan",
                    onPressed: () {
                      final balance = amountStr;
                      if (isPocket) {
                        if (controller.wallets.isNotEmpty) {
                          controller.addPocket(
                            walletId: controller.wallets.first.id,
                            name: name,
                            balance: balance,
                            monthlyBudget: balance,
                            iconName: selectedIcon,
                            colorValue: selectedColorInt,
                          );
                        }
                      } else {
                        controller.addWallet(name, balance, selectedIcon, selectedColorInt);
                      }
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class DompetCard extends StatelessWidget {
  final Wallet wallet;
  final List<Pocket> pockets;
  final BudgetController controller;

  const DompetCard({super.key, required this.wallet, required this.pockets, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppCard(
          color: Color(wallet.colorValue),
          onTap: () => _handleLongPress(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconTile(
                  iconName: wallet.iconName,
                  colorValue: Colors.white.value,
                  size: 48,
                  iconSize: 24,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(wallet.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(formatRupiah(wallet.balance), style: const TextStyle(color: Colors.white70, fontSize: 16)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (pockets.isNotEmpty) ...[
          const SizedBox(height: 12),
          ...pockets.map((pocket) => _buildPocketItem(pocket)).toList(),
        ],
      ],
    );
  }

  Widget _buildPocketItem(Pocket pocket) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          IconTile(iconName: pocket.iconName, colorValue: pocket.colorValue, size: 32, iconSize: 14),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pocket.name, style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
                Text(formatRupiah(pocket.balance), style: TextStyle(color: AppColors.inkSecondary, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(formatRupiah(pocket.monthlyBudget), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              SizedBox(
                width: 60,
                child: ProgressBarAnimated(
                  progress: pocket.remainingRatio,
                  color: pocket.isOverBudget ? AppColors.warning : AppColors.emerald,
                  height: 4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleLongPress(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text("Edit Dompet"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text("Hapus Dompet", style: TextStyle(color: Colors.red)),
            onTap: () {
              controller.deleteWallet(wallet.id);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
