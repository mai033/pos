import 'package:flutter/material.dart';

void main() {
  runApp(const KineticPosApp());
}

class KineticPosApp extends StatelessWidget {
  const KineticPosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'The Kinetic Atelier POS',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF004354)),
        useMaterial3: true,
      ),
      home: const PosHomePage(),
    );
  }
}

class MenuItemData {
  const MenuItemData({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
  });

  final String id;
  final String name;
  final String category;
  final double price;
}

class EmployeeData {
  EmployeeData({
    required this.name,
    required this.role,
    required this.clockedIn,
  });

  final String name;
  final String role;
  bool clockedIn;
}

class TableData {
  TableData({required this.number, required this.guests, required this.status});

  final int number;
  int guests;
  String status;
}

class PosState extends ChangeNotifier {
  final List<MenuItemData> menu = const <MenuItemData>[
    MenuItemData(
      id: 'm1',
      name: 'Harvest Grain Bowl',
      category: 'Main',
      price: 18.50,
    ),
    MenuItemData(
      id: 'm2',
      name: 'Old Fashioned',
      category: 'Drink',
      price: 14.00,
    ),
    MenuItemData(
      id: 'm3',
      name: 'Artisan Margherita',
      category: 'Main',
      price: 16.50,
    ),
    MenuItemData(
      id: 'm4',
      name: 'Ricotta Pancakes',
      category: 'Dessert',
      price: 12.50,
    ),
    MenuItemData(
      id: 'm5',
      name: 'Seared Salmon',
      category: 'Main',
      price: 24.00,
    ),
    MenuItemData(
      id: 'm6',
      name: 'Oat Milk Latte',
      category: 'Drink',
      price: 5.50,
    ),
  ];

  final List<EmployeeData> employees = <EmployeeData>[
    EmployeeData(
      name: 'Elena Rodriguez',
      role: 'Floor Manager',
      clockedIn: true,
    ),
    EmployeeData(name: 'Marcus Chen', role: 'Senior Server', clockedIn: true),
    EmployeeData(name: 'Sarah Miller', role: 'Lead Host', clockedIn: false),
    EmployeeData(name: 'Julian Vane', role: 'Server', clockedIn: true),
  ];

  final List<TableData> tables = <TableData>[
    TableData(number: 1, guests: 4, status: 'Occupied'),
    TableData(number: 2, guests: 0, status: 'Reserved'),
    TableData(number: 4, guests: 0, status: 'Available'),
    TableData(number: 7, guests: 6, status: 'Billing'),
    TableData(number: 9, guests: 0, status: 'Available'),
    TableData(number: 12, guests: 4, status: 'Occupied'),
  ];

  final Map<String, int> cart = <String, int>{};
  int selectedTable = 12;
  int paidOrders = 0;
  double todayRevenue = 12482.50;
  String paymentMethod = 'Card';

  void selectTable(int tableNumber) {
    selectedTable = tableNumber;
    notifyListeners();
  }

  void setTableStatus(TableData table, String status) {
    table.status = status;
    notifyListeners();
  }

  void toggleClock(EmployeeData employee) {
    employee.clockedIn = !employee.clockedIn;
    notifyListeners();
  }

  void addItem(MenuItemData item) {
    cart[item.id] = (cart[item.id] ?? 0) + 1;
    notifyListeners();
  }

  void removeItem(MenuItemData item) {
    final int current = cart[item.id] ?? 0;
    if (current <= 1) {
      cart.remove(item.id);
    } else {
      cart[item.id] = current - 1;
    }
    notifyListeners();
  }

  int quantityFor(String itemId) => cart[itemId] ?? 0;

  List<(MenuItemData, int)> get cartItems {
    return cart.entries.map((MapEntry<String, int> entry) {
      final MenuItemData item = menu.firstWhere(
        (MenuItemData m) => m.id == entry.key,
      );
      return (item, entry.value);
    }).toList();
  }

  double get subtotal {
    return cartItems.fold<double>(
      0,
      (double sum, (MenuItemData, int) row) => sum + (row.$1.price * row.$2),
    );
  }

  double get tax => subtotal * 0.085;
  double get total => subtotal + tax;

  void setPaymentMethod(String value) {
    paymentMethod = value;
    notifyListeners();
  }

  bool processPayment() {
    if (cart.isEmpty) return false;
    paidOrders += 1;
    todayRevenue += total;
    cart.clear();
    notifyListeners();
    return true;
  }
}

class PosHomePage extends StatefulWidget {
  const PosHomePage({super.key});

  @override
  State<PosHomePage> createState() => _PosHomePageState();
}

class _PosHomePageState extends State<PosHomePage> {
  final PosState state = PosState();
  int currentTab = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, _) {
        final List<Widget> screens = <Widget>[
          DashboardScreen(
            state: state,
            onStartOrder: () => setState(() => currentTab = 2),
          ),
          TablesScreen(
            state: state,
            onOpenOrder: () => setState(() => currentTab = 2),
          ),
          OrderScreen(state: state),
          BillingScreen(state: state),
          StaffScreen(state: state),
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Text('The Kinetic Atelier POS'),
            actions: <Widget>[
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          body: screens[currentTab],
          bottomNavigationBar: NavigationBar(
            selectedIndex: currentTab,
            onDestinationSelected: (int i) => setState(() => currentTab = i),
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.table_restaurant),
                label: 'Tables',
              ),
              NavigationDestination(
                icon: Icon(Icons.add_shopping_cart),
                label: 'Order',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long),
                label: 'Billing',
              ),
              NavigationDestination(icon: Icon(Icons.badge), label: 'Staff'),
            ],
          ),
        );
      },
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.state,
    required this.onStartOrder,
  });

  final PosState state;
  final VoidCallback onStartOrder;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          'Today\'s Performance',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            title: const Text('Total Sales'),
            subtitle: Text('\$${state.todayRevenue.toStringAsFixed(2)}'),
            trailing: const Icon(Icons.trending_up),
          ),
        ),
        Card(
          child: ListTile(
            title: const Text('Active Tables'),
            subtitle: Text(
              '${state.tables.where((TableData t) => t.status != 'Available').length}/${state.tables.length}',
            ),
            trailing: const Icon(Icons.table_bar),
          ),
        ),
        Card(
          child: ListTile(
            title: const Text('Paid Orders Today'),
            subtitle: Text('${state.paidOrders}'),
            trailing: const Icon(Icons.payments),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: onStartOrder,
          icon: const Icon(Icons.add),
          label: const Text('Start New Order'),
        ),
      ],
    );
  }
}

