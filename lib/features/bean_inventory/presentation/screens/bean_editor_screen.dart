import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../tasting_journal/models/tasting_note_model.dart';
import '../../cubit/bean_inventory_cubit.dart';
import '../../cubit/bean_inventory_state.dart';
import '../../models/coffee_bean_model.dart';

/// Yeni çekirdek paketi ekleme ve mevcut paketi düzenleme ekranı.
class BeanEditorScreen extends StatefulWidget {
  const BeanEditorScreen({super.key, this.initialBean});

  final CoffeeBeanModel? initialBean;

  @override
  State<BeanEditorScreen> createState() => _BeanEditorScreenState();
}

class _BeanEditorScreenState extends State<BeanEditorScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _roasterController;
  late final TextEditingController _originController;
  late final TextEditingController _totalGramsController;
  late final TextEditingController _remainingGramsController;

  late RoastLevel _roastLevel;
  late ProcessMethod _processMethod;
  late DateTime _roastDate;
  late Set<String> _selectedNotes;
  bool _isSaving = false;

  bool get _isEditing => widget.initialBean != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialBean;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _roasterController = TextEditingController(text: initial?.roaster ?? '');
    _originController = TextEditingController(text: initial?.origin ?? '');
    _totalGramsController = TextEditingController(
      text: _formatNumeric(initial?.totalGrams ?? 250),
    );
    _remainingGramsController = TextEditingController(
      text: _formatNumeric(initial?.remainingGrams ?? 250),
    );

    _roastLevel = initial?.roastLevel ?? RoastLevel.medium;
    _processMethod = initial?.processMethod ?? ProcessMethod.washed;
    _roastDate = initial?.roastDate ?? DateTime.now();
    _selectedNotes = Set<String>.from(
      initial?.tastingNotes ?? const <String>[],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roasterController.dispose();
    _originController.dispose();
    _totalGramsController.dispose();
    _remainingGramsController.dispose();
    super.dispose();
  }

  String _formatNumeric(double value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  double? _parseDouble(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  String _formatShortDate(DateTime date) {
    const months = <String>[
      'Oca',
      'Şub',
      'Mar',
      'Nis',
      'May',
      'Haz',
      'Tem',
      'Ağu',
      'Eyl',
      'Eki',
      'Kas',
      'Ara',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _pickRoastDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _roastDate.isAfter(now) ? now : _roastDate,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() => _roastDate = picked);
    }
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    final totalGrams = _parseDouble(_totalGramsController.text);
    final remainingGrams = _parseDouble(_remainingGramsController.text);
    if (totalGrams == null ||
        totalGrams <= 0 ||
        remainingGrams == null ||
        remainingGrams < 0 ||
        remainingGrams > totalGrams) {
      return;
    }

    setState(() => _isSaving = true);

    final existing = widget.initialBean;
    final bean = CoffeeBeanModel(
      id: existing?.id ?? '',
      name: _nameController.text.trim(),
      roaster: _roasterController.text.trim(),
      origin: _originController.text.trim(),
      roastLevel: _roastLevel,
      processMethod: _processMethod,
      roastDate: _roastDate,
      totalGrams: totalGrams,
      remainingGrams: remainingGrams,
      tastingNotes: _selectedNotes.toList(growable: false),
    );

    final cubit = context.read<BeanInventoryCubit>();
    if (_isEditing) {
      await cubit.updateBean(bean);
    } else {
      await cubit.addBean(bean);
    }

    if (!mounted) return;
    if (cubit.state.status == BeanInventoryStatus.error) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cubit.state.errorMessage ?? 'Çekirdek kaydedilirken hata oluştu.',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.espresso),
        ),
        title: Text(
          _isEditing ? 'Çekirdeği Düzenle' : 'Yeni Çekirdek',
          style: AppTypography.titleLarge,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'ÇEKİRDEK KİMLİĞİ',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.terracotta,
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Çekirdek Adı',
                    hintText: 'Örn. Etiyopya Worka Sakaro',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Çekirdek adını gir';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _roasterController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Kavurucu',
                    hintText: 'Örn. Montag Coffee',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _originController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Menşei',
                    hintText: 'Örn. Gedeb, Etiyopya',
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'KAVRUM DERECESİ',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.terracotta,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: RoastLevel.values
                      .map((level) {
                        final selected = level == _roastLevel;
                        return ChoiceChip(
                          label: Text(level.label),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _roastLevel = level),
                          selectedColor: AppColors.terracottaSoft,
                          backgroundColor: AppColors.surface,
                          side: BorderSide(
                            color: selected
                                ? AppColors.terracotta
                                : AppColors.border,
                            width: 0.9,
                          ),
                          labelStyle: AppTypography.bodyMedium.copyWith(
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: selected
                                ? AppColors.terracotta
                                : AppColors.roast,
                          ),
                        );
                      })
                      .toList(growable: false),
                ),
                const SizedBox(height: 20),
                Text(
                  'İŞLEME YÖNTEMİ',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.terracotta,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ProcessMethod.values
                      .map((method) {
                        final selected = method == _processMethod;
                        return ChoiceChip(
                          label: Text(method.label),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _processMethod = method),
                          selectedColor: AppColors.terracottaSoft,
                          backgroundColor: AppColors.surface,
                          side: BorderSide(
                            color: selected
                                ? AppColors.terracotta
                                : AppColors.border,
                            width: 0.9,
                          ),
                          labelStyle: AppTypography.bodyMedium.copyWith(
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: selected
                                ? AppColors.terracotta
                                : AppColors.roast,
                          ),
                        );
                      })
                      .toList(growable: false),
                ),
                const SizedBox(height: 20),
                Text(
                  'KAVRUM TARİHİ VE GRAMAJ',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.terracotta,
                  ),
                ),
                const SizedBox(height: 10),
                SurfaceCard(
                  onTap: _pickRoastDate,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  borderRadius: 14,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 18,
                        color: AppColors.terracotta,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Kavrum Tarihi',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                      Text(
                        _formatShortDate(_roastDate),
                        style: AppTypography.titleMedium.copyWith(
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _totalGramsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Toplam Gramaj (g)',
                          hintText: '250',
                        ),
                        validator: (value) {
                          final parsed = _parseDouble(value ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Geçerli gramaj gir';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _remainingGramsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Kalan Gramaj (g)',
                          hintText: '250',
                        ),
                        validator: (value) {
                          final parsed = _parseDouble(value ?? '');
                          if (parsed == null || parsed < 0) {
                            return 'Geçerli gramaj gir';
                          }
                          final total = _parseDouble(
                            _totalGramsController.text,
                          );
                          if (total != null && total > 0 && parsed > total) {
                            return 'Toplamdan büyük olamaz';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  'TAT NOTALARI',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.terracotta,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: TastingNoteModel.availableFlavorTags
                      .map((tag) {
                        final selected = _selectedNotes.contains(tag);
                        return FilterChip(
                          label: Text(tag),
                          selected: selected,
                          onSelected: (isSelected) {
                            setState(() {
                              if (isSelected) {
                                _selectedNotes.add(tag);
                              } else {
                                _selectedNotes.remove(tag);
                              }
                            });
                          },
                          selectedColor: AppColors.sageSoft,
                          checkmarkColor: AppColors.sage,
                          backgroundColor: AppColors.surface,
                          side: BorderSide(
                            color: selected ? AppColors.sage : AppColors.border,
                            width: 0.9,
                          ),
                          labelStyle: AppTypography.bodyMedium.copyWith(
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: selected ? AppColors.sage : AppColors.roast,
                          ),
                        );
                      })
                      .toList(growable: false),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _isSaving ? null : _handleSave,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.terracotta,
                      foregroundColor: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(
                      _isEditing ? 'Değişiklikleri Kaydet' : 'Kilere Ekle',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.surface,
                      ),
                    ),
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
