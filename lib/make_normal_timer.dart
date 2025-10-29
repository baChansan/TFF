import 'package:flutter/material.dart';
import 'package:focus_timer/change_list_state.dart';
import 'package:focus_timer/normal_timer.dart';
import 'package:provider/provider.dart'; //状態管理パッケージ

//タイマーの名前、時間を受け取ってそれを用いて画面遷移を行う
class MakeNormalTimer {
  final String title;
  final int focusH;
  final int focusM;
  final int focusS;

  MakeNormalTimer({
    required this.title,
    required this.focusH,
    required this.focusM,
    required this.focusS,
  });

  // JSONに変換するためのメソッド
  Map<String, dynamic> toJson() => {
    'name': title,
    'focusH': focusH,
    'focusM': focusM,
    'focusS': focusS,
  };

  // JSONからオブジェクトを生成するためのファクトリコンストラクタ
  factory MakeNormalTimer.fromJson(Map<String, dynamic> json) {
    return MakeNormalTimer(
      title: json['name'],
      focusH: json['focusH'],
      focusM: json['focusM'],
      focusS: json['focusS'],
    );
  }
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
                final normalTimerList = context
                    .read<ChangeListState>()
                    .normalTimerList;
                for (int i = 0; i < normalTimerList.length; i++) {
                  if (normalTimerList[i].title == title) {
                    //providerを用いて状態を更新
                    context.read<ChangeListState>().updateNormalTimerList(i);
                    //SharedPreferencesに更新したリストをセーブする
                    context.read<ChangeListState>().saveNormalTimer(
                      context.read<ChangeListState>().normalTimerList,
                    );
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

  Widget TimerSet(BuildContext context) {
    return ListTile(
      title: Text(title, style: TextStyle(fontSize: 20)),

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
              //TODO:アイコンをタップすると設定されている時間を表示する（ゆくゆくは時間を変更できるようになんかもしたい）
            },
            icon: Icon(Icons.timer),
          ),
          SizedBox(width: 2) /*アイコン同士の間隔をあける*/,
          //削除などのメニューを表示する
          detailMenu(context),
        ],
      ),
    );
  }
}
