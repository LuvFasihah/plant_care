import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';  
import '../logic/scan_cubit.dart';
import '../theme/app_theme.dart';
import 'scan_screen.dart';

class DiagnoseScreen extends StatefulWidget {
  const DiagnoseScreen({super.key});

  @override
  State<DiagnoseScreen> createState() => _DiagnoseScreenState();
}

class _DiagnoseScreenState extends State<DiagnoseScreen> {
  String? _selectedPlant;
  final Set<String> _selectedSymptoms = {};

  final List<Map<String, dynamic>> _plants = [
    {'name': 'Tomato',     'emoji': '🍅', 'diseases': 10},
    {'name': 'Chili',      'emoji': '🌶️', 'diseases': 2},
    {'name': 'Rice',       'emoji': '🌾', 'diseases': 3},
    {'name': 'Potato',     'emoji': '🥔', 'diseases': 3},
    {'name': 'Corn',       'emoji': '🌽', 'diseases': 4},
    {'name': 'Grape',      'emoji': '🍇', 'diseases': 4},
    {'name': 'Apple',      'emoji': '🍎', 'diseases': 4},
    {'name': 'Strawberry', 'emoji': '🍓', 'diseases': 2},
    {'name': 'Peach',      'emoji': '🍑', 'diseases': 2},
    {'name': 'Orange',     'emoji': '🍊', 'diseases': 1},
    {'name': 'Other',      'emoji': '🌿', 'diseases': 38},
  ];


  final List<Map<String, dynamic>> _symptoms = [
    {'label': 'Yellow spots',   'icon': Icons.circle_outlined,       'color': 0xFFF9A825},
    {'label': 'Brown patches',  'icon': Icons.crop_square_outlined,  'color': 0xFF5D4037},
    {'label': 'White powder',   'icon': Icons.blur_on_outlined,      'color': 0xFF9E9E9E},  // ✅ outlined
    {'label': 'Wilting',        'icon': Icons.trending_down_rounded, 'color': 0xFF2E7D32},
    {'label': 'Black lesions',  'icon': Icons.lens_outlined,         'color': 0xFF1B1B1B},  // ✅ outlined
    {'label': 'Curling leaves', 'icon': Icons.loop_rounded,         'color': 0xFFD32F2F},
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ScanCubit, ScanState>(
    listener: (context, state) {
      if (state is ScanSuccess) {
        Navigator.pushNamed(
          context,
          '/result',
          arguments: {
            'label': state.label,
            'confidence': state.confidence,
          },
        );
      } else if (state is ScanError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.message)),
        );
      }
    },
    builder: (context, state) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Diagnose Plant'),
      ),
      body:Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIntroCard(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Select your plant', 'Optional — helps narrow the result'),
                  const SizedBox(height: 12),
                  _buildPlantGrid(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Visible symptoms', 'Optional — select all that apply'),
                  const SizedBox(height: 12),
                  _buildSymptomChips(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('How to take a good photo', null),
                  const SizedBox(height: 12),
                  _buildPhotoGuide(),
                  const SizedBox(height: 28),
                  // ✅ Pass the state into your scan buttons so they can disable when loading
                  _buildScanButtons(state),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            
            // ✅ Show a professional loader overlay while MobileNetV2 is processing
            if (state is ScanLoading)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      const SizedBox(height: 16),
                      Text(
                        "Analyzing Plant Health...",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    },
  ); 
}
  // ── Intro card ───────────────────────────────────────────────

  Widget _buildIntroCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryPale,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.primary.withOpacity(0.2), width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            // ✅ biotech_outlined — matches PictureThis diagnose icon style
            child: const Icon(
              Icons.biotech_outlined,
              color: AppColors.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI disease detection',  // ✅ sentence case
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  // ✅ · middle dot separator — matches Plantum
                  'MobileNetV2 · 38 disease classes · On-device · No internet needed',
                  style: TextStyle(
                      fontSize: 11, color: AppColors.textMid),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String? subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textMid)),
        ],
      ],
    );
  }

  // ── Plant grid ───────────────────────────────────────────────

  Widget _buildPlantGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemCount: _plants.length,
      itemBuilder: (_, i) {
        final plant = _plants[i];
        final name = plant['name'] as String;
        final isSelected = _selectedPlant == name;
        return GestureDetector(
          onTap: () => setState(() =>
              _selectedPlant = isSelected ? null : name),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primaryPale
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.divider,
                width: isSelected ? 1.5 : 0.8,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ✅ Emoji for plant names only — correct usage
                Text(plant['emoji'] as String,
                    style: const TextStyle(fontSize: 26)),
                const SizedBox(height: 5),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textDark,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Symptom chips ────────────────────────────────────────────

  Widget _buildSymptomChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _symptoms.map((s) {
        final label = s['label'] as String;
        final color = Color(s['color'] as int);
        final isSelected = _selectedSymptoms.contains(label);
        return GestureDetector(
          onTap: () => setState(() => isSelected
              ? _selectedSymptoms.remove(label)
              : _selectedSymptoms.add(label)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: isSelected
                  ? color.withOpacity(0.12)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? color : AppColors.divider,
                width: isSelected ? 1.5 : 0.8,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ✅ outlined icons in chips
                Icon(
                  s['icon'] as IconData,
                  size: 14,
                  color:
                      isSelected ? color : AppColors.textMid,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: isSelected ? color : AppColors.textMid,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Photo guide ──────────────────────────────────────────────

  Widget _buildPhotoGuide() {
    // ✅ sentence case titles, outlined icons, en dash in ranges
    final tips = [
      (
        Icons.crop_free_rounded,
        'Fill the frame',
        'Centre the affected leaf in frame — it should fill at least 70% of the photo.',
      ),
      (
        Icons.wb_sunny_outlined,   // ✅ outlined
        'Good lighting',
        'Natural daylight is best. Avoid harsh shadows or direct flash.',
      ),
      (
        Icons.photo_camera_outlined, // ✅ outlined
        'Stay steady',
        'Hold your phone still. Blurry photos reduce detection accuracy significantly.',
      ),
      (
        Icons.flip_rounded,
        'Both sides',
        'Capture the top and underside of the leaf if possible.',
      ),
    ];

    return Column(
      children: tips.asMap().entries.map((e) {
        final tip = e.value;
        final isLast = e.key == tips.length - 1;
        return Container(
          margin: EdgeInsets.only(bottom: isLast ? 0 : 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 0.8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryPale,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(tip.$1,
                    color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tip.$2,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        )),
                    const SizedBox(height: 3),
                    Text(tip.$3,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMid,
                          height: 1.4,
                        )),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ── Scan buttons ─────────────────────────────────────────────

  Widget _buildScanButtons(ScanState state) {
    final bool isBusy = state is ScanLoading;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: isBusy ? null : () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ScanScreen(
                  preSelectedPlant: _selectedPlant,
                  preSelectedSymptoms: _selectedSymptoms.toList(),
                ),
              ),
            ),
            // ✅ outlined icon in button
            icon: const Icon(Icons.document_scanner_outlined, size: 20),
            label: Text(
              _selectedPlant != null
                  ? 'Scan $_selectedPlant leaf'
                  : 'Scan a leaf',
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              textStyle: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ScanScreen(
                  preSelectedPlant: _selectedPlant,
                  preSelectedSymptoms: _selectedSymptoms.toList(),
                  openGallery: true,
                ),
              ),
            ),
            // ✅ outlined icon in button
            icon: const Icon(Icons.photo_library_outlined, size: 18),
            label: const Text('Choose from gallery'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ],
    );
  }
}