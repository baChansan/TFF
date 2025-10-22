import 'package:flutter/material.dart';
import 'package:focus_timer/focus_rest.dart';
import 'package:focus_timer/normal_timer_set.dart';
import 'package:focus_timer/watch.dart';
import 'set_focus_timer.dart';
import 'set_normal_timer.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'; //通知用
import 'package:shared_preferences/shared_preferences.dart'; //アプリを閉じてもタイマーのデータを保存するためのもの
import 'dart:convert';
import 'watch.dart';
import 'package:flutter/services.dart'; //SystemChromeを使うために必要

//flutter pub add flutter_local_notificationsをインストール（通知機能のため）

//TODO: シンプルな時計も作りたい（画面いっぱいに表示して、設定した時間になったら読み上げる機能を付ける）
//TODO: ：を押した時に削除すると言う項目を出して確認画面を出したのちにリストから削除する機能をつける

void main() {
  //画面を横向きにする(アプリ全体に適応するときはrunAppの前に記述)-----------
  // ウィジェットバインディングが初期化されるのを確実にする
  WidgetsFlutterBinding.ensureInitialized();

  // 画面の向きを横向きのみに固定
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp, // 縦向き（通常）
  ]);
  //------------------------------------------------------------------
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

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  //現在選択しているモードの値を保存(0はタイマー、1はフォーカスタイマー、2は時計)
  int selectedMode = 0;

  //通知を扱うためのクラスのインスタンス化
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  //各タイマーのデータを保存
  List<NormalTimerSet> normalTimerList = [];
  List<FocusRest> focusTimerList = [];

  //SharedPreferencesは文字列で保存するため、リストを文字列化して保存し、文字列をリストに変換することで使用する。
  //shared_preferencesによるFocusRest型のデータの保存を行う関数
  Future<void> saveFocusTimer(List<FocusRest> presets) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. リストの各オブジェクトを.toJson()でMapに変換(toJosonはFocusRestで定義している)
    final List<Map<String, dynamic>> jsonList = presets
        .map((p) => p.toJson())
        .toList();

    // 2. Mapのリストをjson.encode()でJSON文字列（ただの文字列）に変換
    final String jsonString = json.encode(jsonList);

    // 3. 変換した文字列をSharedPreferencesに保存
    await prefs.setString('focus_timer', jsonString);
  }

  Future<void> saveNormalTimer(List<NormalTimerSet> presets) async {
    final prefs = await SharedPreferences.getInstance();

    final List<Map<String, dynamic>> jsonList = presets
        .map((p) => p.toJson())
        .toList();

    final String jsonString = json.encode(jsonList);

    await prefs.setString('normal_timer', jsonString);
  }

  //shared_preferencesに保存したデータを返す（利用する）関数
  Future<List<FocusRest>> loadFocusTimer() async {
    final prefs = await SharedPreferences.getInstance();
    //保存していた文字列を取得する
    final String? jsonString = prefs.getString('focus_timer');

    // データがなければ空のリストを返す
    if (jsonString == null) {
      return [];
    }

    // 1. JSON文字列をjson.decode()でリストに戻す
    final List<dynamic> jsonList = json.decode(jsonString);

    // 2. リストの各要素を.fromJson()でTimerPresetオブジェクトに変換(fromJsonはFocusRestで定義済み)
    final List<FocusRest> presets = jsonList
        .map((json) => FocusRest.fromJson(json))
        .toList();

    return presets;
  }

  Future<List<NormalTimerSet>> loadNormalTimer() async {
    final prefs = await SharedPreferences.getInstance();
    //保存していた文字列を取得する
    final String? jsonString = prefs.getString('normal_timer');

    // データがなければ空のリストを返す
    if (jsonString == null) {
      return [];
    }

    // 1. JSON文字列をjson.decode()でリストに戻す
    final List<dynamic> jsonList = json.decode(jsonString);

    // 2. リストの各要素を.fromJson()でTimerPresetオブジェクトに変換(fromJsonはFocusRestで定義済み)
    final List<NormalTimerSet> presets = jsonList
        .map((json) => NormalTimerSet.fromJson(json))
        .toList();

    return presets;
  }

  //shared_preferencesによって保存していたデータをfocusTimerListに格納
  Future<void> _loadData() async {
    // await を使って非同期関数の結果を待つ
    List<FocusRest> loadedFocus = await loadFocusTimer();
    List<NormalTimerSet> loadedNormal = await loadNormalTimer();
    // 結果を setState() で状態に反映
    setState(() {
      focusTimerList = loadedFocus;
      normalTimerList = loadedNormal;
    });
  }

  @override
  void initState() /*起動時に行う操作*/ {
    super.initState();
    //通知の許可の確認を行う（許可していなかった荒）
    flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    //各モードの導入部分
    final List<Widget> TimerMode = <Widget>[
      //------------------------------------------------------0 NormalTimer------------------------------------------------------
      SizedBox(
        height: 500,
        child: ListView /*（スクロール可能な）リストの表示*/ (
          children: [
            NormalTimerSet(
              title: "テスト",
              focusH: 0,
              focusM: 0,
              focusS: 5,
            ).TimerSet(context),
            for (NormalTimerSet s in normalTimerList) s.TimerSet(context),
            //タイマーを追加するための欄
            ListTile(
              title: Center(
                child: Text("新たなタイマーを追加する", style: TextStyle(fontSize: 13)),
              ),
              onTap: () async {
                Object? testNum = await Navigator.push(
                  context,
                  MaterialPageRoute<NormalTimerSet>(
                    builder: (context) => const SetNormalTimer(),
                  ),
                );
                //保存されずに戻るボタンを押されたときと分岐させる
                if (testNum != null && testNum is NormalTimerSet) {
                  setState(() {
                    normalTimerList.add(testNum); //リストにタイマーの設定を追加
                  });
                  saveNormalTimer(normalTimerList); //関数によって保存
                }
              },
            ),
          ],
        ),
      ),
      //------------------------------------------------------1 FocusTimer------------------------------------------------------
      SizedBox(
        height: 500,
        child: ListView /*（スクロール可能な）リストの表示*/ (
          children: [
            //テストのリスト
            FocusRest(
              title: "テスト",
              focusM: 0,
              focusS: 3,
              restM: 0,
              restS: 3,
            ).TimerSet(context),
            for (FocusRest s in focusTimerList) s.TimerSet(context),
            ListTile(
              title: Center(
                child: Text("新たなタイマーを追加する", style: TextStyle(fontSize: 13)),
              ),
              onTap: () async {
                Object? testNum = await Navigator.push(
                  context,
                  MaterialPageRoute<FocusRest>(
                    builder: (context) => SetFocusTimer(),
                  ),
                );
                if (testNum != null && testNum is FocusRest) {
                  setState(() {
                    focusTimerList.add(testNum); //リストにタイマーの設定を追加
                  });
                  saveFocusTimer(focusTimerList); //関数によって保存
                }
              },
            ),
          ],
        ),
      ),
      //------------------------------------------------------2 watch------------------------------------------------------
      //TODO:時計を横画面でいっぱいに表示する機能を追加する
      SizedBox(
        height: 500,
        child: ListView /*（スクロール可能な）リストの表示*/ (
          children: [
            ListTile(
              title: Text("テスト", style: TextStyle(fontSize: 20)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (context) => Watch()),
                );
              },
            ),
          ],
        ),
      ),
      //------------------------------------------------------------------------------------------------------------------------
    ];
    //アイコンがタップされたときの処理(selectedModeをコールバックで取得するindexに置き換え)
    void onTappedChange(int index) {
      setState(() {
        selectedMode = index;
      });
    }

    //AppBarの上のタイトルの文字を変更
    String menuTitle = "";
    if (selectedMode == 0) {
      menuTitle = "Timer";
    } else if (selectedMode == 1) {
      menuTitle = "FocuTimer";
    } else if (selectedMode == 2) {
      menuTitle = "Watch";
    }

    return Scaffold(
      //画面上部の部分
      appBar: AppBar(
        title: Text(
          menuTitle,
          style: TextStyle(
            fontSize: 30,
            color: const Color.fromARGB(255, 1, 134, 94),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 203, 185, 252),
        toolbarHeight: 70 /*AppBarの部分の大きさを変えることができる(デフォルトで56)*/,
      ),
      //中身(TimerModeの中身を選択されているものに表示する)
      body: Container(child: TimerMode[selectedMode]),

      //画面下の選択されたタブに応じて画面を切り替える
      //bottomNavigationBar
      bottomNavigationBar: BottomNavigationBar(
        //itemを以下のように必ずする
        items: const <BottomNavigationBarItem>[
          //画面下のリストについて記述
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Timer'),
          BottomNavigationBarItem(
            icon: Icon(Icons.hourglass_full),
            label: 'Focus Timer',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.watch), label: 'Watch'),
        ],
        currentIndex: selectedMode, //今現在アクティブなページ番号を指定
        onTap: onTappedChange,
      ),
    );
  }
}