class TablesScreen extends StatelessWidget {
  const TablesScreen({
    super.key,
    required this.state,
    required this.onOpenOrder,
  });

  final PosState state;
  final VoidCallback onOpenOrder;

  @override
  Widget build(BuildContext context) {
    const List<String> statuses = <String>[
      'Available',
      'Occupied',
      'Reserved',
      'Billing',
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.tables.length,
      itemBuilder: (BuildContext context, int index) {
        final TableData table = state.tables[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Table ${table.number}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Guests: ${table.guests}'),
                    ],
                  ),
                ),
                DropdownButton<String>(
                  value: table.status,
                  items: statuses
                      .map(
                        (String s) =>
                            DropdownMenuItem<String>(value: s, child: Text(s)),
                      )
                      .toList(),
                  onChanged: (String? value) {
                    if (value != null) state.setTableStatus(table, value);
                  },
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    state.selectTable(table.number);
                    onOpenOrder();
                  },
                  child: const Text('Open'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key, required this.state});

  final PosState state;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final List<MenuItemData> filtered = widget.state.menu
        .where(
          (MenuItemData item) =>
              item.name.toLowerCase().contains(search.toLowerCase()),
        )
        .toList();

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search menu items',
              border: OutlineInputBorder(),
            ),
            onChanged: (String value) => setState(() => search = value),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: <Widget>[
              Chip(label: Text('Table ${widget.state.selectedTable}')),
              const SizedBox(width: 8),
              Chip(
                label: Text(
                  'Items: ${widget.state.cart.values.fold<int>(0, (int a, int b) => a + b)}',
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: filtered.length,
            itemBuilder: (BuildContext context, int index) {
              final MenuItemData item = filtered[index];
              final int qty = widget.state.quantityFor(item.id);
              return Card(
                child: ListTile(
                  title: Text(item.name),
                  subtitle: Text(
                    '${item.category} • \$${item.price.toStringAsFixed(2)}',
                  ),
                  trailing: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      if (qty > 0)
                        IconButton(
                          onPressed: () => widget.state.removeItem(item),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                      if (qty > 0) Text('$qty'),
                      IconButton(
                        onPressed: () => widget.state.addItem(item),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class BillingScreen extends StatelessWidget {
  const BillingScreen({super.key, required this.state});

  final PosState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          'Invoice • Table ${state.selectedTable}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        if (state.cartItems.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No items in the cart yet. Add items from Order screen.',
              ),
            ),
          )
        else
          ...state.cartItems.map(
            ((MenuItemData, int) row) => Card(
              child: ListTile(
                title: Text(row.$1.name),
                subtitle: Text('Qty ${row.$2}'),
                trailing: Text(
                  '\$${(row.$1.price * row.$2).toStringAsFixed(2)}',
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: <Widget>[
                _billRow('Subtotal', state.subtotal),
                _billRow('Tax (8.5%)', state.tax),
                const Divider(),
                _billRow('Total', state.total, bold: true),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: <String>['Card', 'Cash', 'Digital']
              .map(
                (String method) => ChoiceChip(
                  label: Text(method),
                  selected: state.paymentMethod == method,
                  onSelected: (_) => state.setPaymentMethod(method),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () {
            final bool ok = state.processPayment();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  ok ? 'Payment processed successfully' : 'Cart is empty',
                ),
              ),
            );
          },
          icon: const Icon(Icons.payments),
          label: const Text('Process Payment'),
        ),
      ],
    );
  }

  Widget _billRow(String label, double value, {bool bold = false}) {
    final TextStyle style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: style),
          Text('\$${value.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}

class StaffScreen extends StatelessWidget {
  const StaffScreen({super.key, required this.state});

  final PosState state;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.employees.length,
      itemBuilder: (BuildContext context, int index) {
        final EmployeeData employee = state.employees[index];
        return Card(
          child: SwitchListTile(
            title: Text(employee.name),
            subtitle: Text(employee.role),
            value: employee.clockedIn,
            onChanged: (_) => state.toggleClock(employee),
            secondary: Icon(
              employee.clockedIn
                  ? Icons.check_circle
                  : Icons.pause_circle_outline,
            ),
          ),
        );
      },
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool autoGratuity = true;
  bool requireVoidApproval = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: <Widget>[
          SwitchListTile(
            title: const Text('Auto-gratuity'),
            subtitle: const Text('Apply for parties above 6'),
            value: autoGratuity,
            onChanged: (bool v) => setState(() => autoGratuity = v),
          ),
          SwitchListTile(
            title: const Text('Void requires manager approval'),
            value: requireVoidApproval,
            onChanged: (bool v) => setState(() => requireVoidApproval = v),
          ),
          ListTile(
            title: const Text('Save Configuration'),
            trailing: FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Settings saved')));
              },
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    );
  }
}
