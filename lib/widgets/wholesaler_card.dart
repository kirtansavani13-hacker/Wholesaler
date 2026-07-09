import 'package:flutter/material.dart';
import 'package:wholesale_price_finder/l10n/app_localizations.dart';
import '../models/price.dart';
import '../utils/format_util.dart';
import 'contact_buttons.dart';

class WholesalerCard extends StatelessWidget {
  final Price price;
  final double distance;
  final VoidCallback onViewOnMap;
  final VoidCallback? onEdit; // Available for admin users

  const WholesalerCard({
    Key? key,
    required this.price,
    required this.distance,
    required this.onViewOnMap,
    this.onEdit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wholesaler = price.wholesaler;
    
    if (wholesaler == null) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        wholesaler.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1976D2),
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        wholesaler.address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
                if (onEdit != null)
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blueGrey, size: 20),
                    tooltip: 'Edit Wholesaler',
                    onPressed: onEdit,
                  ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      FormatUtil.formatPrice(price.price),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[800],
                          ),
                    ),
                    Text(
                      "/ ${price.unit}",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
                if (distance >= 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Color(0xFF1976D2)),
                        const SizedBox(width: 4),
                        Text(
                          FormatUtil.formatDistance(distance),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF1976D2),
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ContactButtons(
                  phone: wholesaler.phone,
                  email: wholesaler.email,
                  name: wholesaler.name,
                ),
                TextButton.icon(
                  onPressed: onViewOnMap,
                  icon: const Icon(Icons.map, size: 18),
                  label: Text(l10n.viewOnMap),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF1976D2),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
