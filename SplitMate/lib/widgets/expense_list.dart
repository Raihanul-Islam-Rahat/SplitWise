import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/expense.dart';
import '../models/member.dart';
import '../models/category.dart';
import 'glass_card.dart';

class ExpenseList extends StatefulWidget {
  final List<Expense> expenses;
  final List<Member> members;
  final Function(String) onDeleteExpense;
  final VoidCallback onArchiveGroup;

  const ExpenseList({
    super.key,
    required this.expenses,
    required this.members,
    required this.onDeleteExpense,
    required this.onArchiveGroup,
  });

  @override
  State<ExpenseList> createState() => _ExpenseListState();
}

class _ExpenseListState extends State<ExpenseList> {
  String _selectedFilter = 'All';
  final _formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

  List<String> get _filterOptions => [
    'All',
    ...ExpenseCategory.categories.map((c) => c.name),
  ];

  List<Expense> get _filteredExpenses {
    if (_selectedFilter == 'All') return widget.expenses;
    return widget.expenses.where((e) => e.category == _selectedFilter).toList();
  }

  String _getMemberName(String memberId) {
    final member = widget.members.firstWhere(
      (m) => m.id == memberId,
      orElse: () => Member(id: memberId, name: 'Unknown'),
    );
    return member.name;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.receipt_long,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Expenses',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                onSelected: (value) {
                  if (value == 'archive') {
                    _showArchiveConfirmation();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'archive',
                    child: Row(
                      children: [
                        Icon(Icons.archive, color: Colors.orange),
                        SizedBox(width: 12),
                        Text('Archive Group'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildFilterChips(theme),
          const SizedBox(height: 16),
          _buildExpensesList(theme),
        ],
      ),
    );
  }

  Widget _buildFilterChips(ThemeData theme) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _filterOptions.length,
        itemBuilder: (context, index) {
          final option = _filterOptions[index];
          final isSelected = option == _selectedFilter;
          
          return Padding(
            padding: EdgeInsets.only(right: index < _filterOptions.length - 1 ? 8 : 0),
            child: FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (option != 'All') ...[
                    Text(
                      ExpenseCategory.findByName(option)?.icon ?? '💡',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(option),
                ],
              ),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _selectedFilter = option;
                });
              },
              backgroundColor: theme.colorScheme.surface,
              selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
              checkmarkColor: theme.colorScheme.primary,
            ),
          );
        },
      ),
    );
  }

  Widget _buildExpensesList(ThemeData theme) {
    if (_filteredExpenses.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 32),
        alignment: Alignment.center,
        child: Column(
          children: [
            Icon(
              Icons.receipt,
              size: 48,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No expenses yet',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first expense to get started!',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children: _filteredExpenses.map((expense) {
        return _buildExpenseCard(expense, theme);
      }).toList(),
    );
  }

  Widget _buildExpenseCard(Expense expense, ThemeData theme) {
    final category = ExpenseCategory.findByName(expense.category);
    final participants = expense.participantIds
        .map((id) => _getMemberName(id))
        .join(', ');
    final dateFormatter = DateFormat('MMM d, y');
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(
            color: Color(category?.color ?? 0xFFDFE4EA),
            width: 4,
          ),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Color(category?.color ?? 0xFFDFE4EA).withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              category?.icon ?? '💡',
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
        title: Text(
          expense.description,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  category?.name ?? 'Other',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                Text(
                  ' • ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                Text(
                  expense.isPersonal ? 'Personal' : 'Group',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: expense.isPersonal 
                        ? theme.colorScheme.secondary
                        : theme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'Shared by: $participants',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              dateFormatter.format(expense.timestamp),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _formatter.format(expense.amount),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                size: 18,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              onSelected: (value) {
                if (value == 'delete') {
                  _showDeleteConfirmation(expense);
                } else if (value == 'share') {
                  _shareExpense(expense);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'share',
                  child: Row(
                    children: [
                      Icon(Icons.share, color: Colors.blue),
                      SizedBox(width: 12),
                      Text('Share'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 12),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _shareExpense(Expense expense) {
    final category = ExpenseCategory.findByName(expense.category);
    final participants = expense.participantIds
        .map((id) => _getMemberName(id))
        .join(', ');
    final dateFormatter = DateFormat('MMM d, yyyy \'at\' hh:mm a');
    
    final String shareText = '''
${category?.icon ?? '💰'} ${expense.description}
💲 Amount: ${_formatter.format(expense.amount)}
📂 Category: ${category?.name ?? 'Other'}
👥 Type: ${expense.isPersonal ? 'Personal' : 'Group'} expense
🤝 Shared by: $participants
📅 ${dateFormatter.format(expense.timestamp)}

Shared via SplitMate 💫
''';
    
    Share.share(shareText.trim(), subject: 'Expense: ${expense.description}');
  }

  void _showDeleteConfirmation(Expense expense) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text('Are you sure you want to delete "${expense.description}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onDeleteExpense(expense.id);
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showArchiveConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Archive Group'),
        content: const Text('Are you sure you want to archive this group?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onArchiveGroup();
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.orange,
            ),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
  }
}