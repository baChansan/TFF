//アラームの情報を保存するリストを作成
//nameはアラームの名前、pathはファイルのパス(pubspec.yaml)
class AlarmList {
  final String name; //音声データの名前
  final String path; //音声データのpath
  const AlarmList({required this.name, required this.path});
  //AlarmLIstをjson型に変換
  Map<String, dynamic> toJson() => {'name': name, 'path': path};
  factory AlarmList.fromJson(Map<String, dynamic> json) {
    return AlarmList(name: json['name'], path: json['path']);
  }
}

List<AlarmList> alarmlist = [
  //normal timer
  AlarmList(name: "とびたち", path: "alarm/alarm1.mp3"), //デフォルト
  //focus timer
  AlarmList(name: "おちつき", path: "alarm/focusalarm1.mp3"),
  AlarmList(name: "ひといき", path: "alarm/focusalarm2.mp3"), //デフォルト
  //rest timer
  AlarmList(name: "はじまる", path: "alarm/restalarm1.mp3"), //デフォルト
  //時計
  AlarmList(name: "おしらせ", path: "alarm/watchAlarm.mp3"), //デフォルト
];

//nameがリストの何番目かを出力する
int getIdx(String name) {
  int idx = 0;
  for (AlarmList a in alarmlist) {
    if (a.name == name) {
      break;
    } else {
      idx++;
    }
  }
  return idx;
}
