// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Hayalo';

  @override
  String get next => '다음';

  @override
  String get back => '뒤로';

  @override
  String get cancel => '취소';

  @override
  String get ok => '확인';

  @override
  String get save => '저장';

  @override
  String get close => '닫기';

  @override
  String get onboardingLanguageTitle => '언어를 골라 주세요';

  @override
  String get onboardingPaperTitle => '종이와 연필을 준비해요!';

  @override
  String get onboardingPaperBody =>
      'Hayalo는 진짜 종이와 연필로 사용해요. 아이는 화면에서 한 단계씩 보고 종이에 따라 그려요.';

  @override
  String get onboardingProfileTitle => '누가 그리나요?';

  @override
  String get onboardingInterestsTitle => '무엇을 그리고 싶어요?';

  @override
  String get onboardingInterestsHint => '원하는 만큼 골라요.';

  @override
  String get onboardingStart => '그리기 시작';

  @override
  String get interestSea => '바다';

  @override
  String get interestAnimals => '동물';

  @override
  String get interestCute => '귀여운 것들';

  @override
  String get interestDinosaurs => '공룡';

  @override
  String get interestSpace => '우주';

  @override
  String get interestFairy => '동화';

  @override
  String get profileName => '이름';

  @override
  String get profileAvatar => '친구를 골라요';

  @override
  String get profileAge => '나이';

  @override
  String get profileLeftHanded => '왼손잡이';

  @override
  String get profileLeftHandedHint => '그리는 손이 선을 가리지 않도록 그림을 좌우로 뒤집어 보여 줘요.';

  @override
  String get profilePickTitle => '오늘은 누가 그려요?';

  @override
  String get profileAdd => '추가';

  @override
  String get profileEdit => '프로필 편집';

  @override
  String get profileNew => '새 프로필';

  @override
  String get profileDelete => '프로필 삭제';

  @override
  String get profileDeleteTitle => '이 프로필을 삭제할까요?';

  @override
  String profileDeleteBody(String name) {
    return '$name의 그림, 진행 상황, 나의 세상이 이 기기에서 삭제됩니다. 되돌릴 수 없어요.';
  }

  @override
  String get profileDeleteConfirm => '삭제';

  @override
  String get mapGallery => '내 그림';

  @override
  String get mapSwitchProfile => '프로필 바꾸기';

  @override
  String get mapLessonLocked => '먼저 앞의 그림을 끝내요.';

  @override
  String get mapComingSoon => '새 그림이 곧 와요!';

  @override
  String get mapEmpty => '아직 배울 그림이 없어요.';

  @override
  String playerStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get playerPrevious => '이전 단계';

  @override
  String get playerNext => '다음 단계';

  @override
  String get playerReplay => '다시 보기';

  @override
  String get playerDone => '다 그렸어요!';

  @override
  String get playerSoundOn => '소리 켜짐';

  @override
  String get playerSoundOff => '소리 꺼짐';

  @override
  String get playerSpeed => '속도';

  @override
  String get playerLessonMissing => '이 그림은 사용할 수 없어요.';

  @override
  String doneTitle(String name) {
    return '정말 잘했어요, $name!';
  }

  @override
  String get doneBody => '그림을 다 그렸어요. 사진을 찍고 그림이 살아 움직이는 걸 봐요!';

  @override
  String get doneTakePhoto => '사진 찍기';

  @override
  String get doneBackToMap => '지도로 돌아가기';

  @override
  String get galleryTitle => '내 그림';

  @override
  String get galleryEmpty => '여기에 그림들이 살게 돼요. 하나 찍어 봐요!';

  @override
  String get galleryAdd => '사진 추가';

  @override
  String get galleryFreeDrawing => '내가 만든 그림';

  @override
  String get gateTitle => '어른만';

  @override
  String get gateBody => '어른에게 풀어 달라고 해요.';

  @override
  String gateQuestion(int a, int b) {
    return '$a × $b = ?';
  }

  @override
  String get gateAnswer => '답';

  @override
  String get gateWrong => '틀렸어요. 이 문제를 풀어 보세요.';

  @override
  String get cameraExplainTitle => '카메라 사용';

  @override
  String get cameraExplainBody =>
      'Hayalo는 아이의 그림을 찍을 때만 카메라를 사용합니다. 사진은 이 기기에 남고, Hayalo는 사진을 어디로도 보내지 않습니다.';

  @override
  String get cameraExplainContinue => '계속';

  @override
  String get cameraUnavailable => '카메라를 열 수 없어요. 기기 설정에서 카메라 권한을 확인해 주세요.';

  @override
  String get cameraHint => '종이 전체가 틀 안에 들어오게 해요.';

  @override
  String get cameraShutter => '사진 찍기';

  @override
  String get processingTitle => '그림이 살아나는 중…';

  @override
  String get aliveTitle => '그림이 살아났어요!';

  @override
  String alivePraise(String name) {
    return '멋진 그림이에요, $name!';
  }

  @override
  String get aliveAgain => '다시 그리기';

  @override
  String get aliveContinue => '계속';

  @override
  String get cornersHint => '종이를 찾지 못했어요. 네 개의 점을 종이 모서리로 옮겨 주세요.';

  @override
  String get cornersSkip => '이대로 둘래요';

  @override
  String get playerTrace => '카메라로 종이 위에 따라 그리기';

  @override
  String get traceHint => '카메라가 종이를 내려다보도록 휴대폰을 컵에 기대 세워요. 선을 끌고 벌려서 종이에 맞춰요.';

  @override
  String get traceOpacity => '선 진하기';

  @override
  String get traceLock => '화면 잠그기';

  @override
  String get traceUnlock => '길게 눌러 잠금 해제';

  @override
  String get mapWorld => '나의 세상';

  @override
  String get worldEmpty => '그림들을 여기로 데려와요! 그림이 살아나면 \'나의 세상에 넣기\'를 눌러요.';

  @override
  String get sceneOcean => '바다';

  @override
  String get sceneForest => '숲';

  @override
  String get sceneSky => '하늘';

  @override
  String get sceneRoom => '방';

  @override
  String get sceneValley => '공룡 계곡';

  @override
  String get sceneSpace => '우주';

  @override
  String get sceneFairyland => '동화 나라';

  @override
  String get aliveAddWorld => '나의 세상에 넣기';

  @override
  String get aliveSeeWorld => '나의 세상에서 보기';

  @override
  String get parentTitle => '부모님';

  @override
  String get parentMinutesThisWeek => '이번 주 그린 시간(분)';

  @override
  String get parentLessonsDone => '배운 그림';

  @override
  String get parentSkills => '익힌 것';

  @override
  String get parentNothingYet => '아직 없어요.';

  @override
  String get parentThenNow => '그때 / 지금';

  @override
  String get parentThenNowHint =>
      '같은 그림을 30일 이상 지나 다시 그리면 처음 그림과 최근 그림이 여기에 나란히 보여요.';

  @override
  String get parentThen => '그때';

  @override
  String get parentNow => '지금';

  @override
  String get parentRecent => '최근 그림';

  @override
  String get parentUnlockAll => '모든 그림 열기';

  @override
  String get parentSubscribed => '모든 그림이 열려 있어요. 감사합니다!';

  @override
  String get skillOval => '타원';

  @override
  String get skillTriangle => '삼각형';

  @override
  String get skillCircle => '원';

  @override
  String get skillLine => '선';

  @override
  String get skillCurve => '곡선';

  @override
  String get skillPattern => '무늬';

  @override
  String get skillSymmetry => '대칭';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsSound => '내레이션과 소리';

  @override
  String get settingsNotifications => '매일 그리기 알림';

  @override
  String get settingsNotificationsHint => '다음 버전에서 제공돼요.';

  @override
  String get settingsProfiles => '아이들';

  @override
  String get settingsRestore => '구매 복원';

  @override
  String get settingsRestoreAsked => '스토어에 이전 구매를 요청했어요.';

  @override
  String get settingsRedeem => '오퍼 코드 사용';

  @override
  String get settingsAccessCode => '액세스 코드';

  @override
  String get settingsAccessCodeWrong => '유효하지 않은 코드입니다.';

  @override
  String get settingsPrivacy => '개인정보';

  @override
  String get settingsPrivacyBody =>
      'Hayalo는 어떤 데이터도 수집하지 않습니다. 계정, 분석, 광고가 없습니다. 그림은 이 기기에 남고, 부모님이 휴대폰의 공유 메뉴로 공유할 때만 기기 밖으로 나갑니다. 네트워크 통신은 App Store 또는 Google Play 구매뿐입니다.';

  @override
  String get paywallTitle => '온 가족을 위한 Hayalo 전체';

  @override
  String get paywallFirstTitle => '아이가 첫 그림을 완성했어요!';

  @override
  String get paywallThanks => '감사합니다! 이제 모든 그림이 열렸어요.';

  @override
  String get paywallPointLessons => '모든 그리기 코스와 앞으로 추가될 새 그림';

  @override
  String get paywallPointProfiles => '이 기기에서 아이 최대 5명';

  @override
  String get paywallPointNoAds => '광고는 절대 없어요';

  @override
  String get paywallPointOffline => '오프라인에서 작동하고, 그림은 기기에 남아요';

  @override
  String get paywallStoreUnavailable => '지금은 스토어에 연결할 수 없어요. 무료 그림은 계속 열려 있어요.';

  @override
  String get paywallYearly => '연간';

  @override
  String get paywallMonthly => '월간';

  @override
  String get paywallLifetime => '평생 (한 번 결제)';

  @override
  String get paywallTrial => '7일 무료, 이후 연간';

  @override
  String get paywallLegal => '구독은 자동으로 갱신되며 스토어 계정 설정에서 언제든지 해지할 수 있습니다.';

  @override
  String gateWords(String words) {
    return '이 수를 숫자로 입력하세요: $words';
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
  String get reviewTitle => 'Hayalo가 마음에 드세요?';

  @override
  String get reviewBody =>
      '아이가 그림 세 개를 살아 움직이게 했어요. 짧은 평가가 다른 가족이 Hayalo를 찾는 데 도움이 됩니다.';

  @override
  String get reviewYes => 'Hayalo 평가하기';

  @override
  String get reviewLater => '나중에';

  @override
  String get share => '공유';

  @override
  String get clipMaking => '동영상을 만드는 중…';

  @override
  String get clipTagline => '그리면, 살아나요.';

  @override
  String get shareText => '종이에 그리고, Hayalo로 살아났어요.';

  @override
  String get clipFailed => '동영상을 만들 수 없었어요.';

  @override
  String get skillSquare => '사각형';

  @override
  String get skillArc => '호';

  @override
  String get skillWavyLine => '물결선';

  @override
  String get skillZigzag => '지그재그';

  @override
  String get skillSpiral => '나선';

  @override
  String get skillStar => '별';

  @override
  String get questTitle => '오늘의 미션';

  @override
  String questLesson(String title) {
    return '오늘의 그림: $title';
  }

  @override
  String get questOwn => '좋아하는 걸 그리고 사진을 찍어요!';

  @override
  String get questHint => '그림이 살아나면 미션 완료!';

  @override
  String get questStart => '시작';

  @override
  String get questDone => '완료!';

  @override
  String questStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 연속',
    );
    return '$_temp0';
  }

  @override
  String get aliveQuestDone => '오늘의 미션을 완료했어요!';

  @override
  String aliveNewBadge(String name) {
    return '새 배지: $name';
  }

  @override
  String get badgesTitle => '내 배지';

  @override
  String get mapBadges => '내 배지';

  @override
  String get badgeLocked => '아직이에요';

  @override
  String get badgeFirstDrawing => '첫 그림';

  @override
  String get badgeFirstDrawingHow => '첫 그림이 살아났어요.';

  @override
  String get badgeDrawings5 => '그림 다섯 개';

  @override
  String get badgeDrawings5How => '그림 다섯 개가 살아났어요.';

  @override
  String get badgeDrawings20 => '그림 스무 개';

  @override
  String get badgeDrawings20How => '그림 스무 개가 살아났어요.';

  @override
  String get badgeOwn3 => '엄청난 상상력';

  @override
  String get badgeOwn3How => '내가 생각한 그림 세 개가 살아났어요.';

  @override
  String get badgeQuests3 => '미션 스타';

  @override
  String get badgeQuests3How => '오늘의 미션을 세 번 완료했어요.';

  @override
  String get badgeQuests10 => '미션 챔피언';

  @override
  String get badgeQuests10How => '오늘의 미션을 열 번 완료했어요.';

  @override
  String get badgeWorld10 => '세상 만들기 대장';

  @override
  String get badgeWorld10How => '나의 세상에 그림 열 개가 살고 있어요.';

  @override
  String badgePath(String path) {
    return '$path 마스터';
  }

  @override
  String badgePathHow(String path) {
    return '$path 코스의 모든 수업을 끝냈어요.';
  }

  @override
  String artBookButton(String year) {
    return '$year 아트북 (PDF)';
  }

  @override
  String get artBookHint => '한 해의 모든 그림을 인쇄해서 간직할 수 있는 책으로.';

  @override
  String artBookYear(String year) {
    return '$year년의 그림';
  }

  @override
  String get artBookOwn => '내가 만든 그림';

  @override
  String artBookSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '그림 $count개',
    );
    return '$_temp0';
  }

  @override
  String get artBookClosing => '계속 그려요!';

  @override
  String get artBookMaking => '책을 만드는 중…';

  @override
  String get artBookFailed => '책을 만들 수 없었어요.';

  @override
  String get artBookShareText => 'Hayalo로 그린 한 해의 그림.';

  @override
  String get linkPrivacyPolicy => '개인정보 처리방침';

  @override
  String get linkTerms => '이용 약관';

  @override
  String get paywallFailed => '구매를 완료하지 못했어요.';

  @override
  String get paywallPending => '구매가 승인을 기다리고 있어요. 승인되면 그림이 열려요.';

  @override
  String get photoSaveFailed => '그림을 저장하지 못했어요. 기기 저장 공간이 부족할 수 있어요.';

  @override
  String get artworkDelete => '그림 삭제';

  @override
  String get artworkDeleteTitle => '이 그림을 삭제할까요?';

  @override
  String get artworkDeleteBody => '이 기기와 나의 세상에서 삭제됩니다. 되돌릴 수 없어요.';
}
