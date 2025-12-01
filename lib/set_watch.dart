import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:focus_timer/alarm_list.dart';
import 'package:focus_timer/make_watch.dart';

//新たな時計を設定できるようにする
class SetWatch extends StatefulWidget {
  final String title;
  final bool alarm_check;
  final int alarm_hour;
  final int alarm_minute;
  final AlarmList alarm;
  final bool snooze_check;
  final int snooze_minute;

  const SetWatch({
    super.key,
    this.title = "",
    this.alarm_check = false,
    this.alarm_hour = 0,
    this.alarm_minute = 0,
    this.alarm = const AlarmList(name: "おしらせ", path: "alarm/watchAlarm.mp3"),
    this.snooze_check = false,
    this.snooze_minute = 1,
  });
  const SetWatch.changeSet({
    super.key,
    required this.title,
    required this.alarm_check,
    required this.alarm_hour,
    required this.alarm_minute,
    required this.alarm,
    required this.snooze_check,
    required this.snooze_minute,
  });
  @override
  State<SetWatch> createState() => _SetWatch();
}

class _SetWatch extends State<SetWatch> {
  late TextEditingController titleController;
  late bool alarm_check;
  late int alarm_hour;
  late int alarm_minute;
  late AlarmList alarm;
  late bool snooze_check;
  late int snooze_minute;

  //ピッカーを呼び出す関数
  //時計のピッカー
  void watchShowTimerpicker(BuildContext context) {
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
                //focus/分のピッカー
                SizedBox(
                  width: 100,
                  //ピッカーの定義
                  child: CupertinoPicker(
                    //アイテムの高さ
                    itemExtent: 40,
                    //ピッカーを表示したときに最初に指定される値を決める
                    scrollController: FixedExtentScrollController(
                      initialItem: alarm_hour,
                    ),
                    //選ばれたときに行う操作(iは選ばれたときに持っている値)
                    onSelectedItemChanged: (i) {
                      setState(() {
                        alarm_hour = i;
                      });
                    },
                    //childrenはピッカーで表示するアイテムのリスト
                    children: List.generate(24, (i) => Text('$i 時')),
                  ),
                ),
                //focus/秒のピッカー
                SizedBox(
                  width: 100,
                  //ピッカーの定義
                  child: CupertinoPicker(
                    //アイテムの高さ
                    itemExtent: 40,
                    //ピッカーを表示したときに最初に指定される値を決める
                    scrollController: FixedExtentScrollController(
                      initialItem: alarm_minute,
                    ),
                    //選ばれたときに行う操作(iは選ばれたときに持っている値)
                    onSelectedItemChanged: (i) {
                      setState(() {
                        alarm_minute = i;
                      });
                    },
                    //childrenはピッカーで表示するアイテムのリスト
                    children: List.generate(60, (i) => Text('$i 分')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  //アラーム音のピッカー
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
                            overflow: TextOverflow.ellipsis, //はみ出したら...とする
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

  //スヌーズのピッカー
  void snoozeShowTimerpicker(BuildContext context) {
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
                SizedBox(
                  width: 100,
                  //ピッカーの定義
                  child: CupertinoPicker(
                    //アイテムの高さ
                    itemExtent: 40,
                    //ピッカーを表示したときに最初に指定される値を決める
                    scrollController: FixedExtentScrollController(
                      initialItem: snooze_minute - 1,
                    ),
                    //選ばれたときに行う操作(iは選ばれたときに持っている値)
                    onSelectedItemChanged: (i) {
                      setState(() {
                        snooze_minute = i + 1;
                      });
                    },
                    //childrenはピッカーで表示するアイテムのリスト
                    children: List.generate(60, (i) => Text('${i + 1} 分')),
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
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.title);
    alarm_check = widget.alarm_check;
    alarm_hour = widget.alarm_hour;
    alarm_minute = widget.alarm_minute;
    alarm = widget.alarm;
    snooze_check = widget.snooze_check;
    snooze_minute = widget.snooze_minute;
  }

  @override
  Widget build(BuildContext context) {
    double blank_size = 40;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "時計のセット",
          style: TextStyle(
            fontSize: 30,
            color: const Color.fromARGB(255, 1, 134, 94),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 203, 185, 252),
        toolbarHeight: 70,
      ),

      body: SingleChildScrollView /*画面からウィジェットがはみ出したときに画面スクロールできるようにする*/ (
        child: Column(
          children: [
            SizedBox(height: blank_size),
            //時計の名前を記入----------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(width: 15),
                Text("時計の名前"),
                SizedBox(width: 30),
                SizedBox(
                  width: 225,
                  //入力部分
                  child: TextField(
                    controller: titleController,
                    //hitTextは入力欄に何も書かれていないときに表示するテキスト
                    decoration: InputDecoration(hintText: "時計の名前"),
                  ),
                ),
                SizedBox(width: 15),
              ],
            ),
            SizedBox(height: blank_size),
            //アラームをONにするかどうかを切り替える--------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                //SizedBox(width: 25),
                Text("アラームを使用する"),
                SizedBox(width: 35),
                Switch(
                  value: alarm_check,
                  onChanged: (bool newValue) {
                    setState(() {
                      alarm_check = newValue;
                      if (newValue == false) {
                        snooze_check = false;
                        snooze_minute = 1;
                      }
                    });
                  },
                ),
              ],
            ),
            SizedBox(height: blank_size),
            //アラームの時刻の入力-------------------------------------------------------
            if (alarm_check) //アラームがoffの場合は表示しない
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  SizedBox(width: 15),
                  Text("アラームの時刻："),
                  SizedBox(width: 25),
                  Text(
                    "${alarm_hour.toString().padLeft(2, '0')}:${alarm_minute.toString().padLeft(2, '0')}",
                    style: TextStyle(fontSize: 30),
                  ),
                  SizedBox(width: 25),
                  OutlinedButton(
                    onPressed: () {
                      watchShowTimerpicker(context);
                    },
                    child: Text("変更する"),
                  ),
                  SizedBox(width: 15),
                ],
              ),
            SizedBox(height: blank_size),
            //アラーム音の種類の変更--------------------------------------------------
            if (alarm_check)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  SizedBox(width: 15),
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
            //スヌーズの使用の確認--------------------------------------------------
            if (alarm_check)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  //SizedBox(width: 40),
                  Text("スヌーズを使用する"),
                  SizedBox(width: 35),
                  Switch(
                    value: snooze_check,
                    onChanged: (bool newValue) {
                      setState(() {
                        snooze_check = newValue;
                        if (newValue == false) snooze_minute = 1;
                      });
                    },
                  ),
                ],
              ),
            SizedBox(height: blank_size),
            //スヌーズの時間の間隔の設定
            if (alarm_check && snooze_check)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  SizedBox(width: 15),
                  Text("スヌーズの時間の感覚："),
                  SizedBox(width: 15),
                  Text(
                    "${snooze_minute.toString().padLeft(2, ' ')}分",
                    style: TextStyle(fontSize: 30),
                  ),
                  SizedBox(width: 15),
                  OutlinedButton(
                    onPressed: () {
                      snoozeShowTimerpicker(context);
                    },
                    child: Text("変更する"),
                  ),
                  SizedBox(width: 15),
                ],
              ),
            //--------------------------------------------------------------------
            SizedBox(height: 100),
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
                } else {
                  Navigator.pop(
                    context,
                    MakeWatch(
                      title: titleController.text,
                      alarm_check: alarm_check,
                      alarm_hour: alarm_hour,
                      alarm_minute: alarm_minute,
                      alarm: alarm,
                      snooze_check: snooze_check,
                      snooze_minute: snooze_minute,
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
