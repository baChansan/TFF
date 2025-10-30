import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; //SystemChromeを使うために必要
import 'package:wakelock_plus/wakelock_plus.dart'; //画面がスリープにならないようにするために使用

//通常のカウントダウンタイマーの構築
class Watch extends StatefulWidget {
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
    });
  }

  @override
  void initState() /*起動時に行う操作*/ {
    super.initState();
    //フルスクリーンモードにする
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    startWatch();
    //画面の電源が勝手に落ちないようにする
    WakelockPlus.toggle(enable: true);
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
