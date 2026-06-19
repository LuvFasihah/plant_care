import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final NotificationService _notif = NotificationService();

  bool _organicOnly       = true;
  bool _wateringReminder  = false;
  bool _morningCheck      = false;
  bool _treatmentReminder = false;
  bool _weeklySummary     = false;
  double _budget          = 50;

  TimeOfDay _wateringTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _morningTime  = const TimeOfDay(hour: 8, minute: 30);

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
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

  Future<void> _toggleWatering(bool value) async {
    setState(() => _wateringReminder = value);
    await _savePref('watering_reminder', value);
    if (value) {
      await _notif.scheduleDailyWateringReminder(
          hour: _wateringTime.hour, minute: _wateringTime.minute);
      // ✅ Emoji ONLY in notification messages — correct usage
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
      // ✅ Emoji in notification messages — correct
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
              const ColorScheme.light(primary: AppColors.primary),
        ),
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
              const ColorScheme.light(primary: AppColors.primary),
        ),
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10)),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        // ✅ No emoji in AppBar title — matches Plantum
        title: const Text('Profile & preferences'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileCard(),
            const SizedBox(height: 24),
            // ✅ sentence case section titles
            _buildSectionTitle('Recommendation preferences'),
            const SizedBox(height: 10),
            _buildRecommendationCard(),
            const SizedBox(height: 24),
            _buildSectionTitle('Care reminders'),
            const SizedBox(height: 4),
            const Text(
              'Notifications are sent at your selected times daily',
              style: TextStyle(fontSize: 12, color: AppColors.textMid),
            ),
            const SizedBox(height: 10),
            _buildNotificationsCard(),
            const SizedBox(height: 24),
            _buildSectionTitle('Model info'),
            const SizedBox(height: 10),
            _buildModelInfoCard(),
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

  // ── Profile card ───────────────────────────────────────────

  Widget _buildProfileCard() {
  final user = Supabase.instance.client.auth.currentUser;

  // Prefer display name from metadata, fall back to email
  final fullName = (user?.userMetadata?['full_name'] as String?)?.trim()
      ?? (user?.userMetadata?['name'] as String?)?.trim()
      ?? user?.email
      ?? 'User';

  // Generate initials: take up to 2 words, first letter each
  final initials = fullName
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();

  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF2E7D32), Color(0xFF5D4037)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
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
              Text(
                fullName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Home Gardener · Malaysia',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
              const SizedBox(height: 6),
              const Row(
                children: [
                  _ProfileBadge('MobileNetV2'),
                  SizedBox(width: 8),
                  _ProfileBadge('38 classes'),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

  // ── Recommendation card ────────────────────────────────────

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
            // ✅ spa_outlined — outlined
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
                    // ✅ attach_money_rounded — consistent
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('RM 10',
                        style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textLight)),
                    Text('RM 200',
                        style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textLight)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Notifications card ─────────────────────────────────────

  Widget _buildNotificationsCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Column(
        children: [
          // ✅ All outlined icons in notification rows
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
            icon: Icons.wb_sunny_outlined,   // ✅ outlined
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
            icon: Icons.science_outlined,    // ✅ outlined
            color: AppColors.primary,
            title: 'Treatment reminders',
            subtitle: 'Reminds you to apply treatment after scanning',
            value: _treatmentReminder,
            onChanged: _toggleTreatmentReminder,
            showTimePicker: false,
          ),
          Divider(height: 1, color: AppColors.divider),
          _NotifRow(
            icon: Icons.bar_chart_outlined,  // ✅ outlined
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

  // ── Sign out ───────────────────────────────────────────────

  Future<void> _signOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign out?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        content: const Text('You will be returned to the login screen.',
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

  Widget _buildSignOutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: _signOut,
        icon: const Icon(Icons.logout_rounded, size: 18, color: AppColors.red),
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

  // ── Model info card ────────────────────────────────────────

  Widget _buildModelInfoCard() {
    // ✅ All outlined icons, · middle dot separator
    final info = [
      ('Model',     'MobileNetV2',                   Icons.memory_outlined,       AppColors.primary),
      ('Dataset',   'PlantVillage + Malaysian field', Icons.dataset_outlined,      AppColors.teal),
      ('Classes',   '38 disease categories',         Icons.category_outlined,     AppColors.brown),
      ('Size',      '~3.5 MB (quantised)',           Icons.compress_rounded,      AppColors.amber),
      ('Inference', '<150ms on-device',              Icons.speed_outlined,        AppColors.red),
      ('Backend',   'Supabase · Google Colab',       Icons.cloud_outlined,        AppColors.primary),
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
                Divider(
                    height: 1,
                    color: AppColors.divider,
                    indent: 46),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ── Helper widgets ─────────────────────────────────────────────

class _ProfileBadge extends StatelessWidget {
  final String label;
  const _ProfileBadge(this.label);

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            )),
      );
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                          fontSize: 11,
                          color: AppColors.textMid)),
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
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTimeTap;
  final bool showTimePicker;

  const _NotifRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.onTimeTap,
    required this.showTimePicker,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    onTap: showTimePicker && value
                        ? onTimeTap
                        : null,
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