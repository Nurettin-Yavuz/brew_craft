import 'package:equatable/equatable.dart';

import '../models/analytics_summary_model.dart';

/// Analitik ekraninin durumunu temsil eden degismez sinif.
final class AnalyticsState extends Equatable {
  const AnalyticsState({required this.summary});

  const AnalyticsState.initial()
    : summary = const AnalyticsSummaryModel.empty();

  final AnalyticsSummaryModel summary;

  AnalyticsState copyWith({AnalyticsSummaryModel? summary}) {
    return AnalyticsState(summary: summary ?? this.summary);
  }

  @override
  List<Object?> get props => [summary];
}
