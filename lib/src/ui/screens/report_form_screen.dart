import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../data/report_repository.dart';
import '../../generated/app_localizations.dart';
import '../../models/lost_item.dart';
import '../../models/report_validator.dart';
import '../../services/image_storage.dart';
import '../formatting.dart';
import '../widgets/report_card.dart' show categoryIcon, categoryLabel;

/// Create and edit form for a report.
///
/// When [item] is `null` the form creates a new report; when it is provided
/// the same record is updated in place (same primary key, no duplicate row).
class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({super.key, required this.repository, this.item});

  final ReportRepository repository;
  final LostItem? item;

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;

  late ReportType _type;
  late ItemCategory _category;
  late DateTime _date;
  String? _imagePath;
  bool _saving = false;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _titleController = TextEditingController(text: item?.title ?? '');
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    _locationController = TextEditingController(text: item?.location ?? '');
    _type = item?.type ?? ReportType.lost;
    _category = item?.category ?? ItemCategory.other;
    _date = item?.relevantDate ?? DateTime.now();
    _imagePath = item?.imagePath;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await ImageStorage.pickAndStore();
    if (!mounted) return;
    if (result.success) {
      setState(() => _imagePath = result.path);
    } else if (result.unavailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.imageUnavailable)),
      );
    }
    // cancelled → do nothing
  }

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: field.value ?? _date,
      // The picker itself refuses future dates.
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
    field.didChange(picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final item = LostItem(
      id: widget.item?.id,
      title: _titleController.text.trim(),
      type: _type,
      category: _category,
      description: _descriptionController.text.trim(),
      location: _locationController.text.trim(),
      relevantDate: _date,
      imagePath: _imagePath,
      status: widget.item?.status ?? ItemStatus.active,
      createdAt: widget.item?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      if (_isEditing) {
        await widget.repository.update(item);
      } else {
        await widget.repository.insert(item);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editReport : l10n.newReport),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: l10n.fieldTitle,
                  hintText: l10n.titleHint,
                ),
                textInputAction: TextInputAction.next,
                maxLength: ReportValidator.maxTitleLength,
                validator: (value) =>
                    ReportValidator.validateTitle(value, l10n),
              ),
              const SizedBox(height: 16),

              Text(l10n.fieldReportType, style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              SegmentedButton<ReportType>(
                segments: [
                  ButtonSegment(
                    value: ReportType.lost,
                    label: Text(l10n.typeLost),
                    icon: const Icon(Icons.search_off),
                  ),
                  ButtonSegment(
                    value: ReportType.found,
                    label: Text(l10n.typeFound),
                    icon: const Icon(Icons.search),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) =>
                    setState(() => _type = selection.first),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<ItemCategory>(
                initialValue: _category,
                decoration: InputDecoration(labelText: l10n.fieldCategory),
                items: [
                  for (final category in ItemCategory.values)
                    DropdownMenuItem(
                      value: category,
                      child: Row(
                        children: [
                          Icon(categoryIcon(category), size: 18),
                          const SizedBox(width: 8),
                          Text(categoryLabel(l10n, category)),
                        ],
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: l10n.fieldDescription,
                  hintText: l10n.descriptionHint,
                  alignLabelWithHint: true,
                ),
                minLines: 3,
                maxLines: 5,
                maxLength: ReportValidator.maxDescriptionLength,
                validator: (value) =>
                    ReportValidator.validateDescription(value, l10n),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: l10n.fieldLocation,
                  hintText: l10n.locationHint,
                ),
                maxLength: ReportValidator.maxLocationLength,
                validator: (value) =>
                    ReportValidator.validateLocation(value, l10n),
              ),
              const SizedBox(height: 8),

              _dateField(l10n, theme),
              const SizedBox(height: 16),

              _imageSection(l10n, theme),
              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Date selector implemented as a [FormField] so the same validator rules
  /// apply as for text fields, and errors render under the field.
  Widget _dateField(AppLocalizations l10n, ThemeData theme) {
    return FormField<DateTime>(
      initialValue: _date,
      validator: (value) => ReportValidator.validateRelevantDate(value, l10n),
      builder: (FormFieldState<DateTime> field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.fieldDate, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _pickDate(field),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(12),
                  color: theme.colorScheme.surfaceContainerLowest,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Text(formatDate(context, field.value ?? _date)),
                  ],
                ),
              ),
            ),
            if (field.hasError) ...[
              const SizedBox(height: 6),
              Text(
                field.errorText!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  /// Optional photo picker. Disabled with an explanatory hint when the
  /// platform cannot pick images; a missing file never blocks saving.
  Widget _imageSection(AppLocalizations l10n, ThemeData theme) {
    final supported = ImageStorage.isSupported;
    final path = _imagePath;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.fieldImage, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        if (path != null && path.isNotEmpty)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(path),
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 140,
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton.filledTonal(
                  tooltip: l10n.removeImage,
                  onPressed: () => setState(() => _imagePath = null),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ),
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton.icon(
                onPressed: supported && !_saving ? _pickImage : null,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.pickImage),
              ),
              if (!supported) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.imageUnavailable,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}
