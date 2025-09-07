import 'package:flutter/material.dart';
import 'dart:async';

//フォーカスタイマー（集中する時間と休憩する時間を交互に）の構築
class FocusTimer extends StatefulWidget {
  final int focus /*widgetは不変でないといけないためfinalをつけなきゃいけない*/;
  final int rest;
  const FocusTimer({super.key, required this.focus, required this.rest});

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

  @override
  void initState() /*起動時に行う操作*/ {
    super.initState();
    timerCounter = widget.focus * 60;
    //focusはfinalな変数で実行中に代入されないと値が決まらないので
    //起動前に値が代入されるからこの中で値を定義する
    //また'widget.'の形で変数にアクセスできる。
    minuteTime = timerCounter ~/ 60;
    secondTime = timerCounter % 60;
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
            //focusタイマー終了後の処理
            if (focusOrRest == 1) {
              timerCounter = widget.rest * 60;
              timerName = "Rest Time...";
              timerNameColor = Colors.blue;
            }
            //restタイマー終了後の処理
            else if (focusOrRest == -1) {
              timerCounter = widget.focus * 60;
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "TimerPage",
          style: TextStyle(
            fontSize: 30,
            color: const Color.fromARGB(255, 1, 134, 94),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 203, 185, 252),
        toolbarHeight: 70,
      ),

      //中身
      body: Column(
        children: [
          //現在動いてるタイマーの名前を表示
          Padding(
            padding: const EdgeInsets.only(top: 50),
            child: Center(
              child: Text(
                timerName,
                style: TextStyle(fontSize: 30, color: timerNameColor),
              ),
            ),
          ),
          //タイム
          Padding(
            //paddingを用いてCenterウィジェット全体が上から'top'ピクセル分だけ下にずれて表示されるようにする
            padding: const EdgeInsets.only(top: 75),
            child: Center(
              child: Text(
                //表示する文字、toStringでint型を文字列に変換,padLeftはn桁で表示し0で埋める
                "${minuteTime.toString().padLeft(2, '0')}:${secondTime.toString().padLeft(2, '0')}",
                style: TextStyle(fontSize: 100, color: Colors.deepPurpleAccent),
              ),
            ),
          ),
          //ボタン
          Padding(
            //paddingを用いてCenterウィジェット全体が上から'top'ピクセル分だけ下にずれて表示されるようにする
            //ただし、おそらく上にあるウィジェットを除いた全体かと
            padding: const EdgeInsets.only(
              top: 200 /*500にしてたけど上にほかのウィジェットがある分値を減らす*/,
            ) /*-.only(top:...)で上だけ余白があく*/,
            child: Center(
              //時間をスタートさせるボタン
              child: IconButton(
                onPressed: () {
                  //アイコンをタップすると時間がスタートするようにする
                  if (timerCounter > 0) startTimer(); //タイマー関数を起動
                },
                icon: Icon(timerIcon, size: 140),
              ),
              //
            ),
          ),
        ],
      ),
    );
  }
}
