import 'package:flutter/material.dart';
import 'focus_timer.dart';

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
