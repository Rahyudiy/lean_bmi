import 'package:flutter/material.dart';

import 'package:lean_bmi_calc/core/constants/app_colors.dart';
import 'package:lean_bmi_calc/core/utils/bmi_calculator.dart';
import 'package:lean_bmi_calc/models/bmi_record.dart';
import 'package:lean_bmi_calc/screens/bmi_form_screen.dart';
import 'package:lean_bmi_calc/services/bmi_export_service.dart';
import 'package:lean_bmi_calc/services/bmi_storage_service.dart';
import 'package:lean_bmi_calc/widgets/ambient_background.dart';
import 'package:lean_bmi_calc/widgets/bmi_category_badge.dart';
import 'package:lean_bmi_calc/widgets/delete_confirm_dialog.dart';
import 'package:lean_bmi_calc/widgets/glass_container.dart';
import 'package:lean_bmi_calc/widgets/lean_brand_heading.dart';

/// Result returned from [BmiDetailScreen] to keep the history list in sync.
class BmiDetailResult {
  const BmiDetailResult({
    required this.record,
    this.deleted = false,
  });

  final BmiRecord record;
  final bool deleted;
}

/// Detail screen displaying a shareable BMI hero card, measurement metrics,
/// and persisted edit/delete actions.
class BmiDetailScreen extends StatefulWidget {
  const BmiDetailScreen({
    super.key,
    required this.record,
    this.storageService = const BmiStorageService(),
  });

  final BmiRecord record;
  final BmiStorageService storageService;

  @override
  State<BmiDetailScreen> createState() => _BmiDetailScreenState();
}

class _BmiDetailScreenState extends State<BmiDetailScreen> {
  final GlobalKey _shareCardKey = GlobalKey();
  late BmiRecord _record;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
  }

  Future<void> _editRecord() async {
    final updated = await Navigator.of(context).push<BmiRecord>(
      MaterialPageRoute<BmiRecord>(
        builder: (_) => BmiFormScreen(existingData: _record),
      ),
    );

    if (updated != null && mounted) {
      await widget.storageService.updateRecord(updated);
      if (!mounted) return;
      setState(() {
        _record = updated;
      });
    }
  }

  Future<void> _deleteRecord() async {
    final confirmed = await showDeleteConfirmDialog(
      context,
      recordName: _record.name,
    );

    if (confirmed && mounted) {
      await widget.storageService.deleteRecord(_record.id);
      if (!mounted) return;
      Navigator.of(context).pop(
        BmiDetailResult(record: _record, deleted: true),
      );
    }
  }

  Future<void> _shareCard() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    try {
      await BmiExportService.shareCardAsPng(
        boundaryKey: _shareCardKey,
        fileName: 'lean_bmi_${_record.name}_${_record.id}',
        shareText: 'Hasil BMI ${_record.name}: ${_record.bmi.toStringAsFixed(1)} '
            '(${_record.category}) - Lean',
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Gagal membagikan kartu BMI. Coba lagi.'),
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  void _popWithResult() {
    Navigator.of(context).pop(BmiDetailResult(record: _record));
  }

  @override
  Widget build(BuildContext context) {
    final weightText = '${BmiCalculator.formatMeasurement(_record.weightKg)} kg';
    final heightText = '${BmiCalculator.formatMeasurement(_record.heightCm)} cm';
    final dateText = BmiCalculator.formatDate(_record.date);

    return PopScope<BmiDetailResult>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _popWithResult();
        }
      },
      child: Scaffold(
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
                        onPressed: _popWithResult,
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: LeanBrandHeading(
                          subtitle: 'Detail Pengukuran',
                        ),
                      ),
                      GlassCircleButton(
                        icon: Icons.share_rounded,
                        tooltip: 'Bagikan Kartu',
                        onPressed: _shareCard,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        RepaintBoundary(
                          key: _shareCardKey,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 26,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.skyGlowTop,
                                  AppColors.skyGlowMid,
                                  AppColors.bgPrimary,
                                ],
                                stops: [0.0, 0.45, 1.0],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.glassBorder,
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.cardShadow,
                                  blurRadius: 24,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: AppColors.surfacePure
                                                .withValues(alpha: 0.9),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: const Icon(
                                            Icons.spa_rounded,
                                            size: 14,
                                            color: AppColors.charcoal,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Text(
                                          'Lean',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.charcoal,
                                            letterSpacing: -0.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      dateText,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'INDEKS MASSA TUBUH',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _record.bmi.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 56,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.charcoal,
                                    letterSpacing: -1.6,
                                    height: 1.05,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                BmiCategoryBadge(
                                  category: _record.category,
                                  fontSize: 13,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 6,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfacePure
                                        .withValues(alpha: 0.78),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.glassBorder,
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _record.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.charcoal,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '$weightText • $heightText',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        GlassContainer(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          child: Column(
                            children: [
                              _DetailMetricRow(
                                label: 'Nama',
                                value: _record.name,
                              ),
                              const _DetailDivider(),
                              _DetailMetricRow(
                                label: 'Tanggal',
                                value: dateText,
                              ),
                              const _DetailDivider(),
                              _DetailMetricRow(
                                label: 'Berat Badan (kg)',
                                value: weightText,
                              ),
                              const _DetailDivider(),
                              _DetailMetricRow(
                                label: 'Tinggi Badan (cm)',
                                value: heightText,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: _isSharing ? null : _shareCard,
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                AppColors.surfacePure.withValues(alpha: 0.85),
                            foregroundColor: AppColors.charcoal,
                            side: BorderSide(
                              color: AppColors.glassBorder,
                              width: 1.2,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          icon: _isSharing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.charcoal,
                                  ),
                                )
                              : const Icon(Icons.share_rounded, size: 18),
                          label: Text(
                            _isSharing
                                ? 'Menyiapkan Kartu...'
                                : 'Bagikan Kartu',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 52,
                              child: OutlinedButton.icon(
                                onPressed: _editRecord,
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.glassFill,
                                  foregroundColor: AppColors.charcoal,
                                  side: const BorderSide(
                                    color: AppColors.charcoal,
                                    width: 1.3,
                                  ),
                                  shape: const StadiumBorder(),
                                ),
                                icon:
                                    const Icon(Icons.edit_outlined, size: 18),
                                label: const Text(
                                  'Ubah Data',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 52,
                              child: FilledButton.icon(
                                onPressed: _deleteRecord,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.danger,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: const StadiumBorder(),
                                ),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                ),
                                label: const Text(
                                  'Hapus Riwayat',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailMetricRow extends StatelessWidget {
  const _DetailMetricRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.charcoal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailDivider extends StatelessWidget {
  const _DetailDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 1,
      color: AppColors.dividerSoft,
    );
  }
}
