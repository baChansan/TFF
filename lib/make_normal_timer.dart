import 'package:flutter/material.dart';
import 'package:focus_timer/AdManager.dart';
import 'package:focus_timer/change_list_state.dart';
import 'package:focus_timer/normal_timer.dart';
import 'package:focus_timer/set_normal_timer.dart';
import 'package:provider/provider.dart'; //状態管理パッケージ
import 'alarm_list.dart';
import 'list_size_number.dart';

//タイマーの名前、時間を受け取ってそれを用いて画面遷移を行う
class MakeNormalTimer {
  final String title;
  final int focusH;
  final int focusM;
  final int focusS;
  final bool notification; //通知をオンにするかどうか
  final AlarmList alarm; //アラーム音

  MakeNormalTimer({
    required this.title,
    required this.focusH,
    required this.focusM,
    required this.focusS,
    required this.notification,
    required this.alarm,
  });

  // JSONに変換するためのメソッド
  Map<String, dynamic> toJson() => {
    'name': title,
    'focusH': focusH,
    'focusM': focusM,
    'focusS': focusS,
    'notification': notification,
    'alarm': alarm,
  };

  // JSONからオブジェクトを生成するためのファクトリコンストラクタ
  factory MakeNormalTimer.fromJson(Map<String, dynamic> json) {
    return MakeNormalTimer(
      title: json['name'],
      focusH: json['focusH'],
      focusM: json['focusM'],
      focusS: json['focusS'],
      notification:
          json['notification'] as bool? ?? false, //引数が増えたことによる過去のデータの食い違いを防ぐ
      alarm:
          AlarmList.fromJson(json['alarm']) as AlarmList? ??
          AlarmList(name: "とびたち", path: "alarm/alarm1.mp3"),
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
          title: Text("タイマーの削除"), //ダイアログのタイトル
          content: Text("タイマーを削除します。よろしいですか？"), //ダイアログの警告文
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
                final normalTimerList = context
                    .read<ChangeListState>()
                    .normalTimerList;
                for (int i = 0; i < normalTimerList.length; i++) {
                  if (normalTimerList[i].title == title) {
                    //providerを用いて状態を更新
                    context.read<ChangeListState>().deleteNormalTimerList(i);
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
    //画面の縦幅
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

  //設定したタイマーの時間などを確認、変更する
  void showCheckNormalTimer(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, //画面の外をタップしても消えないようにする
      builder: (BuildContext dialogContext) {
        Object? newTimer; //設定変更後の値を保存
        return AlertDialog(
          title: Text("$titleの詳細"), //ダイアログのタイトル
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "設定されている時間: ${focusH.toString().padLeft(2, '0')}:${focusM.toString().padLeft(2, '0')}:${focusS.toString().padLeft(2, '0')}",
              ),
              Row(
                children: [
                  Text("通知を利用する: "),
                  if (notification) Text("ON") else Text("OFF"),
                ],
              ),
              Row(children: [Text("アラーム音: "), Text(alarm.name)]),
            ],
          ), //ダイアログの警告文
          actions: [
            //変更ボタン(設定の変更をできる)
            TextButton(
              child: Column(children: [Text("変更する")]),
              onPressed: () async {
                //広告を表示
                AdManager.instance.showAd1();
                Navigator.of(dialogContext).pop(); //ダイアログを閉じる
                newTimer = await Navigator.push(
                  context,
                  MaterialPageRoute<MakeNormalTimer>(
                    builder: (context) => SetNormalTimer.chengeSet(
                      t: title,
                      h: focusH,
                      m: focusM,
                      s: focusS,
                      notification: notification,
                      alarm: alarm,
                    ),
                  ),
                );
                //値の変更を行う
                if (newTimer != null && newTimer is MakeNormalTimer) {
                  for (
                    int i = 0;
                    i < context.read<ChangeListState>().normalTimerList.length;
                    i++
                  ) {
                    if (context
                            .read<ChangeListState>()
                            .normalTimerList[i]
                            .title ==
                        title) {
                      context.read<ChangeListState>().changeNormalTimerList(
                        i,
                        newTimer as MakeNormalTimer,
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

  Widget TimerSet(BuildContext context) {
    //画面の縦幅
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
                builder: (context) => NormalTimer(
                  title: title,
                  focusH: focusH,
                  focusM: focusM,
                  focusS: focusS,
                  notification: notification,
                  alarm: alarm,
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
                  showCheckNormalTimer(context);
                },
                icon: Icon(Icons.timer, size: screenHeight / iconSize),
              ),
              SizedBox(width: 2) /*アイコン同士の間隔をあける*/,
              //削除などのメニューを表示する
              detailMenu(context),
            ],
          ),
        ),
      ),
    );
  }
}
