import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:product_app/main_page.dart';

class SplashPage extends StatefulWidget{
  String routeName = '/splash';
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  void initState(){

    super.initState();
  }
  @override
  void didChangeDependencies() {
    _delayToMain();
    super.didChangeDependencies();
  }

  _delayToMain(){
    Future.delayed(const Duration(seconds: 3), () {
     Navigator.pushReplacementNamed(context, MainPage().routeName);
    });
  }


  @override
  Widget build(BuildContext context) {
 return Scaffold(
   backgroundColor: Colors.white,
   body: Center(
     child:
     Image.network(
         width: 200,
         height: 200,
         fit: BoxFit.contain,
         "https://img.freepik.com/free-vector/bird-colorful-gradient-design-vector_343694-2506.jpg?semt=ais_hybrid&w=740&q=80"
     ),


   ),
 );
  }
}