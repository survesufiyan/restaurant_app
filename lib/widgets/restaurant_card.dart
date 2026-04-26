import 'package:flutter/material.dart';
import '../models/restaurant.dart';

class RestaurantCard extends StatelessWidget {
  final Restaurant restaurant;
  final VoidCallback onTap;

  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'img_${restaurant.id}',
              child: _CardImage(
                url: restaurant.coverImage ?? restaurant.imageUrl,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (restaurant.isOpen != null)
                        _StatusBadge(isOpen: restaurant.isOpen!),
                    ],
                  ),
                  if (restaurant.cuisineType != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      restaurant.cuisineType!,
                      style: TextStyle(
                        fontSize: 13,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  _MetaRow(restaurant: restaurant),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardImage extends StatelessWidget {
  final String? url;
  const _CardImage({this.url});

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return _placeholder(context);
    }
    return SizedBox(
      height: 155,
      width: double.infinity,
      child: Image.network(
        url!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(context),
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return Container(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
          );
        },
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      height: 155,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.restaurant,
          size: 40,
          color: Theme.of(context).colorScheme.outline,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isOpen;
  const _StatusBadge({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: (isOpen ? Colors.green : Colors.red).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (isOpen ? Colors.green : Colors.red).withOpacity(0.4),
        ),
      ),
      child: Text(
        isOpen ? 'Open' : 'Closed',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isOpen ? Colors.green[700] : Colors.red[700],
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final Restaurant restaurant;
  const _MetaRow({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final spans = <InlineSpan>[];

    if (restaurant.rating != null) {
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.star_rounded, size: 14, color: Colors.amber[700]),
          const SizedBox(width: 2),
          Text(restaurant.rating!.toStringAsFixed(1),
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        ]),
      ));
    }

    if (restaurant.deliveryTime != null) {
      if (spans.isNotEmpty) spans.add(const TextSpan(text: '  '));
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.schedule_rounded, size: 14, color: cs.primary),
          const SizedBox(width: 2),
          Text('${restaurant.deliveryTime} min',
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        ]),
      ));
    }

    if (restaurant.minOrder != null) {
      if (spans.isNotEmpty) spans.add(const TextSpan(text: '  '));
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.shopping_bag_outlined, size: 14, color: cs.secondary),
          const SizedBox(width: 2),
          Text(
              'Min ${restaurant.minOrder!.toStringAsFixed(0)} ${restaurant.currency ?? ''}',
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        ]),
      ));
    }

    if (spans.isEmpty) return const SizedBox.shrink();

    return Text.rich(TextSpan(children: spans));
  }
}
