import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _organicOnly    = true;
  bool _offlineMode    = true;
  bool _notifications  = false;
  double _budget       = 50;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Profile & Preferences')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileCard(),
            const SizedBox(height: 24),
            _buildSectionTitle('Recommendation Preferences'),
            const SizedBox(height: 10),
            _buildPreferenceCard(),
            const SizedBox(height: 24),
            _buildSectionTitle('Model Info'),
            const SizedBox(height: 10),
            _buildModelInfoCard(),
            const SizedBox(height: 24),
            _buildSectionTitle('App Settings'),
            const SizedBox(height: 10),
            _buildSettingsCard(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Text(
        title,
        style: const TextStyle(
            fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textDark),
      );

  Widget _buildProfileCard() {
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
            child: const Center(
              child: Text('NF',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nur Fasihah Najwa',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                SizedBox(height: 3),
                Text('Home Gardener · Malaysia',
                    style: TextStyle(fontSize: 12, color: Colors.white70)),
                SizedBox(height: 6),
                Row(
                  children: [
                    _ProfileBadge('24 Scans'),
                    SizedBox(width: 8),
                    _ProfileBadge('6 Detected'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceCard() {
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
            onChanged: (v) => setState(() => _organicOnly = v),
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
                      child: Text('Budget per treatment (RM)',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textDark)),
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
                            color: AppColors.primary),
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
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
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

  Widget _buildModelInfoCard() {
    final info = [
      ('Model', 'MobileNetV2', Icons.memory_rounded, AppColors.primary),
      ('Dataset', 'PlantVillage + Malaysian Field', Icons.dataset_outlined, AppColors.teal),
      ('Classes', '38 disease categories', Icons.category_outlined, AppColors.brown),
      ('Size', '~3.5 MB (quantised)', Icons.compress_rounded, AppColors.amber),
      ('Inference', '<150ms on-device', Icons.speed_rounded, AppColors.red),
      ('Backend', 'Supabase + Google Colab', Icons.cloud_outlined, AppColors.primary),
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
                            color: AppColors.textDark)),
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

  Widget _buildSettingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Column(
        children: [
          _ToggleRow(
            icon: Icons.wifi_off_rounded,
            color: AppColors.brown,
            title: 'Offline mode',
            subtitle: 'Use on-device model without internet',
            value: _offlineMode,
            onChanged: (v) => setState(() => _offlineMode = v),
          ),
          Divider(height: 1, color: AppColors.divider),
          _ToggleRow(
            icon: Icons.notifications_outlined,
            color: AppColors.amber,
            title: 'Care reminders',
            subtitle: 'Get notified for watering and treatment schedules',
            value: _notifications,
            onChanged: (v) => setState(() => _notifications = v),
          ),
        ],
      ),
    );
  }
}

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
                fontWeight: FontWeight.w500)),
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
  Widget build(BuildContext context) {
    return Padding(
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
                        color: AppColors.textDark)),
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
}
