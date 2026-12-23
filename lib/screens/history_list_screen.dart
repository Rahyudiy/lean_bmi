import 'package:flutter/material.dart';

import 'package:lean_bmi_calc/core/constants/app_colors.dart';
import 'package:lean_bmi_calc/core/utils/bmi_calculator.dart';
import 'package:lean_bmi_calc/models/bmi_record.dart';
import 'package:lean_bmi_calc/screens/bmi_detail_screen.dart';
import 'package:lean_bmi_calc/screens/bmi_form_screen.dart';
import 'package:lean_bmi_calc/services/bmi_storage_service.dart';
import 'package:lean_bmi_calc/widgets/ambient_background.dart';
import 'package:lean_bmi_calc/widgets/bmi_category_badge.dart';
import 'package:lean_bmi_calc/widgets/bmi_history_card.dart';
import 'package:lean_bmi_calc/widgets/delete_confirm_dialog.dart';
import 'package:lean_bmi_calc/widgets/glass_container.dart';
import 'package:lean_bmi_calc/widgets/lean_brand_heading.dart';

/// Main dashboard screen displaying persisted BMI summary, category filters,
/// measurement history list, quick stats, and floating bottom dock.
class HistoryListScreen extends StatefulWidget {
  const HistoryListScreen({
    super.key,
    this.storageService = const BmiStorageService(),
  });

  final BmiStorageService storageService;

  @override
  State<HistoryListScreen> createState() => _HistoryListScreenState();
}

class _HistoryListScreenState extends State<HistoryListScreen> {
  static const List<String> _filterOptions = [
    'Semua',
    'Kurus',
    'Normal',
    'Gemuk',
    'Obesitas',
  ];

