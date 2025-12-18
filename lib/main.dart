import 'package:flutter/material.dart';
import 'package:focus_timer/AdManager.dart';
import 'package:focus_timer/change_list_state.dart';
import 'package:focus_timer/focus_rest.dart';
import 'package:focus_timer/focus_timer.dart';
import 'package:focus_timer/make_normal_timer.dart';
import 'package:focus_timer/make_watch.dart';
import 'package:focus_timer/normal_timer.dart';
import 'package:focus_timer/set_watch.dart';
import 'package:focus_timer/watch.dart';
import 'set_focus_timer.dart';
import 'set_normal_timer.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'; //通知用
import 'package:shared_preferences/shared_preferences.dart'; //アプリを閉じてもタイマーのデータを保存するためのもの
import 'dart:convert';
import 'package:flutter/services.dart'; //SystemChromeを使うために必要
import 'package:provider/provider.dart'; //状態管理パッケージ
import 'package:google_fonts/google_fonts.dart';

//flutter pub add flutter_local_notificationsをインストール（通知機能のため）

void main() {
  //画面を横向きにする(アプリ全体に適応するときはrunAppの前に記述)-----------
  // ウィジェットバインディングが初期化されるのを確実にする
  WidgetsFlutterBinding.ensureInitialized();

  // 画面の向きを横向きのみに固定
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp, // 縦向き（通常）
  ]);
  //------------------------------------------------------------------
  //広告に関する記述---------------------------------------------------
  // アプリ起動と同時に、裏で最初の広告を読み込む
  AdManager.instance.loadAd();
  //------------------------------------------------------------------
  runApp(
    //全体でChangeNotifierクラスを子Widgetから参照できるようになる
    ChangeNotifierProvider(
      create: (context) => ChangeListState(),
      child: const MyApp(),
    ),
  );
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

  Future<List<MakeNormalTimer>> loadNormalTimer() async {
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
    final List<MakeNormalTimer> presets = jsonList
        .map((json) => MakeNormalTimer.fromJson(json))
        .toList();

    return presets;
  }

  Future<List<MakeWatch>> loadWatch() async {
    final prefs = await SharedPreferences.getInstance();
    //保存していた文字列を取得する
    final String? jsonString = prefs.getString('watch');

    // データがなければ空のリストを返す
    if (jsonString == null) {
      return [];
    }

    // 1. JSON文字列をjson.decode()でリストに戻す
    final List<dynamic> jsonList = json.decode(jsonString);

    // 2. リストの各要素を.fromJson()でTimerPresetオブジェクトに変換(fromJsonはFocusRestで定義済み)
    final List<MakeWatch> presets = jsonList
        .map((json) => MakeWatch.fromJson(json))
        .toList();

    return presets;
  }

  //shared_preferencesによって保存していたデータをfocusTimerListに格納
  Future<void> _loadData() async {
    // await を使って非同期関数の結果を待つ
    List<FocusRest> loadedFocus = await loadFocusTimer();
    List<MakeNormalTimer> loadedNormal = await loadNormalTimer();
    List<MakeWatch> loadedWatch = await loadWatch();

    // providerを用いて管理するためproviderで更新
    //readは値の取得などを行う(UIは更新しない)
    context.read<ChangeListState>().setNormalTimerList(loadedNormal);
    context.read<ChangeListState>().setFocusTimerList(loadedFocus);
    context.read<ChangeListState>().setWatchList(loadedWatch);
  }

  @override
  void initState() /*起動時に行う操作*/ {
    super.initState();
    //通知の許可の確認を行う（許可していなかった場合）
    flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    _loadData();
  }

  //リストで広告が表示されるようになる数
  final int maxList = 4;
  @override
  Widget build(BuildContext context) {
    final normalTimerListState = context
        .watch<ChangeListState>()
        .normalTimerList;
    final focusTimerListState = context.watch<ChangeListState>().focusTimerList;
    final WatchListState = context.watch<ChangeListState>().watchList;
    double t = 2; /*Dividerの線の厚さ*/
    /*Dividerの線の色*/
    Color linecolor = const Color.fromARGB(255, 145, 144, 144);
    //新たに追加するリストの背景の色
    Color addListButtonColor = Color.fromARGB(255, 255, 183, 255);
    //新たに追加するボタンの文字の大きさ(screenHeight/newTimerHeight)
    final int newTimerHeight = 60;
    //画面の縦の幅
    final screenHeight = MediaQuery.of(context).size.height;

    //各モードの導入部分
    final List<Widget> TimerMode = <Widget>[
      //------------------------------------------------------0 NormalTimer------------------------------------------------------
      Column(
        children: [
          Expanded(
            child: ListView.builder /*（スクロール可能な）リストの表示*/ (
              itemCount: normalTimerListState.length + 1,
              //まずタイマーリストの構築
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: linecolor, width: t),
                    ),
                  ),
                  child:
                      index <
                          normalTimerListState
                              .length //返すwidgetを3項演算子で分岐する(:の左がtrue)
                      ? normalTimerListState[index].TimerSet(context)
                      //タイマーを追加するための処理
                      : SizedBox(
                          height: screenHeight / 15,
                          child: ListTile(
                            tileColor: addListButtonColor,
                            title: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (normalTimerListState.length < maxList)
                                  Text(
                                    "新たなタイマーを追加する",
                                    style: TextStyle(
                                      fontSize: screenHeight / newTimerHeight,
                                    ),
                                  )
                                else
                                  Text(
                                    "新たなタイマーを追加する(Ad)",
                                    style: TextStyle(
                                      fontSize: screenHeight / newTimerHeight,
                                    ),
                                  ),
                              ],
                            ),
                            onTap: () async {
                              //広告をみたらtrue
                              bool Adcheck = false;
                              //リストがすでに5個以上作られているとき.広告を表示してタイマーを作るかどうか聞く
                              if (normalTimerListState.length >= maxList) {
                                Adcheck = await showAdCheck(context);
                                if (!Adcheck) return;
                              }
                              Object? testNum = await Navigator.push(
                                context,
                                MaterialPageRoute<MakeNormalTimer>(
                                  builder: (context) => const SetNormalTimer(),
                                ),
                              );
                              if (normalTimerListState.length >= maxList) {
                                if (testNum != null &&
                                    testNum is MakeNormalTimer) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (context) =>
                                          NormalTimer.toMake(testNum),
                                    ),
                                  );
                                }
                              } else {
                                //保存されずに戻るボタンを押されたときと分岐させる
                                if (testNum != null &&
                                    testNum is MakeNormalTimer) {
                                  context
                                      .read<ChangeListState>()
                                      .addNormalTimerList(testNum);
                                  context
                                      .read<ChangeListState>()
                                      .saveNormalTimer(
                                        context
                                            .read<ChangeListState>()
                                            .normalTimerList,
                                      ); //関数によって保存
                                }
                              }
                            },
                          ),
                        ),
                );
              },
            ),
          ),
        ],
      ),
      //------------------------------------------------------1 FocusTimer------------------------------------------------------
      Column(
        children: [
          Expanded /*Expandedを用いる*/ (
            child: ListView.builder /*（スクロール可能な）リストの表示*/ (
              itemCount: focusTimerListState.length + 1,
              //まずタイマーリストの構築
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: linecolor, width: t),
                    ),
                  ),
                  child:
                      index <
                          focusTimerListState
                              .length //返すwidgetを3項演算子で分岐する(:の左がtrue)
                      ? focusTimerListState[index].TimerSet(context)
                      : SizedBox(
                          height: screenHeight / 15,
                          child: ListTile(
                            tileColor: addListButtonColor,
                            title: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (focusTimerListState.length < maxList)
                                  Text(
                                    "新たなタイマーを追加する",
                                    style: TextStyle(
                                      fontSize: screenHeight / newTimerHeight,
                                    ),
                                  )
                                else
                                  Text(
                                    "新たなタイマーを追加する(Ad)",
                                    style: TextStyle(
                                      fontSize: screenHeight / newTimerHeight,
                                    ),
                                  ),
                              ],
                            ),
                            onTap: () async {
                              //広告をみたらtrue
                              bool Adcheck = false;
                              if (focusTimerListState.length >= maxList) {
                                Adcheck = await showAdCheck(context);
                                if (!Adcheck) return;
                              }
                              Object? testNum = await Navigator.push(
                                context,
                                MaterialPageRoute<FocusRest>(
                                  builder: (context) => SetFocusTimer(),
                                ),
                              );
                              if (focusTimerListState.length >= maxList) {
                                if (testNum != null && testNum is FocusRest) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (context) =>
                                          FocusTimer.toMake(testNum),
                                    ),
                                  );
                                }
                              } else {
                                if (testNum != null && testNum is FocusRest) {
                                  context
                                      .read<ChangeListState>()
                                      .addFocusTimerList(testNum);
                                  context
                                      .read<ChangeListState>()
                                      .saveFocusTimer(
                                        context
                                            .read<ChangeListState>()
                                            .focusTimerList,
                                      ); //関数によって保存
                                }
                              }
                            },
                          ),
                        ),
                );
              },
            ),
          ),
        ],
      ),
      //------------------------------------------------------2 watch------------------------------------------------------
      Column(
        children: [
          Expanded(
            child: ListView.builder /*（スクロール可能な）リストの表示*/ (
              itemCount: WatchListState.length + 1,
              //まずタイマーリストの構築
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: linecolor, width: t),
                    ),
                  ),
                  child:
                      index <
                          WatchListState
                              .length //返すwidgetを3項演算子で分岐する(:の左がtrue)
                      ? WatchListState[index].watchSet(context)
                      : SizedBox(
                          height: screenHeight / 15,
                          child: ListTile(
                            tileColor: addListButtonColor,
                            title: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (WatchListState.length < maxList)
                                  Text(
                                    "新たなタイマーを追加する",
                                    style: TextStyle(
                                      fontSize: screenHeight / newTimerHeight,
                                    ),
                                  )
                                else
                                  Text(
                                    "新たなタイマーを追加する(Ad)",
                                    style: TextStyle(
                                      fontSize: screenHeight / newTimerHeight,
                                    ),
                                  ),
                              ],
                            ),
                            onTap: () async {
                              //広告をみたらtrue
                              bool Adcheck = false;
                              if (WatchListState.length >= maxList) {
                                Adcheck = await showAdCheck(context);
                                if (!Adcheck) return;
                              }
                              Object? testNum = await Navigator.push(
                                context,
                                MaterialPageRoute<MakeWatch>(
                                  builder: (context) => SetWatch(),
                                ),
                              );
                              if (WatchListState.length >= maxList) {
                                if (testNum != null && testNum is MakeWatch) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (context) =>
                                          Watch.toMake(testNum),
                                    ),
                                  );
                                }
                              } else {
                                if (testNum != null && testNum is MakeWatch) {
                                  context.read<ChangeListState>().addWatchList(
                                    testNum,
                                  );
                                  context.read<ChangeListState>().saveWatch(
                                    context.read<ChangeListState>().watchList,
                                  ); //関数によって保存
                                }
                              }
                            },
                          ),
                        ),
                );
              },
            ),
          ),
        ],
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
      menuTitle = "FocusTimer";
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
        actions: [
          IconButton(
            onPressed: () {
              showInformation(context);
            },
            icon: Icon(Icons.info),
          ),
        ],
        backgroundColor: const Color.fromARGB(255, 203, 185, 252),
        toolbarHeight: 70 /*AppBarの部分の大きさを変えることができる(デフォルトで56)*/,
      ),
      backgroundColor: Colors.white,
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

  //設定した時計のアラームなどを確認、変更する
  void showInformation(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, //画面の外をタップしても消えないようにする

      builder: (BuildContext dialogContext) {
        var bodyFont = GoogleFonts.kosugi;
        var EbodyFont = GoogleFonts.notoSans;
        return AlertDialog(
          backgroundColor: Color.fromARGB(255, 213, 231, 255),
          title: Text("このアプリについて", style: bodyFont()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  style: bodyFont(),
                  children: [
                    TextSpan(text: "基本的に時間が見える状況で使用していただくことを想定しているため、"),
                    TextSpan(
                      text: "画面を開いていないとアラームや音声が再生されません。",
                      style: bodyFont(fontSize: 14, color: Colors.red),
                    ),
                    TextSpan(
                      text: "また、作業や勉強のために用いる方は集中モードなどで通知をオフにすることをおすすめいたします",
                    ),
                  ],
                ),
              ),
              //normaltimer
              Text("～Timer～", style: EbodyFont(fontSize: 17)),
              Text(
                "通常のカウントダウンタイマーです。通知をオンにするとバックグラウンドでタイマーが0になったときに通知されるようになります。",
                style: bodyFont(fontSize: 14),
              ),
              //focustimer
              Text("～Focus Timer～", style: EbodyFont(fontSize: 17)),
              Text(
                "2種類のタイマーが交互に作動し、一方は作業時間もう一方は(短時間の)休憩時間とすることで高い集中力で作業するのに最適です。(※バックグラウンドへ行くとタイマーが止まっていしまいます)",
                style: bodyFont(fontSize: 14),
              ),
              //watch
              Text("～Watch～", style: EbodyFont(fontSize: 17)),
              Text(
                "置時計として利用できます。設定によって指定の時刻を音声によってお知らせいたします。",
                style: bodyFont(fontSize: 14),
              ),
            ],
          ), //ダイアログの警告文
          actions: [
            //okボタン
            TextButton(
              child: Text("OK", style: bodyFont()),
              onPressed: () => Navigator.of(dialogContext).pop(), //ダイアログを閉じる
            ),
          ],
        );
      },
    );
  }

  //設定した時計のアラームなどを確認、変更する
  Future<bool> showAdCheck(BuildContext context) async {
    bool? result = await showDialog(
      context: context,
      barrierDismissible: false, //画面の外をタップしても消えないようにする

      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Color.fromARGB(255, 246, 212, 253),
          title: Text("広告を見る"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //ダイアログの警告文
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "リストに追加できるのは$maxList個までです。広告を見ることで追加でタイマーを作成できます。",
                    ),
                    TextSpan(
                      text: "ただし、そのタイマーはリストには保存されないのでご注意ください。",
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            //キャンセル
            TextButton(
              child: Text("キャンセル"),
              onPressed: () {
                Navigator.of(dialogContext).pop(false); //ダイアログを閉じ,falseを返す
              },
            ),
            //キャンセル
            TextButton(
              child: Text("広告を見る"),
              onPressed: () async {
                bool Adcheck = await AdManager.instance.showAd2_addTimer();
                Navigator.of(dialogContext).pop(Adcheck); //ダイアログを閉じる
              },
            ),
          ],
        );
      },
    );
    return result ?? false;
  }
}
