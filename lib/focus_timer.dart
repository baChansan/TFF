import 'package:flutter/material.dart';

class FocusTimer extends StatefulWidget {
  final int focus /*widgetは不変でないといけないためfinalをつけなきゃいけない*/;
  final int rest;
  const FocusTimer({super.key, required this.focus, required this.rest});

  @override
  State<FocusTimer> createState() => _FocusTimer();
}

class _FocusTimer extends State<FocusTimer> {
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
      body: Container(
        child: Padding(
          //paddingを用いてCenterウィジェット全体が上から300ピクセル分だけ下にずれて表示されるようにする
          padding: const EdgeInsets.only(top: 380) /*-.only(top:...)で上だけ余白があく*/,
          child: Center(
            //時間をスタートさせるボタン
            child: IconButton(
              onPressed: () {
                //TODO:アイコンをタップすると時間がスタートするようにする
              },
              icon: Icon(Icons.play_circle, size: 130),
            ),
            //
          ),
        ),
      ),
    );
  }
}
