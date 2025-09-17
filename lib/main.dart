import 'package:flutter/material.dart';
import 'package:focus_timer/focus_rest.dart';
import 'package:focus_timer/normal_timer_set.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'; //通知用

//flutter pub add flutter_local_notificationsをインストール（通知機能のため）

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

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  //現在選択しているモードの値を保存(0はタイマー、1はフォーカスタイマー)
  int selectedMode = 0;
  //通知を扱うためのクラスのインスタンス化
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  //通知の許可の確認

  @override
  void initState() /*起動時に行う操作*/ {
    super.initState();
    //通知の許可の確認を行う（許可していなかった荒）
    flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  @override
  Widget build(BuildContext context) {
    //各モードの導入部分
    final List<Widget> TimerMode = <Widget>[
      //0,NormalTimer
      SizedBox(
        height: 500,
        child: ListView /*（スクロール可能な）リストの表示*/ (
          children: [
            //デフォルトのリスト
            NormalTimerSet(title: "25分", focus: 25).TimerSet(context),
            //短めのリスト
            NormalTimerSet(title: "10分", focus: 10).TimerSet(context),
            //テストのリスト
            NormalTimerSet(title: "1分", focus: 1).TimerSet(context),
          ],
        ),
      ),
      //1,FocusTimer
      SizedBox(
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
      //
    ];
    //アイコンがタップされたときの処理(selectedModeをコールバックで取得するindexに置き換え)
    void onTappedChange(int index) {
      setState(() {
        selectedMode = index;
      });
    }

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
      //中身(TimerModeの中身を選択されているものに表示する)
      body: Container(child: TimerMode[selectedMode]),

      //画面下の選択されたタブに応じて画面を切り替える
      //bottomNavigationBar
      bottomNavigationBar: BottomNavigationBar(
        //itemを以下のように必ずする
        items: const <BottomNavigationBarItem>[
          //画面下のリストについて記述
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Timer'),
          BottomNavigationBarItem(
            icon: Icon(Icons.hourglass_full),
            label: 'Focus Timer',
          ),
        ],
        currentIndex: selectedMode, //今現在アクティブなページ番号を指定
        onTap: onTappedChange,
      ),
    );
  }
}
