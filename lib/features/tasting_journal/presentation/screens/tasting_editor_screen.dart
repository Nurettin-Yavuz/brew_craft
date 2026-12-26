import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/flavor_radar_painter.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../bean_inventory/cubit/bean_inventory_cubit.dart';
import '../../../bean_inventory/models/coffee_bean_model.dart';
import '../../../brew_guide/data/brew_method_catalog.dart';
import '../../cubit/tasting_journal_cubit.dart';
import '../../cubit/tasting_journal_state.dart';
import '../../models/tasting_note_model.dart';
import '../widgets/flavor_slider_group.dart';

/// Yeni tadim notu ekleme ve mevcut kaydi duzenleme ekrani.
class TastingEditorScreen extends StatefulWidget {
  const TastingEditorScreen({
    super.key,
    this.initialNote,
    this.prefilledMethodId,
    this.prefilledCoffeeGrams,
    this.prefilledWaterMl,
  });

  final TastingNoteModel? initialNote;
  final String? prefilledMethodId;
  final double? prefilledCoffeeGrams;
  final int? prefilledWaterMl;

  @override
  State<TastingEditorScreen> createState() => _TastingEditorScreenState();
}

class _TastingEditorScreenState extends State<TastingEditorScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _beanController;
  late final TextEditingController _roasterController;
  late final TextEditingController _originController;
  late final TextEditingController _coffeeGramsController;
  late final TextEditingController _waterMlController;
  late final TextEditingController _notesController;

  late String _selectedMethodId;
  late double _rating;
  late FlavorProfile _flavorProfile;
  late Set<String> _selectedFlavorTags;
  String? _selectedBeanId;
  late bool _consumeFromInventory;
  bool _isSaving = false;

  bool get _isEditing => widget.initialNote != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialNote;
    final prefilledMethodId = widget.prefilledMethodId;
    final defaultMethod = initial != null
        ? BrewMethodCatalog.findById(initial.methodId)
        : prefilledMethodId != null && prefilledMethodId.trim().isNotEmpty
        ? BrewMethodCatalog.findById(prefilledMethodId)
        : BrewMethodCatalog.defaultMethod;

    final initialCoffeeGrams =
        initial?.coffeeGrams ??
        widget.prefilledCoffeeGrams ??
        defaultMethod.defaultCoffeeGrams;
    final initialWaterMl =
        initial?.waterMl ??
        widget.prefilledWaterMl?.toDouble() ??
        (defaultMethod.defaultCoffeeGrams * defaultMethod.defaultRatio);

    _beanController = TextEditingController(text: initial?.beanName ?? '');
    _roasterController = TextEditingController(text: initial?.roaster ?? '');
    _originController = TextEditingController(text: initial?.origin ?? '');
    _coffeeGramsController = TextEditingController(
      text: _formatNumeric(initialCoffeeGrams),
    );
    _waterMlController = TextEditingController(
      text: _formatNumeric(initialWaterMl),
    );
    _notesController = TextEditingController(text: initial?.notes ?? '');

    _selectedMethodId = defaultMethod.id;
    _rating = (initial?.rating ?? 4.0).clamp(1.0, 5.0);
    _flavorProfile = initial?.flavorProfile ?? const FlavorProfile.balanced();
    _selectedFlavorTags = Set<String>.from(
      initial?.flavorTags ?? const <String>[],
    );
    _selectedBeanId = initial?.beanId;
    _consumeFromInventory = !_isEditing;
  }

  @override
  void dispose() {
    _beanController.dispose();
    _roasterController.dispose();
    _originController.dispose();
    _coffeeGramsController.dispose();
    _waterMlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatNumeric(double value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  double? _parsePositiveDouble(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed <= 0) {
      return null;
    }
    return parsed;
  }

  List<CoffeeBeanModel> _readAvailableBeans(BuildContext context) {
    try {
      final beans = context.watch<BeanInventoryCubit>().state.beans;
      return beans.where((bean) => !bean.isDepleted).toList(growable: false);
    } on ProviderNotFoundException {
      return const <CoffeeBeanModel>[];
    }
  }

  void _onBeanSelected(String? beanId, List<CoffeeBeanModel> availableBeans) {
    setState(() {
      _selectedBeanId = beanId;
      if (beanId == null) {
        return;
      }
      CoffeeBeanModel? matched;
      for (final bean in availableBeans) {
        if (bean.id == beanId) {
          matched = bean;
          break;
        }
      }
      if (matched == null) {
        return;
      }
      _beanController.text = matched.name;
      _roasterController.text = matched.roaster;
      _originController.text = matched.origin;
      if (matched.tastingNotes.isNotEmpty) {
        _selectedFlavorTags = Set<String>.from(matched.tastingNotes);
      }
    });
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    final coffeeGrams = _parsePositiveDouble(_coffeeGramsController.text);
    final waterMl = _parsePositiveDouble(_waterMlController.text);
    if (coffeeGrams == null || waterMl == null) {
      return;
    }

    setState(() => _isSaving = true);

    final method = BrewMethodCatalog.findById(_selectedMethodId);
    final existing = widget.initialNote;
    final note = TastingNoteModel(
      id: existing?.id ?? '',
      beanName: _beanController.text.trim(),
      roaster: _roasterController.text.trim(),
      origin: _originController.text.trim(),
      methodId: method.id,
      methodName: method.name,
      rating: _rating,
      coffeeGrams: coffeeGrams,
      waterMl: waterMl,
      brewDate: existing?.brewDate ?? DateTime.now(),
      notes: _notesController.text.trim(),
      flavorProfile: _flavorProfile,
      isFavorite: existing?.isFavorite ?? false,
      flavorTags: List<String>.unmodifiable(_selectedFlavorTags),
      beanId: _selectedBeanId,
    );

    final cubit = context.read<TastingJournalCubit>();
    if (_isEditing) {
      await cubit.updateNote(note);
    } else {
      await cubit.addNote(note);
    }

    if (!mounted) return;

    final journalState = cubit.state;
    if (journalState.status == JournalStatus.error) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            journalState.errorMessage ?? 'Tadım kaydı kaydedilemedi.',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final selectedBeanId = _selectedBeanId;
    if (!_isEditing && _consumeFromInventory && selectedBeanId != null) {
      try {
        await context.read<BeanInventoryCubit>().consumeGrams(
          selectedBeanId,
          coffeeGrams,
        );
      } on ProviderNotFoundException {
        // Kiler saglayicisi olmayan izole test ortamlarinda sessizce devam et.
      }
      if (!mounted) return;
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final availableBeans = _readAvailableBeans(context);
    final effectiveSelectedBeanId =
        availableBeans.any((bean) => bean.id == _selectedBeanId)
        ? _selectedBeanId
        : null;
    final allFlavorTags = <String>{
      ...TastingNoteModel.availableFlavorTags,
      ..._selectedFlavorTags,
    }.toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Tadımı Düzenle' : 'Yeni Tadım'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Kapat',
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _isSaving ? null : _handleSave,
              child: Text(
                'Kaydet',
                style: AppTypography.titleMedium.copyWith(
                  color: _isSaving ? AppColors.muted : AppColors.terracotta,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (availableBeans.isNotEmpty) ...[
                  const _SectionLabel(
                    title: 'KİLERDEN ÇEKİRDEK SEÇ (OPSİYONEL)',
                  ),
                  const SizedBox(height: 10),
                  SurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<String?>(
                          initialValue: effectiveSelectedBeanId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Kilerdeki Çekirdek',
                            prefixIcon: Icon(Icons.inventory_2_rounded),
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('Seçilmedi (manuel giriş)'),
                            ),
                            for (final bean in availableBeans)
                              DropdownMenuItem<String?>(
                                value: bean.id,
                                child: Text(
                                  '${bean.name} · ${bean.remainingGrams.round()} g',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (value) =>
                              _onBeanSelected(value, availableBeans),
                        ),
                        if (!_isEditing && effectiveSelectedBeanId != null) ...[
                          const SizedBox(height: 8),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _consumeFromInventory,
                            activeThumbColor: AppColors.terracotta,
                            title: const Text(
                              'Kilerden stok düş',
                              style: AppTypography.bodyMedium,
                            ),
                            subtitle: Text(
                              'Kaydetme anında kahve gramajı paketten düşülür.',
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                            onChanged: (value) {
                              setState(() => _consumeFromInventory = value);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                const _SectionLabel(title: 'ÇEKİRDEK BİLGİLERİ'),
                const SizedBox(height: 10),
                SurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _beanController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Çekirdek Adı',
                          hintText: 'Örn. Etiyopya Yirgacheffe',
                          prefixIcon: Icon(Icons.coffee_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Çekirdek adı zorunludur.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _roasterController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Kavurucu',
                          hintText: 'Örn. Petra Roasting Co.',
                          prefixIcon: Icon(Icons.storefront_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Kavurucu bilgisi zorunludur.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _originController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Menşei',
                          hintText: 'Örn. Etiyopya, Kolombiya',
                          prefixIcon: Icon(Icons.public_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Menşei bilgisi zorunludur.';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const _SectionLabel(title: 'DEMLEME YÖNTEMİ VE REÇETE'),
                const SizedBox(height: 10),
                SurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: BrewMethodCatalog.methods
                            .map((method) {
                              final isSelected = method.id == _selectedMethodId;
                              return ChoiceChip(
                                label: Text(method.name),
                                selected: isSelected,
                                onSelected: (_) {
                                  setState(() {
                                    _selectedMethodId = method.id;
                                  });
                                },
                              );
                            })
                            .toList(growable: false),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _coffeeGramsController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.,]'),
                                ),
                              ],
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Kahve (g)',
                                suffixText: 'g',
                              ),
                              validator: (value) {
                                if (value == null ||
                                    _parsePositiveDouble(value) == null) {
                                  return 'Geçerli gramaj girin.';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _waterMlController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.,]'),
                                ),
                              ],
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Su (ml)',
                                suffixText: 'ml',
                              ),
                              validator: (value) {
                                if (value == null ||
                                    _parsePositiveDouble(value) == null) {
                                  return 'Geçerli hacim girin.';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const _SectionLabel(title: 'GENEL PUAN'),
                const SizedBox(height: 10),
                SurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(5, (index) {
                              final starValue = index + 1;
                              final icon = _rating >= starValue
                                  ? Icons.star_rounded
                                  : _rating >= starValue - 0.5
                                  ? Icons.star_half_rounded
                                  : Icons.star_border_rounded;
                              return Icon(
                                icon,
                                color: AppColors.amber,
                                size: 24,
                              );
                            }),
                          ),
                          Text(
                            '${_rating.toStringAsFixed(1)} / 5.0',
                            style: AppTypography.titleMedium.copyWith(
                              color: AppColors.espresso,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Slider(
                        value: _rating,
                        min: 1.0,
                        max: 5.0,
                        divisions: 8,
                        label: _rating.toStringAsFixed(1),
                        onChanged: (value) {
                          final snapped = (value * 2).round() / 2;
                          setState(() => _rating = snapped.clamp(1.0, 5.0));
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const _SectionLabel(title: 'LEZZET PROFİLİ'),
                const SizedBox(height: 10),
                SurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Center(
                        child: FlavorRadarChart(
                          values: _flavorProfile.toMap(),
                          size: 210,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      FlavorSliderGroup(
                        profile: _flavorProfile,
                        onChanged: (next) {
                          setState(() => _flavorProfile = next);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const _SectionLabel(title: 'TAT NOTALARI'),
                const SizedBox(height: 10),
                SurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: allFlavorTags
                        .map((tag) {
                          final isSelected = _selectedFlavorTags.contains(tag);
                          return FilterChip(
                            label: Text(tag),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedFlavorTags.add(tag);
                                } else {
                                  _selectedFlavorTags.remove(tag);
                                }
                              });
                            },
                          );
                        })
                        .toList(growable: false),
                  ),
                ),
                const SizedBox(height: 20),
                const _SectionLabel(title: 'TADIM NOTLARI'),
                const SizedBox(height: 10),
                SurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: TextFormField(
                    controller: _notesController,
                    maxLines: 4,
                    minLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Duyusal Gözlemler',
                      hintText:
                          'Bergamot, yasemin, parlak asidite ve temiz bitiş...',
                      alignLabelWithHint: true,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _handleSave,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(
                    _isEditing ? 'Değişiklikleri Kaydet' : 'Tadımı Kaydet',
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(title, style: AppTypography.labelMedium),
    );
  }
}
