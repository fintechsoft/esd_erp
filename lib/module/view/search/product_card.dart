import 'package:esderp/module/model/product.dart';
import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTapInventory;
  final VoidCallback? onTapHistory;
  final VoidCallback? onTapEdit;

  const ProductCard({
    super.key,
    required this.product,
    this.onTapInventory,
    this.onTapHistory,
    this.onTapEdit,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final stock = product.inStock ?? 0;
    final belowAlert =
        product.alertQty != null && stock <= product.alertQty! && stock > 0;
    final outOfStock = stock == 0;

    Color stockColor = outOfStock
        ? cs.error
        : belowAlert
            ? Colors.orange.shade700
            : Colors.green.shade700;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row ────────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product image / placeholder
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: product.img != null
                      ? Image.network(
                          product.img!,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _placeholder(cs),
                        )
                      : _placeholder(cs),
                ),
                const SizedBox(width: 12),
                // Name + code
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: tt.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.code,
                        style: tt.bodySmall?.copyWith(
                          color: cs.primary,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                // Stock badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: stockColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$stock',
                    style: tt.labelMedium?.copyWith(
                      color: stockColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // ── Meta chips ───────────────────────────────────────────
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (product.categoryName != null)
                  _chip(context, product.categoryName!,
                      icon: Icons.category_outlined),
                if (product.brandName != null)
                  _chip(context, product.brandName!,
                      icon: Icons.branding_watermark_outlined),
                if (product.cost != null)
                  _chip(context, '₹${product.cost!.toStringAsFixed(0)}',
                      icon: Icons.currency_rupee),
                if (product.alertQty != null)
                  _chip(context, '₹${product.alertQty!.toStringAsFixed(0)}',
                      icon: Icons.compare_arrows_sharp),
                if (product.color != null && product.color!.isNotEmpty)
                  _chip(context, product.color!, icon: Icons.palette_outlined),
              ],
            ),
            if (belowAlert || outOfStock) ...[
              const SizedBox(height: 8),
              Row(children: [
                Icon(Icons.warning_amber_rounded,
                    size: 14, color: stockColor),
                const SizedBox(width: 4),
              ]),
            ],
            const Divider(height: 16),
            // ── Actions ───────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onTapEdit != null)
                  _actionBtn(
                    context,
                    icon: Icons.edit_outlined,
                    label: 'Edit',
                    color: cs.primary,
                    onTap: onTapEdit!,
                  ),
                const SizedBox(width: 8),
                if (onTapInventory != null)
                  _actionBtn(
                    context,
                    icon: Icons.inventory_2_outlined,
                    label: 'Inventory',
                    color: Colors.orange.shade700,
                    onTap: onTapInventory!,
                  ),
                const SizedBox(width: 8),
                if (onTapHistory != null)
                  _actionBtn(
                    context,
                    icon: Icons.history,
                    label: 'History',
                    color: Colors.green.shade700,
                    onTap: onTapHistory!,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(ColorScheme cs) => Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.devices_other,
            size: 28, color: cs.onPrimaryContainer),
      );

  Widget _chip(BuildContext context, String label, {required IconData icon}) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: cs.surfaceVariant,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: cs.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _actionBtn(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
