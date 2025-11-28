//書くリスト、アイコン、文字の大きさをここで保存して、この値を変えればすべてが変わるようにする
class ListSizeNumber {
  //画面の大きさに対するリストの縦の大きさの割合を定義
  late int listSize;
  //こちらも同様で、アイコンのサイズ
  late int IconSize;
  //同様にフォントの大きさ
  late int letterSize;

  ListSizeNumber() {
    listSize = 15;
    IconSize = 35;
    letterSize = 40;
  }
}
