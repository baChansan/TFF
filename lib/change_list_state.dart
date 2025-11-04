import 'package:flutter/material.dart';
import 'package:focus_timer/focus_rest.dart';
import 'package:focus_timer/make_normal_timer.dart';
import 'package:focus_timer/make_watch.dart';
import 'package:shared_preferences/shared_preferences.dart'; //アプリを閉じてもタイマーのデータを保存するためのもの
import 'dart:convert';

//状態クラス
//providerで状態を管理する

//これにより別ファイルの変数の状態を変更し画面に反映させることができる
class ChangeListState extends ChangeNotifier {
  // 管理するリストをクラス内に持つ
  final List<MakeNormalTimer> _normalTimerList = []; //_によりブラックボックス化
  final List<FocusRest> _focusTimerList = []; //_によりブラックボックス化
  final List<MakeWatch> _watchList = [];

  // 外部からリストを参照するための getter
  List<MakeNormalTimer> get normalTimerList => _normalTimerList;
  List<FocusRest> get focusTimerList => _focusTimerList;
  List<MakeWatch> get watchList => _watchList;

  //normalTimerに関する記述----------------------------------------------
  //始めにListを作成するときに用いる
  void setNormalTimerList(List<MakeNormalTimer> l) {
    for (MakeNormalTimer m in l) {
      _normalTimerList.add(m);
    }
    notifyListeners();
  }

  //リストを変更した結果をSharedPreferencesに保存する関数
  Future<void> saveNormalTimer(List<MakeNormalTimer> presets) async {
    final prefs = await SharedPreferences.getInstance();

    final List<Map<String, dynamic>> jsonList = presets
        .map((p) => p.toJson())
        .toList();

    final String jsonString = json.encode(jsonList);

    await prefs.setString('normal_timer', jsonString);
  }

  //値が追加されたときの処理
  void addNormalTimerList(MakeNormalTimer m) {
    _normalTimerList.add(m);
    notifyListeners();
  }

  //normalタイマーリストのi番目を削除
  void deleteNormalTimerList(int i) {
    //タイマーを削除する処理
    _normalTimerList.removeAt(i);
    //UIが更新されたことを通知する
    //これによりwatchなどでこれを受け取りUIを更新する
    notifyListeners();
    saveNormalTimer(_normalTimerList);
  }

  //i番目の要素の値を変更
  void changeNormalTimerList(int i, MakeNormalTimer m) {
    _normalTimerList[i] = m;
    notifyListeners();
    saveNormalTimer(_normalTimerList);
  }

  //focusTimerに関する記述------------------------------------------------------------------
  //始めにListを作成するときに用いる
  void setFocusTimerList(List<FocusRest> l) {
    for (FocusRest f in l) {
      _focusTimerList.add(f);
    }
    notifyListeners();
  }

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

  //値を追加するときに用いる
  void addFocusTimerList(FocusRest f) {
    _focusTimerList.add(f);
    notifyListeners();
  }

  //focusタイマーのi番目の要素を削除する
  void updateFocusTimerList(int i) {
    //タイマーを削除する処理
    _focusTimerList.removeAt(i);
    notifyListeners();
  }

  //i番目の要素の値を変更
  void changeFocusTimerList(int i, FocusRest m) {
    _focusTimerList[i] = m;
    notifyListeners();
    saveFocusTimer(_focusTimerList);
  }

  //watchに関する記述------------------------------------------------------------------
  void setWatchList(List<MakeWatch> l) {
    for (MakeWatch f in l) {
      _watchList.add(f);
    }
    notifyListeners();
  }

  //shared_preferencesによるMakeWatch型のデータの保存を行う関数
  Future<void> saveWatch(List<MakeWatch> presets) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. リストの各オブジェクトを.toJson()でMapに変換(toJosonはFocusRestで定義している)
    final List<Map<String, dynamic>> jsonList = presets
        .map((p) => p.toJson())
        .toList();

    // 2. Mapのリストをjson.encode()でJSON文字列（ただの文字列）に変換
    final String jsonString = json.encode(jsonList);

    // 3. 変換した文字列をSharedPreferencesに保存
    await prefs.setString('watch', jsonString);
  }

  void addWatchList(MakeWatch f) {
    _watchList.add(f);
    notifyListeners();
  }

  void deleteWatchList(int i) {
    //タイマーを削除する処理
    _watchList.removeAt(i);
    //UIが更新されたことを通知する
    //これによりwatchなどでこれを受け取りUIを更新する
    notifyListeners();
    saveWatch(_watchList);
  }

  //i番目の要素の値を変更
  void changeWatchList(int i, MakeWatch m) {
    _watchList[i] = m;
    notifyListeners();
    saveWatch(_watchList);
  }
}
