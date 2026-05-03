import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

enum LoyaltyTier { bronze, silver, gold, platinum }

class Product {
  final String id;
  final String name;
  final double price;
  final IconData icon;
  final int stock;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.icon,
    this.stock = 100,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'icon': icon.codePoint,
    'stock': stock,
  };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'],
    name: json['name'],
    price: json['price'],
    icon: IconData(json['icon'], fontFamily: 'LucideIcons', fontPackage: 'lucide_icons'),
    stock: json['stock'],
  );

  Product copyWith({int? stock}) {
    return Product(
      id: id,
      name: name,
      price: price,
      icon: icon,
      stock: stock ?? this.stock,
    );
  }
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  Map<String, dynamic> toJson() => {
    'product': product.toJson(),
    'quantity': quantity,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    product: Product.fromJson(json['product']),
    quantity: json['quantity'],
  );

  double get total => product.price * quantity;
}

class Transaction {
  final String id;
  final List<CartItem> items;
  final double total;
  final DateTime timestamp;
  final String? customerId;

  Transaction({
    required this.id,
    required this.items,
    required this.total,
    required this.timestamp,
    this.customerId,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'items': items.map((i) => i.toJson()).toList(),
    'total': total,
    'timestamp': timestamp.toIso8601String(),
    'customerId': customerId,
  };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: json['id'],
    items: (json['items'] as List).map((i) => CartItem.fromJson(i)).toList(),
    total: json['total'],
    timestamp: DateTime.parse(json['timestamp']),
    customerId: json['customerId'],
  );
}

class Customer {
  final String id;
  final String name;
  final String email;
  final LoyaltyTier tier;
  final double totalSpend;
  final int visits;
  final int points;
  final DateTime lastVisit;

  Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.tier,
    required this.totalSpend,
    required this.visits,
    required this.points,
    required this.lastVisit,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'tier': tier.index,
    'totalSpend': totalSpend,
    'visits': visits,
    'points': points,
    'lastVisit': lastVisit.toIso8601String(),
  };

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: json['id'],
    name: json['name'],
    email: json['email'],
    tier: LoyaltyTier.values[json['tier']],
    totalSpend: json['totalSpend'],
    visits: json['visits'],
    points: json['points'],
    lastVisit: DateTime.parse(json['lastVisit']),
  );

  Customer copyWith({
    LoyaltyTier? tier,
    double? totalSpend,
    int? visits,
    int? points,
    DateTime? lastVisit,
  }) {
    return Customer(
      id: id,
      name: name,
      email: email,
      tier: tier ?? this.tier,
      totalSpend: totalSpend ?? this.totalSpend,
      visits: visits ?? this.visits,
      points: points ?? this.points,
      lastVisit: lastVisit ?? this.lastVisit,
    );
  }
}

class PersistenceService {
  final _storage = const FlutterSecureStorage();

  Future<void> saveProducts(List<Product> products) async {
    await _storage.write(key: 'products', value: jsonEncode(products.map((p) => p.toJson()).toList()));
  }

  Future<List<Product>?> loadProducts() async {
    final data = await _storage.read(key: 'products');
    if (data == null) return null;
    return (jsonDecode(data) as List).map((p) => Product.fromJson(p)).toList();
  }

  Future<void> saveTransactions(List<Transaction> transactions) async {
    await _storage.write(key: 'transactions', value: jsonEncode(transactions.map((t) => t.toJson()).toList()));
  }

  Future<List<Transaction>?> loadTransactions() async {
    final data = await _storage.read(key: 'transactions');
    if (data == null) return null;
    return (jsonDecode(data) as List).map((t) => Transaction.fromJson(t)).toList();
  }

  Future<void> saveCustomers(List<Customer> customers) async {
    await _storage.write(key: 'customers', value: jsonEncode(customers.map((c) => c.toJson()).toList()));
  }

  Future<List<Customer>?> loadCustomers() async {
    final data = await _storage.read(key: 'customers');
    if (data == null) return null;
    return (jsonDecode(data) as List).map((c) => Customer.fromJson(c)).toList();
  }
}

final persistenceProvider = Provider((ref) => PersistenceService());

class ProductsNotifier extends Notifier<List<Product>> {
  @override
  List<Product> build() {
    // Initial data, but we'll try to load from storage
    _loadFromStorage();
    return [
      Product(id: '1', name: 'Quantum Coffee', price: 12.0, icon: LucideIcons.coffee, stock: 45),
      Product(id: '2', name: 'Neon Burger', price: 25.0, icon: LucideIcons.utensils, stock: 12),
      Product(id: '3', name: 'Cyber Tea', price: 8.0, icon: LucideIcons.cupSoda, stock: 80),
      Product(id: '4', name: 'Data Fries', price: 10.0, icon: LucideIcons.package, stock: 15),
      Product(id: '5', name: 'Fusion Drink', price: 15.0, icon: LucideIcons.zap, stock: 30),
      Product(id: '6', name: 'Nano Cake', price: 18.0, icon: LucideIcons.cake, stock: 22),
    ];
  }

  Future<void> _loadFromStorage() async {
    final loaded = await ref.read(persistenceProvider).loadProducts();
    if (loaded != null) state = loaded;
  }

