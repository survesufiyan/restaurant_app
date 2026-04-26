import 'dart:async';
import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_config.dart';
import '../core/exception_handler.dart';
import '../models/restaurant.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/error_fallback.dart';
import 'restaurant_detail_screen.dart';

class RestaurantListScreen extends StatefulWidget {
  const RestaurantListScreen({super.key});

  @override
  State<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _restaurants = <Restaurant>[];

  late ApiClient _api;

  Timer? _debounce;
  bool _loading = false;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;
  int _page = 1;
  String _query = '';
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ready) {
      _ready = true;
      final config = AppConfigProvider.of(context)?.config ?? AppConfig();
      _api = ApiClient(config: config);
      _scrollCtrl.addListener(_onScroll);
      _fetch(reset: true);
    }
  }

  void _onScroll() {
    final pos = _scrollCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 300 && !_loadingMore && _hasMore) {
      _fetchMore();
    }
  }

  void _onSearch(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (val.trim() != _query) {
        _query = val.trim();
        _fetch(reset: true);
      }
    });
  }

  Future<void> _fetch({bool reset = false}) async {
    if (_loading) return;
    if (reset) {
      setState(() {
        _loading = true;
        _error = null;
        _page = 1;
        _hasMore = true;
        _restaurants.clear();
      });
    }

    try {
      final data = await _api.searchRestaurants(query: _query, page: _page);
      final list = _parseList(data);
      setState(() {
        _loading = false;
        _restaurants.addAll(list);
        if (list.length < 20) _hasMore = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = ExceptionHandler.getReadableMessage(e);
      });
    }
  }

  Future<void> _fetchMore() async {
    setState(() {
      _loadingMore = true;
      _page++;
    });

    try {
      final data = await _api.searchRestaurants(query: _query, page: _page);
      final list = _parseList(data);
      setState(() {
        _loadingMore = false;
        _restaurants.addAll(list);
        if (list.length < 20) _hasMore = false;
      });
    } catch (_) {
      setState(() {
        _loadingMore = false;
        _page--;
      });
    }
  }

  List<Restaurant> _parseList(Map<String, dynamic> response) {
    List<dynamic>? raw;

    final data = response['data'];
    if (data is List) {
      raw = data;
    } else if (data is Map<String, dynamic>) {
      raw = data['restaurants'] ?? data['items'] ?? data['list'];
    }
    raw ??= response['restaurants'] ?? response['items'];

    if (raw == null) return [];

    return raw
        .whereType<Map<String, dynamic>>()
        .map((e) {
          try {
            return Restaurant.fromJson(e);
          } catch (_) {
            return null;
          }
        })
        .whereType<Restaurant>()
        .toList();
  }

  void _goToDetail(Restaurant r) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantDetailScreen(
          restaurantId: r.id,
          restaurantName: r.name,
          heroTag: 'img_${r.id}',
          imageUrl: r.coverImage ?? r.imageUrl,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    _debounce?.cancel();
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollCtrl,
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: true,
            expandedHeight: 110,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Restaurants',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              titlePadding: const EdgeInsets.only(left: 20, bottom: 14),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primaryContainer,
                      Theme.of(context).colorScheme.surface,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _onSearch,
                decoration: InputDecoration(
                  hintText: 'Search restaurants...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchCtrl.clear();
                            _onSearch('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          if (_loading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            SliverFillRemaining(
              child: ErrorFallbackWidget(
                errorMessage: _error!,
                onRetry: () => _fetch(reset: true),
              ),
            )
          else if (_restaurants.isEmpty)
            SliverFillRemaining(child: _emptyState())
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: RestaurantCard(
                    key: ValueKey(_restaurants[i].id),
                    restaurant: _restaurants[i],
                    onTap: () => _goToDetail(_restaurants[i]),
                  ),
                ),
                childCount: _restaurants.length,
              ),
            ),
          if (_loadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _query.isNotEmpty ? Icons.search_off : Icons.restaurant,
            size: 60,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 14),
          Text(
            _query.isNotEmpty ? 'No results for "$_query"' : 'No restaurants found',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
