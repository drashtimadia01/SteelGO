import 'package:flutter/material.dart';
import 'signup_screen.dart';
import 'products_screen.dart';

class LoginScreen extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('SteelGo')),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Welcome back', style: TextStyle(fontSize:26, fontWeight: FontWeight.bold)),
            SizedBox(height:16),
            TextField(controller: emailController, decoration: InputDecoration(labelText:'Email')),
            SizedBox(height:12),
            TextField(controller: passController, decoration: InputDecoration(labelText:'Password'), obscureText:true),
            SizedBox(height:20),
            ElevatedButton(
              onPressed: () { Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ProductsScreen())); },
              child: SizedBox(width:double.infinity, child: Center(child: Text('Login'))),
            ),
            TextButton(onPressed: (){ Navigator.push(context, MaterialPageRoute(builder: (_) => SignupScreen())); }, child: Text('Create account'))
          ],
        ),
      ),
    );
  }
}
