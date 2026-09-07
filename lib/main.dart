import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xff6750A4), scaffoldBackgroundColor: const Color(0xffF7F7FC)),
        home: const Dashboard(),
      );
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int tab = 0;
  String period = 'This week';

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width > 760;
    final compact = width < 440;
    final home = ListView(padding: EdgeInsets.all(wide ? 28 : 18), children: [
      _welcome(wide), const SizedBox(height: 24), _stats(wide, compact), const SizedBox(height: 28),
      _performance(wide), const SizedBox(height: 28),
      Row(children: [
        const Expanded(child: Text('Overview', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold))),
        PopupMenuButton<String>(
          initialValue: period, onSelected: (v) => setState(() => period = v),
          itemBuilder: (_) => ['Today', 'This week', 'This month'].map((v) => PopupMenuItem(value: v, child: Text(v))).toList(),
          child: Chip(avatar: const Icon(Icons.calendar_today_outlined, size: 16), label: Text(period)),
        ),
      ]),
      const SizedBox(height: 12),
      GridView.count(
        crossAxisCount: wide ? 4 : 2, childAspectRatio: wide ? 1 : 1.05, shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(), crossAxisSpacing: 12, mainAxisSpacing: 12,
        children: [
          _action(Icons.add_chart_rounded, 'Analytics', const Color(0xffEEE9FF)),
          _action(Icons.receipt_long_rounded, 'Orders', const Color(0xffE5F8F2)),
          _action(Icons.people_alt_rounded, 'Customers', const Color(0xffFFF1DC)),
          _action(Icons.campaign_rounded, 'Campaigns', const Color(0xffFFE8EF)),
        ],
      ),
      const SizedBox(height: 28), const Text('Recent orders', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)), const SizedBox(height: 12),
      Card(elevation: 0, child: const Column(children: [
        OrderTile('Olivia Martin', 'Website redesign', '\$1,240', 'OM'), Divider(height: 1),
        OrderTile('Noah Williams', 'Starter package', '\$480', 'NW'), Divider(height: 1),
        OrderTile('Emma Brown', 'Social campaign', '\$860', 'EB'),
      ])),
    ]);

    final content = tab == 1 ? _statsPage(wide) : tab == 2 ? _profilePage(wide) : home;
    final page = Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1180), child: content));
    return Scaffold(
      body: SafeArea(child: wide ? Row(children: [_rail(), Expanded(child: page)]) : page),
      bottomNavigationBar: wide ? null : NavigationBar(
        selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.bar_chart_rounded), label: 'Stats'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _rail() => NavigationRail(
    selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), labelType: NavigationRailLabelType.all,
    leading: const Padding(padding: EdgeInsets.only(bottom: 28, top: 12), child: CircleAvatar(child: Icon(Icons.dashboard_rounded))),
    destinations: const [
      NavigationRailDestination(icon: Icon(Icons.grid_view_rounded), label: Text('Home')),
      NavigationRailDestination(icon: Icon(Icons.bar_chart_rounded), label: Text('Stats')),
      NavigationRailDestination(icon: Icon(Icons.person_outline), label: Text('Profile')),
    ],
  );

  Widget _statsPage(bool wide) => ListView(
    padding: EdgeInsets.all(wide ? 28 : 18),
    children: [
      const Text('Analytics', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4), const Text('A closer look at your business this month.', style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 22),
      GridView.count(
        crossAxisCount: wide ? 4 : 2, childAspectRatio: .85, shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(), crossAxisSpacing: 12, mainAxisSpacing: 12,
        children: const [
          MetricTile('Conversion', '4.8%', '+0.6%', Icons.ads_click_rounded),
          MetricTile('Avg. order', '\$51', '+4.1%', Icons.shopping_bag_outlined),
          MetricTile('Returning', '38%', '+2.4%', Icons.replay_rounded),
          MetricTile('Refund rate', '1.2%', '-0.3%', Icons.assignment_return_outlined),
        ],
      ),
      const SizedBox(height: 26), _performance(wide), const SizedBox(height: 26),
      const Text('Top channels', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)), const SizedBox(height: 12),
      Card(elevation: 0, child: const Column(children: [
        DetailRow('Online store', '6,840 visits', '48%', Color(0xff6750A4)), Divider(height: 1),
        DetailRow('Social media', '4,210 visits', '31%', Color(0xff0D9488)), Divider(height: 1),
        DetailRow('Email campaign', '2,060 visits', '15%', Color(0xffD97706)),
      ])),
    ],
  );

  Widget _profilePage(bool wide) => ListView(padding: EdgeInsets.all(wide ? 28 : 18), children: const [
    CircleAvatar(radius: 36, child: Text('A', style: TextStyle(fontSize: 28))), SizedBox(height: 14),
    Center(child: Text('Alex Morgan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
    Center(child: Text('Administrator', style: TextStyle(color: Colors.black54))), SizedBox(height: 28),
    Card(elevation: 0, child: Column(children: [
      ListTile(leading: Icon(Icons.mail_outline), title: Text('alex@acme.co')), Divider(height: 1),
      ListTile(leading: Icon(Icons.notifications_none), title: Text('Notifications')), Divider(height: 1),
      ListTile(leading: Icon(Icons.settings_outlined), title: Text('Account settings')),
    ])),
  ]);

  Widget _welcome(bool wide) => Container(
    padding: const EdgeInsets.all(22), decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: const LinearGradient(colors: [Color(0xff7057C7), Color(0xff9B82E5)])),
    child: Row(children: [
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Good morning, Alex', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)), SizedBox(height: 6),
        Text('Here is what is happening today.', style: TextStyle(color: Colors.white70)),
      ])),
      if (wide) const Icon(Icons.waving_hand_rounded, color: Colors.amber, size: 42),
    ]),
  );

  Widget _stats(bool wide, bool compact) {
    const revenue = StatCard('Total revenue', '\$12,500', '+12.5%', Icons.trending_up_rounded, Color(0xff6750A4));
    const orders = StatCard('New orders', '245', '+8.2%', Icons.shopping_bag_outlined, Color(0xff0D9488));
    if (compact) return Column(children: [revenue, const SizedBox(height: 12), orders]);
    return Row(children: [
      Expanded(child: revenue), const SizedBox(width: 12), Flexible(child: orders),
      if (wide) ...[const SizedBox(width: 12), const Flexible(child: StatCard('Customers', '1,429', '+4.6%', Icons.people_outline, Color(0xffD97706)))],
    ]);
  }

  Widget _performance(bool wide) => Card(
    elevation: 0,
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Sales performance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Revenue for the last 7 days', style: TextStyle(color: Colors.black54, fontSize: 12)),
          ])),
          Text('\$12.5k', style: TextStyle(fontSize: wide ? 22 : 18, fontWeight: FontWeight.bold, color: const Color(0xff6750A4))),
        ]),
        const SizedBox(height: 22),
        SizedBox(height: wide ? 130 : 100, child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: const [
            ChartBar('M', .35), ChartBar('T', .55), ChartBar('W', .42), ChartBar('T', .8), ChartBar('F', .65), ChartBar('S', .95), ChartBar('S', .7),
          ],
        )),
        const SizedBox(height: 16),
        const Row(children: [
          Expanded(child: Text('Monthly goal', style: TextStyle(fontWeight: FontWeight.w600))),
          Text('72%', style: TextStyle(color: Color(0xff6750A4), fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 8),
        const LinearProgressIndicator(value: .72, minHeight: 8, borderRadius: BorderRadius.all(Radius.circular(8))),
      ]),
    ),
  );

  Widget _action(IconData icon, String label, Color color) => InkWell(
    borderRadius: BorderRadius.circular(18), onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label opened'))),
    child: Ink(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)), child: Padding(
      padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(backgroundColor: Colors.white70, child: Icon(icon, color: Colors.black87)), const Spacer(),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 2), const Text('View details', style: TextStyle(fontSize: 12, color: Colors.black54)),
      ]),
    )),
  );
}

