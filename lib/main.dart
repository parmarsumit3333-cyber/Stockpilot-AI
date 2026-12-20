import 'package:flutter/material.dart';
import 'core/stock_api_client.dart';

const String _envApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: '',
);

void main() => runApp(const StockPilotApp());

class StockPilotApp extends StatefulWidget {
  const StockPilotApp({super.key});

  @override
  State<StockPilotApp> createState() => _StockPilotAppState();
}

class _StockPilotAppState extends State<StockPilotApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  int _tabIndex = 0;

  static const List<String> _tabKeys = [
    'home',
    'stocks',
    'fno',
    'future',
    'portfolio',
  ];

  static const Map<String, List<StockCardDto>> _demoData = {
    'home': [
      StockCardDto(
        title: 'Daily Briefing',
        signal: 'WAIT',
        summary: 'Markets show mixed cues; avoid chasing breakouts until volume confirms.',
        timestampUtc: 'DEMO',
        isDemo: true,
      ),
      StockCardDto(
        title: 'TCS (NSE)',
        signal: 'HOLD',
        summary: 'Strong cash flow and low debt; monitor IT spend guidance next quarter.',
        timestampUtc: 'DEMO',
        isDemo: true,
      ),
      StockCardDto(
        title: 'HDFC Bank (NSE)',
        signal: 'WATCH',
        summary: 'Steady deposit growth; watch net interest margins before adding.',
        timestampUtc: 'DEMO',
        isDemo: true,
      ),
    ],
    'stocks': [
      StockCardDto(
        title: 'Reliance Industries',
        signal: 'HOLD',
        summary: 'Balanced earnings across retail, telecom, and energy segments.',
        timestampUtc: 'DEMO',
        isDemo: true,
      ),
      StockCardDto(
        title: 'Infosys',
        signal: 'WATCH',
        summary: 'Healthy ROE; waiting for clearer deal-pipeline momentum.',
        timestampUtc: 'DEMO',
        isDemo: true,
      ),
      StockCardDto(
        title: 'Sample High-Debt Co',
        signal: 'AVOID',
        summary: 'Debt-to-equity elevated with declining operating margins.',
        timestampUtc: 'DEMO',
        isDemo: true,
      ),
    ],
    'fno': [
      StockCardDto(
        title: 'NIFTY Current Expiry',
        signal: 'WAIT',
        summary: 'No high-conviction defined-risk setup detected in demo data.',
        timestampUtc: 'DEMO',
        isDemo: true,
      ),
      StockCardDto(
        title: 'BANK NIFTY',
        signal: 'WAIT',
        summary: 'Implied volatility elevated; stand aside until trend clarifies.',
        timestampUtc: 'DEMO',
        isDemo: true,
      ),
    ],
    'future': [
      StockCardDto(
        title: 'Renewable Energy',
        signal: 'WATCH',
        summary: 'Policy support & capacity additions; check valuation comfort.',
        timestampUtc: 'DEMO',
        isDemo: true,
      ),
      StockCardDto(
        title: 'Defence & Electronics',
        signal: 'WATCH',
        summary: 'Growing domestic order books; monitor execution timelines.',
        timestampUtc: 'DEMO',
        isDemo: true,
      ),
    ],
    'portfolio': [
      StockCardDto(
        title: 'Total Simulated Value',
        signal: 'DEMO',
        summary: '₹1,00,000 starting virtual capital • 0 live trades.',
        timestampUtc: 'DEMO',
        isDemo: true,
      ),
      StockCardDto(
        title: 'Risk Alert',
        signal: 'INFO',
        summary: 'No backend URL configured; showing local demo snapshot.',
        timestampUtc: 'DEMO',
        isDemo: true,
      ),
    ],
  };

  late Map<String, Future<List<StockCardDto>>> _tabFutures;

  @override
  void initState() {
    super.initState();
    _tabFutures = {
      for (final key in _tabKeys) key: _loadTab(key),
    };
  }

  Future<List<StockCardDto>> _loadTab(String tab) async {
    final fallback = _demoData[tab] ?? const <StockCardDto>[];
    if (_envApiBaseUrl.trim().isEmpty) {
      return fallback;
    }

    try {
      final client = StockApiClient(baseUrl: _envApiBaseUrl.trim());
      final items = await client.fetchFeed(tab);
      return items.isEmpty ? fallback : items;
    } catch (_) {
      return fallback;
    }
  }

  void _refreshAll() {
    setState(() {
      _tabFutures = {
        for (final key in _tabKeys) key: _loadTab(key),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasBackend = _envApiBaseUrl.trim().isNotEmpty;

    return MaterialApp(
      title: 'StockPilot AI',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF1B8A5A), useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF1B8A5A),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('StockPilot AI'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: Chip(
                  label: Text(
                    hasBackend ? 'API' : 'DEMO',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _refreshAll,
            ),
            IconButton(
              icon: Icon(_themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => setState(() {
                _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
              }),
            ),
          ],
        ),
        body: IndexedStack(
          index: _tabIndex,
          children: [
            for (final key in _tabKeys)
              FutureBuilder<List<StockCardDto>>(
                future: _tabFutures[key],
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = snapshot.data ?? _demoData[key] ?? const <StockCardDto>[];
                  final isAnyDemo = !hasBackend || items.any((e) => e.isDemo);
                  return _FeedTabView(
                    banner: isAnyDemo
                        ? 'DEMO / Fallback Snapshot • Educational research only, not SEBI advisory.'
                        : 'Connected to backend API • Verify timestamps before acting.',
                    items: items,
                  );
                },
              ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.show_chart), label: 'Stocks'),
            NavigationDestination(icon: Icon(Icons.analytics_outlined), label: 'F&O'),
            NavigationDestination(icon: Icon(Icons.trending_up), label: 'Future'),
            NavigationDestination(icon: Icon(Icons.pie_chart_outline), label: 'Portfolio'),
          ],
        ),
      ),
    );
  }
}

class _FeedTabView extends StatelessWidget {
  const _FeedTabView({required this.banner, required this.items});

  final String banner;
  final List<StockCardDto> items;

  Color _badgeColor(String signal) => switch (signal.toUpperCase()) {
        'BUY' => const Color(0xFF1B8A5A),
        'AVOID' || 'SELL' => const Color(0xFFC62828),
        _ => Colors.blueGrey,
      };

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(banner, style: Theme.of(context).textTheme.bodySmall),
          ),
        ),
        const SizedBox(height: 12),
        for (final item in items)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(item.title, style: Theme.of(context).textTheme.titleMedium),
                      ),
                      Chip(
                        label: Text(
                          item.isDemo ? 'DEMO · ${item.signal}' : item.signal,
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        backgroundColor: _badgeColor(item.signal),
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(item.summary, style: Theme.of(context).textTheme.bodyMedium),
                  if (item.timestampUtc.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      item.timestampUtc,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
