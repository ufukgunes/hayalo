// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Hayalo';

  @override
  String get next => 'つぎへ';

  @override
  String get back => 'もどる';

  @override
  String get cancel => 'キャンセル';

  @override
  String get ok => 'OK';

  @override
  String get save => '保存';

  @override
  String get close => 'とじる';

  @override
  String get onboardingLanguageTitle => '言語をえらんでね';

  @override
  String get onboardingPaperTitle => '紙とえんぴつを用意しよう！';

  @override
  String get onboardingPaperBody =>
      'Hayaloは本物の紙とえんぴつで使います。お子さまは画面で一つずつ手順を見て、紙にかきます。';

  @override
  String get onboardingProfileTitle => 'だれがかくの？';

  @override
  String get onboardingInterestsTitle => 'なにをかくのがすき？';

  @override
  String get onboardingInterestsHint => 'いくつでもえらべるよ。';

  @override
  String get onboardingStart => 'かきはじめる';

  @override
  String get interestSea => 'うみ';

  @override
  String get interestAnimals => 'どうぶつ';

  @override
  String get interestCute => 'かわいいもの';

  @override
  String get interestDinosaurs => 'きょうりゅう';

  @override
  String get interestSpace => 'うちゅう';

  @override
  String get interestFairy => 'おとぎばなし';

  @override
  String get profileName => 'なまえ';

  @override
  String get profileAvatar => 'なかまをえらぼう';

  @override
  String get profileAge => 'ねんれい';

  @override
  String get profileLeftHanded => '左きき';

  @override
  String get profileLeftHandedHint => 'かく手で線がかくれないように、絵を左右反転して表示します。';

  @override
  String get profilePickTitle => 'きょうはだれがかく？';

  @override
  String get profileAdd => 'ついか';

  @override
  String get profileEdit => 'プロフィールを編集';

  @override
  String get profileNew => '新しいプロフィール';

  @override
  String get profileDelete => 'プロフィールを削除';

  @override
  String get profileDeleteTitle => 'このプロフィールを削除しますか？';

  @override
  String profileDeleteBody(String name) {
    return '$nameさんの絵、進み具合、マイワールドがこの端末から削除されます。元に戻せません。';
  }

  @override
  String get profileDeleteConfirm => '削除';

  @override
  String get mapGallery => 'わたしの絵';

  @override
  String get mapSwitchProfile => 'プロフィールをかえる';

  @override
  String get mapLessonLocked => 'まえの絵をさきにかきおえよう。';

  @override
  String get mapComingSoon => '新しい絵がもうすぐくるよ！';

  @override
  String get mapEmpty => 'まだならう絵がありません。';

  @override
  String playerStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get playerPrevious => 'まえの手順';

  @override
  String get playerNext => 'つぎの手順';

  @override
  String get playerReplay => 'もう一度見る';

  @override
  String get playerDone => 'できた！';

  @override
  String get playerSoundOn => '音あり';

  @override
  String get playerSoundOff => '音なし';

  @override
  String get playerSpeed => 'はやさ';

  @override
  String get playerLessonMissing => 'この絵は使えません。';

  @override
  String doneTitle(String name) {
    return 'よくできたね、$name！';
  }

  @override
  String get doneBody => '絵ができたね。写真をとって、絵がうごきだすのを見よう！';

  @override
  String get doneTakePhoto => '写真をとる';

  @override
  String get doneBackToMap => 'マップにもどる';

  @override
  String get galleryTitle => 'わたしの絵';

  @override
  String get galleryEmpty => 'ここにあなたの絵がならぶよ。一枚とってみよう！';

  @override
  String get galleryAdd => '写真をついか';

  @override
  String get galleryFreeDrawing => 'じぶんの絵';

  @override
  String get gateTitle => 'おとなの方へ';

  @override
  String get gateBody => 'おとなの人にといてもらってね。';

  @override
  String gateQuestion(int a, int b) {
    return '$a × $b = ?';
  }

  @override
  String get gateAnswer => 'こたえ';

  @override
  String get gateWrong => 'ちがいます。こちらをどうぞ。';

  @override
  String get cameraExplainTitle => 'カメラの使用';

  @override
  String get cameraExplainBody =>
      'Hayaloはお子さまの絵を撮るためだけにカメラを使います。写真はこの端末に残り、Hayaloがどこかへ送ることはありません。';

  @override
  String get cameraExplainContinue => 'つづける';

  @override
  String get cameraUnavailable => 'カメラを開けませんでした。端末の設定でカメラの許可を確認してください。';

  @override
  String get cameraHint => '紙ぜんたいをわくの中に入れてね。';

  @override
  String get cameraShutter => '写真をとる';

  @override
  String get processingTitle => '絵がうごきだすよ…';

  @override
  String get aliveTitle => '絵がうごきだした！';

  @override
  String alivePraise(String name) {
    return 'すてきな絵だね、$name！';
  }

  @override
  String get aliveAgain => 'もう一度かく';

  @override
  String get aliveContinue => 'つづける';

  @override
  String get cornersHint => '紙が見つかりませんでした。4つの点を紙のかどまでうごかしてね。';

  @override
  String get cornersSkip => 'このままでいい';

  @override
  String get playerTrace => 'カメラで紙の上をなぞる';

  @override
  String get traceHint =>
      'カメラが紙を見下ろすように、スマホをコップに立てかけてね。線をドラッグしたりひろげたりして紙に合わせよう。';

  @override
  String get traceOpacity => '線のこさ';

  @override
  String get traceLock => '画面をロック';

  @override
  String get traceUnlock => '長おしでロック解除';

  @override
  String get mapWorld => 'マイワールド';

  @override
  String get worldEmpty => 'ここに絵をつれてこよう！絵がうごきだしたら「マイワールドにいれる」をタップしてね。';

  @override
  String get sceneOcean => 'うみ';

  @override
  String get sceneForest => 'もり';

  @override
  String get sceneSky => 'そら';

  @override
  String get sceneRoom => 'おへや';

  @override
  String get sceneValley => 'きょうりゅうの谷';

  @override
  String get sceneSpace => 'うちゅう';

  @override
  String get sceneFairyland => 'おとぎの国';

  @override
  String get aliveAddWorld => 'マイワールドにいれる';

  @override
  String get aliveSeeWorld => 'マイワールドで見る';

  @override
  String get parentTitle => '保護者';

  @override
  String get parentMinutesThisWeek => '今週お絵かきした分数';

  @override
  String get parentLessonsDone => '覚えた絵';

  @override
  String get parentSkills => 'できるようになったこと';

  @override
  String get parentNothingYet => 'まだありません。';

  @override
  String get parentThenNow => 'まえ / いま';

  @override
  String get parentThenNowHint => '同じ絵を30日以上あけてもう一度かくと、最初と最新の絵がここにならびます。';

  @override
  String get parentThen => 'まえ';

  @override
  String get parentNow => 'いま';

  @override
  String get parentRecent => 'さいきんの絵';

  @override
  String get parentUnlockAll => 'すべての絵をひらく';

  @override
  String get parentSubscribed => 'すべての絵がひらいています。ありがとうございます！';

  @override
  String get skillOval => 'だ円';

  @override
  String get skillTriangle => '三角';

  @override
  String get skillCircle => 'まる';

  @override
  String get skillLine => '線';

  @override
  String get skillCurve => '曲線';

  @override
  String get skillPattern => 'もよう';

  @override
  String get skillSymmetry => '左右対称';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsSound => 'ナレーションと音';

  @override
  String get settingsNotifications => '毎日のお絵かきリマインダー';

  @override
  String get settingsNotificationsHint => '今後のバージョンで対応予定です。';

  @override
  String get settingsProfiles => '子ども';

  @override
  String get settingsRestore => '購入を復元';

  @override
  String get settingsRestoreAsked => 'ストアに以前の購入を問い合わせました。';

  @override
  String get settingsRedeem => 'オファーコードを使う';

  @override
  String get settingsAccessCode => 'アクセスコード';

  @override
  String get settingsAccessCodeWrong => 'このコードは使えません。';

  @override
  String get settingsPrivacy => 'プライバシー';

  @override
  String get settingsPrivacyBody =>
      'Hayaloはデータを集めません。アカウント、分析、広告はありません。絵はこの端末に残り、保護者がスマホの共有メニューで共有したときだけ端末の外に出ます。通信はApp StoreまたはGoogle Playでの購入だけです。';

  @override
  String get paywallTitle => 'Hayaloのすべてをご家族に';

  @override
  String get paywallFirstTitle => 'お子さまがはじめての絵をかきあげました！';

  @override
  String get paywallThanks => 'ありがとうございます！すべての絵がひらきました。';

  @override
  String get paywallPointLessons => 'すべてのお絵かきコースと、これから増える新しい絵';

  @override
  String get paywallPointProfiles => 'この端末で最大5人のお子さま';

  @override
  String get paywallPointNoAds => '広告はずっとなし';

  @override
  String get paywallPointOffline => 'オフラインで使え、絵は端末に残ります';

  @override
  String get paywallStoreUnavailable => 'いまはストアにつながりません。無料の絵はそのまま使えます。';

  @override
  String get paywallYearly => '年額';

  @override
  String get paywallMonthly => '月額';

  @override
  String get paywallLifetime => '買い切り（1回のお支払い）';

  @override
  String get paywallTrial => '7日間無料、その後は年額';

  @override
  String get paywallLegal => 'サブスクリプションは自動更新され、ストアのアカウント設定からいつでも解約できます。';

  @override
  String gateWords(String words) {
    return 'この数を数字で入力してください：$words';
  }

  @override
  String get gateHundreds => '';

  @override
  String get gateTens => '';

  @override
  String get gateTeens => '';

  @override
  String get gateOnes => '';

  @override
  String get gateTensJoin => '';

  @override
  String get reviewTitle => 'Hayaloはいかがですか？';

  @override
  String get reviewBody =>
      'お子さまの絵が3つうごきだしました。短いレビューが、ほかのご家族がHayaloを見つける助けになります。';

  @override
  String get reviewYes => 'Hayaloを評価する';

  @override
  String get reviewLater => 'あとで';

  @override
  String get share => '共有';

  @override
  String get clipMaking => '動画をつくっています…';

  @override
  String get clipTagline => 'かいて、うごかそう。';

  @override
  String get shareText => '紙にかいて、Hayaloでうごきだしました。';

  @override
  String get clipFailed => '動画をつくれませんでした。';

  @override
  String get skillSquare => '四角';

  @override
  String get skillArc => '弧';

  @override
  String get skillWavyLine => 'なみ線';

  @override
  String get skillZigzag => 'ジグザグ';

  @override
  String get skillSpiral => 'うずまき';

  @override
  String get skillStar => '星';

  @override
  String get questTitle => 'きょうのおだい';

  @override
  String questLesson(String title) {
    return 'きょうの絵：$title';
  }

  @override
  String get questOwn => 'すきなものをかいて、写真をとろう！';

  @override
  String get questHint => '絵がうごきだしたらクリア！';

  @override
  String get questStart => 'はじめる';

  @override
  String get questDone => 'クリア！';

  @override
  String questStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日つづけてクリア',
    );
    return '$_temp0';
  }

  @override
  String get aliveQuestDone => 'きょうのおだいをクリアしたよ！';

  @override
  String aliveNewBadge(String name) {
    return '新しいバッジ：$name';
  }

  @override
  String get badgesTitle => 'わたしのバッジ';

  @override
  String get mapBadges => 'わたしのバッジ';

  @override
  String get badgeLocked => 'まだだよ';

  @override
  String get badgeFirstDrawing => 'はじめての絵';

  @override
  String get badgeFirstDrawingHow => 'はじめての絵がうごきだした。';

  @override
  String get badgeDrawings5 => '5まいの絵';

  @override
  String get badgeDrawings5How => '5まいの絵がうごきだした。';

  @override
  String get badgeDrawings20 => '20まいの絵';

  @override
  String get badgeDrawings20How => '20まいの絵がうごきだした。';

  @override
  String get badgeOwn3 => 'そうぞう力いっぱい';

  @override
  String get badgeOwn3How => 'じぶんで考えた絵が3まいうごきだした。';

  @override
  String get badgeQuests3 => 'おだいスター';

  @override
  String get badgeQuests3How => 'きょうのおだいを3回クリアした。';

  @override
  String get badgeQuests10 => 'おだいチャンピオン';

  @override
  String get badgeQuests10How => 'きょうのおだいを10回クリアした。';

  @override
  String get badgeWorld10 => 'ワールドビルダー';

  @override
  String get badgeWorld10How => 'マイワールドに絵が10まいすんでいる。';

  @override
  String badgePath(String path) {
    return '$pathマスター';
  }

  @override
  String badgePathHow(String path) {
    return '$pathのレッスンをぜんぶおえた。';
  }

  @override
  String artBookButton(String year) {
    return '$year年のアートブック（PDF）';
  }

  @override
  String get artBookHint => 'その年の絵をぜんぶ、印刷してとっておける一冊に。';

  @override
  String artBookYear(String year) {
    return '$year年の絵';
  }

  @override
  String get artBookOwn => 'じぶんの絵';

  @override
  String artBookSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countまいの絵',
    );
    return '$_temp0';
  }

  @override
  String get artBookClosing => 'これからもかこうね！';

  @override
  String get artBookMaking => '本をつくっています…';

  @override
  String get artBookFailed => '本をつくれませんでした。';

  @override
  String get artBookShareText => 'Hayaloでかいた一年分の絵。';

  @override
  String get linkPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get linkTerms => '利用規約';

  @override
  String get paywallFailed => '購入を完了できませんでした。';

  @override
  String get paywallPending => '購入は承認待ちです。承認されると絵が開きます。';

  @override
  String get photoSaveFailed => '絵を保存できませんでした。端末の空き容量が足りない可能性があります。';

  @override
  String get artworkDelete => '絵を削除';

  @override
  String get artworkDeleteTitle => 'この絵を削除しますか？';

  @override
  String get artworkDeleteBody => 'この端末とマイワールドから削除されます。元に戻せません。';
}
