import 'package:flutter/material.dart';
import 'package:focus_timer/change_list_state.dart';
import 'package:focus_timer/set_watch.dart';
import 'package:focus_timer/watch.dart';
import 'package:provider/provider.dart';

class MakeWatch {
  final String title;
  final int alarm_hour;
  final int alarm_minute;

  MakeWatch({
    required this.title,
    required this.alarm_hour,
    required this.alarm_minute,
  });

  // JSONに変換するためのメソッド
  Map<String, dynamic> toJson() => {
    'name': title,
    'alarm_hour': alarm_hour,
    'alarm_minute': alarm_minute,
  };

  // JSONからオブジェクトを生成するためのファクトリコンストラクタ
  factory MakeWatch.fromJson(Map<String, dynamic> json) {
    return MakeWatch(
      title: json['name'],
      alarm_hour: json['alarm_hour'],
      alarm_minute: json['alarm_minute'],
    );
  }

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
    return PopupMenuButton(
      icon: const Icon(Icons.more_vert),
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
  void showCheckWatch(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, //画面の外をタップしても消えないようにする
      builder: (BuildContext dialogContext) {
        Object? newWatch; //設定変更後の値を保存
        return AlertDialog(
          title: Text("$titleの詳細"), //ダイアログのタイトル
          content: Text(
            "アラームの時間: ${alarm_hour.toString().padLeft(2, '0')}:${alarm_minute.toString().padLeft(2, '0')}",
          ), //ダイアログの警告文
          actions: [
            //変更ボタン(設定の変更をできる)
            TextButton(
              child: Text("変更する"),
              onPressed: () async {
                Navigator.of(dialogContext).pop(); //ダイアログを閉じる
                newWatch = await Navigator.push(
                  context,
                  MaterialPageRoute<MakeWatch>(
                    builder: (context) => SetWatch.changeSet(
                      title: title,
                      alarm_hour: alarm_hour,
                      alarm_minute: alarm_minute,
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
    return ListTile(
      title: Text(title, style: TextStyle(fontSize: 20)),
      //画面推移
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (context) => Watch(
              title: title,
              alarm_hour: alarm_hour,
              alarm_minute: alarm_minute,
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
            icon: Icon(Icons.timer),
          ),
          SizedBox(width: 2) /*アイコン同士の間隔をあける*/, //削除などのメニューを表示する
          //削除などのメニューを表示する
          detailMenu(context),
        ],
      ),
    );
  }
}
