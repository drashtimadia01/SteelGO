import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';

class OrdersScreen extends StatefulWidget {
  @override
  _OrdersScreenState createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  Map<String,int> cart = {};
  List<Map<String,dynamic>> orders = [];

  @override
  void initState() {
    super.initState();
    _loadCart();
    _loadOrders();
  }

  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('cart') ?? '{}';
    setState(() { cart = Map<String,int>.from(json.decode(raw)); });
  }

  Future<void> _saveCart(Map<String,int> newCart) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('cart', json.encode(newCart));
    setState(() { cart = newCart; });
  }

  Future<void> _loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('orders') ?? '[]';
    setState(() { orders = List<Map<String,dynamic>>.from(json.decode(raw)); });
  }

  Future<void> _saveOrders() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('orders', json.encode(orders));
  }

  void _placeOrder() {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cart is empty')));
      return;
    }
    final id = Uuid().v4();
    final order = {'id': id, 'items': cart, 'status': 'Pending', 'date': DateTime.now().toIso8601String()};
    orders.insert(0, order);
    _saveOrders();
    _saveCart({});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order placed')));
    setState(() { cart = {}; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Orders')),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(children: [
          Expanded(child: orders.isEmpty ? Center(child: Text('No orders yet')) : ListView.builder(itemCount: orders.length, itemBuilder: (c,i){
            final o = orders[i];
            return Card(child: ListTile(title: Text('Order ${o['id'].toString().substring(0,8)}'), subtitle: Text('Status: ${o['status']}\\nDate: ${o['date']}')));
          })),
          Divider(),
          Text('Cart'),
          cart.isEmpty ? Text('Cart empty') : Column(children: cart.entries.map((e) => ListTile(title: Text('${e.key}'), trailing: Text('Qty: ${e.value}'))).toList()),
          SizedBox(height:12),
          ElevatedButton(onPressed: _placeOrder, child: Text('Place Order')),
        ],),
      ),
    );
  }
}
