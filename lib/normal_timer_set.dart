import 'package:flutter/material.dart';
import 'package:focus_timer/normal_timer.dart';

//タイマーの名前、時間を受け取ってそれを用いて画面遷移を行う
class NormalTimerSet {
  final String title;
  final int focusH;
  final int focusM;
  final int focusS;
  const NormalTimerSet({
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
  factory NormalTimerSet.fromJson(Map<String, dynamic> json) {
    return NormalTimerSet(
      title: json['name'],
      focusH: json['focusH'],
      focusM: json['focusM'],
      focusS: json['focusS'],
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
