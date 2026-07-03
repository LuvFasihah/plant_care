import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';
import '../services/database_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  final NotificationService _notif = NotificationService();

  // ── Preferences ────────────────────────────────────────────
  bool _organicOnly       = true;
  bool _wateringReminder  = false;
  bool _morningCheck      = false;
  bool _treatmentReminder = false;
  bool _weeklySummary     = false;
  double _budget          = 50;

  TimeOfDay _wateringTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _morningTime  = const TimeOfDay(hour: 8, minute: 30);

  // ── Stats from DB ──────────────────────────────────────────
  int _totalScans   = 0;
  int _healthyCount = 0;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    _loadStats();
  }

  /// Called by HomeScreen via GlobalKey whenever the profile tab
  /// becomes visible — keeps scan stats in sync with other tabs.
  Future<void> refreshStats() async {
    await _loadStats();
  }

  Future<void> _loadStats() async {
    final db = DatabaseService();
    final total   = await db.getTotalScans();
    final healthy = await db.getHealthyCount();
    if (mounted) setState(() {
      _totalScans    = total;
      _healthyCount  = healthy;
    });
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _organicOnly       = prefs.getBool('organic_only') ?? true;
      _wateringReminder  = prefs.getBool('watering_reminder') ?? false;
      _morningCheck      = prefs.getBool('morning_check') ?? false;
      _treatmentReminder = prefs.getBool('treatment_reminder') ?? false;
      _weeklySummary     = prefs.getBool('weekly_summary') ?? false;
      _budget            = prefs.getDouble('budget') ?? 50;
      _wateringTime = TimeOfDay(
        hour:   prefs.getInt('watering_hour') ?? 7,
        minute: prefs.getInt('watering_minute') ?? 0,
      );
      _morningTime = TimeOfDay(
        hour:   prefs.getInt('morning_hour') ?? 8,
        minute: prefs.getInt('morning_minute') ?? 30,
      );
    });
  }

  Future<void> _savePref(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool)   await prefs.setBool(key, value);
    if (value is double) await prefs.setDouble(key, value);
    if (value is int)    await prefs.setInt(key, value);
  }

  // ── Notification toggles ───────────────────────────────────

  Future<void> _toggleWatering(bool value) async {
    setState(() => _wateringReminder = value);
    await _savePref('watering_reminder', value);
    if (value) {
      await _notif.scheduleDailyWateringReminder(
          hour: _wateringTime.hour, minute: _wateringTime.minute);
      _showSnack('💧 Watering reminder set for ${_wateringTime.format(context)}');
    } else {
      await _notif.cancelWatering();
      _showSnack('Watering reminder turned off');
    }
  }

  Future<void> _toggleMorningCheck(bool value) async {
    setState(() => _morningCheck = value);
    await _savePref('morning_check', value);
    if (value) {
      await _notif.scheduleMorningCheckReminder(
          hour: _morningTime.hour, minute: _morningTime.minute);
      _showSnack('🌱 Morning check set for ${_morningTime.format(context)}');
    } else {
      await _notif.cancelMorningCheck();
      _showSnack('Morning check reminder turned off');
    }
  }

  Future<void> _toggleTreatmentReminder(bool value) async {
    setState(() => _treatmentReminder = value);
    await _savePref('treatment_reminder', value);
    if (value) {
      await _notif.scheduleDailyTreatmentReminder();
      _showSnack('🌿 Treatment reminders enabled');
    } else {
      await _notif.cancelTreatment();
      _showSnack('Treatment reminders turned off');
    }
  }

  Future<void> _toggleWeeklySummary(bool value) async {
    setState(() => _weeklySummary = value);
    await _savePref('weekly_summary', value);
    if (value) {
      await _notif.scheduleWeeklySummary();
      _showSnack('📊 Weekly summary every Sunday at 9:00 AM');
    } else {
      await _notif.cancelWeeklySummary();
      _showSnack('Weekly summary turned off');
    }
  }

  Future<void> _pickWateringTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _wateringTime,
      helpText: 'Set watering reminder time',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
            colorScheme:
                const ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _wateringTime = picked);
      await _savePref('watering_hour', picked.hour);
      await _savePref('watering_minute', picked.minute);
      if (_wateringReminder) {
        await _notif.scheduleDailyWateringReminder(
            hour: picked.hour, minute: picked.minute);
        _showSnack('💧 Watering reminder updated to ${picked.format(context)}');
      }
    }
  }

  Future<void> _pickMorningTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _morningTime,
      helpText: 'Set morning check time',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
            colorScheme:
                const ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _morningTime = picked);
      await _savePref('morning_hour', picked.hour);
      await _savePref('morning_minute', picked.minute);
      if (_morningCheck) {
        await _notif.scheduleMorningCheckReminder(
            hour: picked.hour, minute: picked.minute);
        _showSnack('🌱 Morning check updated to ${picked.format(context)}');
      }
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.primary,
      behavior: SnackBarBehavior.floating,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration: const Duration(seconds: 2),
    ));
  }

  // ── Edit name ──────────────────────────────────────────────

  Future<void> _editName() async {
    final user = Supabase.instance.client.auth.currentUser;
    final currentName =
        (user?.userMetadata?['full_name'] as String?)?.trim() ?? '';
    final controller = TextEditingController(text: currentName);

    final newName = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Update your name',
            style: TextStyle(fontWeight: FontWeight.w600)),
        content: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: 'e.g. Ahmad Faris',
            prefixIcon: const Icon(Icons.person_outline_rounded),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, controller.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newName != null && newName.isNotEmpty) {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(data: {'full_name': newName}),
      );
      if (mounted) setState(() {});
    }
  }

  // ── Sign out ───────────────────────────────────────────────

  Future<void> _signOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign out?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        content: const Text(
            'You will be returned to the login screen.',
            style: TextStyle(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out',
                style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      }
    }
  }

  // ── Build ──────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Profile & Settings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileCard(),
            const SizedBox(height: 16),

            _buildStatsRow(),
            const SizedBox(height: 24),

            // Recommendation preferences — these values are read by
            // HybridRecommendationEngine in recommendation_engine.dart
            // to filter treatment suggestions after a scan.
            _buildSectionTitle('Recommendation preferences'),
            const SizedBox(height: 10),
            _buildRecommendationCard(),
            const SizedBox(height: 24),

            _buildSectionTitle('Care reminders'),
            const SizedBox(height: 4),
            const Text(
              'Tap a time below to change it. Notifications fire daily at your chosen time.',
              style: TextStyle(fontSize: 12, color: AppColors.textMid),
            ),
            const SizedBox(height: 10),
            _buildNotificationsCard(),
            const SizedBox(height: 24),

            _buildSectionTitle('AI model info'),
            const SizedBox(height: 10),
            _buildModelInfoCard(),
            const SizedBox(height: 24),

            _buildSectionTitle('About'),
            const SizedBox(height: 10),
            _buildAboutCard(),
            const SizedBox(height: 32),

            _buildSignOutButton(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      );

  // ── Profile card ──────────────────────────────────────────────

  Widget _buildProfileCard() {
    final user = Supabase.instance.client.auth.currentUser;
    final fullName =
        (user?.userMetadata?['full_name'] as String?)?.trim() ??
            (user?.userMetadata?['name'] as String?)?.trim() ??
            'User';
    final email = user?.email ?? '';
    final initials = fullName
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    final createdAt = user?.createdAt;
    String memberSince = '';
    if (createdAt != null) {
      final dt = DateTime.tryParse(createdAt);
      if (dt != null) {
        const months = [
          'Jan','Feb','Mar','Apr','May','Jun',
          'Jul','Aug','Sep','Oct','Nov','Dec'
        ];
        memberSince = 'Member since ${months[dt.month - 1]} ${dt.year}';
      }
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF388E3C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.20),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            fullName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _editName,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.edit_outlined,
                                color: Colors.white, size: 14),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      email,
                      style: const TextStyle(
                          fontSize: 11, color: Colors.white70),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (memberSince.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        memberSince,
                        style: const TextStyle(
                            fontSize: 10, color: Colors.white54),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          Container(height: 0.8, color: Colors.white24),
          const SizedBox(height: 14),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white24),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.science_outlined,
                        color: Colors.white, size: 12),
                    SizedBox(width: 4),
                    Text(
                      'FYP Prototype',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cloud_off_outlined,
                        color: Colors.white70, size: 11),
                    SizedBox(width: 4),
                    Text(
                      'Offline-first AI',
                      style: TextStyle(
                          fontSize: 10,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Stats row ─────────────────────────────────────────────────

  Widget _buildStatsRow() {
    final healthRate = _totalScans > 0
        ? (_healthyCount / _totalScans * 100).round()
        : 0;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Total Scans',
            value: '$_totalScans',
            icon: Icons.document_scanner_outlined,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'Healthy',
            value: '$_healthyCount',
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.teal,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'Health Rate',
            value: '$healthRate%',
            icon: Icons.favorite_outline_rounded,
            color: AppColors.red,
          ),
        ),
      ],
    );
  }

  // ── Recommendation card ───────────────────────────────────────

  Widget _buildRecommendationCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Column(
        children: [
          _ToggleRow(
            icon: Icons.spa_outlined,
            color: AppColors.teal,
            title: 'Organic treatments only',
            subtitle: 'Prioritise eco-friendly options in recommendations',
            value: _organicOnly,
            onChanged: (v) async {
              setState(() => _organicOnly = v);
              await _savePref('organic_only', v);
            },
          ),
          Divider(height: 1, color: AppColors.divider),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.attach_money_rounded,
                        color: AppColors.brown, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Budget per treatment (RM)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPale,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'RM ${_budget.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _budget,
                  min: 10,
                  max: 200,
                  divisions: 19,
                  activeColor: AppColors.primary,
                  inactiveColor: AppColors.divider,
                  onChanged: (v) => setState(() => _budget = v),
                  onChangeEnd: (v) => _savePref('budget', v),
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('RM 10',
                        style: TextStyle(
                            fontSize: 10, color: AppColors.textLight)),
                    Text('RM 200',
                        style: TextStyle(
                            fontSize: 10, color: AppColors.textLight)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Notifications card ────────────────────────────────────────

  Widget _buildNotificationsCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Column(
        children: [
          _NotifRow(
            icon: Icons.water_drop_outlined,
            color: const Color(0xFF1565C0),
            title: 'Watering reminder',
            subtitle: 'Daily at ${_wateringTime.format(context)}',
            value: _wateringReminder,
            onChanged: _toggleWatering,
            onTimeTap: _pickWateringTime,
            showTimePicker: true,
          ),
          Divider(height: 1, color: AppColors.divider),
          _NotifRow(
            icon: Icons.wb_sunny_outlined,
            color: AppColors.amber,
            title: 'Morning plant check',
            subtitle: 'Daily at ${_morningTime.format(context)}',
            value: _morningCheck,
            onChanged: _toggleMorningCheck,
            onTimeTap: _pickMorningTime,
            showTimePicker: true,
          ),
          Divider(height: 1, color: AppColors.divider),
          _NotifRow(
            icon: Icons.science_outlined,
            color: AppColors.primary,
            title: 'Treatment reminders',
            // FIX: Subtitle now reflects that this is a daily reminder,
            // making it clearer to users what they are enabling.
            subtitle: 'Daily reminder to apply your treatment',
            value: _treatmentReminder,
            onChanged: _toggleTreatmentReminder,
            showTimePicker: false,
          ),
          Divider(height: 1, color: AppColors.divider),
          _NotifRow(
            icon: Icons.bar_chart_outlined,
            color: AppColors.brown,
            title: 'Weekly health summary',
            subtitle: 'Every Sunday at 9:00 AM',
            value: _weeklySummary,
            onChanged: _toggleWeeklySummary,
            showTimePicker: false,
          ),
        ],
      ),
    );
  }

  // ── Model info card ───────────────────────────────────────────

  Widget _buildModelInfoCard() {
    final info = [
      ('Model',     'MobileNetV2',              Icons.memory_outlined,   AppColors.primary),
      ('Dataset',   'PlantVillage (38 classes)', Icons.dataset_outlined,  AppColors.teal),
      ('Accuracy',  '93% validation',            Icons.verified_outlined, AppColors.teal),
      ('Size',      '~3.5 MB (quantised)',       Icons.compress_rounded,  AppColors.amber),
      ('Inference', '<150ms on-device',          Icons.speed_outlined,    AppColors.red),
      ('Mode',      'Offline-first',             Icons.cloud_off_outlined,AppColors.primary),
      ('Backend',   'Supabase · Colab (train)',  Icons.cloud_outlined,    AppColors.primary),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Column(
        children: info.asMap().entries.map((e) {
          final isLast = e.key == info.length - 1;
          final (label, value, icon, color) = e.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Icon(icon, color: color, size: 18),
                    const SizedBox(width: 12),
                    Text(label,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textMid)),
                    const Spacer(),
                    Text(value,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        )),
                  ],
                ),
              ),
              if (!isLast)
                Divider(height: 1, color: AppColors.divider, indent: 46),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ── About card ────────────────────────────────────────────────

  Widget _buildAboutCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.info_outline_rounded,
            label: 'Version',
            value: '1.0.0 (Debug)',
          ),
          Divider(height: 1, color: AppColors.divider, indent: 46),
          _InfoRow(
            icon: Icons.school_outlined,
            label: 'Developer',
            value: 'Nur Fasihah Najwa · UiTM',
          ),
          Divider(height: 1, color: AppColors.divider, indent: 46),
          _InfoRow(
            icon: Icons.supervisor_account_outlined,
            label: 'Supervisor',
            value: 'Sir Zawawi Bin Ismail',
          ),
          Divider(height: 1, color: AppColors.divider, indent: 46),
          _InfoRow(
            icon: Icons.assignment_outlined,
            label: 'Project',
            value: 'CS270 Final Year Project',
          ),
        ],
      ),
    );
  }

  // ── Sign out button ───────────────────────────────────────────

  Widget _buildSignOutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: _signOut,
        icon: const Icon(Icons.logout_rounded,
            size: 18, color: AppColors.red),
        label: const Text(
          'Sign out',
          style: TextStyle(
            color: AppColors.red,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.red, width: 1.2),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helper widgets
// ─────────────────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 10, color: AppColors.textMid),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoRow(
      {required this.icon,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textMid, size: 18),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textMid)),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              )),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow(
      {required this.icon,
      required this.color,
      required this.title,
      required this.subtitle,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark,
                      )),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMid)),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primary,
            ),
          ],
        ),
      );
}

class _NotifRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTimeTap;
  final bool showTimePicker;
  const _NotifRow(
      {required this.icon,
      required this.color,
      required this.title,
      required this.subtitle,
      required this.value,
      required this.onChanged,
      this.onTimeTap,
      required this.showTimePicker});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark,
                      )),
                  const SizedBox(height: 2),
                  GestureDetector(
                    onTap: showTimePicker && value ? onTimeTap : null,
                    child: Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: showTimePicker && value
                            ? AppColors.primary
                            : AppColors.textMid,
                        decoration: showTimePicker && value
                            ? TextDecoration.underline
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primary,
            ),
          ],
        ),
      );
}