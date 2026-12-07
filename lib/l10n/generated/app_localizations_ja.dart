// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'RikiPath';

  @override
  String get toastRegisterSuccessTitle => 'アカウントを作成しました';

  @override
  String get toastRegisterSuccessDescription => '続行するにはメール認証を行ってください。';

  @override
  String get toastVerifyEmailSuccessTitle => 'メール認証が完了しました';

  @override
  String get toastVerifyEmailSuccessDescription => 'ログインできます。';

  @override
  String get toastLoginSuccessTitle => 'ログインしました';

  @override
  String get toastLoginSuccessDescription => 'RikiPathへお帰りなさい。';

  @override
  String get toastProfileUpdateSuccessTitle => 'プロフィールを更新しました';

  @override
  String get toastEmailUpdateSuccessTitle => 'メールアドレスを更新しました';

  @override
  String get toastPasswordChangeSuccessTitle => 'パスワードを変更しました';

  @override
  String get toastAvatarUploadSuccessTitle => 'プロフィール画像を更新しました';

  @override
  String get toastNotificationUpdateSuccessTitle => '通知設定を更新しました';

  @override
  String get toastJlptGoalUpdateSuccessTitle => 'JLPT目標を更新しました';

  @override
  String get toastActionFailedTitle => '操作を完了できませんでした';

  @override
  String get toastAudioFailedTitle => '音声を再生できません';

  @override
  String get languagePickerSemantics => '言語を選択';

  @override
  String get languageMenuTitle => 'Ngôn ngữ / 言語';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageCodeVietnamese => 'VI';

  @override
  String get languageCodeJapanese => 'JA';

  @override
  String get appLanguageTitle => 'アプリの言語';

  @override
  String get appLanguageSubtitle => 'アプリの表示言語を選択してください';

  @override
  String get vietnameseSubLabel => 'ベトナム語';

  @override
  String get japaneseSubLabel => '日本語';

  @override
  String get back => '戻る';

  @override
  String get retry => '再試行';

  @override
  String get clearFilters => '絞り込みを解除';

  @override
  String get all => 'すべて';

  @override
  String get close => '閉じる';

  @override
  String get cancel => 'キャンセル';

  @override
  String get confirm => '確認';

  @override
  String get save => '保存';

  @override
  String get continueLabel => '次へ';

  @override
  String get finish => '完了';

  @override
  String get loading => '読み込み中...';

  @override
  String get preparingLearningContent => 'RikiPathを開いています…';

  @override
  String get preparingLearningSubtext => 'ログイン状態を確認し、学習画面へご案内します。';

  @override
  String get learnerStartupLoadingTitle => '次の学習ステップを確認しています…';

  @override
  String get learnerStartupLoadingSubtitle => 'プロフィールとJLPTの目標を確認しています。';

  @override
  String get learnerStartupOnboardingTitle => '学習設定を開いています…';

  @override
  String get learnerStartupPlacementTitle => 'レベルチェックを開いています…';

  @override
  String get learnerStartupHomeTitle => '学習ホームを開いています…';

  @override
  String get notAvailable => '現在利用できません';

  @override
  String pageNotFound(String uri) {
    return 'ページが見つかりません: $uri';
  }

  @override
  String get navigationHome => 'ホーム';

  @override
  String get navigationLearn => '学習';

  @override
  String get navigationPractice => '練習';

  @override
  String get navigationNotebook => 'ノート';

  @override
  String get navigationProfile => 'マイページ';

  @override
  String get splashTagline => '日本語学習 • JLPT対策';

  @override
  String get authPromotion => '自分に合った日本語学習プラン';

  @override
  String get loginWelcome => 'おかえりなさい！';

  @override
  String get loginSubtitle => 'RikiPathでJLPT合格への学習を続けましょう。';

  @override
  String get studentEmail => 'メールアドレス';

  @override
  String get emailAddress => 'メールアドレス';

  @override
  String get emailHint => 'learner@example.com';

  @override
  String get password => 'パスワード';

  @override
  String get passwordHint => 'パスワードを入力';

  @override
  String get forgotPassword => 'パスワードをお忘れですか？';

  @override
  String get rememberSession => 'この端末でログイン状態を保持する';

  @override
  String get login => 'ログイン';

  @override
  String get loggingIn => 'ログイン中';

  @override
  String get loggingInSubtitle => 'アカウントを確認しています';

  @override
  String get loggingInSemantics => 'ログイン中';

  @override
  String get loginSecureConnection => 'アカウントへ安全に接続しています...';

  @override
  String get loginFailedTitle => 'ログインできません';

  @override
  String get noAccount => 'アカウントをお持ちでないですか？';

  @override
  String get register => '新規登録';

  @override
  String get registerAsMentor => 'メンターに登録する';

  @override
  String get mentorRegistrationPromotion => '知識を分かち合い、JLPT学習者をサポート';

  @override
  String get mentorRegistrationTitle => 'メンターに応募する';

  @override
  String get mentorRegistrationSubtitle =>
      'アカウントを作成し、応募書類を完成させてRikiPathの審査を受けましょう。';

  @override
  String get mentorRegistrationEmail => '連絡先メールアドレス';

  @override
  String get mentorRegistrationEmailHint => 'mentor@example.com';

  @override
  String get mentorRegistrationSubmit => 'アカウントを作成して続ける';

  @override
  String get mentorRegistrationLoginPrompt => 'アカウントをお持ちですか？ログインして応募を続ける';

  @override
  String get mentorCreatingAccountMessage => 'アカウントを作成し、確認メールを送信しています...';

  @override
  String mentorRegistrationCreatedMessage(String email) {
    return '確認コードを$emailに送信しました。メール認証後にログインして応募書類を完成させてください。';
  }

  @override
  String get mentorApplicationTitle => 'メンター応募書類';

  @override
  String get mentorApplicationIntro =>
      'プロフィールと資格証明書を提出し、管理者の審査を受けてください。承認後にメンター権限が付与されます。';

  @override
  String get mentorApplicationPersonal => '個人情報';

  @override
  String get mentorApplicationExpertise => '専門分野と経験';

  @override
  String get mentorApplicationBioRequired => '自己紹介 *';

  @override
  String get mentorApplicationExpertiseRequired => '専門分野 *';

  @override
  String get mentorApplicationJlptRequired => '日本語レベル *';

  @override
  String get mentorApplicationDocumentRequired =>
      '必須：資格証明書（PDF・JPEG・PNG、最大5 MB）を提出前にアップロードしてください。';

  @override
  String get mentorApplicationDocumentUploaded => '資格証明書を非公開ストレージに保存しました。';

  @override
  String get mentorApplicationIncomplete => '提出前に自己紹介、専門分野、日本語レベルを保存してください。';

  @override
  String get mentorApplicationSubmit => '審査に提出する';

  @override
  String get mentorApplicationSubmitting => '提出中...';

  @override
  String get mentorApplicationPending => '審査待ち';

  @override
  String get mentorApplicationStatusLabel => '審査状況';

  @override
  String get mentorApplicationUpload => '資格証明書をアップロード';

  @override
  String get mentorApplicationUploading => 'アップロード中...';

  @override
  String get securityFooter => 'Riki Learningの暗号化セキュリティ';

  @override
  String get registerTitle => 'RikiPathアカウントを作成';

  @override
  String get registerSubtitle => 'あなただけのJLPT学習プランを始めましょう。';

  @override
  String get fullName => '氏名';

  @override
  String get fullNameHint => '山田 太郎';

  @override
  String get minimumSixCharacters => '6文字以上';

  @override
  String get confirmPassword => 'パスワードの確認';

  @override
  String get confirmPasswordHint => 'パスワードを再入力';

  @override
  String get termsPrefix => '登録すると、RikiPathの';

  @override
  String get termsOfService => '利用規約';

  @override
  String get termsJoiner => 'と';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get termsSuffix => 'に同意したものとみなされます。';

  @override
  String get legalPolicyOk => '了解';

  @override
  String get legalPrivacyBody =>
      'RikiPathは、アカウント情報、JLPT学習データ、グループクラスのスケジュールをプラットフォームのプライバシーポリシーに従って保護します。';

  @override
  String get legalTermsBody =>
      'RikiPathアカウントを登録することで、学習規定、クラス登録ルール、およびコミュニティ基準に同意したものとみなされます。';

  @override
  String get registerFailedTitle => 'アカウントを作成できません';

  @override
  String get creatingAccount => 'アカウントを作成中...';

  @override
  String get creatingAccountSemantics => 'アカウントを作成中';

  @override
  String get creatingAccountMessage => '学習者アカウントを作成し、確認メールを送信しています...';

  @override
  String get alreadyHaveAccount => 'すでにアカウントをお持ちですか？';

  @override
  String get accountCreatedStatus => '作成完了';

  @override
  String get accountCreatedTitle => 'アカウントを作成しました';

  @override
  String accountCreatedMessage(String email) {
    return '確認コードを次のメールアドレスに送信しました。\n$email';
  }

  @override
  String get checkEmailVerification => 'メールを確認してアカウントを認証してください。';

  @override
  String get verificationBackendBlocker =>
      'メールに6桁の確認コードが届きます。有効期限は30分です。安全にコード入力へ進むためのアカウント情報がまだ揃っていません。';

  @override
  String get returnToLogin => 'ログインに戻る';

  @override
  String get verifyEmailStatus => 'メール認証';

  @override
  String get emailVerifiedStatus => '認証済み';

  @override
  String get verifyEmailTitle => '確認コードを入力';

  @override
  String get verifyEmailSubtitle => 'メールに届いた6桁のコードを入力してください。';

  @override
  String get verificationCodeSentTo => '確認コードの送信先';

  @override
  String get verificationCodeSentToYourEmail => '確認コードをメールアドレスに送信しました。';

  @override
  String get verificationCode => '確認コード';

  @override
  String get verificationCodeHint => '000000';

  @override
  String get didNotReceiveVerificationCode => 'コードが届きませんか？';

  @override
  String get resendVerificationCode => 'コードを再送信';

  @override
  String resendVerificationCodeIn(String time) {
    return '$time後にコードを再送信';
  }

  @override
  String get resendingVerificationCode => '再送信中...';

  @override
  String get verificationCodeResentMessage => '新しい確認コードをメールに送信しました。';

  @override
  String get resendVerificationFailedTitle => 'コードを再送信できません';

  @override
  String get verify => '認証する';

  @override
  String get verifying => '認証中...';

  @override
  String get verifyEmailSuccessTitle => 'メール認証が完了しました';

  @override
  String get verifyEmailSuccessMessage => 'アカウントでログインできます。';

  @override
  String get forgotPasswordTitle => 'パスワードをお忘れですか？';

  @override
  String get forgotPasswordSubtitle => '登録済みのメールアドレスを入力すると、再設定方法をお送りします。';

  @override
  String get registeredEmail => '登録済みメールアドレス';

  @override
  String get sendRequest => '送信';

  @override
  String get sendingRequest => '送信中...';

  @override
  String get requestSentStatus => 'メール送信済み';

  @override
  String get requestSentTitle => 'リクエストを送信しました';

  @override
  String requestSentMessage(String email) {
    return '$email の受信トレイを確認して、パスワードの再設定を続けてください。';
  }

  @override
  String resendCountdown(int seconds) {
    return '再送信（$seconds秒）';
  }

  @override
  String get passwordRecoveryUnavailableTitle => '現在送信できません';

  @override
  String get account => 'アカウント';

  @override
  String get accountSecurity => 'アカウントのセキュリティ';

  @override
  String get accountSecuritySubtitle => 'ログイン用メール、パスワード、現在のセッションを管理します。';

  @override
  String get changeEmail => 'メールアドレスを変更';

  @override
  String get changeEmailSubtitle => '新しいメールアドレスに確認コードを送信';

  @override
  String get changePassword => 'パスワードを変更';

  @override
  String get changePasswordSubtitle => '現在のパスワードが必要です';

  @override
  String get logout => 'ログアウト';

  @override
  String get newEmail => '新しいメールアドレス';

  @override
  String get newEmailHint => 'new-email@example.com';

  @override
  String get updateEmail => 'メールを更新';

  @override
  String get updatingEmail => '更新中...';

  @override
  String get emailUpdatedTitle => 'メールを更新しました';

  @override
  String get emailUpdatedMessage => '新しいメールを確認して認証を完了してください。';

  @override
  String get currentPassword => '現在のパスワード';

  @override
  String get newPassword => '新しいパスワード';

  @override
  String get confirmNewPassword => '新しいパスワードの確認';

  @override
  String get changePasswordAction => 'パスワードを更新';

  @override
  String get changingPassword => '更新中...';

  @override
  String get passwordChangedTitle => 'パスワードを変更しました';

  @override
  String get passwordChangedMessage => 'パスワードが更新されました。';

  @override
  String get showPassword => 'パスワードを表示';

  @override
  String get hidePassword => 'パスワードを隠す';

  @override
  String get validationEmailRequired => 'メールアドレスを入力してください。';

  @override
  String get validationEmailInvalid => '有効なメールアドレスを入力してください。';

  @override
  String get validationPasswordRequired => 'パスワードを入力してください。';

  @override
  String get validationPasswordLength => 'パスワードは6文字以上で入力してください。';

  @override
  String get validationConfirmPasswordRequired => '確認用パスワードを入力してください。';

  @override
  String get validationPasswordMismatch => 'パスワードが一致しません。';

  @override
  String get validationVerificationCodeRequired => '確認コードを入力してください。';

  @override
  String get validationVerificationCodeLength => '確認コードは6桁の数字で入力してください。';

  @override
  String get validationTermsRequired => '登録前に利用規約への同意が必要です。';

  @override
  String get authErrorPasswordRecoveryUnavailable =>
      'パスワード再設定は現在アプリで利用できません。サポートへお問い合わせください。';

  @override
  String get authErrorUnsupportedRole => 'モバイルアプリは現在、学習者アカウントのみに対応しています。';

  @override
  String get mentorLandingTitle => 'メンターエリア';

  @override
  String get mentorLandingDescription => '公開中の空き時間と今後の相談予定を確認できます。';

  @override
  String get mentorHomeGreeting => 'おかえりなさい';

  @override
  String get mentorAvailabilityTitle => '自分の空き時間';

  @override
  String get mentorAvailabilityDescription => '学習者に公開されている時間枠です。';

  @override
  String mentorAvailabilityCount(int count) {
    return '$count件の時間枠';
  }

  @override
  String get mentorAvailabilityEmpty => '空き時間はまだ登録されていません。';

  @override
  String get mentorAvailabilityError => '空き時間を読み込めませんでした。もう一度お試しください。';

  @override
  String get mentorAvailabilityReadOnlyTitle => '閲覧のみ';

  @override
  String get mentorAvailabilityReadOnlyMessage =>
      'アプリでは空き時間を確認できます。タイムゾーンの取り扱いが確定後、編集機能を提供します。';

  @override
  String get mentorViewAvailability => '空き時間を見る';

  @override
  String get mentorMeetingsTitle => '自分の相談予定';

  @override
  String get mentorMeetingsDescription => '学習者との確定した相談予定です。';

  @override
  String mentorMeetingsCount(int count) {
    return '$count件の相談';
  }

  @override
  String get mentorMeetingsEmpty => '相談予定はまだありません。';

  @override
  String get mentorMeetingsError => '相談予定を読み込めませんでした。もう一度お試しください。';

  @override
  String get mentorViewMeetings => '相談予定を見る';

  @override
  String get mentorMeetingDetailTitle => '相談の詳細';

  @override
  String get mentorLearnerLabel => '学習者';

  @override
  String get mentorLearnerUnknown => '学習者情報はまだありません';

  @override
  String get mentorScheduleLabel => '日時';

  @override
  String get mentorSchedulePending => '日時未定';

  @override
  String get mentorStartTimeLabel => '開始';

  @override
  String get mentorEndTimeLabel => '終了';

  @override
  String get mentorStatusLabel => 'ステータス';

  @override
  String get mentorSlotOpen => '空きあり';

  @override
  String get mentorSlotBooked => '予約済み';

  @override
  String get mentorJoinMeeting => '相談に参加';

  @override
  String get mentorMeetingLinkUnavailable => 'この相談のミーティングルームはまだ利用できません。';

  @override
  String get mentorMeetingNotFound => 'あなたの予定にこの相談はありません。';

  @override
  String get mentorJoinFailedTitle => 'ミーティングルームを開けません';

  @override
  String get mentorJoinFailedDescription => 'この端末ではミーティングルームのリンクを開けませんでした。';

  @override
  String get mentorStatusAwaitingPayment => '支払い待ち';

  @override
  String get mentorStatusPendingAssignment => '割り当て待ち';

  @override
  String get mentorStatusAssigned => '予約確定';

  @override
  String get learnerMentorStatusAssigned => '予約が確定しました';

  @override
  String get mentorStatusAccepted => '承認済み';

  @override
  String get mentorStatusCompleted => '完了';

  @override
  String get mentorStatusCancelled => 'キャンセル済み';

  @override
  String get mentorStatusUnknown => '未確定';

  @override
  String get unsupportedRoleTitle => '未対応のロール';

  @override
  String get unsupportedRoleDescription =>
      'このアカウントはモバイルアプリに対応していません。ログアウトして学習者アカウントでログインするか、RikiPath Webをご利用ください。';

  @override
  String get authErrorNetwork => 'RikiPathに接続できません。通信環境を確認して再試行してください。';

  @override
  String get authErrorInvalidCredentials => 'メールアドレスまたはパスワードが正しくありません。';

  @override
  String get authErrorSessionExpired => 'ログインセッションが無効です。もう一度ログインしてください。';

  @override
  String get authErrorForbidden => 'この操作を実行する権限がありません。';

  @override
  String get authErrorNotFound => '更新するアカウントが見つかりません。';

  @override
  String get authErrorLoginValidation => 'ログイン情報を確認してください。';

  @override
  String get authErrorRegisterValidation => '登録情報が正しくないか、メールアドレスがすでに使用されています。';

  @override
  String get authErrorVerifyValidation => '確認コードが無効、期限切れ、または使用済みです。';

  @override
  String get authErrorResendValidation =>
      'このメールアドレスにコードを再送信できません。内容を確認して再試行してください。';

  @override
  String get authErrorResendRateLimited => '再送信の回数が上限に達しました。しばらくしてから再試行してください。';

  @override
  String get authErrorUpdateEmailValidation => '新しいメールアドレスが無効、または使用済みです。';

  @override
  String get authErrorChangePasswordValidation =>
      '現在のパスワードが正しくないか、新しいパスワードが無効です。';

  @override
  String get authErrorRecoveryValidation => 'メールアドレスを確認してください。';

  @override
  String get authErrorServer => 'RikiPathで問題が発生しています。しばらくしてから再試行してください。';

  @override
  String get authErrorUnknown => '予期しないエラーが発生しました。再試行してください。';

  @override
  String get authErrorVerifyMissingUserId => 'メール認証に必要なアカウント情報がまだ揃っていません。';

  @override
  String get authErrorResendMissingEmail => '確認コードの再送信に必要なメールアドレスがありません。';

  @override
  String get authErrorSessionMissingUserId =>
      '現在のセッションに必要なアカウント情報がありません。もう一度ログインしてください。';

  @override
  String get profileTitle => 'マイページ';

  @override
  String get learner => '学習者';

  @override
  String get currentGoal => '現在の目標';

  @override
  String get learningStatistics => '学習統計';

  @override
  String get latestScore => '直近のスコア';

  @override
  String get progressAndHistory => '進捗と学習履歴';

  @override
  String get consultation => 'メンターと学ぶ';

  @override
  String get settings => '設定';

  @override
  String get languageSettings => '言語';

  @override
  String get emailVerifiedMessage => 'RikiPathでメールアドレスが認証されました。';

  @override
  String get verifyEmailInputSubtitle => 'メールに届いたコードを入力して認証を完了してください。';

  @override
  String get verifyEmailBlockedTitle => '登録画面から続行できません';

  @override
  String get verifyEmailBlockedMessage => '安全に確認コードを送信するためのアカウント情報がまだ揃っていません。';

  @override
  String get verificationCodeValidity => 'コードは6桁の数字で、有効期限は30分です。';

  @override
  String get verifyEmailFailedTitle => 'メールを認証できません';

  @override
  String get verifiedPrompt => '認証済みですか？';

  @override
  String forgotPasswordSentBody(String email) {
    return 'パスワード再設定の案内を $email に送信しました。';
  }

  @override
  String get forgotPasswordCheckEmail => 'メールを確認してパスワードの再設定を続けてください。';

  @override
  String get forgotPasswordSpamHint => 'メールが見つからない場合は、迷惑メールフォルダもご確認ください。';

  @override
  String get forgotPasswordResend => 'メールが届きませんか？ 再送信（58秒）';

  @override
  String get helpDirectPrefix => 'サポートが必要ですか？';

  @override
  String get helpSensei => '先生に問い合わせる';

  @override
  String get helpAccountPrefix => 'アカウントについてお困りですか？';

  @override
  String get helpCenter => 'ヘルプセンター';

  @override
  String get newLoginEmailTitle => '新しいログイン用メール';

  @override
  String get newLoginEmailSubtitle => '更新後、新しいメールアドレスに確認コードが送信されます。';

  @override
  String get missingSessionTitle => 'セッション情報がありません';

  @override
  String get missingSessionMessage =>
      '現在のセッションに必要な情報がありません。ログアウトしてから、もう一度ログインしてください。';

  @override
  String get changeEmailFailedTitle => 'メールを変更できません';

  @override
  String get emailUpdatedVerificationMessage =>
      'メールを更新しました。新しいメールに届いたコードを入力してください。';

  @override
  String get enterVerificationCode => '確認コードを入力';

  @override
  String get protectAccountTitle => 'アカウントを保護';

  @override
  String get passwordContractHint => '新しいパスワードは6文字以上で入力してください。';

  @override
  String get currentPasswordHint => '現在のパスワードを入力';

  @override
  String get newPasswordHint => '新しいパスワードを入力';

  @override
  String get confirmNewPasswordHint => '新しいパスワードを再入力';

  @override
  String get changePasswordFailedTitle => 'パスワードを変更できません';

  @override
  String get passwordUpdatedSessionMessage => 'パスワードを更新しました。現在のログイン状態は維持されます。';

  @override
  String dayCount(int count) {
    return '$count日目';
  }

  @override
  String get notifications => '通知';

  @override
  String get openProfile => 'マイページを開く';

  @override
  String get homeToolsTitle => '学習ツールを使ってみましょう';

  @override
  String get homeLoadFailed => 'ホームを読み込めません';

  @override
  String get checkConnectionRetry => '通信環境を確認して再試行してください。';

  @override
  String greetingName(String name) {
    return 'こんにちは、$nameさん！';
  }

  @override
  String jlptGoal(String level) {
    return 'JLPT $levelを目標に学習中';
  }

  @override
  String get notStarted => '未開始';

  @override
  String lessonPartsCompleted(int completed, int total) {
    return ' • $completed/$total項目完了';
  }

  @override
  String lessonProgressSemantics(int percentage) {
    return 'レッスンの進捗は$percentageパーセントです';
  }

  @override
  String get startLearning => '学習を始める';

  @override
  String stageCount(int count) {
    return '$countステージ';
  }

  @override
  String get personalizedByAbility => '習熟度に合わせて最適化';

  @override
  String get viewRoadmap => '学習プランを見る';

  @override
  String get initialSetup => '初期設定';

  @override
  String get initialSetupSubtitle => '学習を始めるためのステップ';

  @override
  String completedCount(int completed, int total) {
    return '$completed/$total完了';
  }

  @override
  String get leaveSetup => '設定を終了';

  @override
  String get onboardingPlacementChoiceTitle => '学習の始め方を選択';

  @override
  String get onboardingPlacementChoiceDescription =>
      'レベル診断は任意です。スキップして、現在学習中のレベルを自分で選べます。';

  @override
  String get onboardingSkipPlacement => 'レベル診断をスキップ';

  @override
  String get onboardingStudyLevelsTitle => '学習レベルと目標を選択';

  @override
  String get onboardingStudyLevelsDescription =>
      'まず現在学習中のレベルを選び、その後JLPT目標を別に設定します。';

  @override
  String get onboardingCurrentStudyLevelTitle => '現在学習中のレベル';

  @override
  String get onboardingCurrentStudyLevelDescription =>
      '標準ロードマップは現在N5からN3に対応しています。';

  @override
  String get onboardingTargetJlptTitle => 'JLPT目標';

  @override
  String get onboardingTargetJlptDescription => '試験目標は現在の学習レベルとは別に設定されます。';

  @override
  String get onboardingPlacementCanTakeLater => 'プロフィールから後でレベル診断を受けることもできます。';

  @override
  String get onboardingCurrentLevelStepTitle => '現在の学習レベル';

  @override
  String get onboardingCurrentLevelStepDescription =>
      '学習中のレベルを選び、あなたに合う学習プランを始めましょう。';

  @override
  String get onboardingTargetLevelStepTitle => 'JLPTの目標';

  @override
  String get onboardingTargetLevelStepDescription =>
      '目指すJLPTレベルを選んでください。現在の学習レベルとは別に設定できます。';

  @override
  String get onboardingDailyPlanStepTitle => '1日にどのくらい学習しますか？';

  @override
  String get onboardingExamPlanStepTitle => 'どのJLPT試験期を目指しますか？';

  @override
  String get onboardingExamPlanStepDescription =>
      '目標とする試験期を選択してください。後から変更・追加できます。';

  @override
  String get onboardingExamSessionCardTitle => '予定しているJLPT試験';

  @override
  String get onboardingExamYear => '受験年';

  @override
  String get onboardingExamSessionLabel => '試験期';

  @override
  String get onboardingJulySession => '7月の試験期';

  @override
  String get onboardingDecemberSession => '12月の試験期';

  @override
  String onboardingEstimatedDate(String date) {
    return '予定日: $date';
  }

  @override
  String onboardingSavedExamDate(String date) {
    return '保存済みの日付: $date';
  }

  @override
  String get onboardingExamDisclaimer => '試験日は目安です。受験地の公式発表をご確認ください。';

  @override
  String get onboardingSelectedPlan => '選択した学習プラン';

  @override
  String get onboardingConfirmExamSession => '試験期を確定';

  @override
  String get onboardingNoExamSession => '試験期は未定';

  @override
  String get onboardingClearExamSession => '予定日を削除';

  @override
  String get onboardingDefer => 'あとで';

  @override
  String onboardingStepOfFour(int step) {
    return 'ステップ $step / 4';
  }

  @override
  String onboardingProgressOfFour(int step) {
    return '設定の進捗: 全4ステップ中$stepステップ目';
  }

  @override
  String get standardRoadmapTitle => '標準学習ロードマップ';

  @override
  String standardRoadmapProgress(int completed, int total) {
    return '標準学習の進捗: $completed/$totalレッスン';
  }

  @override
  String get standardRoadmapNextLesson => '次のレッスン';

  @override
  String get aiPersonalizedPathTitle => 'パーソナライズ学習プラン';

  @override
  String get aiPlacementRequired =>
      'パーソナライズ学習プランを作成するにはレベル診断を完了してください。標準ロードマップで学習を続けられます。';

  @override
  String get aiLearningGoalRequired =>
      'レベル診断は完了しています。パーソナライズ学習プラン作成にはJLPT目標と学習情報を設定してください。';

  @override
  String get changeStudyLevelTitle => '学習中のレベルを変更しますか？';

  @override
  String get changeStudyLevelConfirmation =>
      '標準ロードマップのレベルを更新します。JLPT目標、試験日、学習時間、進捗、履歴は保持されます。';

  @override
  String get onboardingJlptTitle => '目標とするJLPTレベルは？';

  @override
  String get onboardingJlptDescription =>
      '目標レベルを選ぶと、RikiPathがあなた向けの学習プランを作成します。';

  @override
  String get popular => '人気';

  @override
  String get mostPopular => '一番人気';

  @override
  String get onboardingJlptHelper => 'JLPTレベルを選択してください。';

  @override
  String get jlptCatalogLoadFailed => 'JLPTレベル一覧を読み込めませんでした。';

  @override
  String get jlptCatalogEmpty => '現在利用できるJLPTレベルはありません。';

  @override
  String get learningLessonsEmptyTitle => '利用できるレッスンはまだありません';

  @override
  String get learningLessonsEmptyMessage =>
      'このJLPTレベルのレッスンはまだありません。後でもう一度お試しください。';

  @override
  String get jlptN5Description => '日本語の基礎を身につける';

  @override
  String get jlptN4Description => '初級から中級の知識を強化する';

  @override
  String get jlptN3Description => '中級レベルを目指す';

  @override
  String get jlptN2Description => '上級レベルの日本語力を伸ばす';

  @override
  String get jlptN1Description => '高度な日本語運用力を目指す';

  @override
  String get backToGoalSelection => '目標選択に戻る';

  @override
  String get onboardingStudyTimeTitle => '1日にどのくらい学習しますか？';

  @override
  String get onboardingStudyTimeDescription =>
      '生活リズムに合うペースを選びましょう。速さより継続することが大切です。';

  @override
  String get onboardingCustomMinutesLabel => '1日の学習時間を入力';

  @override
  String get onboardingCustomMinutesHelper => '1日15〜480分の範囲で入力してください。';

  @override
  String get onboardingCustomMinutesError => '15～480分を入力してください。';

  @override
  String studyMinutesPerDay(int minutes) {
    return '1日$minutes分';
  }

  @override
  String get studyPaceGentle => '気軽に';

  @override
  String get studyPaceBalanced => 'バランス';

  @override
  String get studyPaceActive => 'しっかり';

  @override
  String get studyPaceIntensive => '集中';

  @override
  String get studyPaceFocused => '徹底集中';

  @override
  String get onboardingCustomTimeCardTitle => 'カスタム学習時間';

  @override
  String get onboardingCustomTimeCardSubtitle => '1日の学習時間（分）を自由に設定';

  @override
  String get finishSetup => '設定を完了';

  @override
  String get onboardingAdjustHelper => '戻って選択内容を変更することもできます。';

  @override
  String get setupCompleteStatus => '設定完了';

  @override
  String get readyToStart => '準備ができました！';

  @override
  String get learningPlanReady => '学習プランの設定が完了しました。';

  @override
  String studySummary(int minutes, String description) {
    return '1日$minutes分 · $description';
  }

  @override
  String get goalPrefix => '目標:';

  @override
  String stepOfTwo(int step) {
    return 'ステップ $step / 2';
  }

  @override
  String setupProgressSemantics(int step) {
    return '設定の進捗: 全2ステップ中$stepステップ目';
  }

  @override
  String get setupCompleteSemantics => '学習プランの設定が完了しました';

  @override
  String get mockTestTitle => 'JLPT模擬試験';

  @override
  String get mockTestSubtitle => '語彙・文法、読解、聴解の試験形式を練習します';

  @override
  String get notAttempted => '未受験';

  @override
  String get latestResult => '直近の結果';

  @override
  String get view => '見る';

  @override
  String get aiGrading => '作文評価';

  @override
  String get writingAndKanjiPractice => '作文・漢字練習';

  @override
  String get library => 'ライブラリ';

  @override
  String get vocabulary => '語彙';

  @override
  String get vocabularyDetail => '語彙の詳細';

  @override
  String get vocabularyAudioFailed => '語彙の音声を再生できません。';

  @override
  String get chooseNotebook => '単語帳を選択';

  @override
  String wordCount(int count) {
    return '$count語';
  }

  @override
  String savedToCollection(String name) {
    return '「$name」に保存しました。';
  }

  @override
  String get vocabularySearchHint => '日本語、読み方、意味を検索...';

  @override
  String get clearSearch => '検索をクリア';

  @override
  String get illustrationData => '補足コンテンツ';

  @override
  String get saved => '保存済み';

  @override
  String get audioUnavailable => '音声はありません';

  @override
  String get listenPronunciation => '発音を聞く';

  @override
  String get loadMore => 'さらに読み込む';

  @override
  String get vocabularyEmptyTitle => '語彙が見つかりません';

  @override
  String get vocabularyEmptyMessage => '別のキーワードを試すか、JLPTの絞り込みを解除してください。';

  @override
  String get vocabularyLoadFailed => '語彙ライブラリを読み込めません';

  @override
  String get localFixtureNotice => '以下の補足内容は端末に保存されています。';

  @override
  String get meaning => '意味';

  @override
  String get examples => '例文';

  @override
  String get usageNuance => '使い方のニュアンス';

  @override
  String get commonCollocations => 'よく使う組み合わせ';

  @override
  String get kanjiAnalysis => '漢字の分析';

  @override
  String get relatedLessons => '関連レッスン';

  @override
  String get wordAlreadySaved => 'この語彙は保存済みです。';

  @override
  String get personalNotebook => '自分の単語帳';

  @override
  String get saveWordDescription => 'この語彙を単語帳に保存して復習できます。';

  @override
  String get saveToNotebook => '単語帳に保存';

  @override
  String get processing => '処理中...';

  @override
  String get kanjiDetail => '漢字の詳細';

  @override
  String get strokeOrder => '筆順';

  @override
  String get kanjiAudioFailed => '漢字の音声を再生できません。';

  @override
  String itemCount(int count) {
    return '$count件';
  }

  @override
  String get kanjiSearchHint => '漢字または意味を検索';

  @override
  String get search => '検索';

  @override
  String kanjiCount(int count) {
    return '漢字$count字';
  }

  @override
  String get sampleData => '補足コンテンツ';

  @override
  String get showMore => 'さらに表示';

  @override
  String strokeCount(int count) {
    return '$count画';
  }

  @override
  String get onReading => '音読み';

  @override
  String get kunReading => '訓読み';

  @override
  String get listenReading => '読み方を聞く';

  @override
  String get kanjiEmptyTitle => '漢字が見つかりません';

  @override
  String get kanjiLoadFailed => '漢字ライブラリを読み込めません';

  @override
  String get memoryTip => '覚え方のヒント';

  @override
  String get commonCompounds => 'よく使う熟語';

  @override
  String get savedToNotebook => '単語帳に保存済み';

  @override
  String radicalLabel(String radical) {
    return '部首: $radical';
  }

  @override
  String get stitchFixtureNotice => '補足内容は端末に保存されています。';

  @override
  String get reading => '読み方';

  @override
  String get noData => 'データがありません';

  @override
  String get viewStrokeOrder => '筆順の詳細を見る';

  @override
  String get sampleBadge => '補足';

  @override
  String strokeProgress(int current, int total) {
    return '$current/$total画';
  }

  @override
  String get restartStroke => '最初から再生';

  @override
  String get previousStroke => '前の画';

  @override
  String get nextStroke => '次の画';

  @override
  String get strokeProgressTitle => '画ごとの進捗';

  @override
  String strokeNumber(int number) {
    return '第$number画';
  }

  @override
  String get strokeRules => '筆順の規則';

  @override
  String get strokeFixtureWarning => 'この筆順例は学習の参考として表示しています。';

  @override
  String get strokeImageOnlyWarning => '現在は筆順画像のみ利用でき、画ごとの再生には対応していません。';

  @override
  String backToKanjiDetail(String character) {
    return '「$character」の詳細に戻る';
  }

  @override
  String get grammar => '文法';

  @override
  String get grammarDetail => '文法の詳細';

  @override
  String get grammarSearchHint => '文法表現または意味を検索…';

  @override
  String grammarPatternCount(int count) {
    return '$count文型';
  }

  @override
  String grammarStructureInline(String structure) {
    return '接続: $structure';
  }

  @override
  String get grammarEmptyTitle => '文法が見つかりません';

  @override
  String get grammarLoadFailed => '文法ライブラリを読み込めません';

  @override
  String get grammarMeaningNature => '意味とポイント';

  @override
  String get grammarStructure => '文法の接続';

  @override
  String get usage => '使い方';

  @override
  String get grammarFixtureNotice => '補足説明は端末に保存されています。';

  @override
  String get practicalExamples => '実用例';

  @override
  String get usageCautions => '使用上の注意';

  @override
  String get relatedGrammar => '関連・類似文法';

  @override
  String get collectionCreated => '新しいリストを作成しました。';

  @override
  String get wordAddedToNotebook => '単語帳に追加しました。';

  @override
  String get removeFromNotebookQuestion => '単語帳から削除しますか？';

  @override
  String removeEntryMessage(String term) {
    return '「$term」をリストと関連する復習キューから削除します。';
  }

  @override
  String get delete => '削除';

  @override
  String get removedFromNotebook => '単語帳から削除しました。';

  @override
  String get createCollection => '新しいリストを作成';

  @override
  String get collectionNameRequiredLabel => 'リスト名 *';

  @override
  String get collectionNameRequired => 'リスト名を入力してください。';

  @override
  String get optionalDescription => '説明（任意）';

  @override
  String get createCollectionAction => 'リストを作成';

  @override
  String get addNewWord => '単語を追加';

  @override
  String get notebookApiFieldsHint => '保存する単語、読み方、意味、メモを入力してください。';

  @override
  String get japaneseWordRequiredLabel => '日本語の単語 *';

  @override
  String get wordRequired => '保存する単語を入力してください。';

  @override
  String get optionalReading => '読み方（任意）';

  @override
  String get meaningRequiredLabel => '意味 *';

  @override
  String get meaningRequired => '単語の意味を入力してください。';

  @override
  String get optionalPersonalNote => 'メモ（任意）';

  @override
  String get yourCollections => '自分のコレクション';

  @override
  String get collectionSearchHint => 'コレクションを検索…';

  @override
  String get noMatchingCollection => '一致するコレクションがありません';

  @override
  String get collectionSearchEmptyMessage => '別のキーワードを試すか、検索をクリアしてください。';

  @override
  String openCollection(String name) {
    return '「$name」を開く';
  }

  @override
  String get notebookCollectionUnavailable => 'このコレクションは利用できなくなりました。';

  @override
  String get notebookSearchHint => '漢字、かな、意味を検索…';

  @override
  String get savedWords => '保存した単語';

  @override
  String savedItemCount(int count) {
    return '$count件保存済み';
  }

  @override
  String personalCollectionCount(int count) {
    return '個人リスト$count件';
  }

  @override
  String openWordDetail(String term) {
    return '「$term」の詳細を開く';
  }

  @override
  String get removeFromNotebook => '単語帳から削除';

  @override
  String get detail => '詳細';

  @override
  String get personalWord => '個人単語';

  @override
  String get savedItem => '保存済み項目';

  @override
  String get personalNoteLabel => '個人メモ';

  @override
  String get addedToNotebookLabel => '単語帳に追加した日';

  @override
  String get notebookEmptyTitle => '単語帳はまだ空です';

  @override
  String get notebookEmptyMessage => '最初のリストを作成して語彙を保存しましょう。';

  @override
  String get noMatchingWord => '一致する単語が見つかりません';

  @override
  String get collectionHasNoWords => '単語がまだありません';

  @override
  String get notebookSearchEmptyMessage => '別のキーワードを試すか、現在の検索をクリアしてください。';

  @override
  String get notebookCollectionEmptyMessage => '最初の単語を追加して復習を始めましょう。';

  @override
  String get notebookLoadFailed => '単語帳を読み込めません';

  @override
  String get checkConnectionShort => '通信環境を確認して再試行してください。';

  @override
  String get loadingRoadmap => '学習プランを読み込み中';

  @override
  String get generateLearningPath => '個別学習プランを作成';

  @override
  String get regenerateLearningPath => '学習プランを再作成';

  @override
  String get generatingLearningPath => '個別学習プランを作成しています…';

  @override
  String get recommendedLearningPathTitle => 'おすすめ学習プラン';

  @override
  String get learningPathRequirements =>
      'パーソナライズ学習プランを作成するには、レベル診断の完了とJLPT目標の設定が必要です（AIが学習計画を提案します）。診断なしでも標準学習プランで学べます。';

  @override
  String get learningPathGenerateFailed => '個別学習プランを作成できませんでした。もう一度お試しください。';

  @override
  String learningPathDay(int day) {
    return '$day日目';
  }

  @override
  String learningPathLessonCount(int count) {
    return '$countレッスン';
  }

  @override
  String get recommendedNextLessonAction => '次のおすすめレッスンへ';

  @override
  String get lessonAttachment => '添付資料を開く';

  @override
  String get openAttachmentFailed => '添付資料を開けませんでした。';

  @override
  String roadmapSummary(int chapters, int lessons) {
    return '$chapters章 • $lessonsレッスン';
  }

  @override
  String jlptRoadmap(String level) {
    return 'JLPT$level 学習プラン';
  }

  @override
  String jlptProgress(String level) {
    return 'JLPT$level 進捗';
  }

  @override
  String get fiveSkillBreakdown => '5技能の進捗詳細';

  @override
  String get lesson => 'レッスン';

  @override
  String get completeLesson => 'レッスン完了';

  @override
  String lessonNumber(int number) {
    return 'レッスン$number';
  }

  @override
  String get loadingContent => '内容を読み込み中';

  @override
  String chapterLessonSummary(int chapter, String category, String level) {
    return '第$chapter章 • $category $level';
  }

  @override
  String dayShort(int count) {
    return '$count日';
  }

  @override
  String get mainLearningSections => '主な学習コンテンツ';

  @override
  String get viewAll => 'すべて見る';

  @override
  String get roadmap => '学習プラン';

  @override
  String get lessonPlural => 'レッスン';

  @override
  String get overallProgressUpper => '全体の進捗';

  @override
  String overallProgressSemantics(int percentage) {
    return '全体の進捗は$percentageパーセントです';
  }

  @override
  String completedLessons(int completed, int total) {
    return '$totalレッスン中$completed件完了';
  }

  @override
  String studyStreak(int days) {
    return '連続学習: $days日';
  }

  @override
  String get continueRoadmap => '学習プランを続ける';

  @override
  String get inProgressUpper => '学習中';

  @override
  String chapterAndLesson(int chapter, int lesson) {
    return '第$chapter章 • レッスン$lesson';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get continueLearning => '続ける';

  @override
  String get learningLoadFailed => '学習内容を読み込めません';

  @override
  String get continueStudy => '学習を続ける';

  @override
  String get viewDetailedRoadmap => '学習プランの詳細を見る';

  @override
  String targetLevel(String level) {
    return '目標レベル: $level';
  }

  @override
  String get courseOverallProgress => 'コース全体の進捗';

  @override
  String courseProgressSemantics(int percentage) {
    return 'コース全体の進捗は$percentageパーセントです';
  }

  @override
  String completedOverallLessons(int completed, int total) {
    return '全$totalレッスン中$completed件完了';
  }

  @override
  String expectedExam(String date) {
    return '受験予定: $date';
  }

  @override
  String get skillProgressDetail => '技能別の進捗';

  @override
  String skillCount(int count) {
    return '5技能中$count技能';
  }

  @override
  String progressSemantics(String category, int percentage) {
    return '$categoryの進捗は$percentageパーセントです';
  }

  @override
  String get overallProgressTitle => '全体の進捗';

  @override
  String get onTrack => '予定どおり';

  @override
  String completedChapters(int completed, int total) {
    return '全$total章中$completed章完了';
  }

  @override
  String achievedLessons(int completed, int total) {
    return '全$totalレッスン中$completed件達成';
  }

  @override
  String get reviewResults => '結果を確認';

  @override
  String get continueLessonNineteen => '現在のレッスンを続ける';

  @override
  String chapterNumberUpper(int number) {
    return '第$number章';
  }

  @override
  String lessonRange(int first, int last) {
    return '• レッスン$first～$last';
  }

  @override
  String get skillsAchievedUpper => '習得済み技能:';

  @override
  String get fiveSkillProgressUpper => '5技能の進捗:';

  @override
  String lessonCountUpper(int completed, int total) {
    return '$total件中$completedレッスン';
  }

  @override
  String get statusCompleted => '完了';

  @override
  String get statusLearning => '学習中';

  @override
  String get statusReady => '開始可能';

  @override
  String get statusNotStarted => '未開始';

  @override
  String lessonContentCount(int count) {
    return 'レッスン内容（$count項目）';
  }

  @override
  String totalDuration(int minutes) {
    return '合計時間 約$minutes分';
  }

  @override
  String get focusVocabulary => 'このレッスンの重要語彙';

  @override
  String vocabularyCount(int count) {
    return '語彙$count語';
  }

  @override
  String get relatedGrammarShort => '関連文法';

  @override
  String continueLessonProgress(int percentage) {
    return 'レッスンを続ける（$percentage%）';
  }

  @override
  String get startLesson => 'レッスンを始める';

  @override
  String get focusLabel => 'ポイント:';

  @override
  String partProgress(int current, int total) {
    return '$total項目中$current項目目';
  }

  @override
  String get lessonObjective => '学習目標';

  @override
  String streakMotivation(int days) {
    return '$days日連続学習中';
  }

  @override
  String get keepStreakMessage => 'このレッスンを終えて連続記録を守りましょう！';

  @override
  String get done => '完了';

  @override
  String get videoLoadFailed => '講義動画を読み込めません';

  @override
  String get watchingInProgress => '視聴途中';

  @override
  String get hdLecture => 'HD講義';

  @override
  String get pauseVideo => '動画を一時停止';

  @override
  String resumeVideoFrom(String time) {
    return '$timeから動画を再開';
  }

  @override
  String get articleFallbackMessage => '下の要約を使って学習を続けることもできます。';

  @override
  String get viewArticle => 'テキスト版を見る';

  @override
  String get contentTab => '内容';

  @override
  String notesTab(int count) {
    return 'メモ（$count）';
  }

  @override
  String vocabularyTab(int count) {
    return '語彙（$count）';
  }

  @override
  String get coreStructure => '基本構造';

  @override
  String get usageAndContext => '使い方と場面';

  @override
  String get practicalExamplesTitle => '代表的な実用例';

  @override
  String get importantGrammarNotes => '文法上の重要ポイント';

  @override
  String get importantVocabulary => 'レッスンの重要語彙';

  @override
  String wordsAppearing(int count) {
    return '$count語';
  }

  @override
  String topicUpper(String category) {
    return 'テーマ: $category';
  }

  @override
  String get topicSubtitle => '代表的な動作や状態を列挙する表現';

  @override
  String get openLessonVideo => 'レッスン動画を開く';

  @override
  String get excellentCompletion => 'すばらしい成果です';

  @override
  String get completionCongratulations => 'レッスン完了、おめでとうございます！';

  @override
  String lessonUpper(int number) {
    return 'レッスン $number';
  }

  @override
  String streakConsecutive(int days) {
    return '連続学習: $days日';
  }

  @override
  String get masteredContent => '今回身につけた内容';

  @override
  String masteredItemCount(int count) {
    return '$count/$count項目';
  }

  @override
  String nextLessonAction(int number) {
    return '次のレッスンへ（レッスン$number）';
  }

  @override
  String backToLevelRoadmap(String level) {
    return '$levelの学習プランに戻る';
  }

  @override
  String get nextLessonInRoadmap => '学習プランの次のレッスン';

  @override
  String get lockedContentUpper => '進捗によりロック中';

  @override
  String get lessonLockedDefault => 'このレッスンはまだ開放されていません。';

  @override
  String get unlockConditionUpper => '開放条件';

  @override
  String prerequisiteProgress(int completed, int total) {
    return '進捗: $total項目中$completed項目';
  }

  @override
  String remainingMinutes(int minutes) {
    return '残り約$minutes分';
  }

  @override
  String previewLesson(int number) {
    return 'レッスン$numberの内容をプレビュー';
  }

  @override
  String lessonPartsDuration(int parts, int minutes) {
    return '$parts項目 • 約$minutes分';
  }

  @override
  String continuePrerequisite(int number, int remaining) {
    return 'レッスン$numberを続ける（残り$remaining%）';
  }

  @override
  String get backToLearningRoadmap => '学習プランに戻る';

  @override
  String get lessonLoadFailed => 'レッスンを読み込めません';

  @override
  String get lessonProgressTitle => 'レッスンの進捗';

  @override
  String get completedUpper => '100% 完了';

  @override
  String learningProgressValue(int percentage) {
    return '$percentage% • 学習中';
  }

  @override
  String get notebookShort => 'ノート';

  @override
  String get processingSemantics => '処理中';

  @override
  String jlptLevelSemantics(String level) {
    return 'JLPTレベル $level';
  }

  @override
  String get vocabularyLoadMoreFailed => '語彙を追加で読み込めませんでした。もう一度お試しください。';

  @override
  String get fixtureDefaultNotebookName => 'レッスンから保存';

  @override
  String get notebookListsLoadFailed => '単語帳の一覧を読み込めませんでした。';

  @override
  String get vocabularySaveFailed => '語彙を単語帳に保存できませんでした。';

  @override
  String get kanjiLoadMoreFailed => '漢字を追加で読み込めませんでした。もう一度お試しください。';

  @override
  String get kanjiFixtureNotebookName => 'レッスンから保存';

  @override
  String get kanjiSaveFailed => '漢字を単語帳に保存できませんでした。';

  @override
  String get grammarLoadMoreFailed => '文法を追加で読み込めませんでした。もう一度お試しください。';

  @override
  String get grammarBookmark => '文法をブックマーク';

  @override
  String get grammarBookmarked => '文法をブックマークしました';

  @override
  String get grammarSaveFailed => '文法をブックマークできませんでした。';

  @override
  String get notebookEntriesLoadFailed => 'リストの内容を読み込めませんでした。もう一度お試しください。';

  @override
  String get notebookCreateFailed => 'リストを作成できませんでした。もう一度お試しください。';

  @override
  String get notebookAddFailed => '単語帳に単語を追加できませんでした。もう一度お試しください。';

  @override
  String get notebookRemoveFailed => '単語帳から項目を削除できませんでした。もう一度お試しください。';

  @override
  String get notebookLocalRemoveFailed => '端末に保存した項目を更新できませんでした。';

  @override
  String get notebookLocalRestoreUnavailable =>
      '端末内の保存データを一時的に読み込めません。オンラインデータには影響しません。';

  @override
  String get selectLiveCollectionForManualEntry =>
      '手動で追加するには同期可能なリストを選択してください。';

  @override
  String get notebookKanjiLabel => '漢字';

  @override
  String get wordAndMeaningRequired => '日本語の単語と意味は必須です。';

  @override
  String grammarDetailSemantics(String title) {
    return '文法「$title」の詳細を開く';
  }

  @override
  String kanjiDetailSemantics(String character) {
    return '漢字「$character」の詳細を開く';
  }

  @override
  String get lessonDetailsComingSoon => 'レッスンの詳細は準備中です';

  @override
  String examDateLabel(String date) {
    return '試験日 $date';
  }

  @override
  String mockDurationStatus(int minutes, String status) {
    return '$minutes分 • $status';
  }

  @override
  String mockScoreReading(int score, int total, int percentage) {
    return '$score / $total • 読解: $percentage%';
  }

  @override
  String get successSemantics => '成功';

  @override
  String get skillVocabulary => '語彙';

  @override
  String get skillKanji => '漢字';

  @override
  String get skillGrammar => '文法';

  @override
  String get skillReading => '読解';

  @override
  String get skillListening => '聴解';

  @override
  String get unitWords => '語';

  @override
  String get unitCharacters => '字';

  @override
  String get unitLessons => 'レッスン';

  @override
  String get writing => '作文';

  @override
  String mockTestName(String level, String number) {
    return '模擬試験 $level #$number';
  }

  @override
  String levelProgress(String level) {
    return '$level進捗';
  }

  @override
  String get streakMetric => '連続学習';

  @override
  String get authErrorEmailNotVerified => 'ログインする前にメールアドレスを認証してください。';

  @override
  String get profileLoading => 'プロフィールを読み込んでいます...';

  @override
  String get profileLoadFailedTitle => 'プロフィールを読み込めませんでした';

  @override
  String get profileLoadFailedMessage => '現在プロフィール情報を読み込めません。もう一度お試しください。';

  @override
  String get profileEdit => 'プロフィールを編集';

  @override
  String get profileEditSubtitle => '表示する氏名を更新します。';

  @override
  String get profileProgressSubtitle => 'JLPT学習プランと進捗を確認します。';

  @override
  String get profileSettingsSubtitle => 'アカウント、セキュリティ、通知を管理します。';

  @override
  String get profileServicesSection => 'サービス';

  @override
  String get configure => '設定する';

  @override
  String get firstName => '名';

  @override
  String get lastName => '姓';

  @override
  String get firstNameHint => 'ミン・アイン';

  @override
  String get lastNameHint => 'グエン';

  @override
  String get validationFirstNameRequired => '名を入力してください。';

  @override
  String get validationLastNameRequired => '姓を入力してください。';

  @override
  String get saveChanges => '変更を保存';

  @override
  String get savingChanges => '保存しています...';

  @override
  String get profileUpdateSuccess => 'プロフィールを更新しました。';

  @override
  String get profileUpdateFailed => 'プロフィールを更新できませんでした。もう一度お試しください。';

  @override
  String get learningProfile => '学習プロフィール';

  @override
  String get dailyStudyGoal => '1日の学習目標';

  @override
  String get notConfigured => '未設定';

  @override
  String get emailVerification => 'メール認証';

  @override
  String get verified => '認証済み';

  @override
  String get unverified => '未認証';

  @override
  String get editAvatar => 'プロフィール画像を変更';

  @override
  String get chooseAvatar => '端末から画像を選択';

  @override
  String get confirmAvatarTitle => 'プロフィール画像を更新しますか？';

  @override
  String get confirmAvatarMessage => 'JPEG、PNG、またはWEBP画像をプロフィールにアップロードします。';

  @override
  String get confirmUpload => 'アップロード';

  @override
  String get uploadingAvatar => '画像をアップロードしています...';

  @override
  String get avatarUploadSuccess => 'プロフィール画像を更新しました。';

  @override
  String get avatarUploadFailed => 'プロフィール画像を更新できませんでした。もう一度お試しください。';

  @override
  String get avatarUnsupportedType => 'JPEG、PNG、またはWEBP画像のみ使用できます。';

  @override
  String get avatarTooLarge => 'プロフィール画像は5MB以下にしてください。';

  @override
  String get avatarPickerFailed => 'この端末で画像ライブラリを開けませんでした。';

  @override
  String get notificationSettingsTitle => '通知設定';

  @override
  String get notificationSettingsSubtitle => '利用可能な設定はアカウントと同期されます。';

  @override
  String get emailNotifications => 'メール通知';

  @override
  String get emailNotificationsDescription => '学習に関する更新をメールで受け取ります。';

  @override
  String get systemNotifications => 'アプリ内通知';

  @override
  String get systemNotificationsDescription => 'RikiPathからの重要なお知らせを受け取ります。';

  @override
  String get notificationUpdateSuccess => '通知設定を更新しました。';

  @override
  String get notificationUpdateFailed => '通知設定を更新できませんでした。変更は保存されていません。';

  @override
  String get jlptGoalSettings => 'JLPT目標';

  @override
  String get jlptGoalSettingsSubtitle => 'JLPT目標と1日の学習時間を確認します。';

  @override
  String get jlptGoalMappingUnavailableTitle => 'JLPT目標を変更できません';

  @override
  String get jlptGoalMappingUnavailableMessage =>
      '現在JLPT目標を同期できません。現在の選択はそのまま保持されます。';

  @override
  String get currentJlptGoal => '現在の目標';

  @override
  String get currentDailyStudyTime => '現在の学習時間';

  @override
  String get profileErrorUnauthorized => 'ログインセッションが無効です。もう一度ログインしてください。';

  @override
  String get profileErrorForbidden => 'このアカウントでは学習者プロフィールにアクセスできません。';

  @override
  String get profileErrorNetwork => '通信接続に失敗しました。ネットワーク環境を確認してもう一度お試しください。';

  @override
  String get profileErrorValidation => 'プロフィール情報が正しくありません。入力内容を確認してください。';

  @override
  String get profileErrorServer => 'プロフィールの処理を完了できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get profileErrorUnknown => 'プロフィールの処理中にエラーが発生しました。もう一度お試しください。';

  @override
  String get accountSecuritySection => 'セキュリティ';

  @override
  String get accountOptionsSection => '設定';

  @override
  String get accountSessionSection => 'セッション';

  @override
  String get accountVerifiedTitle => '確認済みのアカウント';

  @override
  String get accountUnverifiedTitle => '未確認のアカウント';

  @override
  String get logoutConfirmationTitle => 'RikiPathからログアウトしますか？';

  @override
  String get logoutConfirmationMessage => 'この端末で学習を続けるには、もう一度ログインする必要があります。';

  @override
  String get logoutStay => 'このまま続ける';

  @override
  String get logoutSuccessTitle => 'ログアウトしました';

  @override
  String get logoutSuccessDescription => 'また日本語学習の旅でお会いしましょう！';

  @override
  String get logoutFailureTitle => '端末のログイン情報を削除できませんでした。もう一度お試しください。';

  @override
  String get profileNameSection => '表示情報';

  @override
  String get notificationPreferencesSection => '通知設定';

  @override
  String get currentEmailLabel => '現在のメールアドレス';

  @override
  String get passwordRequirementsTitle => 'パスワード要件';

  @override
  String get passwordMinimumRequirement => '新しいパスワードは6文字以上';

  @override
  String get jlptSelectionTitle => 'JLPT目標を選択';

  @override
  String get dailyStudySelectionTitle => '1日の学習時間';

  @override
  String get jlptSelectionSafeHint => '選択内容はこの端末に保存され、あとから変更できます。';

  @override
  String get profileConsultationSubtitle => '1対1の学習プランと授業予定を確認できます。';

  @override
  String get savedFromLessons => 'レッスンで保存した単語';

  @override
  String get localJlptPreferenceSaved => '端末に学習目標を保存しました';

  @override
  String get dailyReviewTitle => '今日の復習';

  @override
  String get reviewLoadingTitle => '復習カードを準備しています…';

  @override
  String reviewProgress(int current, int total) {
    return '$current / $total 枚';
  }

  @override
  String get reviewRecallPrompt => 'この内容を覚えていますか？';

  @override
  String get revealAnswer => '答えを見る';

  @override
  String get reviewAgain => 'もう一度';

  @override
  String get reviewHard => '難しい';

  @override
  String get reviewGood => '覚えた';

  @override
  String get reviewEasy => '簡単';

  @override
  String get reviewCompleteTitle => '復習が完了しました';

  @override
  String reviewCompleteCount(int count) {
    return 'このセッションで$count枚を復習しました。';
  }

  @override
  String reviewResponseCount(String label, int count) {
    return '$label：$count';
  }

  @override
  String get reviewAgainAction => 'もう一度復習する';

  @override
  String get backToPractice => '練習に戻る';

  @override
  String get reviewQueueEmpty => '今日は復習するカードがありません。';

  @override
  String get reviewLoadFailed => '復習を読み込めませんでした';

  @override
  String reviewDueCount(int count) {
    return '$count枚のカードが復習待ちです';
  }

  @override
  String get mockLoadingTitle => '模擬試験を準備しています…';

  @override
  String get mockLoadFailed => '模擬試験を読み込めませんでした。';

  @override
  String get mockTestUnavailable => 'この模擬試験は現在利用できません。';

  @override
  String get mockTargetLevelRequired => 'プロフィールで目標レベルを選択すると、対象の模擬試験を確認できます。';

  @override
  String get mockNoTestsAvailable => '目標レベル向けに公開されている模擬試験はまだありません。';

  @override
  String get leaveMockTitle => '試験を終了しますか？';

  @override
  String get leaveMockMessage => '戻ったときに現在の解答は保持されます。';

  @override
  String get continueAction => '試験を続ける';

  @override
  String get leaveAction => '試験を終了';

  @override
  String get submitMockTitle => '模擬試験を提出しますか？';

  @override
  String get submitMockMessage =>
      '未回答の問題があっても提出できます。採点と試験の完了はRikiPathシステムで行われます。';

  @override
  String get submitAction => '提出する';

  @override
  String get mockStarting => '開始しています…';

  @override
  String get mockSubmitting => '提出しています…';

  @override
  String mockMinutes(int minutes) {
    return '時間：$minutes分';
  }

  @override
  String mockQuestionCount(int count) {
    return '問題数：$count';
  }

  @override
  String get mockLocalScoringNotice => 'この練習問題は端末内で採点され、公式JLPT結果ではありません。';

  @override
  String get mockBackendScoringNotice => '制限時間とスコアはRikiPathシステムによって決定されます。';

  @override
  String get mockMediaAvailable => 'この問題には試験のメディア内容があります。';

  @override
  String get mockActionFailed => '操作を完了できませんでした';

  @override
  String get mockExpired => 'システムの時刻により、この受験は制限時間を過ぎています。';

  @override
  String get mockAlreadyCompleted => 'この受験はすでに提出されています。';

  @override
  String get mockNetworkUncertain => '通信が中断されたため提出状態を確認できません。結果を再読み込みしてください。';

  @override
  String get mockAttemptConflict => '受験データが無効になりました。戻って新しい受験を開始してください。';

  @override
  String get mockValidationFailed => '解答データを受け付けられませんでした。確認してもう一度お試しください。';

  @override
  String get mockSubmitFailed => '受験の処理中にエラーが発生しました。もう一度お試しください。';

  @override
  String get startMockTest => '試験を始める';

  @override
  String questionProgress(int current, int total) {
    return '問題 $current / $total';
  }

  @override
  String get previousQuestion => '前の問題';

  @override
  String get nextQuestion => '次の問題';

  @override
  String get mockResultTitle => '模擬試験の結果';

  @override
  String get mockResultUnavailable => 'この試験の結果はまだありません。';

  @override
  String mockCorrectCount(int correct, int total) {
    return '$total問中$correct問正解';
  }

  @override
  String get mockLocalResultNotice => 'この結果は練習用で、公式JLPTスコアではありません。';

  @override
  String get mockBackendResultNotice => 'この結果はRikiPathシステムで採点され、返されたものです。';

  @override
  String get sectionBreakdown => 'セクション別結果';

  @override
  String mockSectionResult(int correct, int total, int percentage) {
    return '$total問中$correct問正解・$percentage%';
  }

  @override
  String get detailedReview => '解答を詳しく確認';

  @override
  String get retakeMockTest => 'もう一度受ける';

  @override
  String questionNumber(int number) {
    return '問題 $number';
  }

  @override
  String selectedAnswer(String answer) {
    return '選んだ答え：$answer';
  }

  @override
  String correctAnswer(String answer) {
    return '正解：$answer';
  }

  @override
  String get notAnswered => '未回答';

  @override
  String get mockAnswerUnavailable => 'データがありません';

  @override
  String get practiceLoadingTitle => '練習内容を準備しています…';

  @override
  String get practiceJourneyTitle => '自分のペースで練習';

  @override
  String get practiceJourneySubtitle => 'JLPT模擬試験に挑戦し、結果を確認します。';

  @override
  String mockSummary(String level, int minutes, int count) {
    return '$level・$minutes分・$count問';
  }

  @override
  String mockInProgress(int answered, int total) {
    return '$total問中$answered問回答済み';
  }

  @override
  String mockCompletedStatus(int percentage) {
    return '完了・$percentage%';
  }

  @override
  String get additionalPractice => '追加練習';

  @override
  String get aiWritingPractice => '作文練習';

  @override
  String get practiceAnswerLabel => '練習の回答';

  @override
  String get gradePractice => '練習を採点';

  @override
  String get gradingPractice => '採点中…';

  @override
  String aiGradingResult(int score, String feedback) {
    return 'スコア $score/100・$feedback';
  }

  @override
  String get mentorConsultation => 'メンター相談';

  @override
  String get openDemoBooking => '相談予定をプレビュー';

  @override
  String get confirmDemoBooking => 'プレビューを確認';

  @override
  String get demoBookingConfirmed => '相談予定のプレビューを完了しました。';

  @override
  String get practiceLoadFailed => '練習内容を読み込めませんでした';

  @override
  String get learningAnalyticsTitle => '学習進捗';

  @override
  String get analyticsLoadingTitle => '学習進捗を集計しています…';

  @override
  String get analyticsEmpty => '表示できる学習データがまだありません。';

  @override
  String get studyStreakLabel => '連続学習日数';

  @override
  String streakDaysValue(int days) {
    return '$days日';
  }

  @override
  String get completedLessonsLabel => '学習済み';

  @override
  String get weeklyActivityNoDailyData => '日別の学習データはまだありません';

  @override
  String analyticsPercentComplete(int percent) {
    return '$percent% 完了';
  }

  @override
  String analyticsRemainingLessons(int remaining) {
    return '未完了のレッスンはあと$remaining件';
  }

  @override
  String get analyticsNoLessons => '学習計画にレッスンはまだありません';

  @override
  String get analyticsInvalidProgress => '進捗データを確認してください';

  @override
  String analyticsCompletedLessons(int completed, int total) {
    return '$completed / $total レッスン';
  }

  @override
  String get skillBreakdown => 'スキル別進捗';

  @override
  String get analyticsSkillsEmpty => 'スキルデータがまだありません。';

  @override
  String get analyticsSectionUnavailable => 'このデータは一時的に読み込めません。';

  @override
  String get analyticsLoadFailed => '学習進捗を読み込めませんでした';

  @override
  String get markAllNotificationsRead => 'すべて既読';

  @override
  String get notificationsEmpty => 'アプリ内通知はまだありません。';

  @override
  String get notificationsLoadFailed => '通知を読み込めませんでした';

  @override
  String get notebookEntryTitle => '保存した単語';

  @override
  String get notebookEntryUnavailable => 'この保存項目は利用できなくなりました。';

  @override
  String get homeChooseJlptTitle => 'JLPT目標を選んで始めましょう';

  @override
  String get homeChooseJlptDescription => 'N5・N4・N3から選ぶと、RikiPathが学習プランを準備します。';

  @override
  String get homeChooseJlptAction => '目標を選ぶ';

  @override
  String get homeContinueLearningTitle => '学習を続ける';

  @override
  String homeCurrentLessonMeta(int lesson, int minutes) {
    return 'レッスン$lesson・$minutes分';
  }

  @override
  String get homeRoadmapProgressTitle => '学習プランの進捗';

  @override
  String get homeRoadmapProgressDescription => '現在の学習ロードマップの進捗です。';

  @override
  String homeRoadmapProgressValue(int completed, int total, int percentage) {
    return '$completed/$totalレッスン・$percentage%';
  }

  @override
  String get homeLiveProgressTitle => '学習統計';

  @override
  String get homeLiveProgressDescription => 'RikiPathアカウントから集計したデータです。';

  @override
  String get homeViewProgress => '進捗を見る';

  @override
  String get homeAnalyticsUnavailable => 'オンライン統計を一時的に読み込めません。';

  @override
  String get homeReviewDescription => '学習ペースに合わせて復習を進めます。';

  @override
  String get homeResumeReview => '復習を続ける';

  @override
  String get homeReviewNow => '今すぐ復習';

  @override
  String get homePracticeTitle => '模擬練習';

  @override
  String get homeStartPractice => '練習を始める';

  @override
  String get homeResumeMock => '模擬試験を続ける';

  @override
  String get homeResumeMockDescription => 'この端末の解答は保存されています。';

  @override
  String get homeRecentMockResult => '最近の結果';

  @override
  String homeRecentMockScore(int score, int total, int percentage) {
    return '$total問中$score問正解・$percentage%';
  }

  @override
  String get homeViewResult => '結果を見る';

  @override
  String get homeNotebookShortcutTitle => '単語ノート';

  @override
  String get homeNotebookShortcutDescription => '保存した単語や学習内容を確認します。';

  @override
  String get homeSectionUnavailable => 'このセクションを一時的に読み込めません。';

  @override
  String get homeRefreshSemantics => '学習統計と通知を更新';

  @override
  String get homeAlphabetShortcutTitle => '五十音図';

  @override
  String get homeAlphabetShortcutSubtitle => 'ひらがな・カタカナ';

  @override
  String get homeGrammarShortcutTitle => '文法';

  @override
  String get homeGrammarShortcutSubtitle => '基礎から応用まで';

  @override
  String get homeLearningCategories => '学習カテゴリー';

  @override
  String get homeQuickStudy => '学習';

  @override
  String get homeQuickVocabulary => '語彙';

  @override
  String get homeQuickGrammar => '文法';

  @override
  String get homeQuickListening => 'リスニング';

  @override
  String get homeDailyMotivation => '毎日の学習';

  @override
  String get homeDailyMotivationSubtitle => '一歩ずつの積み重ねで、JLPT合格へ。';

  @override
  String get homeTargetGoalTitle => 'JLPT目標';

  @override
  String get commonErrorNetwork => '現在サーバーに接続できません。';

  @override
  String get commonErrorNoInternet => 'インターネット接続を確認してください。';

  @override
  String get commonErrorServerUnreachable => '現在サーバーに接続できません。';

  @override
  String get commonErrorTimeout => '接続がタイムアウトしました。もう一度お試しください。';

  @override
  String get commonErrorUnauthorized => 'セッションの有効期限が切れました。再度ログインしてください。';

  @override
  String get commonErrorForbidden => 'この操作を行う権限がありません。';

  @override
  String get commonErrorNotFound => 'この内容は現在利用できません。';

  @override
  String get commonErrorConflict => 'データが更新されました。読み込み直してお試しください。';

  @override
  String get commonErrorValidation => '入力内容を確認してください。';

  @override
  String get commonErrorServer => 'RikiPathで問題が発生しています。しばらく後に再試行してください。';

  @override
  String get commonErrorUnknown => '操作を完了できませんでした。再試行してください。';

  @override
  String get notificationsUpdateFailed => '通知を更新できませんでした';

  @override
  String get notificationsCountUnavailable => '未読数を一時的に更新できません。';

  @override
  String analyticsSkillScore(String score, int attempts) {
    return '$score%・$attempts回';
  }

  @override
  String get learnerMentorTitle => 'メンター相談';

  @override
  String get learnerMentorSubtitle => '学習プランに合うパッケージと時間を選びましょう。';

  @override
  String get learnerMentorExplore => '見る';

  @override
  String get learnerMentorPlansTitle => '相談パッケージ';

  @override
  String get learnerMentorPlansEmpty => '現在利用できる相談パッケージはありません。';

  @override
  String get learnerMentorPlansError => '相談パッケージを読み込めませんでした。';

  @override
  String get learnerMentorMyMeetings => '相談予定';

  @override
  String learnerMentorPlanDuration(int days) {
    return '有効期間 $days日';
  }

  @override
  String learnerMentorPlanSessions(int count) {
    return '相談 $count回';
  }

  @override
  String get learnerMentorChoosePlan => 'パッケージを選ぶ';

  @override
  String get learnerMentorAvailabilityTitle => '相談日時を選ぶ';

  @override
  String get learnerMentorAvailabilitySubtitle => '今後30日間の空き時間です。';

  @override
  String get learnerMentorAvailabilityEmpty => '選択した日に空き時間はありません。';

  @override
  String get learnerMentorAvailabilityError => 'メンターの空き時間を読み込めませんでした。';

  @override
  String get mentorFinderTitle => '相談枠を探す';

  @override
  String get mentorFinderChooseDate => 'ご都合のよい日を選んでください';

  @override
  String get mentorFinderPickDate => 'カレンダーから日付を選ぶ';

  @override
  String get mentorFinderJlptLevel => 'JLPTレベル';

  @override
  String get mentorFinderChooseLevel => 'レベルを選ぶと、対象の相談枠が表示されます。';

  @override
  String get mentorFinderNoSlotsTitle => '条件に合う相談枠がありません';

  @override
  String get mentorFinderNoSlotsDescription => '別の日付または絞り込み条件をお試しください。';

  @override
  String get mentorFinderChooseAnotherDate => '別の日を見る';

  @override
  String get mentorFinderViewMyBookings => '自分の予約を見る';

  @override
  String get mentorFinderBackToCalendar => '学習カレンダーに戻る';

  @override
  String get mentorFinderAvailableSlots => '空き時間 · 90分';

  @override
  String get mentorFinderCreditError => '相談回数を読み込めませんでした。もう一度お試しください。';

  @override
  String mentorFinderAvailableTickets(int count, String level) {
    return 'JLPT $level：利用可能な回数 $count回';
  }

  @override
  String mentorFinderNeedCredit(String level) {
    return 'JLPT $level の相談を予約するには利用可能な回数が必要です。';
  }

  @override
  String get mentorFinderChooseSlot => '時間を選ぶ';

  @override
  String get mentorFinderReviewBooking => '予約内容を確認する';

  @override
  String get mentorFinderChoosePlan => '相談プランを選ぶ';

  @override
  String get mentorFinderNoPlans => '対象の相談プランがありません。プラン一覧を更新してください。';

  @override
  String get mentorFinderPlansError => '相談プランを読み込めませんでした。もう一度お試しください。';

  @override
  String mentorFinderPlanSummary(int count, int days) {
    return '$count回 · $days日間';
  }

  @override
  String get mentorFinderTimeAll => 'すべての時間';

  @override
  String get mentorFinderTimeMorning => '午前';

  @override
  String get mentorFinderTimeAfternoon => '午後';

  @override
  String get mentorFinderTimeEvening => '夜';

  @override
  String learnerMentorSlotTime(String start, String end) {
    return '$start～$end';
  }

  @override
  String get learnerMentorSelectSlot => '時間を選ぶ';

  @override
  String get learnerMentorPurchase => '支払いへ進む';

  @override
  String get learnerMentorPurchaseBlockedTitle => '予約は一時停止中です';

  @override
  String get learnerMentorPurchaseBlocked =>
      '相談パッケージと空き時間は確認できます。安全に予約できるようになるまで、お支払いは利用できません。';

  @override
  String get learnerMentorBookingsEmpty => 'メンター相談の予定はまだありません。';

  @override
  String get learnerMentorBookingsError => '相談予定を読み込めませんでした。';

  @override
  String get learnerMentorMeetingDetailTitle => '相談の詳細';

  @override
  String get learnerMentorMeetingNotFound => 'この相談予定は見つかりませんでした。';

  @override
  String get learnerMentorMentorLabel => 'メンター';

  @override
  String get learnerMentorPaymentLabel => '支払い';

  @override
  String get learnerMentorJoin => '相談に参加';

  @override
  String get learnerMentorJoinUnavailable => 'ミーティングルームが未準備、またはリンクが安全ではありません。';

  @override
  String get learnerMentorPurchaseStatus => 'パッケージの状態';

  @override
  String get learnerMentorPurchaseStatusError => '支払い状態を読み込めませんでした。';

  @override
  String get learnerMentorPaymentPending => '支払い待ち';

  @override
  String get learnerMentorPaymentPaid => '支払い済み';

  @override
  String get learnerMentorPaymentFailed => '支払い失敗';

  @override
  String get learnerMentorPaymentRefunded => '返金済み';

  @override
  String get learnerMentorPaymentUnknown => '不明';

  @override
  String learnerMentorSessionsUsage(int used, int included) {
    return '$included回中$used回利用';
  }

  @override
  String get learnerMentorRefreshStatus => '状態を再確認';

  @override
  String get learnerMentorStatusPolling =>
      'RikiPathがお支払い状況を確認しています。アプリに戻っただけでは、お支払い完了とはなりません。';

  @override
  String get learnerMentorUnknownMentor => 'メンター未定';

  @override
  String get learnerMentorCheckoutExpired => '支払いリンクの有効期限が切れました';

  @override
  String get learnerMentorBookingReadOnly => '相談予定はRikiPathから更新されます。';

  @override
  String get learnerMentorConfirmBookingTitle => 'メンター1対1予約確認';

  @override
  String get learnerMentorConfirmPackage => '学習プラン';

  @override
  String get learnerMentorConfirmMentor => '担当メンター';

  @override
  String get learnerMentorConfirmTime => '予約希望日時';

  @override
  String get learnerMentorConfirmPrice => '受講料';

  @override
  String get learnerMentorConfirmNote => '選択した時間帯は仮選択です。決済完了後に自動で本予約が行われます。';

  @override
  String get learnerMentorPayWithPayOs => '支払いを続ける';

  @override
  String get learnerMentorOpenPayOs => '決済ページを開く';

  @override
  String get learnerMentorBookingSuccess => '予約が完了しました！';

  @override
  String get learnerMentorBookingSuccessDesc => 'メンターとの1対1レッスンが正常に予約されました。';

  @override
  String get learnerMentorSlotConflict =>
      'この時間枠は先ほど他の受講生に予約されました。プランの購入は完了しており、受講枠は保持されています。別の時間帯をお選びください。';

  @override
  String get learnerMentorChooseAnotherSlot => '別の時間帯を選択';

  @override
  String get learnerMentorViewBookingDetail => '予約詳細を見る';

  @override
  String get learnerMentorBookNow => '今すぐ予約する';

  @override
  String get learnerMentorIncludedSession => 'プラン内の受講枠を利用';

  @override
  String get learnerMentorConfirmBooking => '予約を確定する';

  @override
  String get learnerMentorSelectedSlot => '選択された時間枠';

  @override
  String get learnerMentorPleaseSelectSlot => '希望する時間枠を選択してください';

  @override
  String get practiceSpeechTitle => '日本語スピーキング練習';

  @override
  String get practiceSpeechDescription => '話した日本語をテキスト化して読み上げ練習を行います。';

  @override
  String get practiceSpeechStatus => 'リアルタイム認識';

  @override
  String get practiceTextScanTitle => '日本語テキストスキャン';

  @override
  String get practiceTextScanDescription => '画像から文章をスキャンして編集します。';

  @override
  String get practiceTextScanStatus => '画像 → テキスト';

  @override
  String get speechPracticeTitle => 'スピーキング練習';

  @override
  String get speechPracticeHeading => '音声をテキストに変換';

  @override
  String get speechPracticeSubtitle => '日本語の文を自然に読んでみましょう。話した内容がリアルタイムで表示されます。';

  @override
  String get speechSampleLabel => '練習文';

  @override
  String get speechSampleSentence => '日本語の話し方を練習しています。';

  @override
  String get speechTranscriptLabel => '認識したテキスト';

  @override
  String get speechTranscriptEmpty => '話し始めると、認識した日本語がここに表示されます。';

  @override
  String get speechStart => '話し始める';

  @override
  String get speechStop => '録音を停止';

  @override
  String get speechConnecting => 'マイクを準備中...';

  @override
  String get speechRetry => 'もう一度試す';

  @override
  String get speechSpeakAgain => 'もう一度練習';

  @override
  String get speechCopy => 'テキストをコピー';

  @override
  String get speechClear => '内容を消去';

  @override
  String get speechCopied => 'テキストをコピーしました';

  @override
  String get speechPermissionTitle => 'マイクの許可が必要です';

  @override
  String get speechPermissionMessage =>
      '端末の設定でRikiPathのマイク使用を許可してから、もう一度お試しください。';

  @override
  String get speechNetworkTitle => '接続できません';

  @override
  String get speechNetworkMessage => '通信環境を確認して、スピーキング練習を再開してください。';

  @override
  String get speechProviderTitle => '音声認識が中断されました';

  @override
  String get speechProviderMessage => '少し待ってから再開してください。認識済みの内容は保持されています。';

  @override
  String get speechListeningTitle => '聞き取り中です';

  @override
  String get speechListeningMessage => 'はっきり話し、端末を近くに置いてください。';

  @override
  String get speechReadyMessage => 'マイクは開始ボタンを押したときだけ動作し、画面を離れると停止します。';

  @override
  String get textScanTitle => 'テキストスキャン';

  @override
  String get textScanHeading => '日本語の手書き文字を認識';

  @override
  String get textScanSubtitle => '鮮明なJPG・PNG・WEBP画像を選んでください。結果は端末上で編集、コピーできます。';

  @override
  String get textScanChooseImage => 'ライブラリから画像を選ぶ';

  @override
  String get textScanSelecting => 'ライブラリを開いています...';

  @override
  String get textScanDropTitle => '日本語作文の画像を選択';

  @override
  String get textScanRequirements => 'JPG・PNG・WEBP • 最大10 MB';

  @override
  String get textScanPrivacyNote =>
      '画像は文字認識のためRikiPathサービスへ送信されますが、保存済み作文としては表示されません。';

  @override
  String get textScanAction => 'テキストをスキャン';

  @override
  String get textScanScanning => '文字を認識中...';

  @override
  String get textScanChooseAnother => '別の画像を選ぶ';

  @override
  String get textScanClear => '画像と結果を消去';

  @override
  String get textScanResultLabel => '認識結果';

  @override
  String get textScanResultHint => '認識したテキストがここに表示されます。';

  @override
  String get textScanLocalEditNote => 'この画面での編集内容は、まだアカウント履歴に保存されません。';

  @override
  String get textScanCopy => '結果をコピー';

  @override
  String get textScanCopied => '結果をコピーしました';

  @override
  String get textScanUnsupportedType => 'JPG・PNG・WEBP画像のみ対応しています。';

  @override
  String get textScanTooLarge => '画像が10 MBを超えています。小さい画像を選んでください。';

  @override
  String get textScanPickerFailedTitle => '写真ライブラリを開けません';

  @override
  String get textScanPickerError => '写真へのアクセス権を確認して、もう一度お試しください。';

  @override
  String get textScanFailedTitle => '画像をスキャンできません';

  @override
  String get textScanNetworkError => '通信環境を確認して、もう一度スキャンしてください。';

  @override
  String get textScanProviderError => '文字認識サービスは現在利用できません。画像は再試行できるよう保持されています。';

  @override
  String get textScanCompleted => '認識が完了しました。テキストを確認、編集、コピーできます。';

  @override
  String get practiceStudioTitle => 'Studio Riki';

  @override
  String get practiceStudioSubtitle => '話す・書く・読み取るインタラクティブな練習ツールです。';

  @override
  String get practiceWritingTitle => 'かな・漢字の書き取り';

  @override
  String get practiceWritingDescription => '筆順を確認し、練習の進捗を記録します。';

  @override
  String get practiceWritingStatus => 'インタラクティブ書写';

  @override
  String get writingTitle => '書き取り練習';

  @override
  String get writingSubtitle => '文字を選び、正しい書き順と方向で練習しましょう。';

  @override
  String get writingHiragana => 'ひらがな';

  @override
  String get writingKatakana => 'カタカナ';

  @override
  String get writingKanji => '漢字';

  @override
  String get writingDue => '復習';

  @override
  String get writingAll => 'すべて';

  @override
  String get writingQueueHint => '復習期限の文字を優先し、その後に承認済みの新しい文字を表示します。';

  @override
  String get writingSelectCharacter => '練習する文字を選択';

  @override
  String get writingEmptyTitle => '練習できる文字がありません';

  @override
  String writingKanaEmptyMessage(String script) {
    return 'このアカウントで利用できる$scriptの文字はまだありません。';
  }

  @override
  String get writingKanjiEmptyMessage => 'この一覧には現在練習できる漢字がありません。';

  @override
  String get writingLoadFailed => '書き取り一覧を読み込めませんでした';

  @override
  String writingStrokeCount(int count) {
    return '$count画';
  }

  @override
  String get writingNewCharacter => '新規';

  @override
  String get writingReviewCharacter => '復習';

  @override
  String writingLastScore(int score) {
    return '前回 $score/100';
  }

  @override
  String get writingMeaningUnavailable => '意味は未登録です';

  @override
  String get writingTargetLabel => '練習する文字';

  @override
  String get writingOnReading => '音読み';

  @override
  String get writingKunReading => '訓読み';

  @override
  String get writingReadingUnavailable => '未登録';

  @override
  String get writingGuidedMode => 'なぞり書き';

  @override
  String get writingFreeMode => '自分で書く';

  @override
  String get writingGuidedHint => '薄いガイドに沿って、正しい順番と方向で書いてください。';

  @override
  String get writingFreeHint => '見本を隠して、書き順と方向を思い出しながら書きます。';

  @override
  String get writingGestureHint => '枠内で指を動かして書く • 枠外でスクロール';

  @override
  String get writingShowStrokes => '書き順を見る';

  @override
  String get writingStart => '書き始める';

  @override
  String get writingRewrite => 'もう一度書く';

  @override
  String get writingNext => '次の文字';

  @override
  String get writingLoadingStrokeData => '書き順データを準備中...';

  @override
  String get writingStrokeDataFailedTitle => '書き順を読み込めません';

  @override
  String get writingStrokeDataFailedMessage =>
      '通信環境を確認して再試行してください。一度読み込んだデータはオフラインでも利用できます。';

  @override
  String get writingQuizInProgress => '書き取り中・順番どおりに一画ずつ書いてください';

  @override
  String get writingAnimationInProgress => '書き順を表示中...';

  @override
  String get writingCompleteTitle => '書き取り完了';

  @override
  String writingMistakeCount(int count) {
    return '間違い $count回';
  }

  @override
  String writingResultScore(int score) {
    return 'スコア $score/100';
  }

  @override
  String get writingSavingResult => '学習記録を保存中...';

  @override
  String get writingResultSaved => '次の復習予定を保存しました';

  @override
  String get writingResultSaveFailed =>
      '結果は端末に保持されていますが、RikiPathにはまだ保存できていません。';

  @override
  String get writingRetrySave => 'もう一度保存';

  @override
  String writingProgress(int current, int total) {
    return '$current/$total';
  }

  @override
  String get meetingTitle => 'ミーティングルーム';

  @override
  String get meetingJoinTitle => 'ミーティングに参加';

  @override
  String get meetingJoinAction => 'ミーティングに参加';

  @override
  String get meetingContinueAction => '次へ';

  @override
  String get meetingLandingDescription => '共有されたルームコードまたはRikiPathのリンクで参加できます。';

  @override
  String get meetingJoinDescription => 'ルームコードを入力するか、RikiPathのリンクを貼り付けてください。';

  @override
  String get meetingLinkLabel => 'ルームコードまたはリンク';

  @override
  String get meetingLinkHint => 'ルームコードを入力、またはリンクを貼り付け';

  @override
  String get meetingLinkRequired => 'ルームコードまたはリンクを入力してください。';

  @override
  String get meetingLinkInvalid => 'ルームコードが正しくありません。もう一度確認してください。';

  @override
  String get meetingPasteAction => '貼り付け';

  @override
  String get meetingRoomCodeHelper => 'ルームコードはミーティングリンクの末尾にあります。';

  @override
  String get meetingErrorRoomNotFound => 'ミーティングルームが見つかりません。ルームコードを確認してください。';

  @override
  String get meetingErrorNotAuthorized => 'このミーティングルームに参加する権限がありません。';

  @override
  String get meetingErrorAuthRequired => 'ミーティングに参加するにはログインしてください。';

  @override
  String get meetingErrorNetwork => 'ミーティングに接続できません。通信環境を確認して、もう一度お試しください。';

  @override
  String get meetingAuthorizationNotice =>
      'リンクだけでは参加権限は付与されません。ルーム側でアカウントと参加権限が確認されます。';

  @override
  String get meetingAuthRequiredTitle => 'ログインしてミーティングに参加';

  @override
  String get meetingAuthRequiredDescription =>
      'ルームコードはこの端末に一時的に保持されます。ログイン後、自動的にミーティングへ戻ります。';

  @override
  String get meetingReadyTitle => 'ミーティングを開く準備ができました';

  @override
  String get meetingEnterRoom => 'ルームに入る';

  @override
  String get meetingOpenFailedTitle => 'ミーティングを開けません';

  @override
  String get meetingOpenFailedDescription => 'ブラウザと通信環境を確認して、もう一度お試しください。';

  @override
  String get meetingDetailsAction => '詳細';

  @override
  String meetingNativeParticipantsCount(int count) {
    return '参加者 $count人';
  }

  @override
  String get meetingNativeConnecting => 'ミーティングに接続しています…';

  @override
  String get meetingNativeJoining => 'ルームに参加しています…';

  @override
  String get meetingNativeReconnecting => '再接続しています…';

  @override
  String get meetingNativeFailedTitle => 'ミーティングに接続できません';

  @override
  String get meetingNativeFailedDescription => '通信環境と参加権限を確認して、もう一度お試しください。';

  @override
  String get meetingNativeRetry => 'もう一度試す';

  @override
  String get meetingNativeOpenWeb => 'Web版を開く';

  @override
  String get meetingNativeMicrophone => 'マイク';

  @override
  String get meetingNativeCamera => 'カメラ';

  @override
  String get meetingNativeSwitchCamera => 'カメラ切替';

  @override
  String get meetingNativeRaiseHand => '手を挙げる';

  @override
  String get meetingNativeLowerHand => '手を下げる';

  @override
  String get meetingNativeChat => 'チャット';

  @override
  String get meetingNativeParticipants => '参加者';

  @override
  String get meetingNativeMoreActions => 'その他の操作';

  @override
  String get meetingNativeMinimize => '小さく表示';

  @override
  String get meetingNativeLeave => '退出';

  @override
  String get meetingNativeLeaveTitle => 'ミーティングから退出しますか？';

  @override
  String get meetingNativeLeaveDescription => '退出するとカメラとマイクが停止します。';

  @override
  String get meetingNativeStay => '残る';

  @override
  String get meetingNativeNoParticipants => 'ほかの参加者を待っています';

  @override
  String get meetingNativeChatEmpty => 'まだメッセージはありません。';

  @override
  String get meetingNativeChatHint => 'メッセージを入力…';

  @override
  String get meetingNativeSend => '送信';

  @override
  String get meetingNativeYou => 'あなた';

  @override
  String get meetingNativeMentor => 'メンター';

  @override
  String get meetingNativeLearner => '学習者';

  @override
  String get meetingNativePermissionDenied =>
      '視聴は続けられます。映像と音声を送るには、設定でカメラとマイクを許可してください。';

  @override
  String get meetingNativeCameraDenied => 'カメラが許可されていません。音声のみで参加できます。';

  @override
  String get meetingNativeMicrophoneDenied => 'マイクが許可されていません。視聴モードで参加できます。';

  @override
  String get meetingNativeMediaUnavailable =>
      'カメラまたはマイクを開始できません。視聴とチャットは利用できます。';

  @override
  String get meetingNativeScreenShareDeferred => '画面共有は現在Web版で利用できます。';

  @override
  String get homeMeetingFallbackTitle => 'ミーティングルーム';

  @override
  String get homeMeetingFallbackDescription => 'ルームコードまたはリンクで参加します。';

  @override
  String get homeUpcomingMeetingTitle => '次の相談予定';

  @override
  String homeMeetingSchedule(String date, String time) {
    return '$date • $time';
  }

  @override
  String get placementTitle => 'JLPTレベル診断';

  @override
  String get placementLoading => 'レベル診断を読み込んでいます…';

  @override
  String get placementLoadErrorTitle => 'レベル診断を読み込めません';

  @override
  String get placementLoadErrorDescription => '通信環境を確認して、もう一度お試しください。';

  @override
  String get placementIntroTitle => '入門レベルチェック';

  @override
  String get placementIntroDescription =>
      'N5からN3までの力を短時間で確認し、JLPT目標と個別学習プランを提案します。';

  @override
  String placementLatestScore(String score) {
    return '直近の診断結果：$score%';
  }

  @override
  String placementLatestLevels(String assessed, String recommended) {
    return '現在のレベル：$assessed · おすすめ目標：$recommended';
  }

  @override
  String get placementStarting => '問題を準備しています…';

  @override
  String get placementRecoverResult => '結果を復元する';

  @override
  String get placementRetake => 'もう一度診断する';

  @override
  String get placementStart => '診断を始める';

  @override
  String placementQuestionProgress(int current, int total, int answered) {
    return '問題 $current/$total · 回答済み $answered/$total';
  }

  @override
  String get placementPreviousQuestion => '前の問題';

  @override
  String get placementNextQuestion => '次の問題';

  @override
  String get placementGrading => '採点しています…';

  @override
  String get placementSubmit => '診断を提出する';

  @override
  String get placementQuestionImageSemantics => '問題の参考画像';

  @override
  String get placementQuestionImageUnavailable => '問題の画像を読み込めません。';

  @override
  String get placementAudioUnavailableSemantics => '問題の音声は未対応または利用できません';

  @override
  String get placementAudioUnavailableDescription =>
      'この問題の音声は未対応、または現在利用できません。';

  @override
  String get placementResultTitle => 'レベル診断結果';

  @override
  String placementResultScore(String score, int correct, int total) {
    return '総合スコア：$score%（$correct/$total問正解）';
  }

  @override
  String get placementAssessedLevel => '現在のレベル';

  @override
  String get placementRecommendedLevel => 'おすすめ目標';

  @override
  String get placementBreakdownTitle => 'JLPTレベル別の詳細';

  @override
  String get placementApplyingGoal => 'JLPT目標を設定しています…';

  @override
  String get placementGeneratingPath => '学習プランを作成しています…';

  @override
  String get placementRefreshingPath => '学習プランを更新しています…';

  @override
  String placementApplyGoalAndPath(String level) {
    return 'JLPT $levelを設定して学習プランを作成';
  }

  @override
  String get placementIssueValidation => '診断データが正しくありません。内容を確認してください。';

  @override
  String get placementIssueExpired => '回答時間が終了しました。新しい診断を開始してください。';

  @override
  String get placementIssueBankNotReady =>
      'N5〜N3の問題バンクはまだ準備中です。しばらくしてからお試しください。';

  @override
  String get placementIssueInvalidAnswer => '無効になった回答があります。選択内容を確認して再提出してください。';

  @override
  String get placementIssueNotCompleted => '診断はまだ完了していません。続行するか、再同期してください。';

  @override
  String get placementIssueAlreadyCompleted => 'この診断はすでに提出されています。';

  @override
  String get placementIssueConflict => '問題を同期できません。もう一度開始してください。';

  @override
  String get placementIssueNotFound => '診断の受験データが見つかりません。';

  @override
  String get placementIssueNetwork => '通信が不安定です。もう一度お試しください。';

  @override
  String get placementIssuePersistence => '回答を端末に一時保存できません。もう一度お試しください。';

  @override
  String get placementIssueUnknown => 'レベル診断の処理中に問題が発生しました。';

  @override
  String get onboardingPlacementTitle => '現在のレベルがまだ分かりませんか？';

  @override
  String get onboardingPlacementDescription =>
      'レベル診断テストを受けて、あなたに合ったJLPT目標レベルの提案を受け取りましょう。';

  @override
  String get onboardingPlacementAction => '入門レベル診断を受ける';

  @override
  String get onboardingStartingLevel => '学習開始レベル';

  @override
  String get onboardingSkipComplete => 'スキップしました。後でプロフィールから受けられます。';

  @override
  String get onboardingSkipRequired => '診断を受けるか、スキップして続けてください。';

  @override
  String get onboardingSupportedLevels => '自動学習プランは現在N5〜N3に対応しています。';

  @override
  String get pathAdjustTitle => '学習プランを調整';

  @override
  String get pathAdjustIntro => '開始レベルと目標を選び、現在のプランを変更する前にプレビューしてください。';

  @override
  String get pathStartingLevel => '学習開始レベル';

  @override
  String get pathTargetLevel => 'JLPT目標';

  @override
  String get pathPreviewAction => 'プランをプレビュー';

  @override
  String get pathPreviewTitle => 'プレビュー';

  @override
  String get pathConfirmAction => '新しいプランを確定';

  @override
  String get pathCancelPreviewAction => 'プレビューを取り消す';

  @override
  String get pathKeepsProgress => '完了したレッスン、単語帳、学習履歴は保持されます。';

  @override
  String get pathHistoryTitle => 'プラン履歴';

  @override
  String get pathNoHistory => '確定したプランはまだありません。';

  @override
  String pathVersionLabel(int version) {
    return '学習プラン #$version';
  }

  @override
  String get pathStatusActive => '使用中';

  @override
  String get pathStatusSuperseded => '以前';

  @override
  String get pathPreviewError => 'プランをプレビューできません。レベルと学習内容を確認して再試行してください。';

  @override
  String get pathConfirmError => 'プレビューを確定できません。現在のプランは維持されています。';

  @override
  String get pathCancelError => 'プレビューを取り消せません。再試行してください。';

  @override
  String get pathChooseDifferentLevels => '現在のプランと異なる開始レベルまたは目標を選んでください。';

  @override
  String get pathInitialRequired => 'プランの調整前に初期設定を完了してください。';

  @override
  String get placementSectionBreakdownTitle => 'セクション別の結果';

  @override
  String placementWrongQuestionsSummary(int count, String questions) {
    return '復習が必要な問題（$count問）：$questions';
  }

  @override
  String get learningPathPreviewTitle => '学習プランのプレビュー';

  @override
  String learningPathPreviewVersion(int version) {
    return '新しい学習プラン（#$version）は確認後にのみ現在の計画と置き換わります。学習履歴は保持されます。';
  }

  @override
  String get learningPathPreviewFailed =>
      '学習計画をプレビューまたは確定できませんでした。現在の計画は保持されます。';

  @override
  String get lessonMaterialsUnavailable =>
      'このレッスンにはまだ詳しい学習内容がありません。内容の更新後にもう一度確認してください。';

  @override
  String homeCurrentLessonLabel(int lesson) {
    return 'レッスン$lesson';
  }

  @override
  String get placementIssueExamDateRequired =>
      '診断結果は保存されました。パーソナライズ学習プランを作成する前に、プロフィールのJLPT目標で受験予定日を選択してください。';

  @override
  String get placementSetExamDate => 'プロフィールで受験予定日を選択';

  @override
  String get placementOpenStandardRoadmap => '標準学習ロードマップを続ける';

  @override
  String get greetingGeneric => 'こんにちは！';

  @override
  String get homeEduBannerTag => '学習習慣';

  @override
  String get homeEduBannerTitle => '毎日の学習リズムを維持';

  @override
  String get homeEduBannerMessage =>
      '週末にまとめて勉強するより、毎日15〜20分コツコツ進める方が定着します。今日の学習を始めましょう！';

  @override
  String get roadmapEduBannerTag => 'JLPTの秘訣';

  @override
  String get roadmapEduBannerTitle => 'ステップごとの確実な習得';

  @override
  String get roadmapEduBannerMessage =>
      '各ステージの語彙と文法をしっかり身につけてから次のステップに進み、着実な土台を作りましょう。';

  @override
  String get kanaEduBannerTag => '筆順ルール';

  @override
  String get kanaEduBannerTitle => '日本語の正しい書き順';

  @override
  String get kanaEduBannerMessage =>
      '上から下、左から右へと正しい筆順で書くことで、美しい文字と筋肉の記憶が身につきます。';

  @override
  String get grammarEduBannerTag => '文脈理解';

  @override
  String get grammarEduBannerTitle => '例文で身につける文法';

  @override
  String get grammarEduBannerMessage =>
      '文法規則を暗記するだけでなく、実際の会話を想定した例文を作って自然に覚えましょう。';

  @override
  String get notebookEduBannerTag => 'SRS学習法';

  @override
  String get notebookEduBannerTitle => '間隔反復で記憶を定着';

  @override
  String get notebookEduBannerMessage =>
      '苦手な単語や文型を単語帳に保存し、1日後・3日後・7日後に復習して長期記憶に変えましょう。';

  @override
  String get vocabularyEduBannerTag => '語彙のコツ';

  @override
  String get vocabularyEduBannerTitle => 'コロケーションで覚える';

  @override
  String get vocabularyEduBannerMessage =>
      '単語を1つずつ覚えるのではなく、助詞や動詞とセットで覚えることで、自然な表現力が身につきます。';

  @override
  String get practiceEduBannerTag => '対策のアドバイス';

  @override
  String get practiceEduBannerTitle => '目的を持った試験演習';

  @override
  String get practiceEduBannerMessage =>
      '時間制限付きの模擬試験と毎日の間隔反復（SRS）を組み合わせることで、本番のプレッシャーに慣れ、自然な解答力を養います。';

  @override
  String homeGreetingLearningLevel(String level) {
    return 'JLPT $level を学習中 · 毎日コツコツ進めましょう！';
  }

  @override
  String homeGreetingCurrentAndTargetLevel(String current, String target) {
    return '$current 学習中 · 目標: $target';
  }

  @override
  String get homeGreetingNoLevel => 'あなたに合った学習ロードマップを見つけましょう。';

  @override
  String get heroBannerTag => 'がんばろう！';

  @override
  String get heroBannerMorningTitle => 'おはようございます！';

  @override
  String get heroBannerMorningSubtitle => '楽しい学習の始まりです。';

  @override
  String get heroBannerNoonTitle => '少し勉強しましょう！';

  @override
  String get heroBannerNoonSubtitle => '新しい知識を取り入れましょう。';

  @override
  String get heroBannerAfternoonTitle => '午後も頑張りましょう！';

  @override
  String get heroBannerAfternoonSubtitle => '一歩一歩が大切です。';

  @override
  String get heroBannerEveningTitle => '一緒に復習しましょう！';

  @override
  String get heroBannerEveningSubtitle => '学んだことを定着させましょう。';

  @override
  String get heroBannerLateNightTitle => '今夜はゆっくり休んでね！';

  @override
  String get heroBannerLateNightSubtitle => '明日もまた続けましょう。';

  @override
  String get mockLibraryTitle => 'JLPT模擬試験';

  @override
  String get mockLibraryDescription => 'レベル別に問題を解き、結果を確認できます。';

  @override
  String mockLibraryAvailableCount(int count) {
    return '受験可能な試験：$count件';
  }

  @override
  String get mockLibraryOpenFailed => '試験を開けませんでした。もう一度お試しください。';

  @override
  String get mockLibraryActiveAttempt => '別の試験を選ぶ前に、進行中の試験を終えてください。';

  @override
  String get essayWritingTitle => '日本語作文練習';

  @override
  String get essayWritingDescription => '文章を書いて評価を受けましょう。';

  @override
  String get essayWritingIntro => '日本語で文章を書いてください。採点ボタンを押すまで送信されません。';

  @override
  String get essayWritingNoLevel => '作文に利用できるJLPTレベルがありません。';

  @override
  String get essayWritingLevelLoadError => 'JLPTレベルを読み込めませんでした。再試行';

  @override
  String get essayWritingLevelLabel => 'JLPTレベル';

  @override
  String get essayWritingInputHint => '日本語の文章を入力してください';

  @override
  String get essayWritingSubmit => '作文を採点する';

  @override
  String get essayWritingSubmitting => '採点中...';

  @override
  String get essayWritingSubmitUncertain =>
      '送信結果を確認できませんでした。再送信する前に履歴を確認してください。';

  @override
  String essayWritingSaved(int id) {
    return '提出 #$id を保存しました';
  }

  @override
  String get essayWritingNew => '新しい作文を書く';

  @override
  String essayWritingScore(String score) {
    return '得点：$score/100';
  }

  @override
  String get essayWritingStrengths => '良い点';

  @override
  String get essayWritingImprovements => '改善点';

  @override
  String get essayWritingCorrections => '修正の提案';

  @override
  String get practiceHeroBadge => 'がんばろう！';

  @override
  String get practiceHeroTitle => '練習の準備はいい？';

  @override
  String get practiceHeroSubtitle => '毎日の練習で、一歩ずつ前進。';

  @override
  String get profilePlacementSubtitle => '実力を測定し、最適なレベルを提案します。';

  @override
  String get profileLogoutSubtitle => 'この端末からログアウトします。';

  @override
  String get profileMentorApplicationTitle => 'メンター登録の申請';

  @override
  String get profileMentorApplicationSubtitle => '専門プロフィールの審査を申請します。';

  @override
  String get notebookEmptyHeroBadge => 'がんばろう！';

  @override
  String get notebookEmptyHeroTitle => '単語帳を始めましょう！';

  @override
  String get notebookEmptyHeroDescription => 'お気に入りの単語や文型を保存しましょう。';

  @override
  String get createFirstCollectionAction => '最初のリストを作成';

  @override
  String get addFirstWordAction => '最初の単語を追加';

  @override
  String get loadingOverlayProcessingTitle => '処理中';

  @override
  String get loadingOverlayWaitSubtitle => 'しばらくお待ちください';

  @override
  String get loadingOverlayCompletingSubtitle => 'リクエストを完了しています';

  @override
  String get loadingOverlaySavingTitle => '変更を保存中';

  @override
  String get loadingOverlayOnboardingSavingTitle => '情報を保存中';

  @override
  String get loadingOverlayUpdatingSubtitle => '最新情報を更新しています';

  @override
  String get loadingOverlayRoadmapTitle => '学習プランを作成中';

  @override
  String get onboardingPlacementSyncErrorMessage =>
      '学習目標は保存されましたが、設定状態の同期に失敗しました。もう一度お試しください。';

  @override
  String get loadingOverlayDataTitle => 'データを読み込み中';

  @override
  String get loadingOverlayListTitle => '一覧を読み込み中';

  @override
  String get loadingOverlayBookingTitle => '予約を確認中';

  @override
  String get loadingOverlaySyncTitle => 'データを同期中';

  @override
  String get loadingOverlayLoggingOutTitle => 'ログアウト中';

  @override
  String get loadingOverlaySubmittingTitle => '送信中';

  @override
  String get meetingPresentationForceStopped => '管理者またはホストによって画面共有が停止されました。';

  @override
  String get mentorNavHome => 'ホーム';

  @override
  String get mentorNavCalendar => '指導予定';

  @override
  String get mentorNavMeetings => '相談一覧';

  @override
  String get mentorNavAvailability => '空き枠';

  @override
  String get mentorNavProfile => 'マイページ';

  @override
  String get mentorHomeAttentionTitle => '要対応事項';

  @override
  String get mentorHomeAttentionEmpty => 'すべて順調です。現在対応待ちの項目はありません。';

  @override
  String get mentorHomeQuickActionsTitle => 'メンター機能メニュー';

  @override
  String get mentorHomeMetricUpcoming => '予定';

  @override
  String get mentorHomeMetricUnreadChat => '未読メッセージ';

  @override
  String get mentorHomeMetricOpenDisputes => '対応中異議';

  @override
  String get mentorHomeMetricUnrepliedReviews => '未返信レビュー';

  @override
  String get mentorHomeMetricOpenSlots => '空き枠';

  @override
  String get mentorHomeMetricCompleted => '完了済み';

  @override
  String get mentorHomePartialFailureBanner =>
      '一部の補助データが一時的に読み込めませんでした。取得済みの情報を表示しています。';

  @override
  String get mentorHomeHeroTitle => '今日も学習者との1対1相談を始めましょう';

  @override
  String get mentorHomeHeroSubtitle => '指導スケジュール管理・事前準備・フィードバックをここで一元管理できます。';

  @override
  String get mentorHomeNextSessionCta => '事前準備画面へ';

  @override
  String get mentorActionChat => '1対1チャット';

  @override
  String get mentorActionReviews => '評価レビュー';

  @override
  String get mentorActionDisputes => '異議申立て';

  @override
  String get mentorActionCompensation => '報酬明細';

  @override
  String get mentorActionBankAccount => '受取口座';

  @override
  String get mentorActionSchedulePolicy => '定期シフト設定';

  @override
  String get mentorActionSessionPrep => '事前準備';

  @override
  String get mentorMeetingsSearchHint => '学習者名・質問・#IDで検索...';

  @override
  String get mentorMeetingsFilterAll => 'すべて';

  @override
  String get mentorMeetingsFilterUpcoming => '予定';

  @override
  String get mentorMeetingsFilterCompleted => '完了';

  @override
  String get mentorMeetingsFilterCancelled => 'キャンセル';

  @override
  String get mentorMeetingsCancelledApiNotice =>
      '注記：現在の一覧には有効な相談のみ表示されます（キャンセル済みは含まれません）。';

  @override
  String get mentorMeetingsSortSchedule => '並び替え：開始日時';

  @override
  String get mentorMeetingsSortNewest => '並び替え：新着順';

  @override
  String get mentorMeetingsFilterEmpty => '条件に一致する相談予約が見つかりません。';

  @override
  String get mentorMeetingJlptLevel => 'JLPTレベル';

  @override
  String get mentorMeetingLearnerQuestion => '学習者からの事前質問';

  @override
  String get mentorMeetingNoQuestion => '事前質問はまだ登録されていません。';

  @override
  String get mentorMeetingAttendanceTitle => '入室・出席ログ';

  @override
  String get mentorMeetingAttendanceEmpty => '出席データがまだ記録されていません。';

  @override
  String get mentorMeetingCancellationPolicyTitle => 'キャンセルポリシー状況';

  @override
  String get mentorMeetingCancellationAllowed => '現在のポリシーに基づきキャンセル可能です。';

  @override
  String get mentorMeetingCancellationBlocked => '現在はキャンセルできません。';

  @override
  String get mentorMeetingReplyReviewButton => 'レビューに返信';

  @override
  String get mentorMeetingRespondDisputeButton => '異議へ回答';

  @override
  String get mentorMeetingReviewNotFound => 'この相談のレビューがまだ見つかりません。';

  @override
  String get mentorMeetingDisputeNotFound => 'この相談の異議申し立てデータがまだ見つかりません。';

  @override
  String get mentorMeetingOpenChat => '学習者と1対1チャット';

  @override
  String get mentorMeetingOpenPrep => '相談の事前準備';

  @override
  String get mentorMeetingOpenDisputeDetail => '異議詳細を確認';

  @override
  String get mentorPrepScreenTitle => '相談セッション事前準備';

  @override
  String get mentorPrepSelectBookingHint => '今後の相談を選択して、学習者の質問やルーム状態を確認してください。';

  @override
  String get mentorPrepChecklistTitle => '開始前チェックリスト';

  @override
  String get mentorPrepCheckAudio => 'マイクと安定したネットワーク接続を確認';

  @override
  String get mentorPrepCheckQuestion => '以下のJLPT目標と質問内容を確認';

  @override
  String get mentorPrepCheckRoomReady => 'オンライン相談ルームの入室準備を確認';

  @override
  String get mentorPrepRoomAccessTitle => 'ルーム状態';

  @override
  String get mentorPrepRoomReady => '入室準備完了';

  @override
  String get mentorPrepRoomNotReady => 'ルーム未オープンまたは時間外です';

  @override
  String get mentorPrepNotesReadOnlyBanner =>
      '準備メモの保存には現在未対応のため、受講者からの予約情報のみ表示しています。';

  @override
  String get mentorScheduleV3Title => '定期シフト設定';

  @override
  String get mentorScheduleV3Subtitle => '毎週の固定シフト（90分枠＋15分休憩）を設定して公開できます。';

  @override
  String get mentorScheduleV3ApprovalRequired =>
      '定期枠のプレビュー・公開には、メンタープロフィールの承認が必要です。';

  @override
  String get mentorScheduleV3AddRule => 'シフトルールを追加';

  @override
  String get mentorScheduleV3SaveRules => '勤務シフトを保存';

  @override
  String get mentorScheduleV3Preview => '7日間プレビュー';

  @override
  String get mentorScheduleV3Publish => '今後7日間を公開';

  @override
  String get mentorScheduleV3AutoPublish => '定期スケジュールを自動公開する';

  @override
  String get mentorScheduleV3DisableSlot => 'この枠を閉じる';

  @override
  String get mentorScheduleV3DeleteSlot => '空き枠を削除';

  @override
  String get mentorScheduleV3RequestCancel => 'キャンセル申請';

  @override
  String get mentorScheduleV3RequestChange => 'シフト変更申請';

  @override
  String get mentorScheduleV3ReasonHint => '詳細な理由を入力してください（5文字以上）...';

  @override
  String get mentorScheduleSlotApproved => '承認済み';

  @override
  String get mentorScheduleSlotPending => '審査待ち';

  @override
  String get mentorScheduleSlotRejected => '却下';

  @override
  String get mentorScheduleSlotCancelRequested => '取消申請中';

  @override
  String get mentorScheduleSlotBookedCount => '予約済み';

  @override
  String get mentorProfileViewDocument => 'アップロード済み証明書を見る';

  @override
  String get mentorProfileDocumentLoading => '証明書を読み込み中...';

  @override
  String get mentorProfileDocumentError => '証明書を開けませんでした。しばらくしてからもう一度お試しください。';

  @override
  String mentorProfileDocumentPdfReady(int sizeKb) {
    return 'PDF証明書の準備ができました ($sizeKb KB)。';
  }

  @override
  String get mentorProfileDocumentOpenExternal => 'ドキュメントビューアーで開く';

  @override
  String get mentorProfilePendingLockedNotice =>
      'プロフィールは現在審査中のため、結果確定まで編集できません。';

  @override
  String get mentorProfileApprovedLockedNotice =>
      'プロフィール承認済みのため、専門分野・JLPTレベル・経験年数・勤務先および証明書は固定されています。';

  @override
  String get mentorProfileAccountReadOnlyNote =>
      '氏名・電話番号・アバター・通知設定などの基本アカウント情報は、現在メンタープロフィール画面からの直接編集に対応していません。';

  @override
  String get mentorChatThreadsTitle => '学習者との1対1チャット';

  @override
  String get mentorChatThreadsEmpty => '相談予約に紐づくチャットはまだありません。';

  @override
  String get mentorChatReadOnlyBanner => '相談完了またはキャンセル済みのため、閲覧専用モードです。';

  @override
  String get mentorChatInputHint => '学習者へメッセージを入力...';

  @override
  String get mentorChatLoadOlder => '以前のメッセージを読み込む';

  @override
  String get mentorChatReconnect => '再接続';

  @override
  String get mentorChatConnecting => 'チャットに接続中...';

  @override
  String get mentorChatReconnecting => '再接続しています...';

  @override
  String get mentorChatDisconnected => '接続が切断されました — タップして再接続';

  @override
  String get mentorChatEmptyMessages => 'メッセージはまだありません。挨拶や事前案内を送ってみましょう。';

  @override
  String get mentorReviewsTitle => '学習者からの評価レビュー';

  @override
  String get mentorReviewsEmpty => 'まだレビューがありません。';

  @override
  String get mentorReviewsAverageLabel => '平均評価';

  @override
  String get mentorReviewsTotalLabel => '総レビュー数';

  @override
  String get mentorReviewsPositiveRate => '高評価率';

  @override
  String get mentorReviewsReplyLabel => 'メンターからの返信';

  @override
  String get mentorReviewsEditReplyAction => '返信を編集';

  @override
  String get mentorReviewsReplyHint => '丁寧な返信を入力してください（1〜1000文字）...';

  @override
  String get mentorReviewsSubmitReply => '返信を送信';

  @override
  String get mentorDisputesTitle => '異議申立て管理';

  @override
  String get mentorDisputesEmpty => 'あなたに関連する異議申立てはありません。';

  @override
  String mentorDisputeDetailTitle(int id) {
    return '異議詳細 #$id';
  }

  @override
  String get mentorDisputeLearnerReason => '学習者の申立て理由';

  @override
  String get mentorDisputeEvidenceTitle => '添付証拠';

  @override
  String get mentorDisputeAttendanceEvidence => 'ルーム入室出席ログ証拠';

  @override
  String get mentorDisputeTimelineTitle => '対応履歴タイムライン';

  @override
  String get mentorDisputeYourResponse => 'あなたの説明回答';

  @override
  String get mentorDisputeResponseHint => 'セッション状況と事実を記入してください（1〜2000文字）...';

  @override
  String get mentorDisputeSubmitResponse => '回答を送信';

  @override
  String get mentorDisputeLockedNotice => 'この異議案件は解決済みまたは既に回答済みです。';

  @override
  String get mentorDisputeAdminDecision => '管理者による決定';

  @override
  String get mentorCompHourlyRatesTitle => '時間単価テーブル';

  @override
  String get mentorCompQualificationsTitle => '認定スキル・保有資格';

  @override
  String get mentorCompPayrollDetailTitle => '給与締め明細';

  @override
  String get mentorCompPayoutDetailTitle => '振込支払い詳細';

  @override
  String get mentorBankPopularPresetsTitle => 'ベトナム主要銀行を選択';

  @override
  String get mentorBankCustomCodeHint => 'または銀行BINコードを手入力';

  @override
  String get mentorCommonCancel => '閉じる';

  @override
  String get mentorCommonSave => '保存';

  @override
  String get mentorCommonConfirm => '確定';

  @override
  String get mentorCommonRetry => '再試行';

  @override
  String get onboardingPlanPreviewEyebrow => 'あなたの学習プラン';

  @override
  String onboardingPlanHeroTitle(String level) {
    return 'JLPT $level 合格を目指す';
  }

  @override
  String get onboardingPlanHeroSubtitle => '新しい学びの旅が待っています！';

  @override
  String get onboardingPlanCurrentLevelLabel => '現在のレベル';

  @override
  String get onboardingPlanTargetLabel => '目標レベル';

  @override
  String get onboardingPlanDailyStudyLabel => '1日の学習時間';

  @override
  String onboardingPlanDailyMinutesValue(int minutes) {
    return '$minutes分';
  }

  @override
  String get onboardingPlanCertificateLabel => '取得済み資格';

  @override
  String get onboardingPlanCertificateNone => 'まだなし';

  @override
  String get onboardingPlanCertificateUnspecified => '未入力';

  @override
  String get onboardingPlanExamSummaryLabel => '受験予定期';

  @override
  String onboardingPlanExamMonthYear(int month, int year) {
    return '$year年$month月期';
  }

  @override
  String get onboardingPlanNoExamTitle => '試験期未選択';

  @override
  String get onboardingPlanNoExamSubtitle => '後から追加・変更できます。';

  @override
  String get discardChangesTitle => '変更を破棄しますか？';

  @override
  String get discardChangesMessage => '保存されていない変更があります。この画面を離れると変更内容は破棄されます。';

  @override
  String get discardChangesStay => '留まる';

  @override
  String get discardChangesLeave => '離れる';

  @override
  String get mentorRoleBadge => 'メンター';

  @override
  String get mentorProfileSectionProfile => 'プロフィール';

  @override
  String get mentorProfileEditSubtitle => '個人情報と専門情報を更新します。';

  @override
  String get mentorProfileSectionActivity => 'メンター活動';

  @override
  String get mentorProfileChatSubtitle => '予約ごとの1対1メッセージを確認します。';

  @override
  String get mentorProfileReviewsSubtitle => '受講者からの評価とコメントを確認します。';

  @override
  String get mentorProfileDisputesSubtitle => '異議申し立ての状況確認と回答を管理します。';

  @override
  String get mentorProfilePrepSubtitle => '受講者の質問を確認し、セッションの準備をします。';

  @override
  String get mentorProfileSectionServices => 'サービス・報酬';

  @override
  String get mentorProfileEarningsTitle => '報酬・収益';

  @override
  String get mentorProfileEarningsSubtitle => '給与締切期間と支払い履歴を確認します。';

  @override
  String get mentorProfileBankTitle => '振込先口座';

  @override
  String get mentorProfileBankSubtitle => '振込口座情報と認証状況を確認・更新します。';

  @override
  String get mentorVerificationApproved => '認証済み';

  @override
  String get mentorVerificationApprovedDetail => '認証済み（公開中）';

  @override
  String get mentorVerificationPending => '審査中';

  @override
  String get mentorVerificationChangesRequested => '追加修正が必要';

  @override
  String get mentorVerificationRejected => '却下されました';

  @override
  String get mentorVerificationUnverified => '未提出';

  @override
  String get mentorVerificationPendingNote => 'プロフィールは管理者へ提出され、現在審査中です。';

  @override
  String mentorVerificationRejectionReason(String reason) {
    return '却下理由: $reason';
  }

  @override
  String mentorVerificationReviewNotes(String notes) {
    return '修正依頼メモ: $notes';
  }

  @override
  String get mentorProfileErrorLoad => 'メンタープロフィール情報を読み込めませんでした。';

  @override
  String get mentorProfilePersonalNameLabel => '氏名';

  @override
  String get mentorProfilePersonalEmailLabel => 'メール';

  @override
  String get mentorProfilePersonalPhoneLabel => '電話番号';

  @override
  String get mentorProfileBioLabel => '自己紹介 *';

  @override
  String get mentorProfileBioHint => '指導経験や指導スタイルなどを入力してください...';

  @override
  String get mentorProfileExpertiseLabel => '専門分野 *';

  @override
  String get mentorProfileExpertiseHint => 'JLPT N1・N2、ビジネス日本語など...';

  @override
  String get mentorProfileJlptLabel => '日本語レベル *';

  @override
  String get mentorProfileJlptNativeOption => 'ネイティブ';

  @override
  String get mentorProfileExpLabel => '経験年数';

  @override
  String get mentorProfileExpHint => '例: 5';

  @override
  String get mentorProfileExpErrorInvalid => '経験年数は0〜50の整数で入力してください。';

  @override
  String get mentorProfileWorkplaceLabel => '勤務先・所属';

  @override
  String get mentorProfileWorkplaceHint => '例: Riki Nihongo';

  @override
  String get mentorProfileVideoLabel => '紹介動画URL (YouTube / Drive)';

  @override
  String get mentorProfileVideoErrorInvalid => '動画URLは有効な http(s) 形式で入力してください。';

  @override
  String get mentorProfileCertificateSection => '資格証明書 *';

  @override
  String get mentorProfileDocumentUploadedNote => '証明書はプライベートストレージにアップロード済みです。';

  @override
  String get mentorProfileDocumentRequiredNote =>
      '必須: 提出前にPDF・JPEG・PNG形式（最大5MB）の証明書をアップロードしてください。';

  @override
  String get mentorProfileDocumentReplace => '別の証明書を選択';

  @override
  String get mentorProfileSaveButton => '変更を保存';

  @override
  String get mentorProfileSaveDraftButton => '入力内容を保存';

  @override
  String get mentorProfileSavingButton => '保存中...';

  @override
  String get mentorProfileSaveSuccessTitle => '更新しました';

  @override
  String get mentorProfileSaveSuccessDesc => 'メンタープロフィールを保存しました。';

  @override
  String get mentorProfileSaveErrorTitle => '更新に失敗しました';

  @override
  String get mentorProfileSaveErrorDesc => '保存できませんでした。入力内容をご確認のうえ再試行してください。';

  @override
  String get mentorProfileSubmitDialogTitle => '審査を提出';

  @override
  String get mentorProfileSubmitDialogBody =>
      '専門情報とアップロード済みの証明書を管理者へ送信して審査を受けます。';

  @override
  String get mentorProfileSubmitDialogNotesLabel => '管理者へのメモ';

  @override
  String get mentorProfileSubmitDialogNotesHint =>
      '例: 2024年JLPT N1合格、指導経験3年...';

  @override
  String get mentorProfileSubmitConfirmAction => '審査へ提出';

  @override
  String get mentorProfileSubmitSuccessTitle => '提出しました';

  @override
  String get mentorProfileSubmitSuccessDesc => '審査のため管理者へプロフィールを送信しました。';

  @override
  String get mentorProfileSubmitErrorTitle => '提出に失敗しました';

  @override
  String get mentorProfileSubmitErrorDesc => '審査提出を完了できませんでした。再試行してください。';

  @override
  String get mentorProfileValidationMissingTitle => '未入力の項目があります';

  @override
  String get mentorProfileValidationBioRequired => '自己紹介（*）を入力してください。';

  @override
  String get mentorProfileValidationExpertiseRequired => '専門分野（*）を入力してください。';

  @override
  String get mentorProfileValidationJlptRequired => '日本語レベル（*）を選択してください。';

  @override
  String get mentorProfileValidationCertRequired =>
      '提出前に資格証明書を選択してアップロードしてください。';

  @override
  String get mentorProfileDocInvalidTitle => '無効なファイルです';

  @override
  String get mentorProfileDocTooLarge => '証明書ファイルは5MB未満にしてください。';

  @override
  String get mentorProfileDocUploadedTitle => '証明書をアップロードしました';

  @override
  String get mentorProfileDocUploadedDesc => 'ドキュメントはプライベートストレージに保存されました。';

  @override
  String get mentorProfileDocUploadFailedTitle => '証明書をアップロードできません';

  @override
  String get mentorProfileDocUploadFailedDesc => '再試行するかサポートにお問い合わせください。';

  @override
  String get mentorProfileDocOpenFailedTitle => 'ファイルを開けませんでした';

  @override
  String get mentorProfileDocOpenFailedDesc => 'PDF・JPEG・PNGファイルをもう一度選択してください。';

  @override
  String get mentorNotificationChannelUnsupportedNotice =>
      '現在、サーバー側ではメンターアカウント向けのメール・システム通知チャンネルの個別オン／オフ設定に対応していません。新規予約・キャンセル・空き枠承認・受講者からのメッセージ通知は通知センターに届きます。';

  @override
  String get mentorOpenNotificationCenter => '通知センター';

  @override
  String get mentorOpenNotificationCenterSubtitle =>
      '新規予約、空き枠承認、異議対応、受講者メッセージを確認します。';

  @override
  String get placementIssueAttemptLimitReached =>
      'この評価範囲の上限（2回）に達しました。結果を確認するか別の評価範囲を選択してください。';

  @override
  String get learnTabRoadmap => 'ロードマップ';

  @override
  String get learnTabLibrary => 'ライブラリ';

  @override
  String get kanaKanjiDictionaryTooltip => 'かな→漢字辞書';

  @override
  String get sharedBankTitle => '知識バンク';

  @override
  String get sharedBankSubtitle => '学習するリソースを選んでください';

  @override
  String get sharedBankVocabularyDesc => '新しい単語を調べて覚えましょう。';

  @override
  String get sharedBankKanjiDesc => '漢字と書き順を学びましょう。';

  @override
  String get sharedBankGrammarDesc => '日本語の文型をしっかり身につけましょう。';

  @override
  String get srsAddToReview => 'SRSに追加';

  @override
  String get srsAddedToReview => 'SRS登録済み';

  @override
  String get srsEnrollFailed => 'SRSカードを追加できませんでした。';

  @override
  String get notebookV3WorkspaceTab => 'すべて';

  @override
  String get notebookV3FavoritesTab => 'お気に入り';

  @override
  String get notebookV3SavedTab => '保存済み';

  @override
  String get notebookV3CollectionsTab => '単語帳';

  @override
  String get notebookV3QuickSave => 'クイックメモ';

  @override
  String get notebookV3SearchHint => 'フォルダ・ページ・保存項目を検索';

  @override
  String get notebookV3NewFolder => '新規フォルダ';

  @override
  String get notebookV3NewFile => '新規ファイル';

  @override
  String get notebookV3NewPage => '新規ページ';

  @override
  String get srsV2OverviewTab => '概要';

  @override
  String get srsV2StudyTab => '学習セッション';

  @override
  String get srsV2CardsTab => 'カード一覧';

  @override
  String get srsV2ModeFlip => 'フラッシュカード';

  @override
  String get srsV2ModeTyping => '入力';

  @override
  String get srsV2ModeMcq => '4択';

  @override
  String get srsV2ModeMixed => 'ミックス';

  @override
  String get practiceSetsTitle => '練習問題セット';

  @override
  String get textScanTakePhoto => 'カメラ撮影';

  @override
  String get aiCreditRemaining => 'AI残り回数';

  @override
  String get homeTeacherLearningTitle => '講師と学ぶ';

  @override
  String get homeTeacherLearningDescription => 'クラスを探して、学習スケジュールや宿題を管理します。';

  @override
  String get teacherLearningSubtitle => 'グループクラス、宿題、スケジュール、講師検索をまとめて管理できます。';
}
