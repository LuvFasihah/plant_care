import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../logic/journal_cubit.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'all'; // 'all' | 'healthy' | 'diseased'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Plant Journal',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        actions: [
          BlocBuilder<JournalCubit, JournalState>(
            builder: (context, state) {
              if (state.scans.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.delete_sweep_outlined,
                    color: AppColors.textMid),
                tooltip: 'Clear all',
                onPressed: () => _confirmClearAll(context),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<JournalCubit, JournalState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (state.scans.isEmpty) {
            return const _EmptyHistoryView();
          }

          final filtered = state.scans.where((s) {
            if (_filter == 'healthy') return s.isHealthy;
            if (_filter == 'diseased') return !s.isHealthy;
            return true;
          }).toList();

          return RefreshIndicator(
            onRefresh: () => context.read<JournalCubit>().loadJournal(),
            color: AppColors.primary,
            child: CustomScrollView(
              slivers: [
                // ── Summary cards ───────────────────────────
                SliverToBoxAdapter(
                  child: _SummarySection(state: state),
                ),

                // ── Filter chips ────────────────────────────
                SliverToBoxAdapter(
                  child: _FilterBar(
                    selected: _filter,
                    onChanged: (val) => setState(() => _filter = val),
                  ),
                ),

                // ── Count label ─────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: Text(
                      '${filtered.length} scan${filtered.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMid,
                      ),
                    ),
                  ),
                ),

                // ── Photo grid ──────────────────────────────
                filtered.isEmpty
                    ? SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 60),
                          child: Center(
                            child: Text(
                              'No $_filter scans yet',
                              style: const TextStyle(
                                  color: AppColors.textMid, fontSize: 14),
                            ),
                          ),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, i) => _GalleryCard(
                              record: filtered[i],
                              onDelete: () =>
                                  _deleteScan(context, filtered[i]),
                              onTap: () =>
                                  _openDetail(context, filtered[i]),
                            ),
                            childCount: filtered.length,
                          ),
                        ),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openDetail(BuildContext context, ScanRecord record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetailSheet(record: record),
    );
  }

  Future<void> _deleteScan(BuildContext context, ScanRecord record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete scan?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        content: Text(
            'Remove ${record.plant} — ${record.displayName} from your journal?',
            style: const TextStyle(fontSize: 14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete',
                  style: TextStyle(color: AppColors.red))),
        ],
      ),
    );
    if (confirm == true && record.id != null && context.mounted) {
      context.read<JournalCubit>().deleteScan(record.id!);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Scan removed')));
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear all scans?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        content: const Text(
            'This will permanently delete all entries from your plant journal.',
            style: TextStyle(fontSize: 14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Clear all',
                  style: TextStyle(color: AppColors.red))),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      context.read<JournalCubit>().clearAll();
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Journal cleared')));
    }
  }
}

// ── Summary section ─────────────────────────────────────────────

class _SummarySection extends StatelessWidget {
  final JournalState state;
  const _SummarySection({required this.state});

