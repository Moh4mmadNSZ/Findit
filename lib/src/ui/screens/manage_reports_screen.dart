import 'package:material_ui/material_ui.dart';

import '../../data/report_repository.dart';
import '../../generated/app_localizations.dart';
import '../../models/lost_item.dart';
import '../navigation.dart';
import '../widgets/empty_state.dart';
import '../widgets/report_card.dart';

/// The "My reports" tab: every report stored on this device, with an
/// active/recovered filter.
///
/// Version 1 has no authentication, so "mine" means "saved locally" — the
/// info banner states this explicitly to the user.
class ManageReportsView extends StatefulWidget {
  const ManageReportsView({super.key, required this.repository});

  final ReportRepository repository;

  @override
  State<ManageReportsView> createState() => _ManageReportsViewState();
}

class _ManageReportsViewState extends State<ManageReportsView> {
  ItemStatus? _statusFilter;
  List<LostItem> _items = const [];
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
      final items = await widget.repository.query(status: _statusFilter);
      if (!mounted) return;
      setState(() {
        _items = items;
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

  Future<void> _openItem(LostItem item) async {
    final changed = await ReportNavigation.openDetails(
      context,
      item,
      widget.repository,
    );
    if (!mounted) return;
    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.myReportsNote,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              _statusChip(l10n.filterAll, _statusFilter == null, () {
                setState(() => _statusFilter = null);
                _load();
              }),
              const SizedBox(width: 8),
              _statusChip(
                l10n.statusActive,
                _statusFilter == ItemStatus.active,
                () {
                  setState(() => _statusFilter = ItemStatus.active);
                  _load();
                },
              ),
              const SizedBox(width: 8),
              _statusChip(
                l10n.statusRecovered,
                _statusFilter == ItemStatus.recovered,
                () {
                  setState(() => _statusFilter = ItemStatus.recovered);
                  _load();
                },
              ),
            ],
          ),
        ),
        Expanded(child: _buildList(l10n)),
      ],
    );
  }

  Widget _statusChip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }

  Widget _buildList(AppLocalizations l10n) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return EmptyState(
        icon: Icons.error_outline,
        title: l10n.errorGeneric,
        message: _error!,
        actionLabel: l10n.close,
        onAction: _load,
      );
    }
    if (_items.isEmpty) {
      if (_statusFilter != null) {
        return EmptyState(
          icon: Icons.filter_alt_off_outlined,
          title: l10n.emptySearchTitle,
          message: l10n.emptySearchMessage,
          actionLabel: l10n.clearFilters,
          onAction: () {
            setState(() => _statusFilter = null);
            _load();
          },
        );
      }
      return EmptyState(
        icon: Icons.inbox_outlined,
        title: l10n.emptyReportsTitle,
        message: l10n.emptyReportsMessage,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) => ReportCard(
        item: _items[index],
        onTap: () => _openItem(_items[index]),
      ),
    );
  }
}