class StatCard extends StatelessWidget {
  final String title, value, change; final IconData icon; final Color color;
  const StatCard(this.title, this.value, this.change, this.icon, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Card(elevation: 0, child: Padding(
    padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      CircleAvatar(backgroundColor: color.withValues(alpha: .12), child: Icon(icon, color: color)), const SizedBox(height: 14),
      Text(title, style: const TextStyle(color: Colors.black54)), const SizedBox(height: 3),
      Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), Text(change, style: const TextStyle(color: Color(0xff0D9488), fontSize: 12)),
    ]),
  ));
}

class ChartBar extends StatelessWidget {
  final String day;
  final double value;
  const ChartBar(this.day, this.value, {super.key});
  @override
  Widget build(BuildContext context) => Expanded(child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
      Expanded(child: Align(alignment: Alignment.bottomCenter, child: FractionallySizedBox(
        heightFactor: value,
        child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xff8C75D6), borderRadius: BorderRadius.circular(8))),
      ))),
      const SizedBox(height: 7), Text(day, style: const TextStyle(fontSize: 11, color: Colors.black54)),
    ]),
  ));
}

class MetricTile extends StatelessWidget {
  final String label, value, change;
  final IconData icon;
  const MetricTile(this.label, this.value, this.change, this.icon, {super.key});
  @override
  Widget build(BuildContext context) => Card(elevation: 0, child: Padding(
    padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: const Color(0xff6750A4)), const Spacer(), Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12)),
      Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)), Text(change, style: const TextStyle(color: Color(0xff0D9488), fontSize: 12)),
    ]),
  ));
}

class DetailRow extends StatelessWidget {
  final String title, subtitle, value;
  final Color color;
  const DetailRow(this.title, this.subtitle, this.value, this.color, {super.key});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: CircleAvatar(backgroundColor: color.withValues(alpha: .12), child: Icon(Icons.circle, size: 12, color: color)),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text(subtitle),
    trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
  );
}

class OrderTile extends StatelessWidget {
  final String name, detail, price, initials;
  const OrderTile(this.name, this.detail, this.price, this.initials, {super.key});
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), leading: CircleAvatar(child: Text(initials)),
    title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text(detail), trailing: Text(price, style: const TextStyle(fontWeight: FontWeight.bold)),
  );
}
