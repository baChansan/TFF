import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'; //通知用

//通常のカウントダウンタイマーの構築
class NormalTimer extends StatefulWidget {
  final String title;
  final int focusM /*widgetは不変でないといけないためfinalをつけなきゃいけない*/;
  final int focusS;
  const NormalTimer({
    super.key,
    required this.title,
    required this.focusM,
    required this.focusS,
  });

  @override
  State<NormalTimer> createState() => _NormalTimer();
}

class _NormalTimer extends State<NormalTimer> {
  //カウントダウンタイマーを構築するための記述
  Timer? normalTimer;
  //総残り時間(仮の値)
  int timerCounter = 0;
  //残り時間の分表示と秒表示（仮の値）
  int minuteTime = 0;
  int secondTime = 0;
  //タイマーが動いている時をtrueとする
  bool timerRunning = false;
  //タイマーのスタートストップを行うボタンのアイコンを保存
  //IconData型として保存することで用いることができる
  IconData timerIcon = Icons.play_circle_fill;
  //通知を扱うためのクラスのインスタンス化
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  //通知表示のためのセットアップを実行する関数（非同期関数）
  Future<void> initNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings(
          'app_icon',
        ); //<-()内はアイコンのファイル名(app/src/main/res/drawableの中にアイコンの画像を保存)
    // 全プラットフォーム共通の初期化設定
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    // 初期化の実行
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  @override
  void initState() /*起動時に行う操作*/ {
    super.initState();
    timerCounter = widget.focusM * 60 + widget.focusS;
    //focusはfinalな変数で実行中に代入されないと値が決まらないので
    //起動前に値が代入されるからこの中で値を定義する
    //また'widget.'の形で変数にアクセスできる。
    minuteTime = timerCounter ~/ 60;
    secondTime = timerCounter % 60;
    initNotifications();
  }

  void showFinish() async {
    //通知内容の設定
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'channel_id',
          'channel_name',
          importance: Importance.max, //重要度をマックスにして通知が出てくるようにする
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    //focusOrRestが1なら右側を、そうでないなら左側を実行
    await flutterLocalNotificationsPlugin.show(
      0, // 通知ID
      "タイムアップ！！！", // タイトル
      "タイマーは０になりました", // 本文
      notificationDetails,
    );
  }

  //buildの中に関数を定義してしまうとsetStateで毎回関数が作られる(更新される)ので外に書く
  void startTimer() {
    //動いているタイマーをストップする
    if (timerRunning) {
      normalTimer?.cancel();
      setState(() => timerRunning = false);
      timerIcon = Icons.play_circle_fill;
    }
    //止まっているタイマーを動かす
    else {
      setState(() {
        timerRunning = true;
        timerIcon = Icons.pause_circle_filled;
      });
      normalTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          timerCounter--;
          minuteTime = timerCounter ~/ 60 /*~/は商を求める演算子*/;
          secondTime = timerCounter % 60;
          if (timerCounter <= 0) /*残り時間が０になったらタイマーを止める*/ {
            setState(() => timerRunning = false);
            normalTimer?.cancel();
            timerIcon = Icons.check_circle;
            showFinish();
          }
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: TextStyle(
            fontSize: 30,
            color: const Color.fromARGB(255, 1, 134, 94),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 203, 185, 252),
        toolbarHeight: 70,
      ),

      //中身
      body: Center(
        child: Column(
          children: [
            SizedBox(height: 130),
            //タイム
            Text(
              //表示する文字、toStringでint型を文字列に変換,padLeftはn桁で表示し0で埋める
              "${minuteTime.toString().padLeft(2, '0')}:${secondTime.toString().padLeft(2, '0')}",
              style: TextStyle(fontSize: 110, color: Colors.deepPurpleAccent),
            ),
            //
            SizedBox(height: 200),
            //ボタン
            IconButton(
              onPressed: () {
                //TODO:アイコンをタップすると時間がスタートするようにする
                if (timerCounter > 0) startTimer(); //タイマー関数を起動
              },
              icon: Icon(timerIcon, size: 150),
            ),
            //TODO:スタート/ストップアイコンの横にリセットするアイコンと機能を付ける
          ],
        ),
      ),
    );
  }
}
