import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'; //通知用
import 'package:focus_timer/alarm_list.dart';
import 'package:focus_timer/focus_rest.dart';
import 'package:wakelock_plus/wakelock_plus.dart'; //画面がスリープにならないようにするために使用
import 'package:audioplayers/audioplayers.dart'; //音声データを再生するために使用

//JSON->データをテキスト形式で表現する方法

//フォーカスタイマー（集中する時間と休憩する時間を交互に）の構築
//TODO:作業中と休憩中をバナーに常に出せるようにしてみる
class FocusTimer extends StatefulWidget {
  final String title;
  final int focusM /*widgetは不変でないといけないためfinalをつけなきゃいけない*/;
  final int focusS;
  final int restM;
  final int restS; //Mは分、Sは秒
  final bool notification;
  final AlarmList focusalarm;
  final AlarmList restalarm;
  const FocusTimer({
    super.key,
    required this.title,
    required this.focusM,
    required this.focusS,
    required this.restM,
    required this.restS,
    required this.notification,
    required this.focusalarm,
    required this.restalarm,
  });

  FocusTimer.toMake(FocusRest f)
    : title = f.title,
      focusM = f.focusM,
      focusS = f.focusS,
      restM = f.restM,
      restS = f.restS,
      notification = f.notification,
      focusalarm = f.focusalarm,
      restalarm = f.focusalarm;

  @override
  State<FocusTimer> createState() => _FocusTimer();
}

class _FocusTimer extends State<FocusTimer> {
  //カウントダウンタイマーを構築するための記述
  Timer? focusTimer;
  Timer? restTimer;
  //総残り時間(仮の値)
  int timerCounter = 0;
  //残り時間の分表示と秒表示（仮の値）
  int minuteTime = 0;
  int secondTime = 0;
  //タイマーが動いている時をtrueとする
  bool timerRunning = false;
  //1はfocusタイマー、-1はrestタイマーが動いている
  int focusOrRest = 1;
  //どちらのタイマーが動いているかを表示(focusタイマーは赤、restタイマーは青)
  String timerName = "Focus Time!!!";
  Color timerNameColor = const Color.fromARGB(255, 241, 97, 0);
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
    //画面の電源が勝手に落ちないようにする
    WakelockPlus.toggle(enable: true);
  }

  @override
  void dispose() {
    focusTimer?.cancel();
    restTimer?.cancel();
    WakelockPlus.toggle(enable: false);
    alarmStop();
    super.dispose();
  }

  //アラームをならす
  final AudioPlayer audio = AudioPlayer();
  void focusAlarmStart() async {
    //音声を繰り返しなるようにする
    await audio.setReleaseMode(ReleaseMode.loop);
    await audio.play(AssetSource(widget.focusalarm.path));
    //1分なり続けたら勝手に止めるようにする
    Future.delayed(const Duration(minutes: 1), () async {
      alarmStop();
    });
  }

  void restAlarmStart() async {
    //音声を繰り返しなるようにする
    await audio.setReleaseMode(ReleaseMode.loop);
    await audio.play(AssetSource(widget.restalarm.path));
    //1分なり続けたら勝手に止めるようにする
    Future.delayed(const Duration(minutes: 1), () async {
      alarmStop();
    });
  }

  //何らかの操作でアラームを止めるときに使用（関数化することでリピート機能をオフにする操作を使えるようにする）
  void alarmStop() async {
    await audio.stop();
    await audio.setReleaseMode(ReleaseMode.stop);
  }

  //通知を表示するための設定
  void showFinish() async {
    //通知内容の設定
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'focus_Timer_channel',
          'channel_name',
          importance: Importance.max, //重要度をマックスにして通知が出てくるようにする
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    //focusOrRestが1なら右側を、そうでないなら左側を実行
    final String title = focusOrRest == 1 ? '作業終了！' : '休憩終了！';
    final String body = focusOrRest == 1 ? '休憩たーいむ。' : '作業はじめ！！！';
    await flutterLocalNotificationsPlugin.show(
      1, // 通知ID
      title, // タイトル
      body, // 本文
      notificationDetails,
    );
  }

  //buildの中に関数を定義してしまうとsetStateで毎回関数が作られる(更新される)ので外に書く
  void startTimer() {
    //動いているタイマーをストップする
    if (timerRunning) {
      focusTimer?.cancel(); //タイマーを止める
      setState(() => timerRunning = false);
      timerIcon = Icons.play_circle_fill;
    }
    //止まっているタイマーを動かす
    else {
      setState(() {
        timerRunning = true;
        timerIcon = Icons.pause_circle_filled;
      });
      focusTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          timerCounter--;
          minuteTime = timerCounter ~/ 60 /*~/は商を求める演算子*/;
          secondTime = timerCounter % 60;
          //残り時間が０になった時の処理（タイマーの切り替え）
          if (timerCounter < 0) {
            //通知の表示
            if (widget.notification) showFinish();
            //focusタイマー終了後の処理
            if (focusOrRest == 1) {
              alarmStop(); //もし間隔が短すぎて音が鳴っていたら止める
              focusAlarmStart();
              timerCounter = widget.restM * 60 + widget.restS;
              timerName = "Rest Time...";
              timerNameColor = Colors.blue;
            }
            //restタイマー終了後の処理
            else if (focusOrRest == -1) {
              alarmStop(); //もし間隔が短すぎて音が鳴っていたら止める
              restAlarmStart();
              timerCounter = widget.focusM * 60 + widget.focusS;
              timerName = "Focus Time!!!";
              timerNameColor = const Color.fromARGB(255, 241, 97, 0);
            }
            focusOrRest *= -1; //タイマーの情報の切り替え
            minuteTime = timerCounter ~/ 60;
            secondTime = timerCounter % 60;
          }
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    //画面の横幅
    final screenWidth = MediaQuery.of(context).size.width;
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
      //Alignによって画面の指定した割合にあった位置に配置する(-1,-1が左上)
      //Containerの以下の記述でその対象を画面全体にする
      body: Container(
        height: double.infinity,
        width: double.infinity,
        child: Stack(
          children: [
            //現在動いてるタイマーの名前を表示
            Align(
              alignment: const Alignment(-0.0, -0.75),
              child: Text(
                timerName,
                style: TextStyle(
                  fontSize: screenWidth / 16,
                  color: timerNameColor,
                ),
              ),
            ),
            //タイム
            Align(
              alignment: const Alignment(0, -0.5),
              child: Text(
                //表示する文字、toStringでint型を文字列に変換,padLeftはn桁で表示し0で埋める
                "${minuteTime.toString().padLeft(2, '0')}:${secondTime.toString().padLeft(2, '0')}",
                style: TextStyle(
                  fontSize: screenWidth / 3.5,
                  color: Colors.deepPurpleAccent,
                ),
              ),
            ),
            //ボタン
            Align(
              alignment: Alignment(0, 0.5),
              child: IconButton(
                onPressed: () {
                  //アイコンをタップすると時間がスタートするようにする
                  startTimer(); //タイマー関数を起動
                },
                icon: Icon(timerIcon, size: screenWidth / 3.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
