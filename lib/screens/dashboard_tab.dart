import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';

class DashboardTab extends StatefulWidget {
  final VoidCallback? onScanNow;

  const DashboardTab({super.key, this.onScanNow});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  final DatabaseService _db = DatabaseService();

  int _totalScans = 0;
  int _detected = 0;
  int _healthy = 0;
  List<ScanRecord> _recentScans = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final total   = await _db.getTotalScans();
      final diseased = await _db.getDiseasedCount();
      final healthy  = await _db.getHealthyCount();
      final recent   = await _db.getRecentScans(limit: 3);
      if (mounted) {
        setState(() {
          _totalScans  = total;
          _detected    = diseased;
          _healthy     = healthy;
          _recentScans = recent;
          _isLoading   = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Dashboard load error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _loadStats,
        color: AppColors.primary,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildStatsRow()),
              SliverToBoxAdapter(child: _buildQuickScanBanner()),
              SliverToBoxAdapter(child: _buildSectionLabel('Supported Plants')),
              SliverToBoxAdapter(child: _buildPlantChips()),
              SliverToBoxAdapter(child: _buildSectionLabel('Recent Activity')),
              SliverToBoxAdapter(child: _buildRecentActivity()),
              SliverToBoxAdapter(child: _buildSectionLabel('Care Tips')),
              SliverToBoxAdapter(child: _buildCareTips()),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ───────────────────────────────────────────────────

  Widget _buildHeader() {
    final hour = DateTime.now().hour;
    // ✅ Emoji only in greeting — matches Plantum pattern
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ emoji only in greeting message, not in titles
                Text(
                  '$greeting, Najwa 👋',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textMid),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Plant Health Dashboard',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          // ✅ notifications_outlined — not filled
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryPale,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.notifications_outlined, // ✅ outlined
              color: AppColors.primary,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  // ── Stats row ────────────────────────────────────────────────

  Widget _buildStatsRow() {
    final totalVal    = _isLoading ? '—' : '$_totalScans';
    final detectedVal = _isLoading ? '—' : '$_detected';
    final healthyVal  = _isLoading ? '—' : '$_healthy';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          // ✅ document_scanner_outlined — not filled
          _StatCard(
            label: 'Scans Done',
            value: totalVal,
            icon: Icons.document_scanner_outlined,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          // ✅ pest_control_rounded — consistent with scan result
          _StatCard(
            label: 'Detected',
            value: detectedVal,
            icon: Icons.pest_control_rounded,
            color: AppColors.red,
          ),
          const SizedBox(width: 10),
          // ✅ check_circle_outline_rounded — outlined style
          _StatCard(
            label: 'Healthy',
            value: healthyVal,
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.teal,
          ),
        ],
      ),
    );
  }

  // ── Quick scan banner ────────────────────────────────────────

  Widget _buildQuickScanBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    // ✅ No emoji in badge — just text like Plantum
                    child: const Text(
                      'AI-Powered Detection',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Scan your plant\nfor disease now',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: widget.onScanNow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      textStyle: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    child: const Text('Scan Now'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              // ✅ eco_outlined for banner decoration
              child: const Icon(
                Icons.eco_outlined, // ✅ outlined
                color: Colors.white,
                size: 48,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section label ────────────────────────────────────────────

  Widget _buildSectionLabel(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      );

  // ── Plant chips ───────────────────────────────────────────────
  // ✅ Emoji ONLY in plant name chips — correct Plantum usage

  Widget _buildPlantChips() {
    final plants = [
      ('Tomato', '🍅'),
      ('Chili', '🌶️'),
      ('Rice', '🌾'),
      ('Hibiscus', '🌺'),
      ('Orchid', '🌸'),
      ('Potato', '🥔'),
      ('Corn', '🌽'),
    ];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: plants.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final (name, emoji) = plants[i];
          return Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.divider, width: 0.8),
            ),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Recent activity — real SQLite data ───────────────────────

  Widget _buildRecentActivity() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (_recentScans.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 0.8),
          ),
          child: Row(
            children: [
              // ✅ eco_outlined for empty state
              const Icon(Icons.eco_outlined,
                  color: AppColors.primary, size: 22),
              const SizedBox(width: 12),
              const Text(
                'No scans yet — tap Scan to get started!',
                style:
                    TextStyle(fontSize: 13, color: AppColors.textMid),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: _recentScans.map((record) {
          final color =
              record.isHealthy ? AppColors.teal : AppColors.red;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border:
                    Border.all(color: AppColors.divider, width: 0.8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      // ✅ outlined icons for activity items
                      record.isHealthy
                          ? Icons.check_circle_outline_rounded
                          : Icons.warning_amber_rounded,
                      color: color,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.plant,
                          style: const TextStyle(
                            fontSize: 13,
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
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPale,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        // ✅ 1 decimal place — matches Plantum
                        child: Text(
                          '${record.confidence.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      // ✅ relative time — matches Plantum
                      Text(
                        record.timeAgo,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Care tips ─────────────────────────────────────────────────
  // ✅ All outlined icons, correct colours per tip type

  Widget _buildCareTips() {
    final tips = [
      (
        'Water early morning',  // ✅ sentence case — no ALL CAPS
        'Watering in the morning reduces leaf wetness duration and lowers fungal infection risk.',
        Icons.water_drop_outlined,  // ✅ outlined
        AppColors.teal,
      ),
      (
        'Check humidity levels',
        'High humidity (>85%) in Malaysia favours fungal and bacterial diseases. Improve airflow.',
        Icons.thermostat_outlined,  // ✅ outlined
        AppColors.amber,
      ),
      (
        'Try organic first',
        'Neem oil spray is an effective first-line defence against common foliar diseases.',
        Icons.spa_outlined,         // ✅ outlined
        AppColors.primary,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: tips
            .map((tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: AppColors.divider, width: 0.8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: tip.$4.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(tip.$3, color: tip.$4, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tip.$1,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                  )),
                              const SizedBox(height: 4),
                              Text(tip.$2,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMid,
                                    height: 1.5,
                                  )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

// ── Stat card ──────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider, width: 0.8),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textMid)),
          ],
        ),
      ),
    );
  }
}
