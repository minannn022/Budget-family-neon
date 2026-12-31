import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:budget_family_neon/state/budget_controller.dart';
import 'package:budget_family_neon/theme/app_theme.dart';
import 'package:budget_family_neon/screens/home_screen.dart';
import 'package:budget_family_neon/screens/wallets_screen.dart';
import 'package:budget_family_neon/screens/savings_screen.dart';
import 'package:budget_family_neon/screens/debts_screen.dart';
import 'package:budget_family_neon/screens/report_screen.dart';
import 'package:budget_family_neon/screens/quick_add_sheet.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = BudgetController();
  await controller.load();
  runApp(BudgetApp(controller: controller));
}

class BudgetApp extends StatelessWidget {
  final BudgetController controller;
  const BudgetApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Budget Family',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: MainShell(controller: controller),
    );
  }
}

class MainShell extends StatefulWidget {
  final BudgetController controller;
  const MainShell({super.key, required this.controller});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _onTapItem(int index) {
    if (index == 2) {
      showQuickAddSheet(context, widget.controller);
    } else {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            controller: widget.controller,
            onOpenWallets: () => setState(() => _currentIndex = 1),
            onOpenSavings: () => setState(() => _currentIndex = 3),
            onOpenReport: () => setState(() => _currentIndex = 4),
            onOpenDebts: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => DebtsScreen(controller: widget.controller)),
            ),
          ),
          WalletsScreen(controller: widget.controller),
          const SizedBox.shrink(), // Placeholder for + button
          SavingsScreen(controller: widget.controller),
          ReportScreen(controller: widget.controller),
        ],
      ),
      bottomNavigationBar: LiquidGlassPanel(
        currentIndex: _currentIndex,
        onTap: _onTapItem,
      ),
    );
  }
}

class LiquidGlassPanel extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const LiquidGlassPanel({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: Container(
        height: 72,
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.8),
                    Colors.white.withOpacity(0.4),
                  ],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavTile(icon: Icons.home_rounded, label: 'Beranda', isActive: currentIndex == 0, onTap: () => onTap(0)),
                  _NavTile(icon: Icons.account_balance_wallet_rounded, label: 'Dompet', isActive: currentIndex == 1, onTap: () => onTap(1)),
                  _CentralAddButton(onTap: () => onTap(2)),
                  _NavTile(icon: Icons.savings_rounded, label: 'Tabungan', isActive: currentIndex == 3, onTap: () => onTap(3)),
                  _NavTile(icon: Icons.bar_chart_rounded, label: 'Laporan', isActive: currentIndex == 4, onTap: () => onTap(4)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavTile({required this.icon, required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.emerald : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          boxShadow: isActive ? [BoxShadow(color: AppColors.emerald.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
        ),
        child: Row(
          children: [
            Icon(icon, color: isActive ? Colors.white : AppColors.inkSecondary, size: 24),
            if (isActive) ...[
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
            ],
          ],
        ),
      ),
    ).animate().fade().scale();
  }
}

class _CentralAddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CentralAddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.emerald,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: AppColors.emerald.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6)),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
      ),
    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack);
  }
}
