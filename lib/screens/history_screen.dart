import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../logic/journal_cubit.dart'; 
import '../theme/app_theme.dart';
import '../services/database_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Plant Journal'),
        actions: [
          BlocBuilder<JournalCubit, JournalState>(
            builder: (context, state) {
              if (state.scans.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.delete_sweep_outlined),
                tooltip: 'Clear all',
                onPressed: () => _confirmClearAll(context),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<JournalCubit, JournalState>(
        builder: (context, state) {
          if (state.isLoading){
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary)
            );
          }
          
          return RefreshIndicator(
            onRefresh: () => context.read<JournalCubit>().loadJournal(),
            color: AppColors.primary,
            child: state.scans.isEmpty
                ? const _EmptyHistoryView()
                : Column(
                    children: [
                      _HistorySummaryBar(state: state),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: state.scans.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final record = state.scans[i];
                            return _buildRecordCard(context, record);
                          },
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
  // ── Record card ──────────────────────────────────────────────
  Widget _buildRecordCard(BuildContext context, ScanRecord record) {
    final color = record.isHealthy ? AppColors.teal : AppColors.red;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: 
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(
            record.isHealthy ? Icons.check_circle : Icons.warning, color: color),
        ),
        title: Text(
          record.displayName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(record.timeAgo), // Assumes timeAgo exists in model
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.grey),
          onPressed: () =>_deleteScan(context, record),
        ),
      ),
    );
  }
  // ── Delete / clear ───────────────────────────────────────────

  Future<void> _deleteScan(BuildContext context,ScanRecord record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete scan?',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600)),
        content: Text(
            'Remove ${record.plant} — ${record.displayName} from your journal?',
            style: const TextStyle(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (confirm == true && record.id != null) {
      context.read<JournalCubit>().deleteScan(record.id!);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scan removed')),
      );
    }
  }

// ── Clear All History ────────────────────────────────────────

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear all scans?',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600)),
        content: const Text(
            'This will permanently delete all entries from your plant journal.',
            style: TextStyle(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear all',
                style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      context.read<JournalCubit>().clearAll();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Journal cleared')),
      );
    }
  }


class _EmptyHistoryView extends StatelessWidget {
  const _EmptyHistoryView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.2),
        const Center(
          child: Column(
            children: [
               Icon(Icons.eco_outlined, color: AppColors.primary, size: 60),
               SizedBox(height: 16),
               Text('No scans yet', style: TextStyle(fontWeight: FontWeight.bold)),
               Text('Start scanning to build your journal'),
            ],
          ),
        ),
      ],
    );
  }
}

class _HistorySummaryBar extends StatelessWidget {
  final JournalState state;
  const _HistorySummaryBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final total = state.scans.length;
    final healthy = state.scans.where((s) => s.isHealthy).length;
    final diseased = total - healthy;

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatText(label: 'Total', value: '$total', color: AppColors.primary),
          _StatText(label: 'Diseased', value: '$diseased', color: Colors.red),
          _StatText(label: 'Healthy', value: '$healthy', color: Colors.teal),
        ],
      ),
    );
  }
}

class _StatText extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatText({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 18)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
