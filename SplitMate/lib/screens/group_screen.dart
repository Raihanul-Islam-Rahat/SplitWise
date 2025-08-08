import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/group.dart';
import '../models/member.dart';
import '../models/expense.dart';
import '../models/category.dart';
import '../widgets/glass_card.dart';
import '../widgets/budget_card.dart';
import '../widgets/add_expense_card.dart';
import '../widgets/expense_list.dart';
import '../widgets/members_drawer.dart';
import '../widgets/dashboard_drawer.dart';
import '../widgets/group_summary_dialog.dart';

class GroupScreen extends StatefulWidget {
  final Group group;
  final String userId;
  final Function(Group) onGroupUpdated;

  const GroupScreen({
    super.key,
    required this.group,
    required this.userId,
    required this.onGroupUpdated,
  });

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  late Group _group;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _group = widget.group;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _updateGroup(Group updatedGroup) {
    setState(() {
      _group = updatedGroup;
    });
    widget.onGroupUpdated(updatedGroup);
  }

  void _toggleCompleted() {
    if (!_group.completed) {
      // Show summary dialog when marking as complete
      _showSummaryDialog();
    } else {
      // Reopen group
      final updated = _group.copyWith(completed: false);
      _updateGroup(updated);
    }
  }

  void _updateBudget(double budget) {
    final updated = _group.copyWith(budget: budget);
    _updateGroup(updated);
  }

  void _addExpense(Expense expense) {
    final expenses = [expense, ..._group.expenses];
    final updated = _group.copyWith(expenses: expenses);
    _updateGroup(updated);
  }

  void _deleteExpense(String expenseId) {
    final expenses = _group.expenses.where((e) => e.id != expenseId).toList();
    final updated = _group.copyWith(expenses: expenses);
    _updateGroup(updated);
  }

  void _addMember(String name) {
    final newMember = Member.create(name);
    final members = [..._group.members, newMember];
    final updated = _group.copyWith(members: members);
    _updateGroup(updated);
  }

  void _updateMember(Member updatedMember) {
    final members = _group.members.map((m) {
      return m.id == updatedMember.id ? updatedMember : m;
    }).toList();
    final updated = _group.copyWith(members: members);
    _updateGroup(updated);
  }

  void _removeMember(String memberId) {
    if (_group.members.length <= 1) return;
    
    final members = _group.members.where((m) => m.id != memberId).toList();
    final expenses = _group.expenses.map((expense) {
      final updatedPayers = expense.payers.where((p) => p.id != memberId).toList();
      final updatedParticipants = expense.participantIds.where((id) => id != memberId).toList();
      
      return Expense(
        id: expense.id,
        description: expense.description,
        amount: expense.amount,
        category: expense.category,
        isPersonal: expense.isPersonal,
        paidByGroupEqually: expense.paidByGroupEqually,
        payers: updatedPayers,
        participantIds: updatedParticipants,
        timestamp: expense.timestamp,
      );
    }).toList();
    
    final updated = _group.copyWith(members: members, expenses: expenses);
    _updateGroup(updated);
  }

  void _archiveGroup() {
    final updated = _group.copyWith(
      deleted: true, 
      deletedAt: DateTime.now(),
    );
    _updateGroup(updated);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primaryContainer,
              theme.colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(theme),
              Expanded(
                child: Scrollbar(
                  controller: _scrollController,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BudgetCard(
                          group: _group,
                          onBudgetChanged: _updateBudget,
                        ),
                        const SizedBox(height: 16),
                        AddExpenseCard(
                          group: _group,
                          userId: widget.userId,
                          onExpenseAdded: _addExpense,
                        ),
                        const SizedBox(height: 16),
                        ExpenseList(
                          expenses: _group.expenses,
                          members: _group.members,
                          onDeleteExpense: _deleteExpense,
                          onArchiveGroup: _archiveGroup,
                        ),
                        const SizedBox(height: 80), // Extra space for FAB
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(ThemeData theme) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  Icons.arrow_back_ios,
                  color: theme.colorScheme.primary,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _group.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${_group.expenses.length} expense${_group.expenses.length != 1 ? 's' : ''} • ${_group.members.length} member${_group.members.length != 1 ? 's' : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'members':
                      _showMembersDrawer();
                      break;
                    case 'dashboard':
                      _showDashboardDrawer();
                      break;
                    case 'complete':
                      _toggleCompleted();
                      break;
                    case 'summary':
                      _showSummaryDialogOnly();
                      break;
                    case 'archive':
                      _showArchiveConfirmation();
                      break;
                  }
                },
                icon: Icon(
                  Icons.more_vert,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'members',
                    child: Row(
                      children: [
                        Icon(Icons.people),
                        SizedBox(width: 12),
                        Text('Members'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'dashboard',
                    child: Row(
                      children: [
                        Icon(Icons.dashboard),
                        SizedBox(width: 12),
                        Text('Dashboard'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'complete',
                    child: Row(
                      children: [
                        Icon(_group.completed ? Icons.replay : Icons.check_circle),
                        const SizedBox(width: 12),
                        Text(_group.completed ? 'Reopen' : 'Mark Complete'),
                      ],
                    ),
                  ),
                  if (_group.completed)
                    const PopupMenuItem(
                      value: 'summary',
                      child: Row(
                        children: [
                          Icon(Icons.summarize, color: Colors.blue),
                          SizedBox(width: 12),
                          Text('View Summary'),
                        ],
                      ),
                    ),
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
          if (_group.completed) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.tertiary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 16,
                    color: theme.colorScheme.tertiary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Completed',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.tertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showMembersDrawer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MembersDrawer(
        group: _group,
        userId: widget.userId,
        onAddMember: _addMember,
        onUpdateMember: _updateMember,
        onRemoveMember: _removeMember,
      ),
    );
  }

  void _showDashboardDrawer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DashboardDrawer(
        group: _group,
        userId: widget.userId,
      ),
    );
  }

  void _showSummaryDialog() {
    showDialog(
      context: context,
      builder: (context) => GroupSummaryDialog(group: _group),
    ).then((_) {
      // After viewing summary, mark as complete
      final updated = _group.copyWith(completed: true);
      _updateGroup(updated);
    });
  }

  void _showSummaryDialogOnly() {
    showDialog(
      context: context,
      builder: (context) => GroupSummaryDialog(group: _group),
    );
  }

  void _showArchiveConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Archive Group'),
        content: Text('Are you sure you want to archive "${_group.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _archiveGroup();
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
  }
}