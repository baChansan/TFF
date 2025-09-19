import 'package:flutter/material.dart';

class SetTimer extends StatefulWidget {
  const SetTimer({super.key});
  @override
  State<SetTimer> createState() => _SetTimer();
}

class _SetTimer extends State<SetTimer> {
  // コントローラーを使い入力を管理する
  final myController = TextEditingController();

  @override
  // ウィジェットが破棄されるときにコントローラーを解放する
  void dispose() {
    myController.dispose();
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
          //タイマーの名前を記入
          Row(
            children: [
              Text("  タイマーの名前"),
              SizedBox(width: 30),
              SizedBox(
                width: 250,
                //入力部分
                child: TextField(
                  controller: myController,
                  //hitTextは入力欄に何も書かれていないときに表示するテキスト
                  decoration: InputDecoration(hintText: "タイマーの名前"),
                  //入力が完了したときの処理
                  onSubmitted: (text /*ストリング型の変数*/) {
                    //TODO:入力されたテキストの値を保存する処理
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 150),
        ],
      ),
    );
  }
}
