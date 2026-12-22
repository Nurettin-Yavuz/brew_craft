import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_shell_screen.dart';
import 'core/theme/app_theme.dart';
import 'features/analytics/cubit/analytics_cubit.dart';
import 'features/bean_inventory/cubit/bean_inventory_cubit.dart';
import 'features/bean_inventory/data/bean_inventory_repository.dart';
import 'features/brew_guide/cubit/brew_timer_cubit.dart';
import 'features/tasting_journal/cubit/tasting_journal_cubit.dart';
import 'features/tasting_journal/data/tasting_journal_repository.dart';

/// BrewCraft kok uygulama widget'i; depo ve Cubit saglayicilarini yapilandirir.
class BrewCraftApp extends StatelessWidget {
  const BrewCraftApp({
    super.key,
    required this.sharedPreferences,
    this.repository,
    this.beanRepository,
  });

  final SharedPreferences sharedPreferences;
  final TastingJournalRepository? repository;
  final BeanInventoryRepository? beanRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TastingJournalRepository>(
          create: (_) =>
              repository ??
              TastingJournalRepository(sharedPreferences: sharedPreferences),
        ),
        RepositoryProvider<BeanInventoryRepository>(
          create: (_) =>
              beanRepository ??
              BeanInventoryRepository(sharedPreferences: sharedPreferences),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<BrewTimerCubit>(
            create: (_) => BrewTimerCubit(),
          ),
          BlocProvider<BeanInventoryCubit>(
            create: (context) => BeanInventoryCubit(
              repository: context.read<BeanInventoryRepository>(),
            )..loadBeans(),
          ),
          BlocProvider<TastingJournalCubit>(
            create: (context) => TastingJournalCubit(
              repository: context.read<TastingJournalRepository>(),
            )..loadNotes(),
          ),
          BlocProvider<AnalyticsCubit>(
            create: (context) => AnalyticsCubit(
              journalCubit: context.read<TastingJournalCubit>(),
            ),
          ),
        ],
        child: MaterialApp(
          title: 'BrewCraft',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const AppShellScreen(),
        ),
      ),
    );
  }
}
