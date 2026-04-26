import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final DatabaseService _db = DatabaseService();

  List<ScanRecord> _records = [];
  int _total = 0;
  int _diseased = 0;
  int _healthy = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final records  = await _db.getAllScans();
      final total    = await _db.getTotalScans();
      final diseased = await _db.getDiseasedCount();
      final healthy  = await _db.getHealthyCount();
      if (mounted) {
        setState(() {
          _records  = records;
          _total    = total;
          _diseased = diseased;
          _healthy  = healthy;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ History load error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        // ✅ No emoji in AppBar title
        title: const Text('Plant Journal'),
        actions: [
          if (_records.isNotEmpty)
            // ✅ outlined icon for action button
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Clear all',
              onPressed: _confirmClearAll,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _loadData,
              color: AppColors.primary,
              child: _records.isEmpty
                  ? _buildEmptyState()
                  : Column(
                      children: [
                        _buildSummaryBar(),
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _records.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) =>
                                _buildRecordCard(_records[i]),
                          ),
                        ),
                      ],
                    ),
            ),
    );
  }

  // ── Summary bar ──────────────────────────────────────────────

  Widget _buildSummaryBar() {
    return Container(
      color: AppColors.surface,
      padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          _MiniStat('Total scans', '$_total', AppColors.primary),
          _Divider(),
          _MiniStat('Diseased', '$_diseased', AppColors.red),
          _Divider(),
          _MiniStat('Healthy', '$_healthy', AppColors.teal),
        ],
      ),
    );
  }

  // ── Record card ──────────────────────────────────────────────

  Widget _buildRecordCard(ScanRecord record) {
    final color = record.isHealthy ? AppColors.teal : AppColors.red;

    // ✅ Pathogen type colour mapping:
    // Fungal = amber, Bacterial = red, Viral = red, Pest = brown, None = teal
    Color pathogenColor() {
      switch (record.pathogenType) {
        case 'Fungal':
          return AppColors.amber;
        case 'Bacterial':
          return AppColors.red;
        case 'Viral':
          return AppColors.red;
        case 'Pest':
          return AppColors.brown;
        default:
          return AppColors.teal;
      }
    }

    return Dismissible(
      key: Key('scan_${record.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.red.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        // ✅ delete_outline — outlined
        child: const Icon(Icons.delete_outline, color: AppColors.red),
      ),
      confirmDismiss: (_) async {
        await _deleteScan(record);
        return false;
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider, width: 0.8),
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                bottomLeft: Radius.circular(14),
              ),
              child: record.imagePath.isNotEmpty
                  ? Image.asset(
                      record.imagePath,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _placeholderThumb(color),
                    )
                  : _placeholderThumb(color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.plant,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      record.displayName,
                      style: TextStyle(
                        fontSize: 12,
                        color: color,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        // ✅ access_time_rounded — rounded style
                        const Icon(Icons.access_time_rounded,
                            size: 11, color: AppColors.textLight),
                        const SizedBox(width: 3),
                        // ✅ relative time — matches Plantum
                        Text(
                          record.timeAgo,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textLight,
                          ),
                        ),
                        if (record.pathogenType != 'None') ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              // ✅ correct pathogen colour
                              color: pathogenColor().withOpacity(0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              record.pathogenType,
                              style: TextStyle(
                                fontSize: 10,
                                color: pathogenColor(),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPale,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    // ✅ 1 decimal place — matches Plantum
                    child: Text(
                      '${record.confidence.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  // ✅ outlined icons for status
                  Icon(
                    record.isHealthy
                        ? Icons.check_circle_outline_rounded
                        : Icons.warning_amber_rounded,
                    color: color,
                    size: 18,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderThumb(Color color) {
    return Container(
      width: 72,
      height: 72,
      color: color.withOpacity(0.10),
      // ✅ eco_outlined for empty thumbnail
      child: Icon(Icons.eco_outlined, color: color, size: 28),
    );
  }

  // ── Empty state ──────────────────────────────────────────────

  Widget _buildEmptyState() {
    return ListView(
      children: [
        SizedBox(
            height: MediaQuery.of(context).size.height * 0.2),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primaryPale,
                  borderRadius: BorderRadius.circular(24),
                ),
                // ✅ eco_outlined for empty state
                child: const Icon(Icons.eco_outlined,
                    color: AppColors.primary, size: 40),
              ),
              const SizedBox(height: 16),
              const Text(
                'No scans yet',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Scan a plant leaf to start\nyour plant journal',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13, color: AppColors.textMid),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Delete / clear ───────────────────────────────────────────

  Future<void> _deleteScan(ScanRecord record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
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
      await _db.deleteScan(record.id!);
      _loadData();
    }
  }

  Future<void> _confirmClearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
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
    if (confirm == true) {
      await _db.clearAll();
      _loadData();
    }
  }
}

// ── Helper widgets ─────────────────────────────────────────────

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: color,
                )),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textMid)),
          ],
        ),
      );
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
      width: 0.8,
      height: 32,
      color: AppColors.divider,
      margin: const EdgeInsets.symmetric(horizontal: 16));
}
