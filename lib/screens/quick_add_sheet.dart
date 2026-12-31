import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../state/budget_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_registry.dart';
import '../widgets/common_widgets.dart';

Future<void> showQuickAddSheet(BuildContext context, BudgetController controller) async {
  await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => QuickAddSheet(controller: controller),
  );
}

class QuickAddSheet extends StatefulWidget {
  final BudgetController controller;
  const QuickAddSheet({super.key, required this.controller});

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  TransactionType _selectedType = TransactionType.pengeluaran;
  String? _selectedCategory;
  String? _selectedWalletId;
  String? _selectedPocketId;
  String? _targetWalletId;
  String? _targetPocketId;
  int _amount = 0;
  DateTime _selectedDate = DateTime.now();
  String? _selectedMember;
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.controller.wallets.isNotEmpty) {
      _selectedWalletId = widget.controller.wallets.first.id;
      final pockets = widget.controller.pocketsOfWallet(_selectedWalletId!);
      if (pockets.isNotEmpty) {
        _selectedPocketId = pockets.first.id;
      }
    }
    _selectedMember = widget.controller.activeMember;
  }

  void _saveTransaction() {
    final nominal = _amount;
    if (nominal <= 0) return;
    if (_selectedWalletId == null) return;

    widget.controller.addTransaction(
      type: _selectedType,
      amount: nominal,
      walletId: _selectedWalletId!,
      pocketId: _selectedPocketId,
      targetWalletId: _targetWalletId,
      targetPocketId: _targetPocketId,
      category: _selectedCategory ?? 'Lainnya',
      note: _noteController.text,
      memberName: _selectedMember ?? widget.controller.activeMember,
      date: _selectedDate,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final wallets = widget.controller.wallets;
    final members = widget.controller.familyMembers;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 16),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.inkSecondary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              _buildTypeSelector(),
              const SizedBox(height: 20),
              _buildCategoryGrid(),
              const SizedBox(height: 20),
              _buildSelectionArea(wallets),
              const SizedBox(height: 20),
              _buildDetailsSection(members),
              const SizedBox(height: 20),
              AmountKeypad(
                value: _amount,
                onChanged: (val) => setState(() => _amount = val),
                showDisplay: false,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: BlackPillButton(
                  label: "Simpan Transaksi",
                  onPressed: _saveTransaction,
                  showArrow: false,
                ),
              ),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: TransactionType.values.map((type) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ChipPilihan(
            label: type.name.toUpperCase(),
            isSelected: _selectedType == type,
            onTap: () => setState(() {
              _selectedType = type;
              _selectedCategory = null;
            }),
            icon: type == TransactionType.pengeluaran 
                ? Icons.arrow_upward 
                : (type == TransactionType.pemasukan ? Icons.arrow_downward : Icons.swap_horiz),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategoryGrid() {
    final list = _selectedType == TransactionType.pengeluaran ? kategoriPengeluaran : kategoriPemasukan;
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final kat = list[index];
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = kat.nama),
            child: Container(
              width: 70,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: _selectedCategory == kat.nama ? AppColors.emerald : AppColors.inkSecondary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconTile(
                    iconName: kat.iconName,
                    colorValue: kat.colorValue,
                    size: 24,
                    iconSize: 24,
                  ),
                  Text(
                    kat.nama,
                    style: TextStyle(
                      fontSize: 10,
                      color: _selectedCategory == kat.nama ? Colors.white : AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSelectionArea(List<Wallet> wallets) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedWalletId,
                  decoration: InputDecoration(
                    labelText: "Dompet Asal",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: wallets.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))).toList(),
                  onChanged: (val) => setState(() {
                    _selectedWalletId = val;
                    _selectedPocketId = null;
                  }),
                ),
              ),
              if (_selectedType == TransactionType.transfer) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _targetWalletId,
                    decoration: InputDecoration(
                      labelText: "Dompet Tujuan",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: wallets.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))).toList(),
                    onChanged: (val) => setState(() => _targetWalletId = val),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedPocketId,
                  decoration: InputDecoration(
                    labelText: "Kantong",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: _selectedWalletId != null 
                    ? widget.controller.pocketsOfWallet(_selectedWalletId!).map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList()
                    : [],
                  onChanged: (val) => setState(() => _selectedPocketId = val),
                ),
              ),
              if (_selectedType == TransactionType.transfer) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _targetPocketId,
                    decoration: InputDecoration(
                      labelText: "Kantong Tujuan",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _targetWalletId != null
                      ? widget.controller.pocketsOfWallet(_targetWalletId!).map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList()
                      : [],
                    onChanged: (val) => setState(() => _targetPocketId = val),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsSection(List<String> members) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              ChipPilihan(
                label: "Hari Ini",
                isSelected: _selectedDate.year == DateTime.now().year && _selectedDate.month == DateTime.now().month && _selectedDate.day == DateTime.now().day,
                onTap: () => setState(() => _selectedDate = DateTime.now()),
                icon: Icons.today,
              ),
              const SizedBox(width: 8),
              ChipPilihan(
                label: "Kemarin",
                isSelected: _selectedDate.year == DateTime.now().subtract(const Duration(days: 1)).year && _selectedDate.month == DateTime.now().subtract(const Duration(days: 1)).month && _selectedDate.day == DateTime.now().subtract(const Duration(days: 1)).day,
                onTap: () => setState(() => _selectedDate = DateTime.now().subtract(const Duration(days: 1))),
                icon: Icons.history,
              ),
              const Spacer(),
              DropdownButton<String>(
                value: _selectedMember,
                underline: const SizedBox(),
                items: members.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                onChanged: (val) => setState(() => _selectedMember = val),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            decoration: InputDecoration(
              hintText: "Catatan ringkas...",
              filled: true,
              fillColor: AppColors.inkSecondary.withOpacity(0.3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
        ],
      ),
    );
  }
}
