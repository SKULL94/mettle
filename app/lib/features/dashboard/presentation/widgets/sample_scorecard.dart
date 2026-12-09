import '../../../../core/constants/app_strings.dart';
import '../../../interview/domain/entities/key_point_result.dart';

typedef SampleDimension = ({String label, double score});

typedef SamplePoint = ({KeyPointStatus status, String text, String? shortText});

abstract final class SampleScorecard {
  static const maxScore = 5.0;
  static const overall = 3.8;

  static const dimensions = <SampleDimension>[
    (label: AppStrings.scoredCorrectness, score: 3.5),
    (label: AppStrings.scoredDepth, score: 4.0),
    (label: AppStrings.scoredClarity, score: 4.0),
    (label: AppStrings.scoredStructure, score: 3.5),
  ];

  static const points = <SamplePoint>[
    (
      status: KeyPointStatus.covered,
      text: AppStrings.samplePoint1,
      shortText: null,
    ),
    (
      status: KeyPointStatus.covered,
      text: AppStrings.samplePoint2,
      shortText: AppStrings.samplePoint2Short,
    ),
    (
      status: KeyPointStatus.partial,
      text: AppStrings.samplePoint3,
      shortText: AppStrings.samplePoint3Short,
    ),
    (
      status: KeyPointStatus.missed,
      text: AppStrings.samplePoint4,
      shortText: AppStrings.samplePoint4,
    ),
  ];

  static List<KeyPointResult> pointsFor({required bool compact}) => [
    for (final point in points)
      if (!compact)
        KeyPointResult(text: point.text, status: point.status)
      else if (point.shortText case final short?)
        KeyPointResult(text: short, status: point.status),
  ];
}
