import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/flavor_radar_painter.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../brew_guide/data/brew_method_catalog.dart';
import '../../cubit/tasting_journal_cubit.dart';
import '../../models/tasting_note_model.dart';
import '../widgets/flavor_slider_group.dart';

/// Yeni tadim notu ekleme ve mevcut kaydi duzenleme ekrani.
class TastingEditorScreen extends StatefulWidget {
  const TastingEditorScreen({
    super.key,
    this.initialNote,
  });

  final TastingNoteModel? initialNote;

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
  bool _isSaving = false;

  bool get _isEditing => widget.initialNote != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialNote;
    final defaultMethod = initial != null
        ? BrewMethodCatalog.findById(initial.methodId)
        : BrewMethodCatalog.defaultMethod;

    _beanController = TextEditingController(text: initial?.beanName ?? '');
    _roasterController = TextEditingController(text: initial?.roaster ?? '');
    _originController = TextEditingController(text: initial?.origin ?? '');
    _coffeeGramsController = TextEditingController(
      text: _formatNumeric(
        initial?.coffeeGrams ?? defaultMethod.defaultCoffeeGrams,
      ),
    );
    _waterMlController = TextEditingController(
      text: _formatNumeric(
        initial?.waterMl ??
            (defaultMethod.defaultCoffeeGrams * defaultMethod.defaultRatio),
      ),
    );
    _notesController = TextEditingController(text: initial?.notes ?? '');

    _selectedMethodId = defaultMethod.id;
    _rating = (initial?.rating ?? 4.0).clamp(1.0, 5.0);
    _flavorProfile = initial?.flavorProfile ?? const FlavorProfile.balanced();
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
    );

    final cubit = context.read<TastingJournalCubit>();
    if (_isEditing) {
      await cubit.updateNote(note);
    } else {
      await cubit.addNote(note);
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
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
