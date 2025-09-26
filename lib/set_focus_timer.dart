import 'package:flutter/material.dart';
import 'package:focus_timer/focus_rest.dart';
//タイマーを設定できるようにする

class SetFocusTimer extends StatefulWidget {
  const SetFocusTimer({super.key});
  @override
  State<SetFocusTimer> createState() => _SetFocusTimer();
}

class _SetFocusTimer extends State<SetFocusTimer> {
  // コントローラーを使い入力を管理する
  final titleController = TextEditingController();
  final focusMController = TextEditingController();
  final focusSController = TextEditingController();
  final restMController = TextEditingController();
  final restSController = TextEditingController();

  @override
  // ウィジェットが破棄されるときにコントローラーを解放する
  void dispose() {
    titleController.dispose();
    focusMController.dispose();
    focusSController.dispose();
    restMController.dispose();
    restSController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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

      body: Column(
        //mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 100),
          //タイマーの名前を記入----------------------------------------------------
          Row(
            children: [
              Text("      タイマーの名前"),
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
            ],
          ),
          SizedBox(height: 30),
          //作業時間の入力-------------------------------------------------------
          Row(
            children: [
              Text("      作業時間"),
              SizedBox(width: 73),
              SizedBox(
                width: 100,
                //入力部分
                child: TextField(
                  controller: focusMController,
                  //hitTextは入力欄に何も書かれていないときに表示するテキスト
                  decoration: InputDecoration(hintText: "分"),
                  //キーボードの種類を自動的に数字にする
                  keyboardType: TextInputType.number,
                ),
              ),
              SizedBox(width: 10),
              Text(":", style: TextStyle(fontSize: 20)),
              SizedBox(width: 10),
              SizedBox(
                width: 100,
                //入力部分
                child: TextField(
                  controller: focusSController,
                  //hitTextは入力欄に何も書かれていないときに表示するテキスト
                  decoration: InputDecoration(hintText: "秒"),
                  //キーボードの種類を自動的に数字にする
                  keyboardType: TextInputType.number,

                  //入力が完了したときの処理
                ),
              ),
            ],
          ),
          SizedBox(height: 30),
          //休憩時間の入力-------------------------------------------------------
          Row(
            children: [
              Text("      休憩時間"),
              SizedBox(width: 73),
              SizedBox(
                width: 100,
                //入力部分
                child: TextField(
                  controller: restMController,
                  //hitTextは入力欄に何も書かれていないときに表示するテキスト
                  decoration: InputDecoration(hintText: "分"),
                  //キーボードの種類を自動的に数字にする
                  keyboardType: TextInputType.number,
                ),
              ),
              SizedBox(width: 10),
              Text(":", style: TextStyle(fontSize: 20)),
              SizedBox(width: 10),
              SizedBox(
                width: 100,
                //入力部分
                child: TextField(
                  controller: restSController,
                  //hitTextは入力欄に何も書かれていないときに表示するテキスト
                  decoration: InputDecoration(hintText: "秒"),
                  //キーボードの種類を自動的に数字にする
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          //--------------------------------------------------------------------
          SizedBox(height: 200),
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
              } else {
                try {
                  //ボタンを押されたときに入力されていたものをint型に変換
                  //それが数字じゃなかったときにエラーメッセージを表示
                  //コントローラー名.textで値を取得できる
                  int focusM_num = int.parse(focusMController.text);
                  int focusS_num = int.parse(focusSController.text);
                  int restM_num = int.parse(restMController.text);
                  int restS_num = int.parse(restSController.text);
                  //入力された値をmain.dartへFocusRest型として返す
                  Navigator.pop(
                    context,
                    FocusRest(
                      title: titleController.text,
                      focusM: focusM_num,
                      focusS: focusS_num,
                      restM: restM_num,
                      restS: restS_num,
                    ),
                  );
                } on FormatException {
                  //警告文の表示の処理
                  final snackBar = SnackBar(
                    content: const Text("タイマーの時間には数字を入力してください"),
                    backgroundColor: const Color.fromARGB(255, 245, 46, 245),
                  );
                  //snackBarを定義したのちに以下を実行する
                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                } catch (e) {
                  //警告文の表示の処理
                  final snackBar = SnackBar(
                    content: const Text("例外処理が起こっています"),
                    backgroundColor: const Color.fromARGB(255, 245, 46, 245),
                  );
                  //snackBarを定義したのちに以下を実行する
                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                }
              }
            },
            child: const Text('OK', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }
}
