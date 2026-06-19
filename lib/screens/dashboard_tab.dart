import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../logic/journal_cubit.dart';
import '../theme/app_theme.dart';

class DashboardTab extends StatelessWidget {
  final VoidCallback? onScanNow;

  const DashboardTab({super.key, this.onScanNow});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<JournalCubit, JournalState>(
        builder: (context, state) {

        final totalScans = state.scans.length;
          final healthyCount = state.scans.where((s) => s.isHealthy).length;
          final diseasedCount = totalScans - healthyCount;
          final recentScans = state.scans.take(3).toList();

          return RefreshIndicator(
            onRefresh: () => context.read<JournalCubit>().loadJournal(),
            color: AppColors.primary,
            child: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildHeader()),
                  SliverToBoxAdapter(
                    child: _buildStatsRow(
                      isLoading: state.isLoading,
                      total: totalScans,
                      diseased: diseasedCount,
                      healthy: healthyCount,
                    ),
                  ),
                  SliverToBoxAdapter(child: _buildQuickScanBanner()),
                  SliverToBoxAdapter(child: _buildSectionLabel('Supported Plants')),
                  SliverToBoxAdapter(child: _buildPlantChips()),
                  SliverToBoxAdapter(child: _buildSectionLabel('Recent Activity')),
                  SliverToBoxAdapter(
                    child: _buildRecentActivity(
                      isLoading: state.isLoading,
                      recentScans: recentScans,
                    ),
                  ),
                  SliverToBoxAdapter(child: _buildSectionLabel('Care Tips')),
                  SliverToBoxAdapter(child: _buildCareTips()),
                  const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Header ───────────────────────────────────────────────────
Widget _buildHeader() {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$greeting, ${_getFirstName()} 👋', style: const TextStyle(fontSize: 13, color: AppColors.textMid)),
                const SizedBox(height: 2),
                const Text(
                  'Plant Health Dashboard',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textDark),
                ),
              ],
            ),
          ),
          _buildNotificationIcon(),
        ],
      ),
    );
  }

String _getFirstName() {
  final user = Supabase.instance.client.auth.currentUser;
  final fullName = (user?.userMetadata?['full_name'] as String?)?.trim()
      ?? (user?.userMetadata?['name'] as String?)?.trim()
      ?? user?.email
      ?? 'there';

  // Return only the first word (first name)
  return fullName.split(' ').first;
}

  Widget _buildNotificationIcon() {
    return Container(
      width: 44, height: 44,
      decoration: BoxDecoration(color: AppColors.primaryPale, borderRadius: BorderRadius.circular(14)),
      child: const Icon(Icons.notifications_outlined, color: AppColors.primary, size: 22),
    );
  }

  // --- Stats Row ---
  Widget _buildStatsRow({required bool isLoading, required int total, required int diseased, required int healthy}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          _StatCard(
            label: 'Scans Done',
            value: isLoading ? '—' : '$total',
            icon: Icons.document_scanner_outlined,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          _StatCard(
            label: 'Detected',
            value: isLoading ? '—' : '$diseased',
            icon: Icons.pest_control_rounded,
            color: AppColors.red,
          ),
          const SizedBox(width: 10),
          _StatCard(
            label: 'Healthy',
            value: isLoading ? '—' : '$healthy',
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.teal,
          ),
        ],
      ),
    );
  }
  
  // ── Recent activity — real SQLite data ───────────────────────
Widget _buildRecentActivity({required bool isLoading, required List recentScans}) {
    if (isLoading) {
      return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
    }

    if (recentScans.isEmpty) {
      return _buildEmptyState();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: recentScans.map((scan) => _ActivityTile(scan: scan)).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider, width: 0.8),
        ),
        child: const Row(
          children: [
            Icon(Icons.eco_outlined, color: AppColors.primary, size: 22),
            SizedBox(width: 12),
            Text('No scans yet — tap Scan to get started!', style: TextStyle(fontSize: 13, color: AppColors.textMid)),
          ],
        ),
      ),
    );
  }
   // --- Quick scan banner ---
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
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'AI-Powered Detection',
                      style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Scan your plant\nfor disease now',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white, height: 1.3),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: onScanNow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Scan Now'),
                  ),
                ],
              ),
            ),
            const Icon(Icons.eco_outlined, color: Colors.white, size: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        child: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark),
        ),
      );

  Widget _buildPlantChips() {
    final plants = [('Tomato', '🍅'), ('Chili', ''), ('Rice', '🌾'), ('Potato', '🥔')];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: plants.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.divider, width: 0.8),
            ),
            child: Row(
              children: [
                Text(plants[i].$2),
                const SizedBox(width: 6),
                Text(plants[i].$1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          );
        },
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
class _ActivityTile extends StatelessWidget {
  final dynamic scan; // Replace 'dynamic' with your ScanRecord model name

  const _ActivityTile({required this.scan});

  @override
  Widget build(BuildContext context) {
    final color = scan.isHealthy ? AppColors.teal : AppColors.red;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider, width: 0.8),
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
                scan.isHealthy 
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
                    scan.plant, // Matches your ScanRecord field
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    scan.displayName,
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
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primaryPale,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${scan.confidence.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  scan.timeAgo,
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
  }
}
