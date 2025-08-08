import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/group.dart';
import '../models/member.dart';
import '../models/expense.dart';
import '../models/category.dart';
import 'glass_card.dart';

class GroupSummaryDialog extends StatelessWidget {
  final Group group;
  
  const GroupSummaryDialog({
    super.key,
    required this.group,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final balances = group.getBalances();
    final categoryTotals = group.getExpensesByCategory();
    final totalGroupExpenses = group.totalGroupSpending;
    final totalPersonalExpenses = _getTotalPersonalExpenses();
    
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSettlementSection(theme, balances),
                      const SizedBox(height: 20),
                      _buildExpenseBreakdown(theme, totalGroupExpenses, totalPersonalExpenses),
                      const SizedBox(height: 20),
                      _buildCategoryBreakdown(theme, categoryTotals),
                      const SizedBox(height: 20),
                      _buildExpenseList(theme),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildActions(context, theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.summarize,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Group Summary',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${group.name} • ${DateFormat('MMM dd, yyyy').format(DateTime.now())}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettlementSection(ThemeData theme, Map<String, double> balances) {
    final settlements = _calculateSettlements(balances);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '💰 Final Settlement',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: settlements.isEmpty
              ? Text(
                  'All settled! No payments needed.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: settlements.map((settlement) {
                    final isOwing = settlement['amount'] < 0;
                    final amount = settlement['amount'].abs();
                    final member = _getMemberName(settlement['memberId']);
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Icon(
                            isOwing ? Icons.arrow_upward : Icons.arrow_downward,
                            size: 16,
                            color: isOwing ? Colors.red : Colors.green,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            member,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isOwing ? 'owes' : 'is owed',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const Spacer(),
                          Text(
                            '\$${amount.toStringAsFixed(2)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isOwing ? Colors.red : Colors.green,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildExpenseBreakdown(ThemeData theme, double groupTotal, double personalTotal) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📊 Expense Breakdown',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            children: [
              _buildExpenseRow(theme, 'Group Expenses', groupTotal, theme.colorScheme.primary),
              const SizedBox(height: 8),
              _buildExpenseRow(theme, 'Personal Expenses', personalTotal, theme.colorScheme.secondary),
              const Divider(),
              _buildExpenseRow(
                theme, 
                'Total Expenses', 
                groupTotal + personalTotal, 
                theme.colorScheme.tertiary,
                isTotal: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExpenseRow(ThemeData theme, String label, double amount, Color color, {bool isTotal = false}) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: isTotal ? theme.colorScheme.tertiary : null,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBreakdown(ThemeData theme, Map<String, double> categoryTotals) {
    if (categoryTotals.isEmpty) return const SizedBox();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📋 Category Breakdown',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            children: categoryTotals.entries.map((entry) {
              final category = ExpenseCategory.findByName(entry.key) ?? 
                  const ExpenseCategory(name: 'Unknown', icon: '💰', color: 0xFF6C757D);
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Text(category.icon, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        category.name,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      '\$${entry.value.toStringAsFixed(2)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildExpenseList(ThemeData theme) {
    if (group.expenses.isEmpty) return const SizedBox();
    
    final sortedExpenses = [...group.expenses];
    sortedExpenses.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📝 All Expenses',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxHeight: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: sortedExpenses.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final expense = sortedExpenses[index];
              final category = ExpenseCategory.findByName(expense.category) ?? 
                  const ExpenseCategory(name: 'Unknown', icon: '💰', color: 0xFF6C757D);
              
              return Row(
                children: [
                  Text(category.icon, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          expense.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          DateFormat('MMM dd, hh:mm a').format(expense.timestamp),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\$${expense.amount.toStringAsFixed(2)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        expense.isPersonal ? 'Personal' : 'Group',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: expense.isPersonal 
                              ? theme.colorScheme.secondary 
                              : theme.colorScheme.primary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context, ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _showShareOptions(context),
            icon: const Icon(Icons.share),
            label: const Text('Share'),
          ),
        ),
      ],
    );
  }

  void _showShareOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 8, bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Share Group Summary',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _ShareOption(
                icon: Icons.text_fields,
                title: 'Share as Text',
                description: 'Simple text format for messaging apps',
                onTap: () {
                  Navigator.pop(context);
                  _shareAsText();
                },
              ),
              _ShareOption(
                icon: Icons.table_chart,
                title: 'Share Detailed Summary',
                description: 'Complete breakdown with all expenses',
                onTap: () {
                  Navigator.pop(context);
                  _shareDetailedSummary();
                },
              ),
              _ShareOption(
                icon: Icons.account_balance_wallet,
                title: 'Share Settlement Only',
                description: 'Just the final payment amounts',
                onTap: () {
                  Navigator.pop(context);
                  _shareSettlementOnly();
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _shareAsText() {
    final balances = group.getBalances();
    final totalGroupExpenses = group.totalGroupSpending;
    final totalPersonalExpenses = _getTotalPersonalExpenses();
    
    final StringBuffer text = StringBuffer();
    text.writeln('💰 ${group.name} - Group Summary');
    text.writeln('Generated on ${DateFormat('MMM dd, yyyy at hh:mm a').format(DateTime.now())}');
    text.writeln();
    
    // Settlement section
    final settlements = _calculateSettlements(balances);
    text.writeln('💸 Final Settlement:');
    if (settlements.isEmpty) {
      text.writeln('✅ All settled! No payments needed.');
    } else {
      for (final settlement in settlements) {
        final isOwing = settlement['amount'] < 0;
        final amount = settlement['amount'].abs();
        final member = _getMemberName(settlement['memberId']);
        text.writeln('${isOwing ? '🔴' : '🟢'} $member ${isOwing ? 'owes' : 'is owed'} \$${amount.toStringAsFixed(2)}');
      }
    }
    
    text.writeln();
    text.writeln('📊 Total Expenses: \$${(totalGroupExpenses + totalPersonalExpenses).toStringAsFixed(2)}');
    text.writeln('• Group: \$${totalGroupExpenses.toStringAsFixed(2)}');
    text.writeln('• Personal: \$${totalPersonalExpenses.toStringAsFixed(2)}');
    
    Share.share(text.toString(), subject: '${group.name} - Expense Summary');
  }

  void _shareDetailedSummary() {
    final balances = group.getBalances();
    final categoryTotals = group.getExpensesByCategory();
    final totalGroupExpenses = group.totalGroupSpending;
    final totalPersonalExpenses = _getTotalPersonalExpenses();
    
    final StringBuffer text = StringBuffer();
    text.writeln('📋 ${group.name} - Detailed Summary');
    text.writeln('Generated on ${DateFormat('MMM dd, yyyy at hh:mm a').format(DateTime.now())}');
    text.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━');
    text.writeln();
    
    // Settlement section
    final settlements = _calculateSettlements(balances);
    text.writeln('💰 FINAL SETTLEMENT');
    if (settlements.isEmpty) {
      text.writeln('✅ All settled! No payments needed.');
    } else {
      for (final settlement in settlements) {
        final isOwing = settlement['amount'] < 0;
        final amount = settlement['amount'].abs();
        final member = _getMemberName(settlement['memberId']);
        text.writeln('${isOwing ? '🔴' : '🟢'} $member ${isOwing ? 'owes' : 'is owed'} \$${amount.toStringAsFixed(2)}');
      }
    }
    
    text.writeln();
    text.writeln('📊 EXPENSE BREAKDOWN');
    text.writeln('• Group Expenses: \$${totalGroupExpenses.toStringAsFixed(2)}');
    text.writeln('• Personal Expenses: \$${totalPersonalExpenses.toStringAsFixed(2)}');
    text.writeln('• Total: \$${(totalGroupExpenses + totalPersonalExpenses).toStringAsFixed(2)}');
    
    // Category breakdown
    if (categoryTotals.isNotEmpty) {
      text.writeln();
      text.writeln('📋 CATEGORY BREAKDOWN');
      for (final entry in categoryTotals.entries) {
        final category = ExpenseCategory.findByName(entry.key) ?? 
            const ExpenseCategory(name: 'Unknown', icon: '💰', color: 0xFF6C757D);
        text.writeln('${category.icon} ${category.name}: \$${entry.value.toStringAsFixed(2)}');
      }
    }
    
    // All expenses
    if (group.expenses.isNotEmpty) {
      text.writeln();
      text.writeln('📝 ALL EXPENSES');
      final sortedExpenses = [...group.expenses];
      sortedExpenses.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      for (final expense in sortedExpenses) {
        final category = ExpenseCategory.findByName(expense.category) ?? 
            const ExpenseCategory(name: 'Unknown', icon: '💰', color: 0xFF6C757D);
        text.writeln('${category.icon} ${expense.description}');
        text.writeln('   \$${expense.amount.toStringAsFixed(2)} • ${expense.isPersonal ? 'Personal' : 'Group'} • ${DateFormat('MMM dd, hh:mm a').format(expense.timestamp)}');
      }
    }
    
    text.writeln();
    text.writeln('Generated by SplitMate 💫');
    
    Share.share(text.toString(), subject: '${group.name} - Detailed Expense Summary');
  }

  void _shareSettlementOnly() {
    final balances = group.getBalances();
    final settlements = _calculateSettlements(balances);
    
    final StringBuffer text = StringBuffer();
    text.writeln('💸 ${group.name} - Settlement Summary');
    text.writeln('Generated on ${DateFormat('MMM dd, yyyy').format(DateTime.now())}');
    text.writeln();
    
    if (settlements.isEmpty) {
      text.writeln('🎉 Great news! Everyone is settled up!');
      text.writeln('No payments needed.');
    } else {
      text.writeln('Who owes what:');
      text.writeln();
      
      for (final settlement in settlements) {
        final isOwing = settlement['amount'] < 0;
        final amount = settlement['amount'].abs();
        final member = _getMemberName(settlement['memberId']);
        
        if (isOwing) {
          text.writeln('💳 $member needs to pay \$${amount.toStringAsFixed(2)}');
        } else {
          text.writeln('💰 $member should receive \$${amount.toStringAsFixed(2)}');
        }
      }
      
      text.writeln();
      text.writeln('💡 Tip: Use payment apps like Venmo, PayPal, or Zelle for easy transfers!');
    }
    
    Share.share(text.toString(), subject: '${group.name} - Payment Settlement');
  }

  double _getTotalPersonalExpenses() {
    return group.expenses
        .where((e) => e.isPersonal)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  List<Map<String, dynamic>> _calculateSettlements(Map<String, double> balances) {
    return balances.entries
        .where((entry) => entry.value.abs() > 0.01) // Ignore very small amounts
        .map((entry) => {
              'memberId': entry.key,
              'amount': entry.value,
            })
        .toList();
  }

  String _getMemberName(String memberId) {
    final member = group.members.firstWhere(
      (m) => m.id == memberId,
      orElse: () => Member(id: memberId, name: 'Unknown'),
    );
    return member.name;
  }
}

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _ShareOption({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: theme.colorScheme.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }
}