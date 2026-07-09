import 'package:flutter/material.dart';
import 'package:wholesale_price_finder/l10n/app_localizations.dart';
import '../providers/wholesaler_list_provider.dart';

class PriceSortFilterBar extends StatelessWidget {
  final SortOption activeSort;
  final double currentMaxPrice;
  final bool isLocationAvailable;
  final ValueChanged<SortOption> onSortChanged;
  final ValueChanged<double> onMaxPriceChanged;

  const PriceSortFilterBar({
    Key? key,
    required this.activeSort,
    required this.currentMaxPrice,
    required this.isLocationAvailable,
    required this.onSortChanged,
    required this.onMaxPriceChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sorting Selector
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text(l10n.sortByPriceLowToHigh),
                    selected: activeSort == SortOption.priceLowToHigh,
                    onSelected: (selected) {
                      if (selected) onSortChanged(SortOption.priceLowToHigh);
                    },
                    selectedColor: const Color(0xFF1976D2).withOpacity(0.15),
                    labelStyle: TextStyle(
                      color: activeSort == SortOption.priceLowToHigh
                          ? const Color(0xFF1976D2)
                          : Colors.black87,
                      fontWeight: activeSort == SortOption.priceLowToHigh
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(l10n.sortByPriceHighToLow),
                    selected: activeSort == SortOption.priceHighToLow,
                    onSelected: (selected) {
                      if (selected) onSortChanged(SortOption.priceHighToLow);
                    },
                    selectedColor: const Color(0xFF1976D2).withOpacity(0.15),
                    labelStyle: TextStyle(
                      color: activeSort == SortOption.priceHighToLow
                          ? const Color(0xFF1976D2)
                          : Colors.black87,
                      fontWeight: activeSort == SortOption.priceHighToLow
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(l10n.sortByNearest),
                    selected: activeSort == SortOption.nearest,
                    onSelected: isLocationAvailable
                        ? (selected) {
                            if (selected) onSortChanged(SortOption.nearest);
                          }
                        : null,
                    selectedColor: const Color(0xFF1976D2).withOpacity(0.15),
                    labelStyle: TextStyle(
                      color: activeSort == SortOption.nearest
                          ? const Color(0xFF1976D2)
                          : isLocationAvailable
                              ? Colors.black87
                              : Colors.black38,
                      fontWeight: activeSort == SortOption.nearest
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 16),
            // Price Range Filter Slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.priceRange(currentMaxPrice.toStringAsFixed(0)),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  "₹2000 Max",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
            Row(
              children: [
                Text("₹0", style: Theme.of(context).textTheme.bodySmall),
                Expanded(
                  child: Slider(
                    value: currentMaxPrice,
                    min: 0.0,
                    max: 2000.0,
                    divisions: 40,
                    activeColor: const Color(0xFF1976D2),
                    inactiveColor: Colors.grey[300],
                    label: "₹${currentMaxPrice.toStringAsFixed(0)}",
                    onChanged: onMaxPriceChanged,
                  ),
                ),
                Text("₹2000", style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
