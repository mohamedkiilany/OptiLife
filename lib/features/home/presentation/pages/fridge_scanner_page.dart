import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:optilife_app/core/models/fridge_scan_result.dart';
import 'package:optilife_app/core/services/gemini_scan_service.dart';
import 'package:optilife_app/core/theme/app_colors.dart';
import 'package:optilife_app/features/home/presentation/widgets/info_chips.dart';
import 'package:optilife_app/features/profile/data/profile_repository.dart';
import 'package:optilife_app/features/profile/model/user_profile.dart';

class FridgeScannerPage extends StatefulWidget {
  const FridgeScannerPage({super.key});

  @override
  State<FridgeScannerPage> createState() => _FridgeScannerPageState();
}

class _FridgeScannerPageState extends State<FridgeScannerPage> {
  final _scanner = GeminiScanService();
  final _picker = ImagePicker();

  File? _image;
  FridgeScanResult? _result;
  String? _error;
  bool _loading = false;

  Future<FridgeScanResult> _runScan() async {
    final sw = Stopwatch()..start();
    UserProfile? profile;
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        profile = await ProfileRepository()
            .fetch(uid)
            .timeout(const Duration(seconds: 8));
      }
      debugPrint('SCAN: profile ok in ${sw.elapsedMilliseconds}ms');
    } catch (e) {
      debugPrint('SCAN: profile failed ($e), continuing without it');
    }
    try {
      final res = await _scanner.scanFridge(_image!, profile: profile);
      debugPrint('SCAN: gemini ok in ${sw.elapsedMilliseconds}ms');
      return res;
    } catch (e) {
      debugPrint('SCAN: gemini failed after ${sw.elapsedMilliseconds}ms: $e');
      rethrow;
    }
  }

  Future<void> _scan() async {
    setState(() {
      _result = null;
      _error = null;
      _loading = true;
    });
    try {
      final res = await _runScan();
      if (!mounted) return;
      setState(() => _result = res);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = _friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pick(ImageSource source) async {
    if (_loading) return;
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1280,
      imageQuality: 80,
    );
    if (picked == null) return;
    setState(() => _image = File(picked.path));
    await _scan();
  }

  String _friendlyError(Object e) {
    if (e is TimeoutException) {
      return 'This is taking too long. Check your connection and try again.';
    }
    if (e is SocketException) {
      return 'No internet connection. Please try again.';
    }
    final msg = e.toString().toLowerCase();
    if (msg.contains('quota') || msg.contains('429')) {
      return 'The scanner is busy right now. Try again in a minute.';
    }
    return "Couldn't scan the image. Please try again with a clearer photo.";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Fridge Scanner',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        backgroundColor: AppColors.backgroundColor,
        surfaceTintColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const Text(
                'Make something delicious',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Scan what you have and find simple meals that fit your ingredients.',
                style: TextStyle(color: AppColors.muted, height: 1.4),
              ),
              const SizedBox(height: 25),
              _imageBox(),
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(
                    child: _sourceButton(
                      'Take a photo',
                      Icons.camera_alt_outlined,
                      () => _pick(ImageSource.camera),
                      primary: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _sourceButton(
                      'Choose photo',
                      Icons.photo_library_outlined,
                      () => _pick(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (_error != null) ...[
                _errorBox(),
                if (_image != null && !_loading)
                  TextButton.icon(
                    onPressed: _scan,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                  ),
              ],
              if (_result != null) ..._resultWidgets(_result!),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageBox() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1E5D4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: _image == null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.kitchen_outlined,
                    color: Color(0xFF9A631B),
                    size: 30,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your ingredients, at a glance',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Choose a clear photo of your fridge or food',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                Image.file(_image!, fit: BoxFit.cover),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: .62),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, color: Colors.white, size: 16),
                        SizedBox(width: 6),
                        Text(
                          'Photo ready to scan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _sourceButton(
    String label,
    IconData icon,
    VoidCallback onTap, {
    bool primary = false,
  }) {
    return SizedBox(
      height: 54,
      child: ElevatedButton.icon(
        onPressed: _loading ? null : onTap,
        icon: Icon(icon, size: 19),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: primary ? AppColors.darkGreen : Colors.white,
          foregroundColor: primary ? Colors.white : AppColors.darkGreen,
          disabledBackgroundColor: Colors.grey.shade300,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: primary ? AppColors.darkGreen : const Color(0xFFDCE8E4),
            ),
          ),
        ),
      ),
    );
  }

  Widget _errorBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(_error!, style: TextStyle(color: Colors.red.shade800)),
    );
  }

  List<Widget> _resultWidgets(FridgeScanResult r) {
    return [
      _sectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.darkGreen,
                ),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text(
                    'Ingredients found',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                Text(
                  '${r.ingredients.length}',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (r.ingredients.isEmpty)
              const Text(
                'No ingredients detected. Try a brighter, clearer photo.',
                style: TextStyle(color: AppColors.muted),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: r.ingredients
                    .map(
                      (i) => InfoChip(
                        icon: Icons.check_circle_outline,
                        iconColor: AppColors.darkGreen,
                        text: i,
                        textColor: AppColors.darkGreen,
                        backgroundColor: AppColors.selectedCardIcon,
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Row(
        children: [
          const Icon(Icons.restaurant_menu, color: Color(0xFFB87518)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Meals you can make',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 19,
                color: AppColors.navy,
              ),
            ),
          ),
          if (r.recipes.isNotEmpty)
            Text(
              '${r.recipes.length} ideas',
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
      const SizedBox(height: 10),
      if (r.recipes.isEmpty)
        _sectionCard(
          child: const Text(
            'No recipes found. Try another photo with more ingredients in view.',
            style: TextStyle(color: AppColors.muted, height: 1.4),
          ),
        ),
      ...r.recipes.map(_recipeCard),
    ];
  }

  Widget _recipeCard(FridgeRecipe m) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        // borderRadius: BorderRadius.circular(20),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFECEDE8)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            title: Text(
              m.name,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
                fontSize: 16,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  InfoChip(
                    icon: Icons.local_fire_department_outlined,
                    iconColor: AppColors.darkGreen,
                    text: '${m.calories} kcal',
                    textColor: AppColors.darkGreen,
                  ),
                  InfoChip(
                    icon: Icons.timer_outlined,
                    iconColor: AppColors.darkGreen,
                    text: '${m.prepMinutes} min',
                    textColor: AppColors.darkGreen,
                  ),
                  InfoChip(
                    icon: Icons.payments_outlined,
                    iconColor: AppColors.darkGreen,
                    text: '~${m.estimatedCost.toStringAsFixed(0)} EGP',
                    textColor: AppColors.darkGreen,
                  ),
                ],
              ),
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  InfoChip(
                    text: 'Protein ${m.protein.round()}g',
                    textColor: AppColors.navy,
                  ),
                  InfoChip(
                    text: 'Carbs ${m.carbs.round()}g',
                    textColor: AppColors.navy,
                  ),
                  InfoChip(
                    text: 'Fat ${m.fat.round()}g',
                    textColor: AppColors.navy,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (m.missingIngredients.isNotEmpty) ...[
                Text(
                  'Missing: ${m.missingIngredients.join(', ')}',
                  style: TextStyle(color: Colors.orange.shade800),
                ),
                const SizedBox(height: 8),
              ],
              const Text(
                'HOW TO MAKE IT',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                m.preparation,
                style: const TextStyle(height: 1.5, color: AppColors.navy),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFECEDE8)),
    ),
    child: child,
  );
}
