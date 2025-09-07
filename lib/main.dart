import 'package:flutter/material.dart';
import 'package:focus_timer/focus_rest.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'メニュー',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  get focusrest => null;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //画面上部の部分
      appBar: AppBar(
        title: Text(
          "home",
          style: TextStyle(
            fontSize: 30,
            color: const Color.fromARGB(255, 1, 134, 94),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 203, 185, 252),
        toolbarHeight: 70 /*AppBarの部分の大きさを変えることができる(デフォルトで56)*/,
      ),
      //
      //中身
      body: SizedBox(
        height: 500,
        child: ListView /*（スクロール可能な）リストの表示*/ (
          children: [
            //デフォルトのリスト
            FocusRest(title: "デフォルト", focus: 25, rest: 5).TimerSet(context),
            //短めのリスト
            FocusRest(title: "短め", focus: 10, rest: 3).TimerSet(context),
            //テストのリスト
            FocusRest(title: "テスト", focus: 2, rest: 1).TimerSet(context),
          ],
        ),
      ),
    );
  }
}
