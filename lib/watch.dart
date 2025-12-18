import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; //SystemChromeを使うために必要
import 'package:focus_timer/alarm_list.dart';
import 'package:focus_timer/make_watch.dart';
import 'package:wakelock_plus/wakelock_plus.dart'; //画面がスリープにならないようにするために使用
import 'package:flutter_tts/flutter_tts.dart'; // 音声読み上げのために使用
import 'package:audioplayers/audioplayers.dart'; //音声データを再生するために使用
import 'package:google_fonts/google_fonts.dart';

//通常のカウントダウンタイマーの構築
class Watch extends StatefulWidget {
  final String title;
  final bool alarm_check;
  final int? alarm_hour;
  final int? alarm_minute;
  final AlarmList? alarm;
  final bool snooze_check;
  final int? snooze_minute;

  const Watch({
    super.key,
    required this.title,
    required this.alarm_check,
    this.alarm_hour,
    this.alarm_minute,
    this.alarm,
    required this.snooze_check,
    this.snooze_minute,
  }) : //assertは開発中に条件式について確認をしてバグを修正できるようにする。リリーズの時はすべて無視される
       //assert(条件式, '条件がfalseだった場合に表示するメッセージ');
       // ルール1: もしアラームがONなら、時と分は必須
       assert(
         !alarm_check ||
             (alarm_hour != null && alarm_minute != null && alarm != null),
         'alarm_checkがtrueの場合、alarm_hourとalarm_minuteは必須です。',
       ),
       // ルール2: もしスヌーズがONなら、スヌーズ分は必須
       assert(
         !snooze_check || (snooze_minute != null),
         'snooze_checkがtrueの場合、snooze_minuteは必須です。',
       ),
       // ルール3 (推奨): スヌーズがONなら、アラームもONでなければならない
       assert(
         !snooze_check || alarm_check,
         'スヌーズをONにするには、アラーム（alarm_check）もONにする必要があります。',
       );

  Watch.toMake(MakeWatch w, {Key? key})
    : this(
        key: key,
        title: w.title,
        alarm_check: w.alarm_check,
        alarm_hour: w.alarm_hour,
        alarm_minute: w.alarm_minute,
        alarm: w.alarm,
        snooze_check: w.snooze_check,
        snooze_minute: w.snooze_minute,
      );

  @override
  State<Watch> createState() => _Watch();
}

