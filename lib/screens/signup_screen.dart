import 'package:flutter/material.dart';
import 'login_screen.dart';

class SignupScreen extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Create account')),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(children: [
          TextField(controller: emailController, decoration: InputDecoration(labelText:'Email')),
          SizedBox(height:8),
          TextField(controller: passController, decoration: InputDecoration(labelText:'Password'), obscureText:true),
          SizedBox(height:8),
          TextField(controller: confirmController, decoration: InputDecoration(labelText:'Confirm Password'), obscureText:true),
          SizedBox(height:16),
          ElevatedButton(onPressed: (){ Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen())); }, child: SizedBox(width:double.infinity, child: Center(child: Text('Sign up')))),
        ],),
      ),
    );
  }
}