  List<BmiRecord> _records = [];
  bool _isLoading = true;
  String _selectedFilter = 'Semua';
  int _dockTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    final loaded = await widget.storageService.loadRecords();
    if (!mounted) return;
    setState(() {
      _records = loaded;
      _isLoading = false;
    });
  }

  List<BmiRecord> get _filteredRecords {
    if (_selectedFilter == 'Semua') return _records;
    return _records.where((r) => r.category == _selectedFilter).toList();
  }

  String _recordsCountLabel(int filteredCount) {
    if (_records.isEmpty || _selectedFilter == 'Semua') {
      return '$filteredCount catatan';
    }
    return '$filteredCount dari ${_records.length} catatan';
  }

  void _resetFilters() {
    setState(() {
      _selectedFilter = 'Semua';
      _dockTabIndex = 0;
    });
  }

  Future<void> _addRecord() async {
    final created = await Navigator.of(context).push<BmiRecord>(
      MaterialPageRoute<BmiRecord>(
        builder: (_) => const BmiFormScreen(),
      ),
    );

    if (created != null && mounted) {
      final updated = await widget.storageService.addRecord(created);
      if (!mounted) return;
      setState(() {
        _records = updated;
      });
    }
  }

  Future<void> _editRecord(BmiRecord target) async {
    final updatedRecord = await Navigator.of(context).push<BmiRecord>(
      MaterialPageRoute<BmiRecord>(
        builder: (_) => BmiFormScreen(existingData: target),
      ),
    );

    if (updatedRecord != null && mounted) {
      final updatedList =
          await widget.storageService.updateRecord(updatedRecord);
      if (!mounted) return;
      setState(() {
        _records = updatedList;
      });
    }
  }

  Future<void> _deleteRecord(BmiRecord target) async {
    final confirmed = await showDeleteConfirmDialog(
      context,
      recordName: target.name,
    );

    if (confirmed && mounted) {
      final updatedList = await widget.storageService.deleteRecord(target.id);
      if (!mounted) return;
      setState(() {
        _records = updatedList;
      });
    }
  }

  Future<void> _openDetail(BmiRecord target) async {
    final result = await Navigator.of(context).push<BmiDetailResult>(
      MaterialPageRoute<BmiDetailResult>(
        builder: (_) => BmiDetailScreen(
          record: target,
          storageService: widget.storageService,
        ),
      ),
    );

    if (result == null || !mounted) return;
    await _loadRecords();
  }

  void _showCategoryInfoSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surfacePure,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.inputBorder,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Panduan Kategori BMI',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Klasifikasi standar Indeks Massa Tubuh untuk orang dewasa.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const _CategoryGuideRow(
                    category: 'Kurus',
                    range: '< 18.5',
                    note: 'Berat badan di bawah rentang ideal',
                  ),
                  const SizedBox(height: 10),
                  const _CategoryGuideRow(
                    category: 'Normal',
                    range: '18.5 – 24.9',
                    note: 'Proporsi berat dan tinggi seimbang',
                  ),
                  const SizedBox(height: 10),
                  const _CategoryGuideRow(
                    category: 'Gemuk',
                    range: '25.0 – 29.9',
                    note: 'Berat badan sedikit berlebih',
                  ),
                  const SizedBox(height: 10),
                  const _CategoryGuideRow(
                    category: 'Obesitas',
                    range: '≥ 30.0',
                    note: 'Perlu perhatian pola makan & aktivitas',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final latestRecord = _records.isNotEmpty ? _records.first : null;
    final filtered = _filteredRecords;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: AmbientBackground(
        headerHeightFraction: 0.35,
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: LeanBrandHeading(
                            subtitle: 'Personal Body Tracker',
                          ),
                        ),
                        GlassCircleButton(
                          icon: _selectedFilter == 'Semua'
                              ? Icons.tune_rounded
                              : Icons.filter_alt_off_rounded,
                          tooltip: 'Reset Filter',
                          onPressed: _resetFilters,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.periwinkleStart,
                            ),
                          )
                        : (_dockTabIndex == 0
                            ? _buildHistoryView(latestRecord, filtered)
                            : _buildStatsView()),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: GlassContainer(
                        borderRadius: BorderRadius.circular(999),
                        padding: const EdgeInsets.all(5),
                        child: Row(
                          children: [
                            Expanded(
                              child: _DockTabButton(
                                icon: Icons.receipt_long_rounded,
                                label: 'Semua Riwayat',
                                isActive: _dockTabIndex == 0,
                                onTap: () => setState(() => _dockTabIndex = 0),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: _DockTabButton(
                                icon: Icons.bar_chart_rounded,
                                label: 'Statistik Ringkas',
                                isActive: _dockTabIndex == 1,
                                onTap: () => setState(() => _dockTabIndex = 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _GlowingAddButton(onTap: _addRecord),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryView(BmiRecord? latestRecord, List<BmiRecord> filtered) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: _HeroSummaryCard(
              latestRecord: latestRecord,
              onCalculateTap: _addRecord,
              onInfoTap: _showCategoryInfoSheet,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Pengukuran',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                    letterSpacing: -0.2,
                  ),
                ),
                Text(
                  _recordsCountLabel(filtered.length),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _filterOptions.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final label = _filterOptions[index];
                final isSelected = _selectedFilter == label;
                return _FilterPillChip(
                  label: label,
                  isSelected: isSelected,
                  onTap: () => setState(() => _selectedFilter = label),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          if (_records.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 2, 20, 112),
              child: _EmptyGlassState(),
            )
          else if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 112),
              child: _EmptyFilterState(
                category: _selectedFilter,
                onReset: _resetFilters,
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final record = filtered[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == filtered.length - 1 ? 0 : 14,
                  ),
                  child: BmiHistoryCard(
                    record: record,
                    onTap: () => _openDetail(record),
                    onEdit: () => _editRecord(record),
                    onDelete: () => _deleteRecord(record),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildStatsView() {
    final total = _records.length;
    final avgBmi = BmiCalculator.averageBmi(_records);
    final categoryCounts = BmiCalculator.countByCategory(_records);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 112),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassContainer(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: _StatMetricTile(
                    label: 'Total Pengukuran',
                    value: '$total',
                    icon: Icons.fact_check_outlined,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _StatMetricTile(
                    label: 'Rata-rata BMI',
                    value: total == 0 ? '--.-' : avgBmi.toStringAsFixed(1),
                    icon: Icons.analytics_outlined,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassContainer(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Distribusi Kategori',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: 16),
                for (final category in BmiCalculator.categories) ...[
                  _CategoryStatBar(
                    category: category,
                    count: categoryCounts[category] ?? 0,
                    total: total,
                  ),
                  if (category != BmiCalculator.categories.last)
                    const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSummaryCard extends StatelessWidget {
  const _HeroSummaryCard({
    required this.latestRecord,
    required this.onCalculateTap,
    required this.onInfoTap,
  });

  final BmiRecord? latestRecord;
  final VoidCallback onCalculateTap;
  final VoidCallback onInfoTap;

  @override
  Widget build(BuildContext context) {
    final hasRecord = latestRecord != null;

    return GlassContainer(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.periwinkleStart,
                      AppColors.periwinkleEnd,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.periwinkleStart.withValues(alpha: 0.28),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.monitor_weight_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasRecord ? 'PENGUKURAN TERAKHIR' : 'MULAI PANTAU BMI',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (hasRecord)
                      Row(
                        children: [
                          Text(
                            latestRecord!.bmi.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: AppColors.charcoal,
                              letterSpacing: -0.8,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(width: 10),
                          BmiCategoryBadge(category: latestRecord!.category),
                        ],
                      )
                    else
                      const Text(
                        'Hitung BMI Pertamamu',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.charcoal,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      hasRecord
                          ? '${latestRecord!.name} • ${BmiCalculator.formatDate(latestRecord!.date)}'
                          : 'Belum ada riwayat pengukuran tersimpan.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: FilledButton(
                    onPressed: onCalculateTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.charcoal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      'Hitung BMI',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: onInfoTap,
                    style: OutlinedButton.styleFrom(
                      backgroundColor:
                          AppColors.surfacePure.withValues(alpha: 0.72),
                      foregroundColor: AppColors.charcoal,
                      side: BorderSide(color: AppColors.glassBorder, width: 1.2),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      'Info Kategori',
                      style: TextStyle(
                        fontSize: 13.5,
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
    );
  }
}

class _FilterPillChip extends StatelessWidget {
  const _FilterPillChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.charcoal : AppColors.glassFill,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? AppColors.charcoal : AppColors.glassBorder,
            width: 1.2,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.charcoal,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyGlassState extends StatelessWidget {
  const _EmptyGlassState();

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.skyBlueSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.spa_outlined,
              size: 26,
              color: AppColors.periwinkleStart,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Belum ada data',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Ketuk tombol + di kanan bawah untuk menambahkan catatan BMI baru.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyFilterState extends StatelessWidget {
  const _EmptyFilterState({
    required this.category,
    required this.onReset,
  });

  final String category;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.skyBlueSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.filter_list_off_rounded,
              size: 24,
              color: AppColors.periwinkleStart,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Tidak ada data kategori $category',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Data tersimpan tidak memiliki catatan pada kategori ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onReset,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.charcoal,
              backgroundColor: AppColors.surfacePure.withValues(alpha: 0.8),
              side: BorderSide(color: AppColors.glassBorder, width: 1.2),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            child: const Text(
              'Tampilkan Semua',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DockTabButton extends StatelessWidget {
  const _DockTabButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.charcoal : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowingAddButton extends StatelessWidget {
  const _GlowingAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.periwinkleStart,
            AppColors.periwinkleEnd,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.periwinkleStart.withValues(alpha: 0.42),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: const Center(
            child: Icon(
              Icons.add_rounded,
              size: 28,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatMetricTile extends StatelessWidget {
  const _StatMetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfacePure.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.periwinkleStart),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.charcoal,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryStatBar extends StatelessWidget {
  const _CategoryStatBar({
    required this.category,
    required this.count,
    required this.total,
  });

  final String category;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : count / total;
    final color = BmiCalculator.categoryColor(category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            BmiCategoryBadge(category: category),
            Text(
              '$count data',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: AppColors.dividerSoft,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _CategoryGuideRow extends StatelessWidget {
  const _CategoryGuideRow({
    required this.category,
    required this.range,
    required this.note,
  });

  final String category;
  final String range;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 86,
            child: BmiCategoryBadge(
              category: category,
              centered: true,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  range,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                ),
                Text(
                  note,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
