import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/segmented_tabs.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../../core/widgets/window_size.dart';
import '../../domain/entities/coding_review.dart';
import 'reviewed_code.dart';

enum _CodeView {
  sideBySide(AppStrings.sideBySide),
  yours(AppStrings.yourCode),
  strong(AppStrings.strongAnswerTab),
  original(AppStrings.originalCode);

  const _CodeView(this.label);

  final String label;
}

class CodeReviewCard extends StatefulWidget {
  const CodeReviewCard({required this.code, required this.review, super.key});

  final String code;
  final CodingReview review;

  @override
  State<CodeReviewCard> createState() => _CodeReviewCardState();
}

class _CodeReviewCardState extends State<CodeReviewCard> {
  static const _tabWidth = 128.0;

  _CodeView? _picked;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final review = widget.review;
    final skipped = widget.code.trim().isEmpty;
    final wide = context.isWideWindow;

    final views = [
      if (!skipped && wide) _CodeView.sideBySide,
      if (!skipped) _CodeView.yours,
      _CodeView.strong,
      if (review.isBug) _CodeView.original,
    ];
    final view = views.contains(_picked) ? _picked! : views.first;
    final tabs = SegmentedTabs(
      options: [for (final view in views) SegmentedOption(label: view.label)],
      selected: views.indexOf(view),
      onSelected: (index) => setState(() => _picked = views[index]),
    );

    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(MettleSpace.s4),
            child: wide
                ? Row(
                    children: [
                      const Expanded(
                        child: CardTitle(text: AppStrings.codeReview),
                      ),
                      if (views.length > 1)
                        SizedBox(width: _tabWidth * views.length, child: tabs),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CardTitle(text: AppStrings.codeReview),
                      if (views.length > 1) ...[
                        const SizedBox(height: MettleSpace.s3),
                        tabs,
                      ],
                    ],
                  ),
          ),
          Divider(height: MettleSpace.border, color: colors.borderSubtle),
          if (review.isBug && !skipped) _Explanation(review.explanation),
          switch (view) {
            _CodeView.sideBySide => _SideBySide(yours: _yours, strong: _strong),
            _CodeView.yours => _yours,
            _CodeView.strong => _strong,
            _CodeView.original => ReviewedCode(code: review.starterCode),
          },
        ],
      ),
    );
  }

  Widget get _yours =>
      ReviewedCode(code: widget.code, comments: widget.review.comments);

  Widget get _strong => ReviewedCode(code: widget.review.strongAnswer);
}

class _SideBySide extends StatelessWidget {
  const _SideBySide({required this.yours, required this.strong});

  final Widget yours;
  final Widget strong;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _Column(label: AppStrings.yourCode, child: yours),
        ),
        Expanded(
          child: _Column(label: AppStrings.strongAnswerTab, child: strong),
        ),
      ],
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            MettleSpace.s4,
            MettleSpace.s3,
            MettleSpace.s4,
            0,
          ),
          child: Text(label.toUpperCase(), style: context.text.overline),
        ),
        child,
      ],
    );
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      margin: const EdgeInsets.all(MettleSpace.s4),
      padding: const EdgeInsets.only(left: MettleSpace.s4),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: colors.accentBorder40, width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.yourExplanation, style: context.text.caption),
          const SizedBox(height: MettleSpace.s1),
          Text(
            text.trim().isEmpty ? AppStrings.noExplanation : text,
            style: context.text.bodyMedium,
          ),
        ],
      ),
    );
  }
}
