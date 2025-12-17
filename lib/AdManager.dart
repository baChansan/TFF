import 'dart:async';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager {
  //シングルトンパターンによって定義
  static final AdManager instance = AdManager._internal();
  //プライベートコンストラクタ(ほかのファイルなどからコンストラクタをもう呼べない)
  AdManager._internal();

  //インタースティシャル広告を用いるための変数
  InterstitialAd? Ad1;
  //アワード広告を用いるための変数
  RewardedAd? Ad2;
  // テスト用ID (Android用)
  final String _adUnitId1 = 'ca-app-pub-3940256099942544/1033173712';
  final String _adUnitId2 = 'ca-app-pub-3940256099942544/5224354917';

  //広告をロードするための関数
  void loadAd() {
    //インタースティシャル広告
    InterstitialAd.load(
      adUnitId: _adUnitId1,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          Ad1 = ad;
          //広告が表紙されたり閉じられたりしたときの動きを設定
          Ad1!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              //使い終わった広告を破棄
              ad.dispose();
              //そして次の広告をまた読み込む
              loadAd();
            },
            // 何かのエラーで表示できなかった時
            onAdFailedToShowFullScreenContent: (ad, err) {
              ad.dispose();
              loadAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          print("広告の読み込みに失敗しました");
        },
      ),
    );
    //アワード広告
    RewardedAd.load(
      adUnitId: _adUnitId2,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad2) {
          Ad2 = ad2;
          //広告が表紙されたり閉じられたりしたときの動きを設定
          Ad2!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad2) {
              //使い終わった広告を破棄
              ad2.dispose();
              //そして次の広告をまた読み込む
              loadAd();
            },
            // 何かのエラーで表示できなかった時
            onAdFailedToShowFullScreenContent: (ad2, err) {
              ad2.dispose();
              loadAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          print("広告の読み込みに失敗しました");
        },
      ),
    );
  }

  //広告を表示する関数
  void showAd1() {
    if (Ad1 != null) {
      Ad1!.show();
    }
    //広告が読み込まれていなかった場合
    else {
      print("まだ広告は読みこまれていないため先へ進む");
    }
  }

  Future<bool> showAd2_addTimer() {
    var completer = Completer<bool>();
    if (Ad2 != null) {
      //もしも途中でとじてしまったとき
      Ad2!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          if (!completer.isCompleted) {
            print("途中で閉じられました");
            completer.complete(false);
          }
        },
        onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
          ad.dispose();
          print("表示エラー: $error");
          if (!completer.isCompleted) {
            completer.complete(false);
          }
        },
      );
      loadAd();
      Ad2!.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          //広告を見終わった後の処理
          //completerに値が代入されているかどうかを調べる
          if (!completer.isCompleted) {
            completer.complete(true);
          }
          loadAd();
        },
      );
    }
    //広告が読み込まれていなかった場合
    else {
      print("まだ広告は読みこまれていないため先へ進む");
      completer.complete(false);
    }
    return completer.future;
  }
}
