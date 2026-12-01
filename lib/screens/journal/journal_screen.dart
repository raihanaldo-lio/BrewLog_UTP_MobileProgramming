import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/brew_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/responsive.dart';
import '../../models/journal_entry.dart';
import '../../providers/journal_provider.dart';
import '../../widgets/common/content_frame.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/reveal.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/journal/journal_widgets.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final journal = context.watch<JournalProvider>();
    final desktop = Responsive.isDesktop(context);

    final intro = _Intro(journal: journal);
    final timeline = journal.isEmpty
        ? EmptyState(
            showArt: true,
            title: 'Your journal is waiting',
            message: 'Note down the first cup you want to remember: what it was, how it tasted, and how much you loved it.',
            actionLabel: 'Write the first entry',
            onAction: () => context.push('/journal/new'),
          )
        : _Timeline(entries: journal.entries);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        child: ContentFrame(
          child: desktop
              ? Padding(
                  padding: EdgeInsets.only(
                    top: Responsive.pageTop(context),
                    bottom: 56,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 340, child: intro),
                      const SizedBox(width: 64),
                      Expanded(child: timeline),
                    ],
                  ),
                )
              : Padding(
                  padding: EdgeInsets.only(
                    top: Responsive.pageTop(context),
                    bottom: 56,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [intro, const SizedBox(height: 32), timeline],
                  ),
                ),
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.journal});

  final JournalProvider journal;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    final tt = context.tt;
    final avg = journal.averageRating;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('Journal'),
        const SizedBox(height: 8),
        Text('My Coffee Journal.', style: tt.displayMedium),
        const SizedBox(height: 8),
        Text(
          'Every cup has a story.',
          style: tt.titleLarge?.copyWith(
            fontStyle: FontStyle.italic,
            color: c.accentStrong,
          ),
        ),
        const SizedBox(height: 28),
        JournalStatsStrip(
          stats: [
            JournalStat(
              value: '${journal.total}',
              label: journal.total == 1 ? 'Entry' : 'Entries',
            ),
            JournalStat(
              value: avg == null ? '-' : avg.toStringAsFixed(1),
              label: 'Avg rating',
            ),
            JournalStat(value: '${journal.thisMonth}', label: 'This month'),
          ],
        ),
        if (journal.topFlavor != null) ...[
          const SizedBox(height: 14),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'You keep coming back to ',
                  style: tt.bodyMedium?.copyWith(color: c.textMuted),
                ),
                TextSpan(
                  text: journal.topFlavor!.toLowerCase(),
                  style: tt.bodyMedium?.copyWith(
                    color: c.accentStrong,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: ' notes.',
                  style: tt.bodyMedium?.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        SizedBox(
          width: Responsive.isMobile(context) ? double.infinity : null,
          child: FilledButton.icon(
            onPressed: () => context.push('/journal/new'),
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Add entry'),
          ),
        ),
      ],
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.entries});

  final List<JournalEntry> entries;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    String? currentMonth;
    var index = 0;

    for (final entry in entries) {
      final month = DateFmt.monthYear(entry.date);
      if (month != currentMonth) {
        currentMonth = month;
        children.add(
          Padding(
            padding: EdgeInsets.only(
              top: children.isEmpty ? 0 : 28,
              bottom: 14,
            ),
            child: Text(month.toUpperCase(), style: context.tt.labelSmall),
          ),
        );
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Reveal(
            key: ValueKey(entry.id),
            delay: Duration(milliseconds: 50 * (index % 6)),
            child: JournalEntryCard(entry: entry),
          ),
        ),
      );
      index++;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}
