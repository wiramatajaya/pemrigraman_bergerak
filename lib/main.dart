import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tokoku/helper/database_helper.dart';
import 'package:tokoku/models/product.dart';
import 'package:tokoku/pages/product_form_page.dart';
import 'package:tokoku/pages/product_list_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Katalog Produk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  int _currentIndex = 0;
  List<Product> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final loadedProducts = await _dbHelper.getAllProducts();
    if (!mounted) return;
    setState(() {
      _products = loadedProducts;
      _isLoading = false;
    });
  }

  Future<void> _addProduct(Product product) async {
    await _dbHelper.insertProduct(product);
    await _loadProducts();
  }

  Future<void> _updateProduct(Product updatedProduct) async {
    await _dbHelper.updateProduct(updatedProduct);
    await _loadProducts();
  }

  void _confirmDelete(String id, String productName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Apakah Anda yakin ingin menghapus "$productName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _dbHelper.deleteProduct(id);
              await _loadProducts();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Produk berhasil dihapus')),
              );
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      ProductListPage(
        products: _products,
        isLoading: _isLoading,
        onDelete: (id) {
          final product = _products.firstWhere((p) => p.id == id);
          _confirmDelete(id, product.name);
        },
        onEdit: (product) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductFormPage(
                product: product,
                onSubmit: _updateProduct,
              ),
            ),
          );
        },
      ),
      ProductFormPage(
        onSubmit: (newProduct) async {
          await _addProduct(newProduct);
          if (!mounted) return;
          setState(() {
            _currentIndex = 0; // Pindah ke tab List Product setelah tambah
          });
        },
      ),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2),
            label: 'List Produk',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box),
            label: 'Tambah Produk',
          ),
        ],
      ),
    );
  }
}