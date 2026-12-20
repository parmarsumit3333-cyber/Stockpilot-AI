import 'package:flutter/material.dart';

void main() => runApp(const StockPilotApp());

class StockPilotApp extends StatefulWidget {
  const StockPilotApp({super.key});
  @override
  State<StockPilotApp> createState() => _StockPilotAppState();
}

class _StockPilotAppState extends State<StockPilotApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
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
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Center(
                child: Chip(
                  label: Text('DEMO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  visualDensity: VisualDensity.compact,
                ),
              ),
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
          children: const [
            _SimpleListTab(
              banner: 'NIFTY 50 & SENSEX (Demo Snapshot) • Educational research only, not SEBI advisory.',
              items: [
                ('Daily Briefing', 'WAIT', 'Markets show mixed cues; avoid chasing breakouts until volume confirms.'),
                ('TCS (NSE)', 'HOLD', 'Strong cash flow and low debt; monitor IT spend guidance next quarter.'),
                ('HDFC Bank (NSE)', 'WATCH', 'Steady deposit growth; watch net interest margins before adding.'),
              ],
            ),
            _SimpleListTab(
              banner: 'Automated Stock Discovery (Demo NIFTY 500 Universe)',
              items: [
                ('Reliance Industries', 'HOLD', 'Balanced earnings across retail, telecom, and energy segments.'),
                ('Infosys', 'WATCH', 'Healthy ROE; waiting for clearer deal-pipeline momentum.'),
                ('Sample High-Debt Co', 'AVOID', 'Debt-to-equity elevated with declining operating margins.'),
              ],
            ),
            _SimpleListTab(
              banner: 'F&O Research • Options carry high risk. Defaulting to WAIT when unclear.',
              items: [
                ('NIFTY Current Expiry', 'WAIT', 'No high-conviction defined-risk setup detected in demo data.'),
                ('BANK NIFTY', 'WAIT', 'Implied volatility elevated; stand aside until trend clarifies.'),
              ],
            ),
            _SimpleListTab(
              banner: 'Future Growth Themes (Multi-year research)',
              items: [
                ('Renewable Energy', 'WATCH', 'Policy support & capacity additions; check valuation comfort.'),
                ('Defence & Electronics', 'WATCH', 'Growing domestic order books; monitor execution timelines.'),
              ],
            ),
            _SimpleListTab(
              banner: 'Paper Portfolio & Watchlist (No broker connected)',
              items: [
                ('Total Simulated Value', 'DEMO', '₹1,00,000 starting virtual capital • 0 live trades.'),
                ('Risk Alert', 'INFO', 'Connect your .NET backend API when ready for live/licensed data.'),
              ],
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

class _SimpleListTab extends StatelessWidget {
  const _SimpleListTab({required this.banner, required this.items});
  final String banner;
  final List<(String, String, String)> items;

  Color _badgeColor(String signal) => switch (signal) {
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
        for (final (title, signal, desc) in items)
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
                      Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
                      Chip(
                        label: Text(signal, style: const TextStyle(color: Colors.white, fontSize: 12)),
                        backgroundColor: _badgeColor(signal),
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(desc, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
