import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_colors.dart';
import '../core/time/kickoff_status.dart';
import '../providers/clock_provider.dart';
import '../providers/match_feed_provider.dart';
import '../providers/standing_provider.dart';
import '../screens/match_detail_screen.dart';

/// A compact amber pill for a tab header: the next confirmed game's countdown
/// while kickoff is under three hours away. Tapping opens that game.
class StartsSoonCue extends ConsumerStatefulWidget {
  const StartsSoonCue({super.key});

  @override
  ConsumerState<StartsSoonCue> createState() => _StartsSoonCueState();
}

class _StartsSoonCueState extends ConsumerState<StartsSoonCue> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _open(String matchId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MatchDetailScreen(matchId: matchId)),
    );
    if (!mounted) return;
    ref.invalidate(myUpcomingMatchesProvider);
    ref.invalidate(matchFeedProvider);
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = ref.watch(myUpcomingMatchesProvider).asData?.value;
    if (upcoming == null || upcoming.isEmpty) return const SizedBox.shrink();

    final match = upcoming.first;
    final status = KickoffStatus.at(
      match.startsAt,
      now: ref.watch(clockProvider)(),
    );
    if (status.phase != KickoffPhase.soon) return const SizedBox.shrink();

    return Tooltip(
      message: 'Next game · ${match.pitchName}',
      child: TextButton(
        key: const ValueKey('starts-soon-cue'),
        onPressed: () => _open(match.id),
        style: TextButton.styleFrom(
          backgroundColor: AppColors.floodlight,
          foregroundColor: Colors.black87,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size(0, 32),
          visualDensity: VisualDensity.compact,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sports_soccer, size: 14),
            const SizedBox(width: 4),
            Text(status.remainingLabel),
          ],
        ),
      ),
    );
  }
}
