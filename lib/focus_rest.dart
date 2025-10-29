import 'package:flutter/material.dart';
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
  const FocusRest({
    required this.title,
    required this.focusM,
    required this.focusS,
    required this.restM,
    required this.restS,
  });

  // JSONに変換するためのメソッド
  Map<String, dynamic> toJson() => {
    'name': title,
    'focusM': focusM,
    'focusS': focusS,
    'restM': restM,
    'restS': restS,
  };
  // JSONからオブジェクトを生成するためのファクトリコンストラクタ
  factory FocusRest.fromJson(Map<String, dynamic> json) {
    return FocusRest(
      title: json['name'],
      focusM: json['focusM'],
      focusS: json['focusS'],
      restM: json['restM'],
      restS: json['restS'],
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
            builder: (context) => FocusTimer(
              title: title,
              focusM: focusM,
              focusS: focusS,
              restM: restM,
              restS: restS,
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
