import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../data/report_repository.dart';
import '../../generated/app_localizations.dart';
import '../../models/lost_item.dart';
import '../../services/image_storage.dart';
import '../formatting.dart';
import '../navigation.dart';
import '../widgets/empty_state.dart';
import '../widgets/report_card.dart';

/// Full details of one report, plus its actions: edit, delete (with
/// confirmation) and marking the item as recovered.
class ReportDetailsScreen extends StatefulWidget {
  const ReportDetailsScreen({
    super.key,
    required this.itemId,
    required this.repository,
  });

  final int itemId;
  final ReportRepository repository;

  @override
  State<ReportDetailsScreen> createState() => _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  LostItem? _item;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final item = await widget.repository.findById(widget.itemId);
      if (!mounted) return;
      setState(() {
        _item = item;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(context)!.errorGeneric;
      });
    }
  }

  Future<void> _edit() async {
    final item = _item;
    if (item == null) return;
    final saved = await ReportNavigation.openForm(
      context,
      item: item,
      repository: widget.repository,
    );
    if (!mounted) return;
    if (saved == true) _load();
  }

  Future<void> _delete() async {
    final item = _item;
    if (item == null) return;
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmDeleteTitle),
        content: Text(l10n.confirmDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await widget.repository.delete(widget.itemId);
      // Clean up the optional photo file so storage does not leak.
      await ImageStorage.deleteFile(item.imagePath);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.reportDeleted)));
    Navigator.of(context).pop(true);
  }

  Future<void> _markRecovered() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final changed = await widget.repository.markRecovered(widget.itemId);
      if (!mounted) return;
      if (changed) {
        await _load();
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.statusRecoveredMessage)));
      }
    } catch (error) {
      if (!mounted) return;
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
        title: Text(l10n.reportDetails),
        actions: [
          if (_item != null) ...[
            IconButton(
              tooltip: l10n.edit,
              onPressed: _edit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: l10n.delete,
              onPressed: _delete,
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
            ),
          ],
        ],
      ),
      body: SafeArea(child: _buildBody(l10n, theme)),
      bottomNavigationBar: _item == null || _item!.status != ItemStatus.active
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: _markRecovered,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(l10n.markRecovered),
                ),
              ),
            ),
    );
  }

  Widget _buildBody(AppLocalizations l10n, ThemeData theme) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final item = _item;
    if (item == null) {
      return EmptyState(
        icon: Icons.error_outline,
        title: l10n.errorGeneric,
        message: _error ?? l10n.emptySearchMessage,
        actionLabel: l10n.close,
        onAction: () => Navigator.of(context).pop(),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (item.imagePath != null && item.imagePath!.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              File(item.imagePath!),
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              // A missing or broken file falls back to a placeholder.
              errorBuilder: (_, _, _) => _imagePlaceholder(theme, l10n),
            ),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            _badge(
              context,
              label: item.type == ReportType.lost
                  ? l10n.typeLost
                  : l10n.typeFound,
              background: item.type == ReportType.lost
                  ? theme.colorScheme.errorContainer
                  : theme.colorScheme.secondaryContainer,
              foreground: item.type == ReportType.lost
                  ? theme.colorScheme.onErrorContainer
                  : theme.colorScheme.onSecondaryContainer,
            ),
            const SizedBox(width: 8),
            _badge(
              context,
              label: item.status == ItemStatus.active
                  ? l10n.statusActive
                  : l10n.statusRecovered,
              background: item.status == ItemStatus.active
                  ? theme.colorScheme.surfaceContainerHighest
                  : theme.colorScheme.tertiaryContainer,
              foreground: item.status == ItemStatus.active
                  ? theme.colorScheme.onSurfaceVariant
                  : theme.colorScheme.onTertiaryContainer,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          item.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.fieldDescription, style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                Text(item.description, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _infoRow(
          theme,
          Icons.category_outlined,
          l10n.fieldCategory,
          categoryLabel(l10n, item.category),
        ),
        _infoRow(
          theme,
          Icons.place_outlined,
          l10n.fieldLocation,
          item.location,
        ),
        _infoRow(
          theme,
          Icons.event_outlined,
          l10n.relevantDateLabel,
          formatDate(context, item.relevantDate),
        ),
        _infoRow(
          theme,
          Icons.add_circle_outline,
          l10n.createdAtLabel,
          formatDateTime(context, item.createdAt),
        ),
        _infoRow(
          theme,
          Icons.update_outlined,
          l10n.updatedAtLabel,
          formatDateTime(context, item.updatedAt),
        ),
      ],
    );
  }

  Widget _imagePlaceholder(ThemeData theme, AppLocalizations l10n) {
    return Container(
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        Icons.image_not_supported_outlined,
        color: theme.colorScheme.outline,
      ),
    );
  }

  Widget _infoRow(ThemeData theme, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }

  Widget _badge(
    BuildContext context, {
    required String label,
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
      ),
    );
  }
}