class _Watch extends State<Watch> with WidgetsBindingObserver {
  //ユーザの地域の時刻を取得
  String hour = "";
  String minute = "";
  String second = "";
  //アラームの時刻とスヌーズの感覚の時間を取得
  late int alarm_hour;
  late int alarm_minute;
  late AlarmList alarm;
  late int snooze_minute;
  //バックグラウンドから帰ってきたときにスヌーズを適切に更新するのに用いる(スヌーズによるアラーム実行の日付を保存)
  late DateTime alarmDate;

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
  bool alarmStartCheck = false; //その時間でアラームが作動したときにtrue
  void startWatch() {
    watchTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      getTime();
      int h = int.parse(hour);
      int m = int.parse(minute);
      int s = int.parse(second);
      if (widget.alarm_check) alarmStart(h, m, s);
    });
  }

  @override
  //アプリが開かれているか、閉じているか、戻ってきたかを監視しその動きに応じて処理を行う
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (widget.snooze_check) {
        timeAdd(widget.snooze_minute!);
      }
    } else if (state == AppLifecycleState.paused) {
      // アプリが「一時停止」した（バックグラウンドに行った）とき
      //特に指定する処理はない
    }
  }

  // TTSの初期設定 (言語など)
  final FlutterTts readWatch = FlutterTts(); // TTSのインスタンス

  // TTSの初期設定 (言語など)
  Future<void> initReadWatch() async {
    await readWatch.setLanguage("ja-JP"); // 日本語に設定
    await readWatch.setSpeechRate(0.4); // 読み上げ速度 (0.0〜1.0)
    await readWatch.setPitch(1.0); // 声の高さ (0.5〜2.0)
  }

  //スヌーズでアラームの時間を進めるときに使う(trueなら進める)
  void timeAdd(int minute) {
    bool checkLoop() {
      DateTime now = DateTime.now();
      //時刻を0:00:00にしてくれる
      DateTime nowDate = DateUtils.dateOnly(now);
      alarmDate = DateUtils.dateOnly(alarmDate);
      //アラームを鳴らす日付が現在の日付よりも前の時
      if (alarmDate.isBefore(nowDate)) {
        return true;
      } else if (alarmDate.isAfter(nowDate)) {
        return false;
        //アラームの日付と現在の日付が同じの時
      } else {
        //"-時"だけを見たとき、現在の時刻がすでにアラームを鳴らす時刻を過ぎているとき
        if (now.hour > alarm_hour) {
          return true;
          //アラームと現在の"-時"が同じの時
        } else if (now.hour == alarm_hour) {
          if (now.minute >= alarm_minute) {
            return true;
          }
        }
      }
      return false;
    }

    setState(() {
      while (checkLoop()) {
        alarm_minute += minute;
        if (alarm_minute >= 60) {
          alarm_minute -= 60;
          alarm_hour += 1;
          //スヌーズが日付をまたいだ時
          if (alarm_hour == 24) {
            alarm_hour = 0;
            alarmDate = alarmDate.add(const Duration(days: 1));
          }
        }
      }
    });
  }

  //時間になったときに音声を読み上げる
  Future<void> alarmStart(int hour, int minute, int second) async {
    int readTime = 2; //読み上げの繰り返す回数

    void alarmOn() async {
      final AudioPlayer playAlarm = AudioPlayer();
      //音源を設定
      await playAlarm.setSource(AssetSource(alarm.path));
      //上記の音の長さを取得
      Duration? alarmDuration = await playAlarm.getDuration();
      Duration waitTime = alarmDuration ?? const Duration(milliseconds: 2700);
      if (widget.snooze_check) timeAdd(snooze_minute);
      String readWord = "$hourじ,$minute分になりました";
      await playAlarm.play(AssetSource(alarm.path));
      //指定した時間待つ
      await Future.delayed(waitTime);
      playAlarm.dispose();
      //awaitが音声の読み終わるまでしっかり待ってくれるようにする
      await readWatch.awaitSpeakCompletion(true);
      for (int i = 0; i < readTime; i++) {
        await readWatch.speak(readWord);
      }
      //元に戻す
      await readWatch.awaitSpeakCompletion(false);
    }

    if (hour == alarm_hour && minute == alarm_minute) {
      if (alarmStartCheck == false) {
        alarmStartCheck = true;
        alarmOn();
      }
    } else {
      alarmStartCheck = false;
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
    //バックグラウンドでアラームの時間を迎えてしまったときに適切にスヌーズの時間を合わせるのに用いる
    alarmDate = DateTime.now();
    if (widget.alarm_check) {
      alarm_hour = widget.alarm_hour!; //変数!でnullチェックを行う
      alarm_minute = widget.alarm_minute!;
      alarm = widget.alarm!;
      if (widget.snooze_check) {
        snooze_minute = widget.snooze_minute!;
      }
      if ((alarmDate.hour > alarm_hour) ||
          (alarmDate.hour == alarm_hour && alarmDate.minute > alarm_minute)) {
        //このままだとアラームの日付に相違が生まれる可能性があるので日付をまたぐ場合makingDateを１日ずらす
        alarmDate = alarmDate.add(const Duration(days: 1));
      }
    }

    WidgetsBinding.instance.addObserver(this);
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
    WidgetsBinding.instance.removeObserver(this);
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
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(top: screenHeight / 8),
              child: Transform.scale /*ウィジェットのスケールを変更する*/ (
                scaleY: 1.45,
                alignment: Alignment.bottomCenter,
                child: Text(
                  "$hour:$minute:$second",
                  style: GoogleFonts.mPlusRounded1c(
                    fontSize: screenWidth / 5,
                    fontWeight: FontWeight.bold,
                  ),
                  //TextStyle(fontSize: screenWidth / 4),
                ),
              ),
            ),
            if (widget.alarm_check)
              // Alignを使って、Stack内での位置を調整
              Align(
                alignment: Alignment.bottomCenter, // Stackの中央下部に配置
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 30.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.alarm),
                      Text(
                        " $alarm_hour:${alarm_minute.toString().padLeft(2, '0')}",
                        style: TextStyle(fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
