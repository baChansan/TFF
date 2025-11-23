//アラームの情報を保存するリストを作成
//nameはアラームの名前、pathはファイルのパス(pubspec.yaml)
class AlarmList {
  final String name; //音声データの名前
  final String path; //音声データのpath
  const AlarmList({required this.name, required this.path});
}

final List<AlarmList> alarmlist = [
  //normal timer
  AlarmList(name: "とびたち", path: "assets/alarm/alarm1.mp3"), //デフォルト
  //focus timer
  AlarmList(name: "おちつき", path: "assets\alarm\focusalarm1.mp3"), //デフォルト
  //rest timer
  AlarmList(name: "はじまる", path: "assets\alarm\restalarm1.mp3"), //デフォルト
  //時計
  AlarmList(name: "おしらせ", path: "assets/alarm/watchAlarm.mp3"), //デフォルト
];
