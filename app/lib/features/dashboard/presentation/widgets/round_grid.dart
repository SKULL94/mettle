import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/option_tile.dart';
import '../../../sessions/domain/entities/session_round.dart';
import 'option_grid.dart';

class RoundGrid extends StatelessWidget {
  const RoundGrid({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  static const _tileMin = 240.0;

  final SessionRound selected;
  final ValueChanged<SessionRound> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => TileGrid(
        columns: box.maxWidth >= _tileMin * 2 ? 2 : 1,
        tiles: [for (final round in SessionRound.values) _tile(context, round)],
      ),
    );
  }

  Widget _tile(BuildContext context, SessionRound round) {
    final coding = round == SessionRound.coding;

    return OptionTile(
      title: coding ? AppStrings.roundCoding : AppStrings.roundInterview,
      subtitle: coding
          ? AppStrings.roundCodingBody
          : AppStrings.roundInterviewBody,
      selected: round == selected,
      onTap: () => onSelected(round),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (coding) const NewBadge(),
          if (round == selected) ...[
            const SizedBox(width: MettleSpace.s2),
            Icon(
              Icons.check_rounded,
              size: MettleSpace.iconInfo,
              color: context.colors.accentText,
            ),
          ],
        ],
      ),
    );
  }
}

class NewBadge extends StatelessWidget {
  const NewBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MettleSpace.s2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: context.colors.accent,
        borderRadius: BorderRadius.circular(MettleSpace.rFull),
      ),
      child: Text(AppStrings.newBadge, style: context.text.badge),
    );
  }
}
