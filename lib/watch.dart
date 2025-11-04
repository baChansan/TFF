import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; //SystemChromeを使うために必要
import 'package:wakelock_plus/wakelock_plus.dart'; //画面がスリープにならないようにするために使用
import 'package:flutter_tts/flutter_tts.dart'; // 音声読み上げのために使用

//通常のカウントダウンタイマーの構築
class Watch extends StatefulWidget {
  final String title;
  final int alarm_hour;
  final int alarm_minute;

  const Watch({
    super.key,
    required this.title,
    required this.alarm_hour,
    required this.alarm_minute,
  });

  @override
  State<Watch> createState() => _Watch();
}

class _Watch extends State<Watch> {
  //ユーザの地域の時刻を取得
  String hour = "";
  String minute = "";
  String second = "";

  //時刻を更新
  void getTime() {
    setState(() {
      DateTime localTime = DateTime.now();
      hour = localTime.hour.toString().padLeft(2, '0');
      minute = localTime.minute.toString().padLeft(2, '0');
      second = localTime.second.toString().padLeft(2, '0');
    });
  }

  Timer? watchTimer;
  void startWatch() {
    watchTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      getTime();
      int h = int.parse(hour);
      int m = int.parse(minute);
      int s = int.parse(second);
      alarmStart(h, m, s);
    });
  }

  // TTSの初期設定 (言語など)
  final FlutterTts readWatch = FlutterTts(); // TTSのインスタンス

  // TTSの初期設定 (言語など)
  Future<void> initReadWatch() async {
    await readWatch.setLanguage("ja-JP"); // 日本語に設定
    await readWatch.setSpeechRate(0.4); // 読み上げ速度 (0.0〜1.0)
    await readWatch.setPitch(1.0); // 声の高さ (0.5〜2.0)
  }

  //時間になったときに音声を読み上げる
  void alarmStart(int hour, int minute, int second) {
    int s = 0; //秒まで

    if (hour == widget.alarm_hour &&
        minute == widget.alarm_minute &&
        second == s) {
      String readWord = "$hourじ,$minuteふんになりました";
      readWatch.speak(readWord);
    }
  }

  @override
  void initState() /*起動時に行う操作*/ {
    super.initState();
    //フルスクリーンモードにする
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    startWatch();
    //画面の電源が勝手に落ちないようにする
    WakelockPlus.toggle(enable: true);
    //読み上げ音声の初期設定
    initReadWatch();
  }

  @override
  void dispose() {
    watchTimer?.cancel();
    //フルスクリーンモードを解除する
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    //画面を立て向きに戻す
    WidgetsFlutterBinding.ensureInitialized();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp, // 縦向き（通常）
    ]);
    //画面が勝手に落ちないようにしていたのを無効にする
    WakelockPlus.toggle(enable: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //画面を横向きにする--------------------------------------------------
    // ウィジェットバインディングが初期化されるのを確実にする
    WidgetsFlutterBinding.ensureInitialized();

    // 画面の向きを横向きのみに固定
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft, // 左向きに固定
      DeviceOrientation.landscapeRight, // 右向きに固定
    ]);
    //------------------------------------------------------------------
    //スマホ画面の幅を取得
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: Center(
        child: Text(
          "$hour:$minute:$second",
          style: TextStyle(fontSize: screenWidth / 4),
        ),
      ),
    );
  }
}
