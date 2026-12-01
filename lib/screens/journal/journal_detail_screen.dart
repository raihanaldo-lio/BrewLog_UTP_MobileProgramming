import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/brew_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/snackbar.dart';
import '../../models/journal_entry.dart';
import '../../providers/journal_provider.dart';
import '../../widgets/common/back_bar.dart';
import '../../widgets/common/brew_pill.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/content_frame.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/reveal.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/common/star_rating.dart';
import '../../widgets/journal/journal_widgets.dart';

class JournalDetailScreen extends StatelessWidget {
  const JournalDetailScreen({super.key, required this.entryId});

  final String entryId;

  Future<void> _delete(BuildContext context, JournalEntry entry) async {
    final provider = context.read<JournalProvider>();
    final confirmed = await confirmDestructive(
      context,
      title: 'Delete this entry?',
      message:
          '"${entry.coffeeName}" will be removed from your journal. This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;

    final ok = await provider.delete(entry.id);
    if (!context.mounted) return;
    if (ok) {
      showBrewSnack('Entry deleted.');
      goBackOr(context, '/journal');
    } else {
      showBrewSnack(
        'Could not delete the entry. Please try again.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = context.watch<JournalProvider>().byId(entryId);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: ContentFrame(
            maxWidth: 1080,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BackBar(
                  fallbackLocation: '/journal',
                  actions: [
                    if (entry != null) ...[
                      IconButton(
                        tooltip: 'Edit entry',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () =>
                            context.push('/journal/${entry.id}/edit'),
                      ),
                      IconButton(
                        tooltip: 'Delete entry',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(context, entry),
                      ),
                    ],
                  ],
                ),
                if (entry == null)
                  EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'Entry not found',
                    message: 'This journal entry does not exist (anymore).',
                    actionLabel: 'Back to journal',
                    onAction: () => context.go('/journal'),
                  )
                else
                  _Body(entry: entry),
                const SizedBox(height: 56),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.entry});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    final split = !Responsive.isMobile(context);
    final c = context.brew;
    final tt = context.tt;

    final photo = Reveal(
      startScale: 0.97,
      duration: const Duration(milliseconds: 800),
      child: AspectRatio(
        aspectRatio: split ? 4 / 5 : 4 / 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: EntryPhoto(entry: entry),
        ),
      ),
    );

    final info = Reveal(
      delay: const Duration(milliseconds: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(DateFmt.weekday(entry.date)),
          const SizedBox(height: 8),
          Text(entry.coffeeName, style: tt.displayMedium),
          const SizedBox(height: 10),
          Text(
            DateFmt.long(entry.date),
            style: tt.bodyMedium?.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              StarRating(value: entry.rating, size: 26),
              const SizedBox(width: 10),
              Text('${entry.rating}/5', style: tt.titleSmall),
            ],
          ),
          if (entry.tags.isNotEmpty) ...[
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final tag in entry.tags) BrewTag(tag)],
            ),
          ],
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 4, 4, 4),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: c.accent, width: 3)),
            ),
            child: SelectableText(
              entry.notes,
              style: context.tt.headlineSmall?.copyWith(
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w400,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            entry.updatedAt.difference(entry.createdAt).inMinutes.abs() > 1
                ? 'Written ${DateFmt.long(entry.createdAt)} · edited ${DateFmt.long(entry.updatedAt)}'
                : 'Written ${DateFmt.long(entry.createdAt)}',
            style: tt.bodySmall,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () => context.push('/journal/${entry.id}/edit'),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit'),
              ),
            ],
          ),
        ],
      ),
    );

    if (split) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: photo),
          const SizedBox(width: 56),
          Expanded(flex: 6, child: info),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [photo, const SizedBox(height: 24), info],
    );
  }
}
