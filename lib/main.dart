import 'package:flutter/material.dart';
import 'focus_timer.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'メニュー',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  get focusrest => null;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //画面上部の部分
      appBar: AppBar(
        title: Text(
          "home",
          style: TextStyle(
            fontSize: 30,
            color: const Color.fromARGB(255, 1, 134, 94),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 203, 185, 252),
        toolbarHeight: 70 /*AppBarの部分の大きさを変えることができる(デフォルトで56)*/,
      ),
      //
      //中身
      body: Container(
        child: SizedBox(
          height: 500,
          child: ListView /*（スクロール可能な）リストの表示*/ (
            children: [
              //デフォルトのリスト
              ListTile(
                title: Text("デフォルト", style: TextStyle(fontSize: 20)),

                //画面推移
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) =>
                          const FocusTimer(focus: 25, rest: 5),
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
              ),
              //デフォルトのリストend
              //短めのリスト
              ListTile(
                title: Text("短め", style: TextStyle(fontSize: 20)),

                //画面推移
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) =>
                          const FocusTimer(focus: 10, rest: 3),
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
              ),
              //短めのリストend
              //テストのリスト
              ListTile(
                title: Text("テスト", style: TextStyle(fontSize: 20)),

                //画面推移
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => const FocusTimer(focus: 1, rest: 1),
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
              ),
              //テストのリストend
            ],
          ),
        ),
      ),
    );
  }
}
