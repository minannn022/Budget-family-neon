// FILE: lib/widgets/common_widgets.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_registry.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  final Border? border;
  final List<BoxShadow>? boxShadow;

  const AppCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.compactCardPadding,
    this.onTap,
    this.color,
    this.border,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        boxShadow: boxShadow ?? AppShadows.card,
      ),
      child: Material(
        color: color ?? AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: AppRadius.cardBorder,
              border: border ?? Border.all(color: AppColors.border, width: 1),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onActionTap,
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

class IconTile extends StatelessWidget {
  final String iconName;
  final int colorValue;
  final double size;
  final double iconSize;

  const IconTile({
    super.key,
    required this.iconName,
    required this.colorValue,
    this.size = 48,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(colorValue);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: -2,
          ),
        ],
      ),
      child: Center(
        child: Icon(
          iconForName(iconName),
          color: Colors.white,
          size: iconSize,
        ),
      ),
    );
  }
}

class BlackPillButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool showArrow;
  final IconData? icon;

  const BlackPillButton({
    super.key,
    required this.label,
    this.onPressed,
    this.showArrow = false,
    this.icon,
  });

  @override
  State<BlackPillButton> createState() => _BlackPillButtonState();
}

class _BlackPillButtonState extends State<BlackPillButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: AppDurations.fast,
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: AppRadius.pillBorder,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
                spreadRadius: -4,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: Colors.white, size: 18),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (widget.showArrow) ...[
                const SizedBox(width: AppSpacing.sm),
                const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onButtonTap;

  const EmptyState({
    super.key,
    required this.emoji,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onButtonTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 72),
            )
                .animate()
                .scale(
                  duration: 600.ms,
                  curve: Curves.elasticOut,
                  begin: const Offset(0.6, 0.6),
                  end: const Offset(1.0, 1.0),
                ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            if (buttonLabel != null) ...[
              const SizedBox(height: AppSpacing.xl),
              BlackPillButton(
                label: buttonLabel!,
                onPressed: onButtonTap,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class TransactionRow extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;

  const TransactionRow({
    super.key,
    required this.transaction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isIncome = transaction.isIncome;
    final bool isTransfer = transaction.isTransfer;
    final bool isExpense = transaction.isExpense;

    String prefix = '';
    Color amountColor = AppColors.ink;

    if (isIncome) {
      prefix = '+ ';
      amountColor = AppColors.income;
    } else if (isExpense) {
      prefix = '- ';
      amountColor = AppColors.expense;
    } else if (isTransfer) {
      prefix = '';
      amountColor = AppColors.transfer;
    }

    final amountText = '$prefix${formatRupiah(transaction.amount)}';

    final kategori = kategoriByNameAndType(transaction.category, isIncome);
    final colorValue = kategori?.colorValue ?? AppColors.emerald.value;
    final iconName = kategori?.iconName ?? transaction.category;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.lg,
        ),
        child: Row(
          children: [
            IconTile(
              iconName: iconName,
              colorValue: colorValue,
              size: 44,
              iconSize: 22,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.note.isEmpty
                        ? transaction.category
                        : transaction.note,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${labelHariRelatif(transaction.date)} • ${transaction.memberName}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              amountText,
              style: AppTypography.amountMedium.copyWith(color: amountColor),
            ),
          ],
        ),
      ),
    );
  }
}

class AmountKeypad extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final bool showDisplay;

  const AmountKeypad({
    super.key,
    required this.value,
    required this.onChanged,
    this.showDisplay = true,
  });

  void _appendDigit(String digits) {
    final newValue = int.parse('$value$digits');
    onChanged(newValue);
  }

  void _backspace() {
    final newValue = value ~/ 10;
    onChanged(newValue);
  }

  Widget _buildKey(String label, VoidCallback onTap,
      {bool isBackspace = false}) {
    return _KeypadKey(
      label: label,
      onTap: onTap,
      isBackspace: isBackspace,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showDisplay)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: Text(
              formatRupiah(value),
              style: AppTypography.amountHero.copyWith(color: AppColors.ink),
            ),
          ),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          childAspectRatio: 2.2,
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
          children: [
            _buildKey('1', () => _appendDigit('1')),
            _buildKey('2', () => _appendDigit('2')),
            _buildKey('3', () => _appendDigit('3')),
            _buildKey('4', () => _appendDigit('4')),
            _buildKey('5', () => _appendDigit('5')),
            _buildKey('6', () => _appendDigit('6')),
            _buildKey('7', () => _appendDigit('7')),
            _buildKey('8', () => _appendDigit('8')),
            _buildKey('9', () => _appendDigit('9')),
            _buildKey('000', () => _appendDigit('000')),
            _buildKey('0', () => _appendDigit('0')),
            _buildKey('', _backspace, isBackspace: true),
          ],
        ),
      ],
    );
  }
}

class _KeypadKey extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool isBackspace;

  const _KeypadKey({
    required this.label,
    required this.onTap,
    this.isBackspace = false,
  });

  @override
  State<_KeypadKey> createState() => _KeypadKeyState();
}

class _KeypadKeyState extends State<_KeypadKey> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: AppDurations.fast,
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: _isPressed ? AppColors.surfaceMuted : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.chip),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          alignment: Alignment.center,
          child: widget.isBackspace
              ? const Icon(Icons.backspace_outlined,
                  color: AppColors.inkSecondary, size: 24)
              : Text(
                  widget.label,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
        ),
      ),
    );
  }
}

class ChipPilihan extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final IconData? icon;

  const ChipPilihan({
    super.key,
    required this.label,
    required this.isSelected,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.normal,
        curve: Curves.easeInOut,
        padding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.emerald : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          border: Border.all(
            color: isSelected ? AppColors.emerald : AppColors.border,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : AppColors.inkSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.ink,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProgressBarAnimated extends StatelessWidget {
  final double progress;
  final Color? color;
  final double height;

  const ProgressBarAnimated({
    super.key,
    required this.progress,
    this.color,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    final progressColor = color ?? AppColors.emerald;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        width: double.infinity,
        color: AppColors.surfaceMuted,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
          duration: AppDurations.slow,
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            return FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value,
              child: Container(
                decoration: BoxDecoration(
                  color: progressColor,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
