import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/brew_colors.dart';
import '../../core/theme/input_styles.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/snackbar.dart';
import '../../models/journal_entry.dart';
import '../../providers/coffee_provider.dart';
import '../../providers/journal_provider.dart';
import '../../services/photo_service.dart';
import '../../widgets/common/back_bar.dart';
import '../../widgets/common/brew_pill.dart';
import '../../widgets/common/coffee_cup_art.dart';
import '../../widgets/common/content_frame.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/common/star_rating.dart';

/// Add a new entry, or edit an existing one ([entryId] != null).
class JournalFormScreen extends StatefulWidget {
  const JournalFormScreen({super.key, this.entryId, this.initialCoffeeName});

  final String? entryId;
  final String? initialCoffeeName;

  @override
  State<JournalFormScreen> createState() => _JournalFormScreenState();
}

class _JournalFormScreenState extends State<JournalFormScreen> {
  static const List<String> _presetTags = [
    'Chocolate',
    'Caramel',
    'Nutty',
    'Fruity',
    'Floral',
    'Citrus',
    'Berry',
    'Sweet',
    'Bitter',
    'Smoky',
    'Creamy',
    'Spicy',
    'Earthy',
    'Bright',
    'Balanced',
    'Smooth',
  ];
  static const int _maxTags = 8;

  final _formKey = GlobalKey<FormState>();
  final _notes = TextEditingController();
  final _customTag = TextEditingController();
  final _picker = ImagePicker();

  TextEditingController? _nameController; // owned by the Autocomplete field
  JournalEntry? _existing;
  bool _notFound = false;

  late DateTime _date;
  int _rating = 0;
  final List<String> _tags = [];
  Uint8List? _photo;
  bool _processingPhoto = false;
  bool _saving = false;

  bool get _isEditing => widget.entryId != null;

