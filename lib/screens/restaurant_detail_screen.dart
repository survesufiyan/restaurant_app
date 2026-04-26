import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_config.dart';
import '../core/exception_handler.dart';
import '../models/restaurant_detail.dart';
import '../widgets/error_fallback.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final int restaurantId;
  final String restaurantName;
  final String heroTag;
  final String? imageUrl;

  const RestaurantDetailScreen({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
    required this.heroTag,
    this.imageUrl,
  });

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen>
    with SingleTickerProviderStateMixin {
  RestaurantDetail? _detail;
  bool _loading = true;
  String? _error;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fade;
  late ApiClient _api;

  int _galleryIndex = 0;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final config = AppConfigProvider.of(context)?.config ?? AppConfig();
    _api = ApiClient(config: config);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await _api.getRestaurantDetail(widget.restaurantId);
      final detail = RestaurantDetail.fromJson(res);
      setState(() {
        _detail = detail;
        _loading = false;
      });
      _fadeCtrl.forward();
    } catch (e) {
      setState(() {
        _loading = false;
        _error = ExceptionHandler.getReadableMessage(e);
      });
    }
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (ctx, constraints) {
          if (constraints.maxWidth > 700) return _wideLayout(ctx);
          return _narrowLayout(ctx);
        },
      ),
    );
  }

  Widget _narrowLayout(BuildContext context) {
    return CustomScrollView(
      slivers: [
        _appBar(context),
        if (_loading)
          const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          SliverFillRemaining(
            child: ErrorFallbackWidget(errorMessage: _error!, onRetry: _load),
          )
        else if (_detail != null)
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fade,
              child: _body(context, _detail!),
            ),
          ),
      ],
    );
  }

  Widget _wideLayout(BuildContext context) {
    final img = _detail?.coverImage ?? _detail?.imageUrl ?? widget.imageUrl;
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Hero(
            tag: widget.heroTag,
            child: img != null
                ? Image.network(img, fit: BoxFit.cover, height: double.infinity)
                : _imgFallback(context),
          ),
        ),
        Expanded(
          flex: 6,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? ErrorFallbackWidget(errorMessage: _error!, onRetry: _load)
                  : _detail != null
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: FadeTransition(
                            opacity: _fade,
                            child: _body(context, _detail!),
                          ),
                        )
                      : const SizedBox(),
        ),
      ],
    );
  }

  SliverAppBar _appBar(BuildContext context) {
    final img = _detail?.coverImage ?? _detail?.imageUrl ?? widget.imageUrl;
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      leading: Padding(
        padding: const EdgeInsets.all(6),
        child: CircleAvatar(
          backgroundColor: Colors.black38,
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          widget.restaurantName,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        background: Hero(
          tag: widget.heroTag,
          child: img != null
              ? Image.network(img, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _imgFallback(context))
              : _imgFallback(context),
        ),
      ),
    );
  }

  Widget _imgFallback(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Center(
        child: Icon(Icons.restaurant,
            size: 56,
            color: Theme.of(context).colorScheme.onPrimaryContainer),
      ),
    );
  }

  Widget _body(BuildContext context, RestaurantDetail d) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _headerSection(context, d),
        if (d.gallery.length > 1) _gallery(context, d),
        if (d.description?.isNotEmpty == true) _description(context, d),
        _infoSection(context, d),
        if (d.menuCategories.isNotEmpty) _menu(context, d),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _headerSection(BuildContext context, RestaurantDetail d) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  d.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (d.isOpen != null)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (d.isOpen! ? Colors.green : Colors.red).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: (d.isOpen! ? Colors.green : Colors.red).withOpacity(0.4),
                    ),
                  ),
                  child: Text(
                    d.isOpen! ? 'Open' : 'Closed',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: d.isOpen! ? Colors.green[700] : Colors.red[700],
                    ),
                  ),
                ),
            ],
          ),
          if (d.cuisineType != null) ...[
            const SizedBox(height: 4),
            Text(d.cuisineType!, style: TextStyle(color: cs.onSurfaceVariant)),
          ],
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (d.rating != null)
                  _StatPill(
                    icon: Icons.star_rounded,
                    iconColor: Colors.amber[700]!,
                    label: d.rating!.toStringAsFixed(1),
                    sub: d.ratingCount != null ? '${d.ratingCount} reviews' : 'rating',
                  ),
                if (d.deliveryTime != null)
                  _StatPill(
                    icon: Icons.delivery_dining,
                    iconColor: cs.primary,
                    label: '${d.deliveryTime} min',
                    sub: 'delivery',
                  ),
                if (d.minOrder != null)
                  _StatPill(
                    icon: Icons.receipt_long,
                    iconColor: cs.secondary,
                    label: '${d.minOrder!.toStringAsFixed(1)} ${d.currency}',
                    sub: 'min order',
                  ),
                if (d.deliveryFee != null)
                  _StatPill(
                    icon: Icons.local_shipping,
                    iconColor: cs.tertiary,
                    label: d.deliveryFee == 0
                        ? 'Free'
                        : '${d.deliveryFee!.toStringAsFixed(1)} ${d.currency}',
                    sub: 'delivery fee',
                  ),
              ]
                  .map((w) =>
                      Padding(padding: const EdgeInsets.only(right: 10), child: w))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gallery(BuildContext context, RestaurantDetail d) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text('Photos',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 170,
          child: PageView.builder(
            onPageChanged: (i) => setState(() => _galleryIndex = i),
            itemCount: d.gallery.length,
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(d.gallery[i],
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            d.gallery.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == _galleryIndex ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == _galleryIndex
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.primary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _description(BuildContext context, RestaurantDetail d) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('About',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            d.description!,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoSection(BuildContext context, RestaurantDetail d) {
    final rows = <Widget>[];
    final cs = Theme.of(context).colorScheme;

    void addRow(IconData icon, String text) {
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 17, color: cs.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ]),
      ));
    }

    if (d.address?.isNotEmpty == true) addRow(Icons.location_on, d.address!);
    if (d.phone?.isNotEmpty == true) addRow(Icons.phone, d.phone!);
    if (d.workingHours?.isNotEmpty == true) addRow(Icons.access_time, d.workingHours!);

    if (rows.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Info',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ...rows,
        ],
      ),
    );
  }

  Widget _menu(BuildContext context, RestaurantDetail d) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Menu',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final cat in d.menuCategories) ...[
            if (cat.name.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  cat.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            for (final item in cat.items) _MenuTile(item: item),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String sub;

  const _StatPill({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          Text(sub,
              style: TextStyle(
                  fontSize: 10,
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final MenuItem item;
  const _MenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          if (item.imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(item.imageUrl!,
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox()),
            ),
          if (item.imageUrl != null) const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                if (item.description?.isNotEmpty == true)
                  Text(item.description!,
                      style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                if (item.calories != null)
                  Text('${item.calories} cal',
                      style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.primary)),
              ],
            ),
          ),
          if (item.price != null)
            Text(
              item.price!.toStringAsFixed(3),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
        ],
      ),
    );
  }
}
