import 'package:flutter/material.dart';

class FocusRest {
  //コンストラクタ
  int focus;
  int rest;
  //

  //
  FocusRest(
    int i, {
    required this.focus /*requiredを付けることで必ず引数を入れないとエラーになる*/,
    required this.rest,
  });
  //
  Widget ListName() {
    return Text("focus: $focus minutes  rest: $rest minutes");
  }
}
