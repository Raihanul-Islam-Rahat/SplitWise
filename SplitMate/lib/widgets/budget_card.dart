import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/group.dart';
import 'glass_card.dart';

class BudgetCard extends StatefulWidget {
  final Group group;
  final Function(double) onBudgetChanged;

  const BudgetCard({
    super.key,
    required this.group,
    required this.onBudgetChanged,
  });

  @override
  State<BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends State<BudgetCard> {
  final _budgetController = TextEditingController();
  final _formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

  @override
  void initState() {
    super.initState();
    _budgetController.text = widget.group.budget > 0 
        ? widget.group.budget.toStringAsFixed(0)
        : '';
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  void _updateBudget() {
    final budgetText = _budgetController.text.trim();
    if (budgetText.isEmpty) {
      widget.onBudgetChanged(0.0);
      return;
    }
    
    final budget = double.tryParse(budgetText) ?? 0.0;
    widget.onBudgetChanged(budget.abs());
  }

  void _shareBudgetStatus() {
    final remainingBudget = widget.group.remainingBudget;
    final totalSpent = widget.group.totalGroupSpending;
    final progressPercentage = widget.group.budget > 0 
        ? (totalSpent / widget.group.budget).clamp(0.0, 1.0)
        : 0.0;

    String statusEmoji;
    String statusMessage;
    
    if (progressPercentage < 0.5) {
      statusEmoji = '✅';
      statusMessage = 'Looking good! Plenty of budget remaining.';
    } else if (progressPercentage < 0.8) {
      statusEmoji = '⚠️';
      statusMessage = 'Getting closer to budget limit.';
    } else if (progressPercentage < 1.0) {
      statusEmoji = '🚨';
      statusMessage = 'Approaching budget limit!';
    } else {
      statusEmoji = '💸';
      statusMessage = 'Over budget! Time to reassess spending.';
    }

    final String shareText = '''
💰 ${widget.group.name} - Budget Update

$statusEmoji Budget Status: ${(progressPercentage * 100).toStringAsFixed(1)}%

📊 Financial Summary:
• Total Budget: ${_formatter.format(widget.group.budget)}
• Amount Spent: ${_formatter.format(totalSpent)}
• Remaining: ${_formatter.format(remainingBudget)}

💡 $statusMessage

Updated: ${DateFormat('MMM dd, yyyy \'at\' hh:mm a').format(DateTime.now())}

Tracked with SplitMate 💫
''';
    
    Share.share(shareText.trim(), subject: '${widget.group.name} - Budget Update');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final remainingBudget = widget.group.remainingBudget;
    final totalSpent = widget.group.totalGroupSpending;
    final progressPercentage = widget.group.budget > 0 
        ? (totalSpent / widget.group.budget).clamp(0.0, 1.0)
        : 0.0;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Group Budget',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (widget.group.budget > 0)
                IconButton(
                  onPressed: () => _shareBudgetStatus(),
                  icon: Icon(
                    Icons.share,
                    size: 20,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  tooltip: 'Share Budget Status',
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Budget',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _budgetController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                      decoration: InputDecoration(
                        hintText: '0',
                        prefixText: '\$ ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: theme.colorScheme.outline.withValues(alpha: 0.5),
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, 
                          vertical: 8,
                        ),
                        isDense: true,
                      ),
                      onChanged: (_) => _updateBudget(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Remaining',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: (remainingBudget >= 0 
                            ? Colors.green 
                            : theme.colorScheme.error).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (remainingBudget >= 0 
                              ? Colors.green 
                              : theme.colorScheme.error).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        _formatter.format(remainingBudget),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: remainingBudget >= 0 
                              ? Colors.green[700]
                              : theme.colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.group.budget > 0) ...[
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    Text(
                      '${(progressPercentage * 100).toStringAsFixed(1)}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progressPercentage,
                  backgroundColor: theme.colorScheme.outline.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progressPercentage < 0.8 
                        ? theme.colorScheme.primary
                        : progressPercentage < 1.0 
                            ? Colors.orange
                            : theme.colorScheme.error,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  minHeight: 8,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Spent: ${_formatter.format(totalSpent)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    Text(
                      'Budget: ${_formatter.format(widget.group.budget)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}