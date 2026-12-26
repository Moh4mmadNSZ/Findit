import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../generated/app_localizations.dart';
import '../../models/lost_item.dart';
import '../formatting.dart';

/// Category icons used as the placeholder thumbnail when a report has no
/// photo, and as a small cue next to the category name.
IconData categoryIcon(ItemCategory category) {
  switch (category) {
    case ItemCategory.wallet:
      return Icons.account_balance_wallet_outlined;
    case ItemCategory.documents:
      return Icons.description_outlined;
    case ItemCategory.electronics:
      return Icons.devices_other_outlined;
    case ItemCategory.keys:
      return Icons.vpn_key_outlined;
    case ItemCategory.clothing:
      return Icons.checkroom_outlined;
    case ItemCategory.other:
      return Icons.category_outlined;
  }
}

/// A single report row in the lists.
///
/// Shows type and status badges, the title, location, category and date,
/// plus a thumbnail when a photo exists. Tapping opens the details screen.
class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.item, required this.onTap});

  final LostItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Thumbnail(item: item),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _TypeBadge(item: item),
                        const SizedBox(width: 6),
                        if (item.status == ItemStatus.recovered)
                          _StatusBadge(label: l10n.statusRecovered),
                        const Spacer(),
                        Text(
                          formatDate(context, item.relevantDate),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          categoryIcon(item.category),
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            categoryLabel(l10n, item.category),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Localized label for each category.
String categoryLabel(AppLocalizations l10n, ItemCategory category) {
  switch (category) {
    case ItemCategory.wallet:
      return l10n.categoryWallet;
    case ItemCategory.documents:
      return l10n.categoryDocuments;
    case ItemCategory.electronics:
      return l10n.categoryElectronics;
    case ItemCategory.keys:
      return l10n.categoryKeys;
    case ItemCategory.clothing:
      return l10n.categoryClothing;
    case ItemCategory.other:
      return l10n.categoryOther;
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.item});

  final LostItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const size = 56.0;
    final path = item.imagePath;
    if (path == null || path.isEmpty) {
      return _placeholder(theme, size);
    }
    // Image.file shows its errorBuilder when the file is missing or
    // corrupted, so a broken photo never crashes the list.
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(
        File(path),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(theme, size),
      ),
    );
  }

  Widget _placeholder(ThemeData theme, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        categoryIcon(item.category),
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.item});

  final LostItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final isLost = item.type == ReportType.lost;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isLost ? scheme.errorContainer : scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isLost ? l10n.typeLost : l10n.typeFound,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: isLost ? scheme.onErrorContainer : scheme.onSecondaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.onTertiaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
