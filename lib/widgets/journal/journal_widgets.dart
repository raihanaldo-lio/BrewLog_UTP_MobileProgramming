import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/brew_colors.dart';
import '../../core/utils/date_format.dart';
import '../../models/journal_entry.dart';
import '../common/coffee_cup_art.dart';
import '../common/brew_pill.dart';
import '../common/star_rating.dart';

/// The entry's photo, or a quiet illustrated placeholder when there is none.
class EntryPhoto extends StatelessWidget {
  const EntryPhoto({super.key, required this.entry});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    final bytes = entry.photoBytes;
    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
      );
    }
    return ColoredBox(
      color: context.brew.surfaceAlt,
      child: const Center(child: CoffeeCupArt(size: 120)),
    );
  }
}

/// Diary-style entry: date column on the left, notes in the middle, photo on
/// the right. [compact] hides notes/tags (used for the Home preview).
class JournalEntryCard extends StatelessWidget {
  const JournalEntryCard({
    super.key,
    required this.entry,
    this.compact = false,
  });

  final JournalEntry entry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    final tt = context.tt;

    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(color: c.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: () => context.push('/journal/${entry.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 52,
                child: Column(
                  children: [
                    Text('${entry.date.day}', style: tt.headlineLarge),
                    Text(
                      DateFmt.weekdayShort(entry.date),
                      style: tt.labelSmall,
                    ),
                    Text(
                      DateFmt.month(entry.date).substring(0, 3).toUpperCase(),
                      style: tt.labelSmall?.copyWith(color: c.accentStrong),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: compact ? 56 : 88,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                color: c.border,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.coffeeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    StarRating(value: entry.rating, size: 16),
                    if (!compact) ...[
                      const SizedBox(height: 8),
                      Text(
                        entry.notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodyMedium?.copyWith(
                          color: c.textMuted,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      if (entry.tags.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final tag in entry.tags.take(3)) BrewTag(tag),
                          ],
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              if (entry.hasPhoto) ...[
                const SizedBox(width: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    width: compact ? 56 : 80,
                    height: compact ? 56 : 80,
                    child: EntryPhoto(entry: entry),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One figure of the stats strip: big serif number + small label.
class JournalStat extends StatelessWidget {
  const JournalStat({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.tt.headlineLarge,
        ),
        const SizedBox(height: 2),
        Text(label.toUpperCase(), style: context.tt.labelSmall),
      ],
    );
  }
}

/// Ruled strip of stats (not a dashboard card).
class JournalStatsStrip extends StatelessWidget {
  const JournalStatsStrip({super.key, required this.stats});

  final List<JournalStat> stats;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: c.border)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < stats.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 40,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                color: c.border,
              ),
            Expanded(child: stats[i]),
          ],
        ],
      ),
    );
  }
}
