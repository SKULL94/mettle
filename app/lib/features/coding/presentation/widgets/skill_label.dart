import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/coding_review.dart';

String skillLabel(CodingSkill skill) => switch (skill) {
  CodingSkill.correctness => AppStrings.correctness,
  CodingSkill.edgeCases => AppStrings.edgeCases,
  CodingSkill.readability => AppStrings.readability,
  CodingSkill.flutterIdioms => AppStrings.flutterIdioms,
};

String skillTip(CodingSkill skill) => switch (skill) {
  CodingSkill.correctness => AppStrings.tipCorrectness,
  CodingSkill.edgeCases => AppStrings.tipEdgeCases,
  CodingSkill.readability => AppStrings.tipReadability,
  CodingSkill.flutterIdioms => AppStrings.tipFlutterIdioms,
};
