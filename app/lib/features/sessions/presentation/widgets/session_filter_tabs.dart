import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/mettle/segmented_tabs.dart';
import '../../domain/entities/session_filter.dart';

String filterName(SessionFilter filter) => switch (filter) {
  SessionFilter.all => AppStrings.all,
  SessionFilter.theory => AppStrings.theory,
  SessionFilter.coding => AppStrings.coding,
};

class SessionFilterTabs extends StatelessWidget {
  const SessionFilterTabs({
    required this.filters,
    required this.selected,
    required this.onSelected,
    this.countOf,
    super.key,
  });

  static const _tabWidth = 120.0;

  final List<SessionFilter> filters;
  final SessionFilter selected;
  final ValueChanged<SessionFilter> onSelected;
  final int Function(SessionFilter filter)? countOf;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: _tabWidth * filters.length),
      child: SegmentedTabs(
        options: [
          for (final filter in filters)
            SegmentedOption(
              label: [filterName(filter), ?countOf?.call(filter)].join(' '),
            ),
        ],
        selected: filters.indexOf(selected),
        onSelected: (index) => onSelected(filters[index]),
      ),
    );
  }
}
