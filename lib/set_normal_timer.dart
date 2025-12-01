import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'make_normal_timer.dart';
import 'alarm_list.dart';
//タイマーを設定できるようにする

class SetNormalTimer extends StatefulWidget {
  final String t;
  final int h;
  final int m;
  final int s;
  final bool notification; //通知をオンにするかどうか
  final AlarmList alarm; //アラーム音
  const SetNormalTimer({
    super.key,
    this.t = "",
    this.h = 0,
    this.m = 0,
    this.s = 0,
    this.notification = false,
    this.alarm = const AlarmList(name: "とびたち", path: "alarm/alarm1.mp3"),
  });
  const SetNormalTimer.chengeSet({
    super.key,
    required this.t,
    required this.h,
    required this.m,
    required this.s,
    required this.notification,
    required this.alarm,
  });

  @override
  State<SetNormalTimer> createState() => _SetNormalTimer();
}

class _SetNormalTimer extends State<SetNormalTimer> {
  // コントローラーを使い入力を管理する
  late final TextEditingController titleController;

  late int hour;
  late int minute;
  late int second;
  late bool notification;
  late AlarmList alarm;

  @override
  void initState() {
    super.initState();
    hour = widget.h;
    minute = widget.m;
    second = widget.s;
    notification = widget.notification;
    alarm = widget.alarm;
    titleController = TextEditingController(text: widget.t);
  }

