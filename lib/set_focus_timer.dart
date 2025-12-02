import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:focus_timer/alarm_list.dart';
import 'package:focus_timer/focus_rest.dart';
//タイマーを設定できるようにする

class SetFocusTimer extends StatefulWidget {
  final String t;
  final int fM;
  final int fS;
  final int rM;
  final int rS;
  final bool notification;
  final AlarmList focusalarm;
  final AlarmList restalarm;
  const SetFocusTimer({
    super.key,
    this.t = "",
    this.fM = 0,
    this.fS = 0,
    this.rM = 0,
    this.rS = 0,
    this.notification = false,
    this.focusalarm = const AlarmList(
      name: "ひといき",
      path: "alarm/focusalarm2.mp3",
    ),
    this.restalarm = const AlarmList(
      name: "はじまる",
      path: "alarm/restalarm1.mp3",
    ),
  });
  const SetFocusTimer.changeSet({
    super.key,
    required this.t,
    required this.fM,
    required this.fS,
    required this.rM,
    required this.rS,
    required this.notification,
    required this.focusalarm,
    required this.restalarm,
  });
  @override
  State<SetFocusTimer> createState() => _SetFocusTimer();
}

class _SetFocusTimer extends State<SetFocusTimer> {
  // コントローラーを使い入力を管理する
  late TextEditingController titleController;
  late int focusM;
  late int focusS;
  late int restM;
  late int restS;
  late bool notification;
  late AlarmList focusalarm;
  late AlarmList restalarm;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.t);
    focusM = widget.fM;
    focusS = widget.fS;
    restM = widget.rM;
    restS = widget.rS;
    notification = widget.notification;
    focusalarm = widget.focusalarm;
    restalarm = widget.restalarm;
  }

  @override
  // ウィジェットが破棄されるときにコントローラーを解放する
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  //ピッカーを呼び出す関数
  //focus
  void focusShowTimerpicker(BuildContext context) {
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
                      initialItem: focusM,
                    ),
                    //選ばれたときに行う操作(iは選ばれたときに持っている値)
                    onSelectedItemChanged: (i) {
                      setState(() {
                        focusM = i;
                      });
                    },
                    //childrenはピッカーで表示するアイテムのリスト
                    children: List.generate(60, (i) => Text('$i 分')),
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
                      initialItem: focusS,
                    ),
                    //選ばれたときに行う操作(iは選ばれたときに持っている値)
                    onSelectedItemChanged: (i) {
                      setState(() {
                        focusS = i;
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

  void showFocusAlarmpicker(BuildContext context) {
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
                      initialItem: getIdx(focusalarm.name),
                    ),
                    //選ばれたときに行う操作(iは選ばれたときに持っている値)
                    onSelectedItemChanged: (i) {
                      setState(() {
                        focusalarm = alarmlist[i];
                      });
                    },
                    //childrenはピッカーで表示するアイテムのリスト
                    children: alarmlist.map((a) => Text(a.name)).toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  //rest
  void restShowTimerpicker(BuildContext context) {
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
                      initialItem: restM,
                    ),
                    //選ばれたときに行う操作(iは選ばれたときに持っている値)
                    onSelectedItemChanged: (i) {
                      setState(() {
                        restM = i;
                      });
                    },
                    //childrenはピッカーで表示するアイテムのリスト
                    children: List.generate(60, (i) => Text('$i 分')),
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
                      initialItem: restS,
                    ),
                    //選ばれたときに行う操作(iは選ばれたときに持っている値)
                    onSelectedItemChanged: (i) {
                      setState(() {
                        restS = i;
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

  void showRestAlarmpicker(BuildContext context) {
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
                      initialItem: getIdx(restalarm.name),
                    ),
                    //選ばれたときに行う操作(iは選ばれたときに持っている値)
                    onSelectedItemChanged: (i) {
                      setState(() {
                        restalarm = alarmlist[i];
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

  @override
  Widget build(BuildContext context) {
    double blank_size = 40;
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

      body: SingleChildScrollView /*画面からウィジェットがはみ出したときに画面スクロールできるようにする*/ (
        child: Column(
          //mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: blank_size),
            //タイマーの名前を記入----------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(width: 15),
                Text("タイマーの名前"),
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
            //作業時間の入力-------------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(width: 25),
                Text("focusタイマー："),
                SizedBox(width: 25),
                Text(
                  "${focusM.toString().padLeft(2, '0')}:${focusS.toString().padLeft(2, '0')}",
                  style: TextStyle(fontSize: 30),
                ),
                SizedBox(width: 25),
                OutlinedButton(
                  onPressed: () {
                    focusShowTimerpicker(context);
                  },
                  child: Text("変更する"),
                ),
                SizedBox(width: 15),
              ],
            ),
            SizedBox(height: blank_size),
            //休憩時間の入力-------------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(width: 25),
                Text("restタイマー："),
                SizedBox(width: 37),
                Text(
                  "${restM.toString().padLeft(2, '0')}:${restS.toString().padLeft(2, '0')}",
                  style: TextStyle(fontSize: 30),
                ),
                SizedBox(width: 25),
                OutlinedButton(
                  onPressed: () {
                    restShowTimerpicker(context);
                  },
                  child: Text("変更する"),
                ),
                SizedBox(width: 15),
              ],
            ),
            SizedBox(height: blank_size),
            //通知をするかどうか------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                //SizedBox(width: 25),
                Text("通知を表示する："),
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
            //focustimerのアラーム音------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [Text("focus timerのアラームの種類：")],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(width: 25),
                Text(focusalarm.name, style: TextStyle(fontSize: 20)),
                SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () {
                    showFocusAlarmpicker(context);
                  },
                  child: Text("変更する"),
                ),
                SizedBox(width: 15),
              ],
            ),
            SizedBox(height: blank_size),
            //resttimerのアラーム音
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [Text("rest timerのアラームの種類：")],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(width: 25),
                Text(restalarm.name, style: TextStyle(fontSize: 20)),
                SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () {
                    showRestAlarmpicker(context);
                  },
                  child: Text("変更する"),
                ),
                SizedBox(width: 15),
              ],
            ),
            SizedBox(height: blank_size),
            //--------------------------------------------------------------------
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
                } else if ((focusM == 0 && focusS == 0) ||
                    (restM == 0 && restS == 0)) {
                  final snackBar = SnackBar(
                    content: const Text("時間を設定してください"),
                    backgroundColor: const Color.fromARGB(255, 245, 46, 245),
                  );
                  //snackBarを定義したのちに以下を実行する
                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                } else {
                  Navigator.pop(
                    context,
                    FocusRest(
                      title: titleController.text,
                      focusM: focusM,
                      focusS: focusS,
                      restM: restM,
                      restS: restS,
                      notification: notification,
                      focusalarm: focusalarm,
                      restalarm: restalarm,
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
