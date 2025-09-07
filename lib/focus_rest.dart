import 'package:flutter/material.dart';
import 'focus_timer.dart';

//フォーカスタイマーの名前、focusとrestの時間を受け取ってそれを用いて画面遷移を行う
class FocusRest {
  final String title;
  final int focus;
  final int rest;
  const FocusRest({
    required this.title,
    required this.focus,
    required this.rest,
  });

  Widget TimerSet(BuildContext context) {
    return ListTile(
      title: Text(title, style: TextStyle(fontSize: 20)),

      //画面推移
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (context) =>
                FocusTimer(title: title, focus: focus, rest: rest),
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
          IconButton(
            onPressed: () {
              //TODO:アイコンをタップすると設定されている時間を表示する（ゆくゆくは時間を変更できるようになんかもしたい）
            },
            icon: Icon(Icons.more_vert),
          ),
        ],
      ),
    );
  }
}