  @override
  // ウィジェットが破棄されるときにコントローラーを解放する
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  //ピッカーを呼び出す関数
  void showTimerpicker(BuildContext context) {
    //画面下から表示する
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 250,
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                //時間のピッカー
                SizedBox(
                  width: 100,
                  //ピッカーの定義
                  child: CupertinoPicker(
                    //アイテムの高さ
                    itemExtent: 40,
                    //ピッカーを表示したときに最初に指定される値を決める
                    scrollController: FixedExtentScrollController(
                      initialItem: hour,
                    ),
                    //選ばれたときに行う操作(iは選ばれたときに持っている値)
                    onSelectedItemChanged: (i) {
                      setState(() {
                        hour = i;
                      });
                    },
                    //childrenはピッカーで表示するアイテムのリスト
                    children: List.generate(100, (i) => Text('$i 時間')),
                  ),
                ),
                //分のピッカー
                SizedBox(
                  width: 100,
                  //ピッカーの定義
                  child: CupertinoPicker(
                    //アイテムの高さ
                    itemExtent: 40,
                    //ピッカーを表示したときに最初に指定される値を決める
                    scrollController: FixedExtentScrollController(
                      initialItem: minute,
                    ),
                    //選ばれたときに行う操作(iは選ばれたときに持っている値)
                    onSelectedItemChanged: (i) {
                      setState(() {
                        minute = i;
                      });
                    },
                    //childrenはピッカーで表示するアイテムのリスト
                    children: List.generate(60, (i) => Text('$i 分')),
                  ),
                ),
                //秒のピッカー
                SizedBox(
                  width: 100,
                  //ピッカーの定義
                  child: CupertinoPicker(
                    //アイテムの高さ
                    itemExtent: 40,
                    //ピッカーを表示したときに最初に指定される値を決める
                    scrollController: FixedExtentScrollController(
                      initialItem: second,
                    ),
                    onSelectedItemChanged: (i) {
                      setState(() {
                        second = i;
                      });
                    },
                    //childrenはピッカーで表示するアイテムのリスト
                    children: List.generate(60, (i) => Text('$i 秒')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void showAlarmpicker(BuildContext context) {
    //画面下から表示する
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 250,
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                //アラーム音の種類のピッカー
                SizedBox(
                  width: 100,
                  //ピッカーの定義
                  child: CupertinoPicker(
                    //アイテムの高さ
                    itemExtent: 40,
                    //ピッカーを表示したときに最初に指定される値を決める
                    scrollController: FixedExtentScrollController(
                      initialItem: getIdx(alarm.name),
                    ),
                    //選ばれたときに行う操作(iは選ばれたときに持っている値)
                    onSelectedItemChanged: (i) {
                      setState(() {
                        alarm = alarmlist[i];
                      });
                    },
                    //childrenはピッカーで表示するアイテムのリスト
                    children: alarmlist
                        .map(
                          (a) => Text(
                            a.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double blank_size = 70;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "タイマーのセット",
          style: TextStyle(
            fontSize: 30,
            color: const Color.fromARGB(255, 1, 134, 94),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 203, 185, 252),
        toolbarHeight: 70,
      ),

      body: SingleChildScrollView(
        child: Column(
          //mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: blank_size),
            //タイマーの名前を記入----------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(width: 15),
                Text("タイマーの名前："),
                SizedBox(width: 30),
                SizedBox(
                  width: 225,
                  //入力部分
                  child: TextField(
                    controller: titleController,
                    //hitTextは入力欄に何も書かれていないときに表示するテキスト
                    decoration: InputDecoration(hintText: "タイマーの名前"),
                  ),
                ),
                SizedBox(width: 15),
              ],
            ),
            SizedBox(height: blank_size),
            //タイマーの時間の入力-------------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(width: 15),
                Text("タイマーの時間"),
                SizedBox(width: 25),
                Text(
                  "$hour:${minute.toString().padLeft(2, '0')}:${second.toString().padLeft(2, '0')}",
                  style: TextStyle(fontSize: 30),
                ),
                SizedBox(width: 25),
                OutlinedButton(
                  onPressed: () {
                    showTimerpicker(context);
                  },
                  child: Text("変更する"),
                ),
                SizedBox(width: 15),
              ],
            ),
            SizedBox(height: blank_size),
            //通知の確認------------------------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                //SizedBox(width: 25),
                Text("通知を表示する"),
                SizedBox(width: 40),
                Switch(
                  value: notification,
                  onChanged: (bool newValue) {
                    setState(() {
                      notification = newValue;
                      if (newValue == false) {
                        notification = false;
                      }
                    });
                  },
                ),
              ],
            ),
            SizedBox(height: blank_size),
            //アラームの種類------------------------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(width: 25),
                Text("アラームの種類："),
                SizedBox(width: 15),
                Text(alarm.name, style: TextStyle(fontSize: 20)),
                SizedBox(width: 25),
                OutlinedButton(
                  onPressed: () {
                    showAlarmpicker(context);
                  },
                  child: Text("変更する"),
                ),
                SizedBox(width: 15),
              ],
            ),
            SizedBox(height: blank_size),
            OutlinedButton(
              onPressed: () {
                if (titleController.text.trimLeft().isEmpty) {
                  //警告文の表示の処理
                  final snackBar = SnackBar(
                    content: const Text("タイマーの名前を決めてください"),
                    backgroundColor: const Color.fromARGB(255, 245, 46, 245),
                  );
                  //snackBarを定義したのちに以下を実行する
                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                } else if (hour == 0 && minute == 0 && second == 0) {
                  final snackBar = SnackBar(
                    content: const Text("時間を設定してください"),
                    backgroundColor: const Color.fromARGB(255, 245, 46, 245),
                  );
                  //snackBarを定義したのちに以下を実行する
                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                } else {
                  //ボタンを押されたときに入力されていたものをint型に変換
                  //それが数字じゃなかったときにエラーメッセージを表示
                  //コントローラー名.textで値を取得できる
                  //入力された値をmain.dartへFocusRest型として返す
                  Navigator.pop(
                    context,
                    MakeNormalTimer(
                      title: titleController.text,
                      focusH: hour,
                      focusM: minute,
                      focusS: second,
                      notification: notification,
                      alarm: alarm,
                    ),
                  );
                }
              },
              child: const Text('OK', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }
}
