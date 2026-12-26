import 'package:material_ui/material_ui.dart';

import '../../data/report_repository.dart';
import '../../generated/app_localizations.dart';
import '../../models/lost_item.dart';
import '../navigation.dart';
import 'manage_reports_screen.dart';
import '../widgets/app_logo.dart';
import '../widgets/empty_state.dart';
import '../widgets/report_card.dart';

/// The application shell: header, bottom navigation (Browse / My reports),
/// search + filters, the report list, and the create action.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.isDark,
    required this.onToggleLocale,
    required this.onToggleTheme,
  });

  final ReportRepository repository;
  final bool isDark;
  final VoidCallback onToggleLocale;
  final VoidCallback onToggleTheme;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  // Browse query state. Every change re-queries the database, so search and
  // filters always combine instead of replacing each other.
  final TextEditingController _searchController = TextEditingController();
  String _search = '';
  ReportType? _typeFilter;
  ItemCategory? _categoryFilter;

  List<LostItem> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _search.trim().isNotEmpty ||
      _typeFilter != null ||
      _categoryFilter != null;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await widget.repository.query(
        search: _search,
        type: _typeFilter,
        category: _categoryFilter,
      );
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

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _search = '';
      _typeFilter = null;
      _categoryFilter = null;
    });
    _load();
  }

  Future<void> _createReport() async {
    final saved = await ReportNavigation.openForm(
      context,
      repository: widget.repository,
    );
    if (!mounted) return;
    if (saved == true) {
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.reportCreated)),
      );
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
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const AppLogo(size: 32),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.appTitle,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  l10n.appTagline,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.languageSwitchTooltip,
            onPressed: widget.onToggleLocale,
            icon: const Icon(Icons.translate_outlined),
          ),
          IconButton(
            tooltip: l10n.themeSwitchTooltip,
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _tab == 0
            ? _browseBody(l10n)
            : ManageReportsView(repository: widget.repository),
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              onPressed: _createReport,
              icon: const Icon(Icons.add),
              label: Text(l10n.newReport),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: const Icon(Icons.search),
            label: l10n.navBrowse,
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2),
            label: l10n.navMine,
          ),
        ],
      ),
    );
  }

  Widget _browseBody(AppLocalizations l10n) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.clearFilters,
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _search = '');
                        _load();
                      },
                    ),
            ),
            onChanged: (value) {
              setState(() => _search = value);
              _load();
            },
          ),
        ),
        _buildTypeFilters(l10n),
        _buildCategoryFilters(l10n),
        Expanded(child: _buildResults(l10n)),
      ],
    );
  }

  Widget _buildTypeFilters(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          _filterChip(
            label: l10n.filterAll,
            selected: _typeFilter == null,
            onTap: () {
              setState(() => _typeFilter = null);
              _load();
            },
          ),
          const SizedBox(width: 8),
          _filterChip(
            label: l10n.filterLost,
            selected: _typeFilter == ReportType.lost,
            onTap: () {
              setState(() => _typeFilter = ReportType.lost);
              _load();
            },
          ),
          const SizedBox(width: 8),
          _filterChip(
            label: l10n.filterFound,
            selected: _typeFilter == ReportType.found,
            onTap: () {
              setState(() => _typeFilter = ReportType.found);
              _load();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters(AppLocalizations l10n) {
    const categories = ItemCategory.values;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          _filterChip(
            label: l10n.categoryAll,
            selected: _categoryFilter == null,
            onTap: () {
              setState(() => _categoryFilter = null);
              _load();
            },
          ),
          for (final category in categories) ...[
            const SizedBox(width: 8),
            _filterChip(
              label: categoryLabel(l10n, category),
              selected: _categoryFilter == category,
              onTap: () {
                setState(() => _categoryFilter = category);
                _load();
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }

  Widget _buildResults(AppLocalizations l10n) {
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
      if (_hasActiveFilters) {
        return EmptyState(
          icon: Icons.search_off,
          title: l10n.emptySearchTitle,
          message: l10n.emptySearchMessage,
          actionLabel: l10n.clearFilters,
          onAction: _clearFilters,
        );
      }
      return EmptyState(
        icon: Icons.inbox_outlined,
        title: l10n.emptyReportsTitle,
        message: l10n.emptyReportsMessage,
        actionLabel: l10n.newReport,
        onAction: _createReport,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) => ReportCard(
        item: _items[index],
        onTap: () => _openItem(_items[index]),
      ),
    );
  }
}
