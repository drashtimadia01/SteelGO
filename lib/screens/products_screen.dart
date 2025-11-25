import 'package:flutter/material.dart';
import 'create_bill_screen.dart';
import 'orders_screen.dart';
import 'bill_history_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ProductsScreen extends StatefulWidget {
  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Map<String, dynamic>> products = [
    {
      'id': 'p1',
      'name': 'Steel Rebar 10mm',
      'stock': 150,
      'price': 850,
      'img':
      'https://images.unsplash.com/photo-1581093588401-0d2b1e2c3f0c?auto=format&fit=crop&w=800&q=60'
    },
    {
      'id': 'p2',
      'name': 'Steel Rebar 12mm',
      'stock': 200,
      'price': 900,
      'img':
      'https://images.unsplash.com/photo-1581092335329-2f0e8b3e1c6f?auto=format&fit=crop&w=800&q=60'
    },
    {
      'id': 'p3',
      'name': 'Steel Plate 5mm',
      'stock': 80,
      'price': 950,
      'img':
      'https://images.unsplash.com/photo-1546075162-3f1b6dbd2b5b?auto=format&fit=crop&w=800&q=60'
    },
    {
      'id': 'p4',
      'name': 'Copper Coil',
      'stock': 60,
      'price': 1250,
      'img':
      'https://images.unsplash.com/photo-1582719478179-6d0a9b6e7a0b?auto=format&fit=crop&w=800&q=60'
    },
    {
      'id': 'p5',
      'name': 'Aluminum Sheet',
      'stock': 120,
      'price': 220,
      'img':
      'https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=800&q=60'
    },
  ];

  Map<String, int> cart = {};

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('cart') ?? '{}';
    setState(() {
      cart = Map<String, int>.from(json.decode(raw));
    });
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('cart', json.encode(cart));
  }

  void _addToCart(String id) {
    setState(() {
      cart[id] = (cart[id] ?? 0) + 1;
    });
    _saveCart();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Added to cart')));
  }

  void _openOrders() {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => OrdersScreen()));
  }

  void _openBillHistory() {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => BillHistoryScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('Products'),
          actions: [
            IconButton(icon: Icon(Icons.receipt_long), onPressed: _openOrders),
            IconButton(icon: Icon(Icons.history), onPressed: _openBillHistory),
          ],
        ),
        body: Padding(
          padding: EdgeInsets.all(12),
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.78,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: products.length,
            itemBuilder: (context, idx) {
              final p = products[idx];
              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 3,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius:
                        BorderRadius.vertical(top: Radius.circular(12)),
                        child: Image.network(
                          p['img'],
                          height: 110,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(12),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p['name'],
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              SizedBox(height: 6),
                              Text('Stock: ${p['stock']} units',
                                  style: TextStyle(color: Colors.grey)),
                              SizedBox(height: 10),
                              Text('₹${p['price']}/unit',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700)),
                              SizedBox(height: 8),
                              Row(children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _addToCart(p['id']),
                                    child: Text('Add to Cart'),
                                  ),
                                ),
                                SizedBox(width: 8),
                                IconButton(
                                  icon: Icon(Icons.edit),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            CreateBillScreen(
                                              product: p['name'],
                                              rate:
                                              (p['price'] as num).toDouble(),
                                            ),
                                      ),
                                    );
                                  },
                                )
                              ])
                            ]),
                      )
                    ]),
              );
            },
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
            onPressed: _openOrders,
            icon: Icon(Icons.shopping_cart),
            label: Text(
              'Cart (${cart.values.fold<int>(0, (int a, int b) => a + b)})',
            )
        )
    );
  }
}
