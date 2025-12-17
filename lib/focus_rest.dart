import 'package:flutter/material.dart';
import 'package:focus_timer/AdManager.dart';
import 'package:focus_timer/alarm_list.dart';
import 'package:focus_timer/list_size_number.dart';
import 'package:focus_timer/set_focus_timer.dart';
import 'focus_timer.dart';
import 'package:focus_timer/change_list_state.dart';
import 'package:provider/provider.dart'; //状態管理パッケージ

//フォーカスタイマーの名前、focusとrestの時間を受け取ってそれを用いて画面遷移を行う
class FocusRest {
  final String title;
  final int focusM;
  final int focusS;
  final int restM;
  final int restS;
  final bool notification;
  final AlarmList focusalarm;
  final AlarmList restalarm;
  FocusRest({
    required this.title,
    required this.focusM,
    required this.focusS,
    required this.restM,
    required this.restS,
    required this.notification,
    required this.focusalarm,
    required this.restalarm,
  });

  // JSONに変換するためのメソッド
  Map<String, dynamic> toJson() => {
    'name': title,
    'focusM': focusM,
    'focusS': focusS,
    'restM': restM,
    'restS': restS,
    'notification': notification,
    'focusalarm': focusalarm,
    'restalarm': restalarm,
  };
  // JSONからオブジェクトを生成するためのファクトリコンストラクタ
  factory FocusRest.fromJson(Map<String, dynamic> json) {
    return FocusRest(
      title: json['name'],
      focusM: json['focusM'],
      focusS: json['focusS'],
      restM: json['restM'],
      restS: json['restS'],
      notification:
          json['notification'] as bool? ?? false, //引数が増えたことによる過去のデータの食い違いを防ぐ
      focusalarm:
          AlarmList.fromJson(json['focusalarm']) as AlarmList? ??
          AlarmList(name: "ひといき", path: "alarm/focusalarm2.mp3"),
      restalarm:
          AlarmList.fromJson(json['restalarm']) as AlarmList? ??
          AlarmList(name: "はじまる", path: "alarm/restalarm1.mp3"),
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
                Navigator.of(dialogContext).pop(); //ダイアログを閉じる
                final focusTimerList = context
                    .read<ChangeListState>()
                    .focusTimerList;
                for (int i = 0; i < focusTimerList.length; i++) {
                  if (focusTimerList[i].title == title) {
                    //providerを用いて状態を更新
                    context.read<ChangeListState>().updateFocusTimerList(i);
                    //SharedPreferencesに更新したリストをセーブする
                    context.read<ChangeListState>().saveFocusTimer(
                      context.read<ChangeListState>().focusTimerList,
                    );
                    break;
                  }
                }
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
        //focus timeの時間を文字列で保存
        String focusTimeString =
            "${focusM.toString().padLeft(2, '0')}:${focusS.toString().padLeft(2, '0')}";
        //rest timeの時間を文字列で保存
        String restTimeString =
            "${restM.toString().padLeft(2, '0')}:${restS.toString().padLeft(2, '0')}";
        return AlertDialog(
          title: Text("$titleの詳細"), //ダイアログのタイトル
          //ダイアログの警告文 TODO:表示のしかたをもう少しいい感じにしたい
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "設定されている時間\nfocus time: $focusTimeString\nrest time: $restTimeString",
              ),
              Row(
                children: [
                  Text("通知を利用する: "),
                  if (notification) Text("ON") else Text("OFF"),
                ],
              ),
              Row(
                children: [Text("focus timerのアラーム音: "), Text(focusalarm.name)],
              ),
              Row(
                children: [Text("rest  timerのアラーム音: "), Text(restalarm.name)],
              ),
            ],
          ),
          actions: [
            //変更ボタン(設定の変更をできる)
            TextButton(
              child: Text("変更する"),
              onPressed: () async {
                //広告を表示
                AdManager.instance.showAd1();
                Navigator.of(dialogContext).pop(); //ダイアログを閉じる
                newTimer = await Navigator.push(
                  context,
                  MaterialPageRoute<FocusRest>(
                    builder: (context) => SetFocusTimer.changeSet(
                      t: title,
                      fM: focusM,
                      fS: focusS,
                      rM: restM,
                      rS: restS,
                      notification: notification,
                      focusalarm: focusalarm,
                      restalarm: restalarm,
                    ),
                  ),
                );
                //値の変更を行う
                if (newTimer != null && newTimer is FocusRest) {
                  for (
                    int i = 0;
                    i < context.read<ChangeListState>().focusTimerList.length;
                    i++
                  ) {
                    if (context
                            .read<ChangeListState>()
                            .focusTimerList[i]
                            .title ==
                        title) {
                      context.read<ChangeListState>().changeFocusTimerList(
                        i,
                        newTimer as FocusRest,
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
                builder: (context) => FocusTimer(
                  title: title,
                  focusM: focusM,
                  focusS: focusS,
                  restM: restM,
                  restS: restS,
                  notification: notification,
                  focusalarm: focusalarm,
                  restalarm: restalarm,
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
                icon: Icon(Icons.hourglass_full, size: screenHeight / iconSize),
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
