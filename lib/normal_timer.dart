import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'; //通知用
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz; //タイムゾーン
import 'package:timezone/timezone.dart' as tz; //時間の計算を行う
import 'package:focus_timer/alarm_list.dart';
import 'package:wakelock_plus/wakelock_plus.dart'; //画面がスリープにならないようにするために使用
import 'package:audioplayers/audioplayers.dart'; //音声データを再生するために使用

//通常のカウントダウンタイマーの構築
class NormalTimer extends StatefulWidget {
  final String title;
  final int focusH;
  final int focusM /*widgetは不変でないといけないためfinalをつけなきゃいけない*/;
  final int focusS;
  final bool notification;
  final AlarmList alarm;
  const NormalTimer({
    super.key,
    required this.title,
    required this.focusH,
    required this.focusM,
    required this.focusS,
    required this.notification,
    required this.alarm,
  });

  @override
  State<NormalTimer> createState() => _NormalTimer();
}

class _NormalTimer extends State<NormalTimer> with WidgetsBindingObserver {
  //カウントダウンタイマーを構築するための記述
  Timer? normalTimer;
  //タイマーが終了する予定時刻を保存
  DateTime? endTime;
  //総残り時間(仮の値)
  int timerCounter = 0;
  //残り時間の分表示と秒表示（仮の値）
  int hourTime = 0;
  int minuteTime = 0;
  int secondTime = 0;
  //タイマーが動いている時をtrueとする
  bool timerRunning = false;
  //タイマーのスタートストップを行うボタンのアイコンを保存
  //IconData型として保存することで用いることができる
  IconData timerIcon = Icons.play_circle_fill;
  //アラームをならす
  AudioPlayer audio = AudioPlayer();
  //通知を扱うためのクラスのインスタンス化
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  //通知表示のためのセットアップを実行する関数（非同期関数）
  Future<void> initNotifications() async {
    //タイムゾーンの初期化
    tz.initializeTimeZones();
    //そのスマホの地域を取得
    final timeZoneName = await FlutterTimezone.getLocalTimezone();
    try {
      tz.setLocalLocation(tz.getLocation(timeZoneName.identifier));
    } catch (e) {
      print("タイムゾーンの取得に失敗しました");
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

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
    timerCounter = widget.focusH * 3600 + widget.focusM * 60 + widget.focusS;
    //focusはfinalな変数で実行中に代入されないと値が決まらないので
    //起動前に値が代入されるからこの中で値を定義する
    //また'widget.'の形で変数にアクセスできる。
    hourTime = timerCounter ~/ 3600;
    minuteTime = timerCounter % 3600 ~/ 60;
    secondTime = timerCounter % 60;
    WakelockPlus.toggle(enable: true);
    initNotifications();
    // ライフサイクルの監視を開始
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    normalTimer?.cancel();
    WakelockPlus.toggle(enable: false);
    //画面から離れるときに音を止める
    alarmStop();
    // 監視を終了
    WidgetsBinding.instance.removeObserver(this);
    cancelNotification();
    super.dispose();
  }

  @override
  //アプリが開かれているか、閉じているか、戻ってきたかを監視しその動きに応じて処理を行う
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      //アプリが「再開」された（画面に戻ってきた）とき
      changeTime();
    } else if (state == AppLifecycleState.paused) {
      // アプリが「一時停止」した（バックグラウンドに行った）とき
      //特に指定する処理はない
    }
  }

  void alarmStart() async {
    try {
      await audio.play(AssetSource(widget.alarm.path));
      //音声を繰り返しなるようにする
      await audio.setReleaseMode(ReleaseMode.loop);

      //1分なり続けたら勝手に止めるようにする
      Future.delayed(const Duration(minutes: 1), () async {
        alarmStop();
      });
    } catch (e) {
      print("うまく音声を取得できませんでした、スルーします");
    }
  }

  //何らかの操作でアラームを止めるときに使用（関数化することでリピート機能をオフにする操作を使えるようにする）
  void alarmStop() async {
    try {
      //音声を再生しているとき
      if (audio.state == PlayerState.playing ||
          audio.state == PlayerState.paused) {
        await audio.stop();
      }
      await audio.setReleaseMode(ReleaseMode.stop);
    } catch (e) {
      print("アラームエラー、スルーしてよい");
      audio = AudioPlayer(); // 新しく作り直す
    }
  }

  //タイマーを開始する前に実行をして、通知の予約を行い、時間になったら通知する
  void showFinish() async {
    // 終了時刻を計算
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local); //現在時刻の取得
    //取得した時刻+timerCounterとして、その時刻を保存
    final tz.TZDateTime scheduledDate = now.add(
      Duration(seconds: timerCounter),
    );
    //通知内容の設定
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'normal_timer_channel',
          'channel_name',
          importance: Importance.max, //重要度をマックスにして通知が出てくるようにする
          playSound: true,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      "タイムアップ！！！",
      "タイマーは０になりました",
      scheduledDate,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );

    print("=== 予約確認スタート ===");
    // 現在予約されている通知リストを取得
    final List<PendingNotificationRequest> pendingNotifications =
        await flutterLocalNotificationsPlugin.pendingNotificationRequests();

    print("予約数: ${pendingNotifications.length} 件");
    print("終了時刻:$scheduledDate、tz.local:${tz.local}");
    if (pendingNotifications.isEmpty) {
      print("❌ 失敗: 予約リストが空です！権限エラーの可能性大。");
    } else {
      for (var notification in pendingNotifications) {
        print(
          "✅ 成功: ID=${notification.id}, Title=${notification.title} が予約されています。",
        );
      }
    }
    print("=======================");
  }

  //タイマーを止めたときに予約した時刻をキャンセルして誤って通知が鳴らないようにする
  Future<void> cancelNotification() async {
    // IDを指定してキャンセル (予約時と同じID: 0 を使う)
    await flutterLocalNotificationsPlugin.cancel(0);
    print("通知の予約はきゃんせるされました");
  }

  //buildの中に関数を定義してしまうとsetStateで毎回関数が作られる(更新される)ので外に書く
  void startTimer() async {
    endTime = DateTime.now().add(Duration(seconds: timerCounter));

    //動いているタイマーをストップする
    if (timerRunning) {
      normalTimer?.cancel();
      setState(() => timerRunning = false);
      timerIcon = Icons.play_circle_fill;
      //通知の予約のキャンセル
      if (widget.notification) {
        cancelNotification();
      }
    }
    //止まっているタイマーを動かす
    else {
      //通知の予約
      if (widget.notification) {
        showFinish();

        print("showFiniishを実行");
      }
      setState(() {
        timerRunning = true;
        timerIcon = Icons.pause_circle_filled;
      });
      normalTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          changeTime();
          hourTime = timerCounter ~/ 3600;
          minuteTime = timerCounter % 3600 ~/ 60 /*~/は商を求める演算子*/;
          secondTime = timerCounter % 60;
          if (timerCounter == 0) /*残り時間が０になったらタイマーを止め,音や通知を鳴らす*/ {
            setState(() => timerRunning = false);
            normalTimer?.cancel();
            timerIcon = Icons.check_circle;
            //アラームを鳴らす
            alarmStart();
          }
        });
      });
    }
  }

  //現在時刻と終了時刻の差によって時間を更新する
  void changeTime() {
    if (endTime == null) return;
    final now = DateTime.now(); //現在時刻を取得
    //小数点以下を切り上げて正確にする
    timerCounter = (endTime!.difference(now).inMilliseconds / 1000).ceil();
    if (timerCounter < 0) /*残り時間が０になったらタイマーを止め,音や通知を鳴らす*/ {
      normalTimer?.cancel();
      setState(() {
        hourTime = 0;
        minuteTime = 0;
        secondTime = 0;
        timerIcon = Icons.check_circle;
      });
    }
  }

  //タイマーをリセットする関数
  void resetTimer() {
    setState(() {
      if (timerRunning) normalTimer?.cancel(); //タイマーが動いていたら関数を止める
      timerRunning = false;
      timerCounter = widget.focusH * 3600 + widget.focusM * 60 + widget.focusS;
      hourTime = timerCounter ~/ 3600;
      minuteTime = timerCounter % 3600 ~/ 60;
      secondTime = timerCounter % 60;
      timerIcon = Icons.play_circle_fill;
    });
    //通知の予約のキャンセル
    if (widget.notification) {
      cancelNotification();
    }
    //アラームをリセットするときに音が鳴っていたら止める
    alarmStop();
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
      body: Container(
        height: double.infinity,
        width: double.infinity,
        child: Stack(
          children: [
            //タイム
            Align(
              alignment: Alignment(0, -0.45),
              child: Text(
                //表示する文字、toStringでint型を文字列に変換,padLeftはn桁で表示し0で埋める
                "${hourTime..toString().padLeft(2, '0')}:${minuteTime.toString().padLeft(2, '0')}:${secondTime.toString().padLeft(2, '0')}",
                style: TextStyle(
                  fontSize: screenWidth / 4,
                  color: Colors.deepPurpleAccent,
                ),
              ),
            ),
            //
            //ボタン
            Align(
              alignment: Alignment(0, 0.65),
              child: IconButton(
                onPressed: () {
                  if (timerCounter > 0) {
                    startTimer(); //タイマー関数を起動
                  } else {
                    alarmStop(); //タイマーが0になっているとき、音が鳴るのでそれをタップで止める
                  }
                },
                icon: Icon(timerIcon, size: screenWidth / 3.5),
              ),
            ),
            //タイマーの時間をリセットする
            Align(
              alignment: Alignment(0.7, 0.65 - (1 / 21)),
              child: IconButton(
                onPressed: () {
                  resetTimer();
                },
                icon: Icon(Icons.refresh, size: screenWidth / 7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
