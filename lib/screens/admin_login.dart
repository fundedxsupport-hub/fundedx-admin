import 'package:flutter/material.dart';
import '../main.dart';

class AdminLoginScreen extends StatefulWidget {
  @override
  _AdminLoginScreenState createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {

  final emailController = TextEditingController();
  final passController = TextEditingController();

  void login() {
    if (emailController.text == "suncity@admin.com" &&
        passController.text == "123456") {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => AdminHome()),
      );

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Access Denied")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Container(
          width: 300,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Text("Admin Login",
                  style: TextStyle(color: Colors.white, fontSize: 24)),

              SizedBox(height: 20),

              TextField(
                controller: emailController,
                decoration: InputDecoration(
                    hintText: "Email",
                    filled: true,
                    fillColor: Colors.white),
              ),

              SizedBox(height: 10),

              TextField(
                controller: passController,
                obscureText: true,
                decoration: InputDecoration(
                    hintText: "Password",
                    filled: true,
                    fillColor: Colors.white),
              ),

              SizedBox(height: 20),

              ElevatedButton(
                onPressed: login,
                child: Text("Login"),
              )
            ],
          ),
        ),
      ),
    );
  }
}