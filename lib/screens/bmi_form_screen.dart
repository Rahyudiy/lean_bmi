import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lean_bmi_calc/core/constants/app_colors.dart';
import 'package:lean_bmi_calc/core/utils/bmi_calculator.dart';
import 'package:lean_bmi_calc/core/utils/validators.dart';
import 'package:lean_bmi_calc/models/bmi_record.dart';
import 'package:lean_bmi_calc/widgets/ambient_background.dart';
import 'package:lean_bmi_calc/widgets/bmi_category_badge.dart';
import 'package:lean_bmi_calc/widgets/glass_container.dart';
import 'package:lean_bmi_calc/widgets/lean_brand_heading.dart';

/// Form screen for creating a new BMI record or editing an existing one.
class BmiFormScreen extends StatefulWidget {
  const BmiFormScreen({
    super.key,
    this.existingData,
  });

  final BmiRecord? existingData;

  @override
  State<BmiFormScreen> createState() => _BmiFormScreenState();
}

class _BmiFormScreenState extends State<BmiFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _weightController;
  late final TextEditingController _heightController;
  late final TextEditingController _dateController;

  late DateTime _selectedDate;
  double? _previewBmi;
  String? _previewCategory;

  bool get _isEditing => widget.existingData != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingData;
    _selectedDate = existing?.date ?? DateTime.now();

    _nameController = TextEditingController(text: existing?.name ?? '');
    _weightController = TextEditingController(
      text: existing != null
          ? BmiCalculator.formatMeasurement(existing.weightKg)
          : '',
    );
    _heightController = TextEditingController(
      text: existing != null
          ? BmiCalculator.formatMeasurement(existing.heightCm)
          : '',
    );
    _dateController = TextEditingController(
      text: BmiCalculator.formatDate(_selectedDate),
    );

    _weightController.addListener(_updateBmiPreview);
    _heightController.addListener(_updateBmiPreview);
    _updateBmiPreview();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _updateBmiPreview() {
    final weight = Validators.parsePositiveNumber(_weightController.text);
    final height = Validators.parsePositiveNumber(_heightController.text);

    double? nextBmi;
    String? nextCategory;
    if (weight != null && height != null) {
      nextBmi = BmiCalculator.calculate(weight, height);
      nextCategory = BmiCalculator.classify(nextBmi);
    }

    if (nextBmi != _previewBmi || nextCategory != _previewCategory) {
      setState(() {
        _previewBmi = nextBmi;
        _previewCategory = nextCategory;
      });
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _selectedDate.isAfter(now) ? now : _selectedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1920),
      lastDate: now,
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = BmiCalculator.formatDate(picked);
      });
    }
  }

  void _saveForm() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final weight = Validators.parsePositiveNumber(_weightController.text)!;
    final height = Validators.parsePositiveNumber(_heightController.text)!;
    final bmi = BmiCalculator.calculate(weight, height);
    final category = BmiCalculator.classify(bmi);

    final resultData = BmiRecord(
      id: widget.existingData?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      weightKg: weight,
      heightCm: height,
      date: _selectedDate,
      bmi: bmi,
      category: category,
    );

    Navigator.of(context).pop(resultData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: AmbientBackground(
        headerHeightFraction: 0.35,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: Row(
                  children: [
                    GlassCircleButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: LeanBrandHeading(
                        subtitle:
                            _isEditing ? 'Ubah Data BMI' : 'Hitung BMI Baru',
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _BmiPreviewGlassCard(
                          bmi: _previewBmi,
                          category: _previewCategory,
                        ),
                        const SizedBox(height: 18),
                        GlassContainer(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _FieldLabel('Nama Lengkap'),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: _inputDecoration(
                                  hintText: 'Masukkan nama lengkap',
                                  prefixIcon: Icons.person_outline_rounded,
                                ),
                                validator: Validators.validateName,
                              ),
                              const SizedBox(height: 18),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        const _FieldLabel('Berat Badan (kg)'),
                                        const SizedBox(height: 8),
                                        TextFormField(
                                          controller: _weightController,
                                          keyboardType: const TextInputType
                                              .numberWithOptions(decimal: true),
                                          textInputAction: TextInputAction.next,
                                          inputFormatters: [
                                            FilteringTextInputFormatter.allow(
                                              RegExp(r'[0-9.,]'),
                                            ),
                                          ],
                                          decoration: _inputDecoration(
                                            hintText: 'cth. 62.5',
                                            suffixText: 'kg',
                                          ),
                                          validator: (value) => Validators
                                              .validatePositiveNumber(
                                            value,
                                            'Berat badan',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        const _FieldLabel('Tinggi Badan (cm)'),
                                        const SizedBox(height: 8),
                                        TextFormField(
                                          controller: _heightController,
                                          keyboardType: const TextInputType
                                              .numberWithOptions(decimal: true),
                                          textInputAction: TextInputAction.done,
                                          inputFormatters: [
                                            FilteringTextInputFormatter.allow(
                                              RegExp(r'[0-9.,]'),
                                            ),
                                          ],
                                          decoration: _inputDecoration(
                                            hintText: 'cth. 170',
                                            suffixText: 'cm',
                                          ),
                                          validator: (value) => Validators
                                              .validatePositiveNumber(
                                            value,
                                            'Tinggi badan',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              const _FieldLabel('Tanggal Pengukuran'),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _dateController,
                                readOnly: true,
                                onTap: _pickDate,
                                decoration: _inputDecoration(
                                  hintText: 'Pilih tanggal',
                                  prefixIcon: Icons.calendar_today_rounded,
                                  suffixIcon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 54,
                          child: FilledButton(
                            onPressed: _saveForm,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.charcoal,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: const StadiumBorder(),
                            ),
                            child: const Text(
                              'Simpan Hasil BMI',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
    String? suffixText,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        fontSize: 14,
        color: AppColors.textMuted,
      ),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 20, color: AppColors.textSecondary)
          : null,
      suffixIcon: suffixIcon,
      suffixText: suffixText,
      suffixStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
      filled: true,
      fillColor: AppColors.surfacePure,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide:
            const BorderSide(color: AppColors.periwinkleStart, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.charcoal,
      ),
    );
  }
}

class _BmiPreviewGlassCard extends StatelessWidget {
  const _BmiPreviewGlassCard({
    required this.bmi,
    required this.category,
  });

  final double? bmi;
  final String? category;

  @override
  Widget build(BuildContext context) {
    final hasPreview = bmi != null && category != null;

    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.skyGlowMid.withValues(alpha: 0.72),
          AppColors.surfacePure.withValues(alpha: 0.85),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ESTIMASI SKOR BMI',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                if (hasPreview)
                  BmiCategoryBadge(category: category!)
                else
                  const Text(
                    'Isi berat & tinggi badan',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            hasPreview ? bmi!.toStringAsFixed(1) : '--.-',
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w800,
              color: hasPreview ? AppColors.charcoal : AppColors.textMuted,
              letterSpacing: -1.0,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