  @override
  Widget build(BuildContext context) {
    final total = state.scans.length;
    final healthy = state.scans.where((s) => s.isHealthy).length;
    final diseased = total - healthy;
    final healthRate = total > 0 ? (healthy / total * 100).round() : 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          // Health rate card
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withOpacity(0.75),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Health Rate',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text('$healthRate%',
                      style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1)),
                  const SizedBox(height: 8),
                  Text('$total total scan${total == 1 ? '' : 's'}',
                      style: const TextStyle(
                          fontSize: 11, color: Colors.white60)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Mini stat cards
          Expanded(
            flex: 1,
            child: Column(
              children: [
                _MiniStatCard(
                  label: 'Healthy',
                  value: '$healthy',
                  color: AppColors.teal,
                  icon: Icons.check_circle_outline_rounded,
                ),
                const SizedBox(height: 10),
                _MiniStatCard(
                  label: 'Diseased',
                  value: '$diseased',
                  color: AppColors.red,
                  icon: Icons.warning_amber_rounded,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final String label, value;
  final Color color;
  final IconData icon;
  const _MiniStatCard(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: color)),
              Text(label,
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textMid)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Filter bar ──────────────────────────────────────────────────

class _FilterBar extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  const _FilterBar({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const filters = [
      {'key': 'all', 'label': 'All'},
      {'key': 'diseased', 'label': 'Diseased'},
      {'key': 'healthy', 'label': 'Healthy'},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Row(
        children: filters.map((f) {
          final isActive = selected == f['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(f['key']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive
                        ? AppColors.primary
                        : AppColors.divider,
                  ),
                ),
                child: Text(
                  f['label']!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isActive
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color:
                        isActive ? Colors.white : AppColors.textMid,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Gallery card ────────────────────────────────────────────────

class _GalleryCard extends StatelessWidget {
  final ScanRecord record;
  final VoidCallback onDelete;
  final VoidCallback onTap;
  const _GalleryCard(
      {required this.record,
      required this.onDelete,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusColor =
        record.isHealthy ? AppColors.teal : AppColors.red;
    final imageFile = File(record.imagePath);
    final imageExists = imageFile.existsSync();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider, width: 0.8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo area
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(15)),
                    child: imageExists
                        ? Image.file(
                            imageFile,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: double.infinity,
                            color:
                                AppColors.primary.withOpacity(0.06),
                            child: const Icon(Icons.eco_outlined,
                                color: AppColors.primary, size: 40),
                          ),
                  ),
                  // Status badge
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            record.isHealthy
                                ? Icons.check_rounded
                                : Icons.warning_rounded,
                            color: Colors.white,
                            size: 10,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            record.isHealthy ? 'Healthy' : 'Diseased',
                            style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Delete button
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.35),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded,
                            color: Colors.white, size: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Info area
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.displayName,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    record.plant,
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textMid),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${record.confidence.toStringAsFixed(0)}%',
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        record.timeAgo,
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.textLight),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Detail bottom sheet ─────────────────────────────────────────

class _DetailSheet extends StatelessWidget {
  final ScanRecord record;
  const _DetailSheet({required this.record});

  @override
  Widget build(BuildContext context) {
    final statusColor =
        record.isHealthy ? AppColors.teal : AppColors.red;
    final imageFile = File(record.imagePath);
    final imageExists = imageFile.existsSync();

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: ListView(
                controller: controller,
                padding:
                    const EdgeInsets.fromLTRB(16, 8, 16, 40),
                children: [
                  // Full image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: imageExists
                        ? Image.file(imageFile,
                            width: double.infinity,
                            height: 240,
                            fit: BoxFit.cover)
                        : Container(
                            height: 240,
                            color:
                                AppColors.primary.withOpacity(0.08),
                            child: const Icon(Icons.eco_outlined,
                                color: AppColors.primary, size: 60),
                          ),
                  ),

                  const SizedBox(height: 16),

                  // Disease name & status badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.displayName,
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark),
                            ),
                            const SizedBox(height: 2),
                            Text(record.plant,
                                style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textMid)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: statusColor.withOpacity(0.25)),
                        ),
                        child: Text(
                          record.isHealthy ? 'Healthy' : 'Diseased',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Scan details
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.divider, width: 0.8),
                    ),
                    child: Column(
                      children: [
                        _DetailRow(
                          icon: Icons.science_outlined,
                          label: 'Pathogen',
                          value: record.pathogenType == 'None'
                              ? '—'
                              : record.pathogenType,
                        ),
                        const SizedBox(height: 10),
                        _DetailRow(
                          icon: Icons.thermostat_outlined,
                          label: 'Severity',
                          value: record.severity == 'None'
                              ? '—'
                              : record.severity,
                        ),
                        const SizedBox(height: 10),
                        _DetailRow(
                          icon: Icons.percent_rounded,
                          label: 'Confidence',
                          value:
                              '${record.confidence.toStringAsFixed(1)}%',
                        ),
                        const SizedBox(height: 10),
                        _DetailRow(
                          icon: Icons.access_time_rounded,
                          label: 'Scanned',
                          value: _formatDate(record.scannedAt),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Care recommendation
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color:
                              AppColors.primary.withOpacity(0.15)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.recommend_outlined,
                                color: AppColors.primary, size: 16),
                            const SizedBox(width: 8),
                            const Text('Care Recommendation',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _getCareRecommendation(record),
                          style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textMid,
                              height: 1.5),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Multi-model fusion
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.divider, width: 0.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.auto_awesome_outlined,
                                color: AppColors.amber, size: 16),
                            const SizedBox(width: 8),
                            const Text('Multi-Model Fusion',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _FusionBar(
                            label: 'Knowledge-Based',
                            weight: 0.50,
                            color: AppColors.primary),
                        const SizedBox(height: 6),
                        _FusionBar(
                            label: 'Content-Based',
                            weight: 0.30,
                            color: AppColors.teal),
                        const SizedBox(height: 6),
                        _FusionBar(
                            label: 'Popularity-Based',
                            weight: 0.20,
                            color: AppColors.amber),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  String _getCareRecommendation(ScanRecord record) {
    if (record.isHealthy) {
      return 'Your plant looks healthy! Continue regular watering, '
          'ensure adequate sunlight, and monitor weekly for any early '
          'signs of disease.';
    }
    switch (record.pathogenType.toLowerCase()) {
      case 'fungal':
        return 'Apply copper-based fungicide every 7–10 days. Remove '
            'and destroy infected leaves. Avoid overhead watering and '
            'improve air circulation around the plant.';
      case 'bacterial':
        return 'Apply copper-based bactericide immediately. Remove '
            'infected parts and disinfect tools with 70% alcohol. '
            'Avoid working with plants when wet.';
      case 'viral':
        return 'No cure available for viral infections. Remove and '
            'destroy infected plants to prevent spread. Control insect '
            'vectors with neem oil or insecticidal soap.';
      default:
        return 'Consult the full result screen for detailed treatment '
            'steps and prevention tips tailored to this condition.';
    }
  }
}

// ── Detail row ──────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _DetailRow(
      {required this.icon,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.textMid),
        const SizedBox(width: 8),
        Text(label,
            style: const TextStyle(
                fontSize: 13, color: AppColors.textMid)),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark)),
      ],
    );
  }
}

// ── Fusion weight bar ───────────────────────────────────────────

class _FusionBar extends StatelessWidget {
  final String label;
  final double weight;
  final Color color;
  const _FusionBar(
      {required this.label,
      required this.weight,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 115,
          child: Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textMid)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: weight,
              minHeight: 7,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('${(weight * 100).round()}%',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color)),
      ],
    );
  }
}

// ── Empty view ──────────────────────────────────────────────────

class _EmptyHistoryView extends StatelessWidget {
  const _EmptyHistoryView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.eco_outlined,
                color: AppColors.primary, size: 48),
          ),
          const SizedBox(height: 20),
          const Text('No scans yet',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark)),
          const SizedBox(height: 8),
          const Text(
            'Scan a plant leaf to start\nbuilding your journal',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 14, color: AppColors.textMid, height: 1.5),
          ),
        ],
      ),
    );
  }
}