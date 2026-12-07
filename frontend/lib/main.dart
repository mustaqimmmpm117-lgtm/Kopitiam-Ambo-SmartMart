import 'package:flutter/material.dart';
import 'services/api_service.dart';

void main() => runApp(const SmartMartApp());

class SmartMartApp extends StatelessWidget {
  const SmartMartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KOPITIAM AMBO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F766E),
        scaffoldBackgroundColor: const Color(0xFFF4F7F6),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      home: const AuthPage(),
    );
  }
}

// ============================================================================
// 1. HALAMAN LOG MASUK & DAFTAR AKAUN CUSTOMER (AUTH PAGE)
// ============================================================================
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final ApiService _api = ApiService();
  bool _isSignUp = false;
  bool _submitting = false;
  bool _obscurePassword = true;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade700 : const Color(0xFF0F766E),
      ),
    );
  }

  Future<void> _submitAuth() async {
    setState(() => _submitting = true);
    try {
      dynamic user;
      if (_isSignUp) {
        user = await _api.registerCustomer(
          fullName: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passCtrl.text,
        );
        _showSnack('Akaun berjaya didaftarkan! Selamat datang, ${user['full_name']}.');
      } else {
        user = await _api.login(
          email: _emailCtrl.text,
          password: _passCtrl.text,
        );
      }

      if (!mounted) return;
      if (user['role'] == 'operator') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => OperatorPage(user: user)),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => CustomerPage(user: user)),
        );
      }
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _fillDemo(String email, String password) {
    setState(() {
      _isSignUp = false;
      _emailCtrl.text = email;
      _passCtrl.text = password;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F766E), Color(0xFF115E59), Color(0xFFF4F7F6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.35, 0.35],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.network(
                        'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&w=800&q=80',
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          height: 150,
                          color: Colors.teal.shade800,
                          child: const Icon(Icons.storefront, size: 64, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'KOPITIAM AMBO',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                    const Text(
                      'Kopitiam & Warung Digital Ordering',
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 18),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SegmentedButton<bool>(
                              segments: const [
                                ButtonSegment(value: false, label: Text('Log Masuk'), icon: Icon(Icons.login)),
                                ButtonSegment(value: true, label: Text('Daftar Customer'), icon: Icon(Icons.person_add)),
                              ],
                              selected: {_isSignUp},
                              onSelectionChanged: (val) => setState(() => _isSignUp = val.first),
                            ),
                            const SizedBox(height: 18),
                            if (_isSignUp) ...[
                              TextField(
                                controller: _nameCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Nama Penuh',
                                  prefixIcon: Icon(Icons.person_outline),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                hintText: 'contoh@smartmart.com',
                                prefixIcon: Icon(Icons.email_outlined),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _passCtrl,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Kata Laluan',
                                prefixIcon: const Icon(Icons.lock_outline),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            FilledButton(
                              onPressed: _submitting ? null : _submitAuth,
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: _submitting
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : Text(_isSignUp ? 'Daftar & Masuk' : 'Log Masuk Sekarang'),
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const Text(
                              'Akses Pantas Demo:',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _fillDemo('operator@smartmart.com', 'operator123'),
                                    icon: const Icon(Icons.admin_panel_settings, size: 18),
                                    label: const Text('Operator'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _fillDemo('ali@smartmart.com', 'customer123'),
                                    icon: const Icon(Icons.shopping_bag, size: 18),
                                    label: const Text('Customer'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 2. HALAMAN CUSTOMER (TANPA BUTTON OPERATOR, DENGAN GAMBAR MENU)
// ============================================================================
class CustomerPage extends StatefulWidget {
  final dynamic user;
  const CustomerPage({super.key, required this.user});

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  final ApiService _api = ApiService();
  int _tabIndex = 0;
  List<dynamic> _products = [];
  List<dynamic> _orders = [];
  final Map<int, int> _cart = {};

  String _search = '';
  String _selectedCategory = 'All';
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _api.fetchProducts(search: _search, category: _selectedCategory),
        _api.fetchOrders(),
      ]);
      setState(() {
        _products = results[0];
        _orders = results[1];
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  double get _cartTotal {
    double sum = 0;
    for (final entry in _cart.entries) {
      final match = _products.where((p) => p['id'] == entry.key);
      if (match.isNotEmpty) {
        sum += (match.first['price'] as num).toDouble() * entry.value;
      }
    }
    return sum;
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade700 : const Color(0xFF0F766E),
      ),
    );
  }

  Future<void> _openCheckoutDialog() async {
    final nameCtrl = TextEditingController(text: widget.user['full_name'] ?? '');
    final timeCtrl = TextEditingController(text: '10:30');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sahkan Tempahan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Jumlah Bayaran: RM ${_cartTotal.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Pelanggan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: timeCtrl,
              decoration: const InputDecoration(
                labelText: 'Masa Ambil / Pickup Time (HH:MM)',
                hintText: '10:30',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              try {
                final items = _cart.entries
                    .map((e) => {'product_id': e.key, 'quantity': e.value})
                    .toList();
                await _api.placeOrder(
                  customerName: nameCtrl.text,
                  pickupTime: timeCtrl.text,
                  items: items,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                setState(() => _cart.clear());
                _showSnack('Tempahan berjaya dihantar!');
                await _loadData();
              } catch (e) {
                _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
              }
            },
            child: const Text('Hantar Pesanan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F766E),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('KOPITIAM AMBO', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Hai, ${widget.user['full_name']}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'Muat Semula', onPressed: _loadData),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log Keluar',
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AuthPage()),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Ralat: $_error'),
                      const SizedBox(height: 8),
                      FilledButton(onPressed: _loadData, child: const Text('Cuba Lagi')),
                    ],
                  ),
                )
              : _tabIndex == 0
                  ? _buildMenuTab()
                  : _buildOrdersTab(),
      floatingActionButton: _tabIndex == 0 && _cart.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _openCheckoutDialog,
              backgroundColor: const Color(0xFF0F766E),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.shopping_cart_checkout),
              label: Text('Checkout (RM ${_cartTotal.toStringAsFixed(2)})'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'Menu'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Pesanan Saya'),
        ],
      ),
    );
  }

  Widget _buildMenuTab() {
    const categories = ['All', 'Food', 'Drinks', 'Snacks'];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Cari Nasi Lemak, Fresh Milk, Teh Tarik...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            onSubmitted: (val) {
              _search = val.trim();
              _loadData();
            },
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: categories.map((cat) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: _selectedCategory == cat,
                  onSelected: (_) {
                    _selectedCategory = cat;
                    _loadData();
                  },
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
            itemCount: _products.length,
            itemBuilder: (_, idx) {
              final p = _products[idx];
              final int id = p['id'];
              final bool available = p['is_available'] == true && (p['stock'] as int) > 0;
              final int qty = _cart[id] ?? 0;
              final String imgUrl = (p['image_url'] ?? '').toString();

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    SizedBox(
                      width: 110,
                      height: 110,
                      child: imgUrl.isNotEmpty
                          ? Image.network(
                              imgUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _fallbackFoodIcon(),
                            )
                          : _fallbackFoodIcon(),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    p['name'],
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.teal.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    p['category'],
                                    style: TextStyle(fontSize: 11, color: Colors.teal.shade800),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'RM ${(p['price'] as num).toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: Color(0xFF0F766E),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  available ? 'Stok: ${p['stock']}' : 'HABIS / SOLD OUT',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: available ? FontWeight.normal : FontWeight.bold,
                                    color: available ? Colors.black54 : Colors.red.shade700,
                                  ),
                                ),
                                if (!available)
                                  const Chip(
                                    label: Text('Sold Out', style: TextStyle(fontSize: 11)),
                                    visualDensity: VisualDensity.compact,
                                  )
                                else
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (qty > 0)
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
                                          onPressed: () => setState(() {
                                            if (qty <= 1) {
                                              _cart.remove(id);
                                            } else {
                                              _cart[id] = qty - 1;
                                            }
                                          }),
                                        ),
                                      if (qty > 0)
                                        Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold)),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        icon: const Icon(Icons.add_circle, color: Color(0xFF0F766E)),
                                        onPressed: qty < (p['stock'] as int)
                                            ? () => setState(() => _cart[id] = qty + 1)
                                            : null,
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _fallbackFoodIcon() {
    return Container(
      color: Colors.teal.shade50,
      child: const Icon(Icons.fastfood, size: 42, color: Color(0xFF0F766E)),
    );
  }

  Widget _buildOrdersTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _orders.length,
      itemBuilder: (_, idx) {
        final o = _orders[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.teal.shade100,
              child: Text('#${o['id']}'),
            ),
            title: Text(o['customer_name'], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              'Pickup: ${o['pickup_time']} • Jumlah: RM ${(o['total_amount'] as num).toStringAsFixed(2)}',
            ),
            trailing: Chip(
              label: Text(o['status']),
              backgroundColor: o['status'] == 'Ready' ? Colors.green.shade100 : Colors.amber.shade100,
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// 3. HALAMAN OPERATOR (TAMBAH/TOLAK STOK, UBAH HARGA, TAMBAH MENU & PESANAN)
// ============================================================================
class OperatorPage extends StatefulWidget {
  final dynamic user;
  const OperatorPage({super.key, required this.user});

  @override
  State<OperatorPage> createState() => _OperatorPageState();
}

class _OperatorPageState extends State<OperatorPage> {
  final ApiService _api = ApiService();
  int _tabIndex = 0;
  List<dynamic> _products = [];
  List<dynamic> _orders = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _api.fetchProducts(),
        _api.fetchOrders(),
      ]);
      setState(() {
        _products = results[0];
        _orders = results[1];
      });
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade700 : const Color(0xFF0F766E),
      ),
    );
  }

  Future<void> _openEditProductDialog(dynamic product) async {
    final priceCtrl = TextEditingController(text: (product['price'] as num).toStringAsFixed(2));
    final stockCtrl = TextEditingController(text: '${product['stock']}');
    final imgCtrl = TextEditingController(text: product['image_url'] ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Kemaskini ${product['name']}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Harga Baharu (RM)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kuantiti Stok',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: imgCtrl,
                decoration: const InputDecoration(
                  labelText: 'URL Gambar Menu',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              try {
                final newPrice = double.parse(priceCtrl.text);
                final newStock = int.parse(stockCtrl.text);
                await _api.updateProduct(
                  productId: product['id'],
                  price: newPrice,
                  stock: newStock,
                  isAvailable: newStock > 0,
                  imageUrl: imgCtrl.text,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                _showSnack('Menu berjaya dikemaskini!');
                await _loadData();
              } catch (e) {
                _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddMenuDialog() async {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '10');
    final imgCtrl = TextEditingController(
      text: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=600&q=80',
    );
    String selectedCat = 'Food';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tambah Menu Baharu'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Makanan / Minuman',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedCat,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Food', 'Drinks', 'Snacks']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedCat = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Harga (RM)',
                    hintText: '6.50',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: stockCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Stok Permulaan',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: imgCtrl,
                  decoration: const InputDecoration(
                    labelText: 'URL Gambar',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                try {
                  await _api.addProduct(
                    name: nameCtrl.text,
                    category: selectedCat,
                    price: double.parse(priceCtrl.text),
                    stock: int.parse(stockCtrl.text),
                    imageUrl: imgCtrl.text,
                  );
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  _showSnack('Menu baharu berjaya ditambah!');
                  await _loadData();
                } catch (e) {
                  _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
                }
              },
              child: const Text('Tambah Menu'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Panel Operator Kedai', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Pengurus: ${widget.user['full_name']}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log Keluar',
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AuthPage()),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tabIndex == 0
              ? _buildInventoryTab()
              : _buildManageOrdersTab(),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openAddMenuDialog,
              backgroundColor: const Color(0xFF1E293B),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Menu'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inventory_2), label: 'Stok & Harga'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Urus Pesanan'),
        ],
      ),
    );
  }

  Widget _buildInventoryTab() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: _products.length,
      itemBuilder: (_, idx) {
        final p = _products[idx];
        final int id = p['id'];
        final int stock = p['stock'];
        final bool isAvail = p['is_available'] == true;
        final String imgUrl = (p['image_url'] ?? '').toString();

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 68,
                        height: 68,
                        child: imgUrl.isNotEmpty
                            ? Image.network(
                                imgUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  color: Colors.blueGrey.shade100,
                                  child: const Icon(Icons.fastfood),
                                ),
                              )
                            : Container(
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.fastfood),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${p['name']} (${p['category']})',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            'Harga: RM ${(p['price'] as num).toStringAsFixed(2)}',
                            style: const TextStyle(color: Color(0xFF0F766E), fontWeight: FontWeight.w600),
                          ),
                          Text(
                            isAvail && stock > 0 ? 'Status: Aktif' : 'Status: SOLD OUT',
                            style: TextStyle(
                              fontSize: 12,
                              color: isAvail && stock > 0 ? Colors.green.shade700 : Colors.red.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_note, color: Colors.blueGrey),
                      tooltip: 'Ubah Harga & Stok',
                      onPressed: () => _openEditProductDialog(p),
                    ),
                  ],
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text('Stok: ', style: TextStyle(fontWeight: FontWeight.w600)),
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                          onPressed: stock > 0
                              ? () async {
                                  final next = stock - 1;
                                  await _api.updateProduct(
                                    productId: id,
                                    stock: next,
                                    isAvailable: next > 0,
                                  );
                                  await _loadData();
                                }
                              : null,
                        ),
                        Text('$stock', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                          onPressed: () async {
                            final next = stock + 1;
                            await _api.updateProduct(
                              productId: id,
                              stock: next,
                              isAvailable: true,
                            );
                            await _loadData();
                          },
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('Jual: '),
                        Switch(
                          value: isAvail,
                          onChanged: (val) async {
                            final nextStock = val && stock == 0 ? 5 : stock;
                            await _api.updateProduct(
                              productId: id,
                              stock: nextStock,
                              isAvailable: val,
                            );
                            await _loadData();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildManageOrdersTab() {
    const statuses = ['Pending', 'Preparing', 'Ready', 'Completed', 'Cancelled'];
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _orders.length,
      itemBuilder: (_, idx) {
        final o = _orders[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text('Order #${o['id']} - ${o['customer_name']}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              'Pickup: ${o['pickup_time']} • RM ${(o['total_amount'] as num).toStringAsFixed(2)}',
            ),
            trailing: DropdownButton<String>(
              value: statuses.contains(o['status']) ? o['status'] : 'Pending',
              items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) async {
                if (val == null) return;
                await _api.updateOrderStatus(o['id'], val);
                await _loadData();
              },
            ),
          ),
        );
      },
    );
  }
}