  void addProduct(Product product) {
    state = [...state, product];
    ref.read(persistenceProvider).saveProducts(state);
  }

  void updateProduct(Product product) {
    state = [
      for (final p in state)
        if (p.id == product.id) product else p
    ];
    ref.read(persistenceProvider).saveProducts(state);
  }

  void deleteProduct(String productId) {
    state = state.where((p) => p.id != productId).toList();
    ref.read(persistenceProvider).saveProducts(state);
  }

  void updateStock(String productId, int quantityChange) {
    state = [
      for (final p in state)
        if (p.id == productId) p.copyWith(stock: (p.stock + quantityChange).clamp(0, 1000)) else p
    ];
    ref.read(persistenceProvider).saveProducts(state);
  }
}

final productsProvider = NotifierProvider<ProductsNotifier, List<Product>>(ProductsNotifier.new);

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => [];

  void add(Product product) {
    final existingIndex = state.indexWhere((item) => item.product.id == product.id);
    if (existingIndex != -1) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existingIndex)
            CartItem(product: state[i].product, quantity: state[i].quantity + 1)
          else
            state[i]
      ];
    } else {
      state = [...state, CartItem(product: product)];
    }
  }

  void remove(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  void clear() {
    state = [];
  }

  double get total => state.fold(0, (sum, item) => sum + item.total);
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

class TransactionsNotifier extends Notifier<List<Transaction>> {
  @override
  List<Transaction> build() {
    _loadFromStorage();
    return [];
  }

  Future<void> _loadFromStorage() async {
    final loaded = await ref.read(persistenceProvider).loadTransactions();
    if (loaded != null) state = loaded;
  }

  void addTransaction(Transaction tx) {
    state = [tx, ...state];
    ref.read(persistenceProvider).saveTransactions(state);
  }

  void clearHistory() {
    state = [];
    ref.read(persistenceProvider).saveTransactions(state);
  }
}

final transactionsProvider = NotifierProvider<TransactionsNotifier, List<Transaction>>(TransactionsNotifier.new);

class CustomersNotifier extends Notifier<List<Customer>> {
  @override
  List<Customer> build() {
    _loadFromStorage();
    return [
      Customer(id: 'C001', name: 'Alex Chen', email: 'alex.chen@neo.io', tier: LoyaltyTier.platinum, totalSpend: 4250.00, visits: 87, points: 8500, lastVisit: DateTime.now().subtract(const Duration(hours: 2))),
      Customer(id: 'C002', name: 'Maya Patel', email: 'maya@future.dev', tier: LoyaltyTier.gold, totalSpend: 2180.50, visits: 52, points: 4361, lastVisit: DateTime.now().subtract(const Duration(days: 1))),
      Customer(id: 'C003', name: 'Jordan Lee', email: 'jlee@quantumcafe.com', tier: LoyaltyTier.gold, totalSpend: 1890.00, visits: 41, points: 3780, lastVisit: DateTime.now().subtract(const Duration(days: 3))),
    ];
  }

  Future<void> _loadFromStorage() async {
    final loaded = await ref.read(persistenceProvider).loadCustomers();
    if (loaded != null) state = loaded;
  }

  void addCustomer(Customer customer) {
    state = [...state, customer];
    ref.read(persistenceProvider).saveCustomers(state);
  }

  void updateCustomerStats(String customerId, double spend) {
    state = [
      for (final c in state)
        if (c.id == customerId)
          (() {
            final newPoints = c.points + (spend * 10).toInt();
            LoyaltyTier newTier = c.tier;
            if (newPoints >= 10000) {
              newTier = LoyaltyTier.platinum;
            } else if (newPoints >= 5000) {
              newTier = LoyaltyTier.gold;
            } else if (newPoints >= 2000) {
              newTier = LoyaltyTier.silver;
            }
            return c.copyWith(
              tier: newTier,
              totalSpend: c.totalSpend + spend,
              visits: c.visits + 1,
              points: newPoints,
              lastVisit: DateTime.now(),
            );
          })()
        else
          c
    ];
    ref.read(persistenceProvider).saveCustomers(state);
  }
}

final customersProvider = NotifierProvider<CustomersNotifier, List<Customer>>(CustomersNotifier.new);

class POSService {
  final Ref ref;
  POSService(this.ref);

  void completePurchase({String? customerId}) {
    final cart = ref.read(cartProvider);
    final total = ref.read(cartProvider.notifier).total;
    
    if (cart.isEmpty) return;

    // 1. Record transaction
    final tx = Transaction(
      id: 'TX-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      items: List.from(cart),
      total: total,
      timestamp: DateTime.now(),
      customerId: customerId,
    );
    ref.read(transactionsProvider.notifier).addTransaction(tx);

    // 2. Update stock
    for (final item in cart) {
      ref.read(productsProvider.notifier).updateStock(item.product.id, -item.quantity);
    }

    // 3. Update customer stats if applicable
    if (customerId != null) {
      ref.read(customersProvider.notifier).updateCustomerStats(customerId, total);
    }

    // 4. Clear cart
    ref.read(cartProvider.notifier).clear();
  }
}

final posServiceProvider = Provider((ref) => POSService(ref));
