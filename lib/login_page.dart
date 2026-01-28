import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:product_app/main_page.dart';
import 'package:product_app/services/user_service.dart';

class LoginPage extends StatefulWidget {
  String routeName='/login';

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _userNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _userservice = UserService();

  _login() async {
    String userName = _userNameController.text;
    String password = _passwordController.text;
    print("Data: ${userName} ${password}");
    var result = await _userservice.login(userName, password);
    if(result=="success"){
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
              content: Text("Login Sucessful"),
      ));
      Navigator.pushReplacementNamed(context,MainPage().routeName);
    }else{
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Login Failed"),
          ));
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 120),
              Container(
                alignment: Alignment.center,
                child: Text(
                  textAlign: TextAlign.center,
                  "Login",
                  style: TextStyle(fontSize: 45),
                ),
              ),
              SizedBox(height: 60),
              TextField(
                controller: _userNameController,
                style: TextStyle(fontSize: 20),
                decoration: InputDecoration(
                  prefixIcon:Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.person, size: 20),
                  ),
                  border: OutlineInputBorder(),
                  hintText: "Username",
                ),
              ),

              SizedBox(height: 20),
              TextField(
                obscureText: true,
                controller: _passwordController,
                style: TextStyle(fontSize: 20),
                decoration: InputDecoration(
                  prefixIcon:Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.password, size: 20),
                  ),
                  border: OutlineInputBorder(),
                  hintText: "Password",
                ),
              ),


              SizedBox(height: 20),
              InkWell(
                onTap: (){
                  _login();
                },
                child: Container(
                  alignment: Alignment.center,
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 15,),
                  decoration: BoxDecoration(
                    color: Colors.cyan,
                    borderRadius: BorderRadius.circular(10,)
                  ),
                  child: Text("Login",

                    style: TextStyle(fontSize: 20,color: Colors.white,fontWeight: FontWeight.bold,
                    ),

                  ),
                ),
              )

            ],
          ),
        ),
      ),
    );
  }
}