  @override
  void initState() {
    super.initState();
    _date = DateFmt.dateOnly(DateTime.now());

    if (_isEditing) {
      final entry = context.read<JournalProvider>().byId(widget.entryId!);
      if (entry == null) {
        _notFound = true;
      } else {
        _existing = entry;
        _date = DateFmt.dateOnly(entry.date);
        _rating = entry.rating;
        _tags.addAll(entry.tags);
        _notes.text = entry.notes;
        _photo = entry.photoBytes;
      }
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    _customTag.dispose();
    super.dispose();
  }

  String get _initialName =>
      _existing?.coffeeName ?? widget.initialCoffeeName ?? '';

  // ---- Actions -------------------------------------------------------------

  Future<void> _pickDate() async {
    final today = DateFmt.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked != null) setState(() => _date = DateFmt.dateOnly(picked));
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (picked == null) return;

      setState(() => _processingPhoto = true);
      final raw = await picked.readAsBytes();
      // Let the spinner paint before the (synchronous) resize work starts.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final prepared = PhotoService.prepare(raw);

      if (!mounted) return;
      if (prepared == null) {
        showBrewSnack(
          'That file could not be read as an image.',
          isError: true,
        );
      } else {
        setState(() => _photo = prepared);
      }
    } catch (_) {
      if (mounted) showBrewSnack('Could not load the photo.', isError: true);
    } finally {
      if (mounted) setState(() => _processingPhoto = false);
    }
  }

  void _toggleTag(String tag) {
    setState(() {
      final index = _tags.indexWhere(
        (t) => t.toLowerCase() == tag.toLowerCase(),
      );
      if (index >= 0) {
        _tags.removeAt(index);
      } else if (_tags.length < _maxTags) {
        _tags.add(tag);
      } else {
        showBrewSnack('You can pick up to $_maxTags tags.', isError: true);
      }
    });
  }

  void _addCustomTag() {
    var text = _customTag.text.trim();
    if (text.isEmpty) return;
    if (text.length > 20) text = text.substring(0, 20);
    text = text[0].toUpperCase() + text.substring(1);
    final exists = _tags.any((t) => t.toLowerCase() == text.toLowerCase());
    if (!exists) {
      if (_tags.length >= _maxTags) {
        showBrewSnack('You can pick up to $_maxTags tags.', isError: true);
        return;
      }
      setState(() => _tags.add(text));
    }
    _customTag.clear();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      showBrewSnack('Please fix the highlighted fields.', isError: true);
      return;
    }
    final provider = context.read<JournalProvider>();
    final now = DateTime.now();
    final existing = _existing;
    final photo = _photo;

    final entry = JournalEntry(
      id: existing?.id ?? now.microsecondsSinceEpoch.toString(),
      coffeeName: (_nameController?.text ?? '').trim(),
      date: _date,
      rating: _rating,
      tags: List<String>.of(_tags),
      notes: _notes.text.trim(),
      photoBase64: photo == null ? null : base64Encode(photo),
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    setState(() => _saving = true);
    final ok = await provider.save(entry);
    if (!mounted) return;
    setState(() => _saving = false);

    if (!ok) {
      showBrewSnack(
        'Could not save: browser storage is full. Remove a photo or an old entry and try again.',
        isError: true,
      );
      return;
    }
    showBrewSnack(
      existing == null ? 'Entry added to your journal.' : 'Entry updated.',
    );
    goBackOr(context, '/journal');
  }

  // ---- UI ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final c = context.brew;

    if (_notFound) {
      return Scaffold(
        body: SafeArea(
          child: ContentFrame(
            child: Column(
              children: [
                const BackBar(fallbackLocation: '/journal'),
                Expanded(
                  child: EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'Entry not found',
                    message: 'There is nothing to edit here.',
                    actionLabel: 'Back to journal',
                    onAction: () => goBackOr(context, '/journal'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final split = !Responsive.isMobile(context);
    final photoBlock = _buildPhoto(context);
    final fields = _buildFields(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ContentFrame(
              maxWidth: 1000,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BackBar(
                    fallbackLocation: '/journal',
                    label: 'Cancel',
                    actions: [
                      Text(
                        _isEditing ? 'EDIT ENTRY' : 'NEW ENTRY',
                        style: context.tt.labelSmall,
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isEditing ? 'Edit this cup.' : 'Log a new cup.',
                    style: context.tt.displayMedium,
                  ),
                  const SizedBox(height: 28),
                  if (split)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 4, child: photoBlock),
                        const SizedBox(width: 48),
                        Expanded(flex: 6, child: fields),
                      ],
                    )
                  else ...[
                    photoBlock,
                    const SizedBox(height: 28),
                    fields,
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Material(
        color: c.surface,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.border)),
          ),
          child: SafeArea(
            top: false,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.padding(context),
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _saving
                              ? null
                              : () => goBackOr(context, '/journal'),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: (_saving || _processingPhoto)
                              ? null
                              : _save,
                          icon: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.check, size: 20),
                          label: Text(
                            _isEditing ? 'Save changes' : 'Save entry',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoto(BuildContext context) {
    final c = context.brew;
    final photo = _photo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('Photo'),
        const SizedBox(height: 10),
        AspectRatio(
          aspectRatio: 4 / 3.4,
          child: Material(
            color: c.surfaceAlt,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: BorderSide(color: c.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _processingPhoto ? null : _pickPhoto,
              child: _processingPhoto
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 12),
                          Text(
                            'Preparing photo...',
                            style: context.tt.bodySmall,
                          ),
                        ],
                      ),
                    )
                  : photo != null
                  ? Image.memory(
                      photo,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      gaplessPlayback: true,
                    )
                  : Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CoffeeCupArt(size: 90),
                          const SizedBox(height: 14),
                          Text('Add a photo', style: context.tt.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            'JPG or PNG, resized automatically',
                            style: context.tt.bodySmall,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
        if (photo != null && !_processingPhoto) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton.icon(
                onPressed: _pickPhoto,
                icon: const Icon(Icons.swap_horiz, size: 18),
                label: const Text('Replace'),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _photo = null),
                style: TextButton.styleFrom(foregroundColor: c.danger),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Remove'),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildFields(BuildContext context) {
    final c = context.brew;
    final tt = context.tt;
    final coffees = context.read<CoffeeProvider>().all;
    final shownTags = <String>[
      ..._presetTags,
      ..._tags.where(
        (t) => !_presetTags.any((p) => p.toLowerCase() == t.toLowerCase()),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('Coffee'),
        const SizedBox(height: 10),
        Autocomplete<String>(
          initialValue: TextEditingValue(text: _initialName),
          optionsBuilder: (value) {
            final query = value.text.trim().toLowerCase();
            if (query.isEmpty) return const Iterable<String>.empty();
            return coffees
                .map((coffee) => coffee.title)
                .toSet()
                .where((title) => title.toLowerCase().contains(query))
                .take(6);
          },
          fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
            _nameController = controller;
            return TextFormField(
              controller: controller,
              focusNode: focusNode,
              maxLength: 60,
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) => onSubmitted(),
              style: tt.bodyLarge,
              decoration: brewInput(
                context,
                label: 'Coffee name',
                hint: 'e.g. Flat White, Ethiopia V60',
                counterText: '',
              ),
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) return 'Tell us what you drank';
                if (text.length < 2) return 'That name is a bit short';
                return null;
              },
            );
          },
        ),
        const SizedBox(height: 20),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(4),
          child: InputDecorator(
            decoration: brewInput(
              context,
              label: 'Date',
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
            ),
            child: Text(DateFmt.long(_date), style: tt.bodyLarge),
          ),
        ),
        const SizedBox(height: 28),
        const Eyebrow('Rating'),
        const SizedBox(height: 6),
        FormField<int>(
          initialValue: _rating,
          validator: (value) =>
              (value == null || value < 1) ? 'Give this cup a rating' : null,
          builder: (state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StarRating(
                  value: state.value ?? 0,
                  size: 34,
                  onChanged: (v) {
                    _rating = v;
                    state.didChange(v);
                  },
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 4),
                    child: Text(
                      state.errorText ?? '',
                      style: tt.bodySmall?.copyWith(color: c.danger),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            const Expanded(child: Eyebrow('Flavor & tasting tags')),
            Text('${_tags.length}/$_maxTags', style: tt.bodySmall),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tag in shownTags)
              BrewPill(
                label: tag,
                dense: true,
                selected: _tags.any(
                  (t) => t.toLowerCase() == tag.toLowerCase(),
                ),
                onTap: () => _toggleTag(tag),
              ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _customTag,
          maxLength: 20,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _addCustomTag(),
          style: tt.bodyLarge,
          decoration: brewInput(
            context,
            hint: 'Add your own tag',
            counterText: '',
            suffixIcon: IconButton(
              tooltip: 'Add tag',
              icon: const Icon(Icons.add),
              onPressed: _addCustomTag,
            ),
          ),
        ),
        const SizedBox(height: 28),
        const Eyebrow('Tasting notes'),
        const SizedBox(height: 10),
        TextFormField(
          controller: _notes,
          minLines: 5,
          maxLines: 10,
          maxLength: 1000,
          style: tt.bodyLarge,
          decoration: brewInput(
            context,
            hint: 'How did it taste? Where were you? What do you want to remember?',
          ),
          validator: (value) {
            final text = (value ?? '').trim();
            if (text.isEmpty) return 'Write a few words about this cup';
            if (text.length < 3) return 'A little more detail, please';
            return null;
          },
        ),
      ],
    );
  }
}
