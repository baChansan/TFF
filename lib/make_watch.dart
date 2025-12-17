import 'package:flutter/material.dart';
import 'package:focus_timer/AdManager.dart';
import 'package:focus_timer/alarm_list.dart';
import 'package:focus_timer/change_list_state.dart';
import 'package:focus_timer/list_size_number.dart';
import 'package:focus_timer/set_watch.dart';
import 'package:focus_timer/watch.dart';
import 'package:provider/provider.dart';

class MakeWatch {
  final String title;
  final bool alarm_check;
  final int alarm_hour;
  final int alarm_minute;
  final AlarmList alarm;
  final bool snooze_check;
  final int snooze_minute;

  MakeWatch({
    required this.title,
    required this.alarm_check,
    required this.alarm_hour,
    required this.alarm_minute,
    required this.alarm,
    required this.snooze_check,
    required this.snooze_minute,
  });

  // JSONに変換するためのメソッド
  Map<String, dynamic> toJson() => {
    'name': title,
    'alarm_check': alarm_check,
    'alarm_hour': alarm_hour,
    'alarm_minute': alarm_minute,
    'alarm': alarm,
    'snooze_check': snooze_check,
    'snooze_minute': snooze_minute,
  };

  // JSONからオブジェクトを生成するためのファクトリコンストラクタ
  factory MakeWatch.fromJson(Map<String, dynamic> json) {
    return MakeWatch(
      title: json['name'],
      alarm_check: json['alarm_check'],
      alarm_hour: json['alarm_hour'] as int? ?? 0,
      alarm_minute: json['alarm_minute'] as int? ?? 0,
      alarm:
          json['alarm'] !=
              null //先に塗るじゃないかをチェックしnullじゃないなら左側を実行
          ? AlarmList.fromJson(json['alarm'])
          : const AlarmList(name: "おしらせ", path: "alarm/watchAlarm.mp3"),
      snooze_check: json['snooze_check'] as bool,
      snooze_minute: json['snooze_minute'] as int? ?? 0,
    );
  }

  //画面に対するリストやアイコンなどの大きさ
  final listSize = ListSizeNumber().listSize;
  final iconSize = ListSizeNumber().IconSize;
  final letterSize = ListSizeNumber().letterSize;

  //ダイアログを表示する関数
  void deleteshowDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, //画面の外をタップしても消えないようにする
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text("時計の削除"), //ダイアログのタイトル
          content: Text("時計を削除します。よろしいですか？"), //ダイアログの警告文
          actions: [
            //キャンセルボタン
            TextButton(
              child: Text("Cancel"),
              onPressed: () => Navigator.of(dialogContext).pop(), //ダイアログを閉じる
            ),
            //OKを押した後の処理
            TextButton(
              child: Text("OK"),
              onPressed: () {
                //広告を表示
                AdManager.instance.showAd1();
                final watchList = context.read<ChangeListState>().watchList;
                for (int i = 0; i < watchList.length; i++) {
                  if (watchList[i].title == title) {
                    //providerを用いて状態を更新
                    context.read<ChangeListState>().deleteWatchList(i);
                    break;
                  }
                }
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );
  }

  //:を押したときに詳細メニューを表示
  PopupMenuButton<String> detailMenu(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return PopupMenuButton(
      icon: Icon(Icons.more_vert, size: screenHeight / iconSize),
      itemBuilder: (context) => [
        //選択肢の表示
        PopupMenuItem<String>(value: "delete", child: Text("削除")),
      ],
      //選択されたときの処理
      onSelected: (String result) => [
        //削除が押されたときにダイアログを表示したのち削除する
        if (result == "delete") {deleteshowDialog(context)},
      ],
    );
  }

  //設定した時計のアラームなどを確認、変更する
  void showCheckWatch(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, //画面の外をタップしても消えないようにする
      builder: (BuildContext dialogContext) {
        Object? newWatch; //設定変更後の値を保存
        return AlertDialog(
          title: Text("$titleの詳細"), //ダイアログのタイトル
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //アラームを使用するかどうか
              Row(
                children: [
                  Text("アラームを利用する: "),
                  if (alarm_check) Text("ON") else Text("OFF"),
                ],
              ),
              //アラームを利用するならその時刻とアラーム音の種類
              if (alarm_check)
                Text(
                  "アラームの時間: ${alarm_hour.toString().padLeft(2, '0')}:${alarm_minute.toString().padLeft(2, '0')}",
                ),
              if (alarm_check)
                Row(children: [Text("アラーム音: "), Text(alarm.name)]),

              //スヌーズを利用するかどうか
              if (alarm_check)
                Row(
                  children: [
                    Text("スヌーズを利用する: "),
                    if (snooze_check) Text("ON") else Text("OFF"),
                  ],
                ),
              //スヌーズを利用するならその時間
              if (alarm_check && snooze_check)
                Text("スヌーズの時間: ${snooze_minute.toString().padLeft(2, ' ')}分"),
            ],
          ), //ダイアログの警告文
          actions: [
            //変更ボタン(設定の変更をできる)
            TextButton(
              child: Text("変更する"),
              onPressed: () async {
                //広告を表示
                AdManager.instance.showAd1();
                Navigator.of(dialogContext).pop(); //ダイアログを閉じる
                newWatch = await Navigator.push(
                  context,
                  MaterialPageRoute<MakeWatch>(
                    builder: (context) => SetWatch.changeSet(
                      title: title,
                      alarm_check: alarm_check,
                      alarm_hour: alarm_hour,
                      alarm_minute: alarm_minute,
                      alarm: alarm,
                      snooze_check: snooze_check,
                      snooze_minute: snooze_minute,
                    ),
                  ),
                );
                //値の変更を行う
                if (newWatch != null && newWatch is MakeWatch) {
                  for (
                    int i = 0;
                    i < context.read<ChangeListState>().watchList.length;
                    i++
                  ) {
                    if (context.read<ChangeListState>().watchList[i].title ==
                        title) {
                      context.read<ChangeListState>().changeWatchList(
                        i,
                        newWatch as MakeWatch,
                      );
                      break;
                    }
                  }
                }
              },
            ),
            //okボタン
            TextButton(
              child: Text("OK"),
              onPressed: () => Navigator.of(dialogContext).pop(), //ダイアログを閉じる
            ),
          ],
        );
      },
    );
  }

  Widget watchSet(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return SizedBox(
      height: screenHeight / listSize,
      child: Center(
        child: ListTile(
          title: Text(
            title,
            style: TextStyle(fontSize: screenHeight / letterSize),
            maxLines: 1,
            overflow: TextOverflow.ellipsis, //はみ出したら...とする
          ),
          //画面推移
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => Watch(
                  title: title,
                  alarm_check: alarm_check,
                  alarm_hour: alarm_hour,
                  alarm_minute: alarm_minute,
                  alarm: alarm,
                  snooze_check: snooze_check,
                  snooze_minute: snooze_minute,
                ),
              ),
            );
          },
          //
          //tailing->リストの右側に設置
          trailing: Row(
            /*Rowが幅いっぱいに適用されるためこれを用いて最小限の幅にする*/
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () {
                  showCheckWatch(context);
                },
                icon: Icon(Icons.watch, size: screenHeight / iconSize),
              ),
              SizedBox(width: 2) /*アイコン同士の間隔をあける*/, //削除などのメニューを表示する
              //削除などのメニューを表示する
              detailMenu(context),
            ],
          ),
        ),
      ),
    );
  }
}
