import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ja.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ja'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath'**
  String get appTitle;

  /// No description provided for @toastRegisterSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản thành công'**
  String get toastRegisterSuccessTitle;

  /// No description provided for @toastRegisterSuccessDescription.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng xác thực email để tiếp tục.'**
  String get toastRegisterSuccessDescription;

  /// No description provided for @toastVerifyEmailSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực email thành công'**
  String get toastVerifyEmailSuccessTitle;

  /// No description provided for @toastVerifyEmailSuccessDescription.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể đăng nhập ngay bây giờ.'**
  String get toastVerifyEmailSuccessDescription;

  /// No description provided for @toastLoginSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập thành công'**
  String get toastLoginSuccessTitle;

  /// No description provided for @toastLoginSuccessDescription.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng bạn trở lại với RikiPath.'**
  String get toastLoginSuccessDescription;

  /// No description provided for @toastProfileUpdateSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật hồ sơ thành công'**
  String get toastProfileUpdateSuccessTitle;

  /// No description provided for @toastEmailUpdateSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật email thành công'**
  String get toastEmailUpdateSuccessTitle;

  /// No description provided for @toastPasswordChangeSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu thành công'**
  String get toastPasswordChangeSuccessTitle;

  /// No description provided for @toastAvatarUploadSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật ảnh đại diện thành công'**
  String get toastAvatarUploadSuccessTitle;

  /// No description provided for @toastNotificationUpdateSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thông báo thành công'**
  String get toastNotificationUpdateSuccessTitle;

  /// No description provided for @toastJlptGoalUpdateSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật mục tiêu JLPT thành công'**
  String get toastJlptGoalUpdateSuccessTitle;

  /// No description provided for @toastActionFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể hoàn tất thao tác'**
  String get toastActionFailedTitle;

  /// No description provided for @toastAudioFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể phát âm thanh'**
  String get toastAudioFailedTitle;

  /// No description provided for @languagePickerSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ'**
  String get languagePickerSemantics;

  /// No description provided for @languageMenuTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ / 言語'**
  String get languageMenuTitle;

  /// No description provided for @languageVietnamese.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @languageJapanese.
  ///
  /// In vi, this message translates to:
  /// **'日本語'**
  String get languageJapanese;

  /// No description provided for @languageCodeVietnamese.
  ///
  /// In vi, this message translates to:
  /// **'VI'**
  String get languageCodeVietnamese;

  /// No description provided for @languageCodeJapanese.
  ///
  /// In vi, this message translates to:
  /// **'JA'**
  String get languageCodeJapanese;

  /// No description provided for @appLanguageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ ứng dụng'**
  String get appLanguageTitle;

  /// No description provided for @appLanguageSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ hiển thị trong ứng dụng'**
  String get appLanguageSubtitle;

  /// No description provided for @vietnameseSubLabel.
  ///
  /// In vi, this message translates to:
  /// **'Vietnamese'**
  String get vietnameseSubLabel;

  /// No description provided for @japaneseSubLabel.
  ///
  /// In vi, this message translates to:
  /// **'Japanese'**
  String get japaneseSubLabel;

  /// No description provided for @back.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get back;

  /// No description provided for @retry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get retry;

  /// No description provided for @clearFilters.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bộ lọc'**
  String get clearFilters;

  /// No description provided for @all.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get all;

  /// No description provided for @close.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get save;

  /// No description provided for @continueLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get continueLabel;

  /// No description provided for @finish.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất'**
  String get finish;

  /// No description provided for @loading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải...'**
  String get loading;

  /// No description provided for @preparingLearningContent.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở RikiPath...'**
  String get preparingLearningContent;

  /// No description provided for @preparingLearningSubtext.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra phiên đăng nhập để đưa bạn vào không gian học tập.'**
  String get preparingLearningSubtext;

  /// No description provided for @learnerStartupLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác định bước học tiếp theo...'**
  String get learnerStartupLoadingTitle;

  /// No description provided for @learnerStartupLoadingSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath đang kiểm tra hồ sơ và mục tiêu JLPT của bạn.'**
  String get learnerStartupLoadingSubtitle;

  /// No description provided for @learnerStartupOnboardingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở phần thiết lập học tập...'**
  String get learnerStartupOnboardingTitle;

  /// No description provided for @learnerStartupPlacementTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở bài kiểm tra đầu vào...'**
  String get learnerStartupPlacementTitle;

  /// No description provided for @learnerStartupHomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở trang học tập của bạn...'**
  String get learnerStartupHomeTitle;

  /// No description provided for @notAvailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa khả dụng'**
  String get notAvailable;

  /// No description provided for @pageNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy trang: {uri}'**
  String pageNotFound(String uri);

  /// No description provided for @navigationHome.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get navigationHome;

  /// No description provided for @navigationLearn.
  ///
  /// In vi, this message translates to:
  /// **'Học tập'**
  String get navigationLearn;

  /// No description provided for @navigationPractice.
  ///
  /// In vi, this message translates to:
  /// **'Luyện tập'**
  String get navigationPractice;

  /// No description provided for @navigationNotebook.
  ///
  /// In vi, this message translates to:
  /// **'Sổ tay'**
  String get navigationNotebook;

  /// No description provided for @navigationProfile.
  ///
  /// In vi, this message translates to:
  /// **'Cá nhân'**
  String get navigationProfile;

  /// No description provided for @splashTagline.
  ///
  /// In vi, this message translates to:
  /// **'Học tiếng Nhật • Luyện thi JLPT'**
  String get splashTagline;

  /// No description provided for @authPromotion.
  ///
  /// In vi, this message translates to:
  /// **'Học tiếng Nhật theo lộ trình cá nhân hóa'**
  String get authPromotion;

  /// No description provided for @loginWelcome.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng trở lại!'**
  String get loginWelcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục hành trình chinh phục JLPT cùng RikiPath.'**
  String get loginSubtitle;

  /// No description provided for @studentEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email học viên'**
  String get studentEmail;

  /// No description provided for @emailAddress.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get emailAddress;

  /// No description provided for @emailHint.
  ///
  /// In vi, this message translates to:
  /// **'hocvien@example.com'**
  String get emailHint;

  /// No description provided for @password.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get forgotPassword;

  /// No description provided for @rememberSession.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhớ phiên đăng nhập trên thiết bị này'**
  String get rememberSession;

  /// No description provided for @login.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get login;

  /// No description provided for @loggingIn.
  ///
  /// In vi, this message translates to:
  /// **'Đang đăng nhập'**
  String get loggingIn;

  /// No description provided for @loggingInSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác thực tài khoản của bạn'**
  String get loggingInSubtitle;

  /// No description provided for @loggingInSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Đang đăng nhập'**
  String get loggingInSemantics;

  /// No description provided for @loginSecureConnection.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối an toàn với tài khoản của bạn...'**
  String get loginSecureConnection;

  /// No description provided for @loginFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể đăng nhập'**
  String get loginFailedTitle;

  /// No description provided for @noAccount.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản?'**
  String get noAccount;

  /// No description provided for @register.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký'**
  String get register;

  /// No description provided for @registerAsMentor.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký làm Giáo viên'**
  String get registerAsMentor;

  /// No description provided for @mentorRegistrationPromotion.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ kiến thức, đồng hành cùng học viên JLPT'**
  String get mentorRegistrationPromotion;

  /// No description provided for @mentorRegistrationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký trở thành Giáo viên'**
  String get mentorRegistrationTitle;

  /// No description provided for @mentorRegistrationSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản để hoàn thiện hồ sơ và tham gia xét duyệt Giáo viên tại RikiPath.'**
  String get mentorRegistrationSubtitle;

  /// No description provided for @mentorRegistrationEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email liên hệ'**
  String get mentorRegistrationEmail;

  /// No description provided for @mentorRegistrationEmailHint.
  ///
  /// In vi, this message translates to:
  /// **'covan@example.com'**
  String get mentorRegistrationEmailHint;

  /// No description provided for @mentorRegistrationSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản và tiếp tục'**
  String get mentorRegistrationSubmit;

  /// No description provided for @mentorRegistrationLoginPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Đã có tài khoản? Đăng nhập để tiếp tục ứng tuyển'**
  String get mentorRegistrationLoginPrompt;

  /// No description provided for @mentorCreatingAccountMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo tài khoản và gửi email xác thực...'**
  String get mentorCreatingAccountMessage;

  /// No description provided for @mentorRegistrationCreatedMessage.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath đã gửi mã xác thực tới\n{email}. Xác thực email rồi đăng nhập để hoàn thiện hồ sơ ứng tuyển Cố vấn.'**
  String mentorRegistrationCreatedMessage(String email);

  /// No description provided for @mentorApplicationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ ứng tuyển Giáo viên'**
  String get mentorApplicationTitle;

  /// No description provided for @mentorApplicationIntro.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thiện hồ sơ và tải chứng chỉ để Quản trị viên xét duyệt. Bạn chỉ có quyền Giáo viên sau khi được phê duyệt.'**
  String get mentorApplicationIntro;

  /// No description provided for @mentorApplicationPersonal.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cá nhân'**
  String get mentorApplicationPersonal;

  /// No description provided for @mentorApplicationExpertise.
  ///
  /// In vi, this message translates to:
  /// **'Chuyên môn và kinh nghiệm'**
  String get mentorApplicationExpertise;

  /// No description provided for @mentorApplicationBioRequired.
  ///
  /// In vi, this message translates to:
  /// **'Giới thiệu bản thân *'**
  String get mentorApplicationBioRequired;

  /// No description provided for @mentorApplicationExpertiseRequired.
  ///
  /// In vi, this message translates to:
  /// **'Lĩnh vực chuyên môn *'**
  String get mentorApplicationExpertiseRequired;

  /// No description provided for @mentorApplicationJlptRequired.
  ///
  /// In vi, this message translates to:
  /// **'Trình độ tiếng Nhật *'**
  String get mentorApplicationJlptRequired;

  /// No description provided for @mentorApplicationDocumentRequired.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc: tải chứng chỉ PDF, JPEG hoặc PNG (tối đa 5 MB) trước khi gửi.'**
  String get mentorApplicationDocumentRequired;

  /// No description provided for @mentorApplicationDocumentUploaded.
  ///
  /// In vi, this message translates to:
  /// **'Đã tải chứng chỉ xác minh lên kho riêng tư.'**
  String get mentorApplicationDocumentUploaded;

  /// No description provided for @mentorApplicationIncomplete.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng lưu giới thiệu, chuyên môn và trình độ tiếng Nhật trước khi gửi hồ sơ.'**
  String get mentorApplicationIncomplete;

  /// No description provided for @mentorApplicationSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi hồ sơ xét duyệt'**
  String get mentorApplicationSubmit;

  /// No description provided for @mentorApplicationSubmitting.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi hồ sơ...'**
  String get mentorApplicationSubmitting;

  /// No description provided for @mentorApplicationPending.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ xét duyệt'**
  String get mentorApplicationPending;

  /// No description provided for @mentorApplicationStatusLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái xét duyệt'**
  String get mentorApplicationStatusLabel;

  /// No description provided for @mentorApplicationUpload.
  ///
  /// In vi, this message translates to:
  /// **'Chọn và tải chứng chỉ'**
  String get mentorApplicationUpload;

  /// No description provided for @mentorApplicationUploading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải chứng chỉ...'**
  String get mentorApplicationUploading;

  /// No description provided for @securityFooter.
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật chuẩn mã hóa Riki Learning'**
  String get securityFooter;

  /// No description provided for @registerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản RikiPath'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu xây dựng lộ trình học JLPT của riêng bạn.'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get fullName;

  /// No description provided for @fullNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Nguyễn Minh Anh'**
  String get fullNameHint;

  /// No description provided for @minimumSixCharacters.
  ///
  /// In vi, this message translates to:
  /// **'Tối thiểu 6 ký tự'**
  String get minimumSixCharacters;

  /// No description provided for @confirmPassword.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mật khẩu'**
  String get confirmPassword;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu'**
  String get confirmPasswordHint;

  /// No description provided for @termsPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Bằng việc đăng ký, bạn đồng ý với '**
  String get termsPrefix;

  /// No description provided for @termsOfService.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản dịch vụ'**
  String get termsOfService;

  /// No description provided for @termsJoiner.
  ///
  /// In vi, this message translates to:
  /// **' & '**
  String get termsJoiner;

  /// No description provided for @privacyPolicy.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách bảo mật'**
  String get privacyPolicy;

  /// No description provided for @termsSuffix.
  ///
  /// In vi, this message translates to:
  /// **' của RikiPath.'**
  String get termsSuffix;

  /// No description provided for @legalPolicyOk.
  ///
  /// In vi, this message translates to:
  /// **'Đã hiểu'**
  String get legalPolicyOk;

  /// No description provided for @legalPrivacyBody.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath bảo mật thông tin tài khoản, dữ liệu luyện tập JLPT và lịch học nhóm của bạn theo chính sách bảo mật nền tảng.'**
  String get legalPrivacyBody;

  /// No description provided for @legalTermsBody.
  ///
  /// In vi, this message translates to:
  /// **'Khi đăng ký tài khoản RikiPath, bạn đồng ý tuân thủ quy định học tập, ghi danh lớp nhóm và tiêu chuẩn cộng đồng của hệ thống.'**
  String get legalTermsBody;

  /// No description provided for @registerFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tạo tài khoản'**
  String get registerFailedTitle;

  /// No description provided for @creatingAccount.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo tài khoản...'**
  String get creatingAccount;

  /// No description provided for @creatingAccountSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo tài khoản'**
  String get creatingAccountSemantics;

  /// No description provided for @creatingAccountMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo tài khoản học viên và gửi email xác thực...'**
  String get creatingAccountMessage;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In vi, this message translates to:
  /// **'Đã có tài khoản?'**
  String get alreadyHaveAccount;

  /// No description provided for @accountCreatedStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo tài khoản'**
  String get accountCreatedStatus;

  /// No description provided for @accountCreatedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản thành công'**
  String get accountCreatedTitle;

  /// No description provided for @accountCreatedMessage.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath đã gửi mã xác thực tới\n{email}.'**
  String accountCreatedMessage(String email);

  /// No description provided for @checkEmailVerification.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng kiểm tra email để xác thực tài khoản.'**
  String get checkEmailVerification;

  /// No description provided for @verificationBackendBlocker.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác thực gồm 6 chữ số và có hiệu lực trong 30 phút. Chúng tôi chưa nhận đủ thông tin tài khoản để tiếp tục; vui lòng thử đăng ký lại.'**
  String get verificationBackendBlocker;

  /// No description provided for @returnToLogin.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại đăng nhập'**
  String get returnToLogin;

  /// No description provided for @verifyEmailStatus.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực email'**
  String get verifyEmailStatus;

  /// No description provided for @emailVerifiedStatus.
  ///
  /// In vi, this message translates to:
  /// **'Email đã xác thực'**
  String get emailVerifiedStatus;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã xác thực'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã 6 chữ số đã được gửi tới email của bạn.'**
  String get verifyEmailSubtitle;

  /// No description provided for @verificationCodeSentTo.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác thực đã được gửi đến'**
  String get verificationCodeSentTo;

  /// No description provided for @verificationCodeSentToYourEmail.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác thực đã được gửi đến email của bạn.'**
  String get verificationCodeSentToYourEmail;

  /// No description provided for @verificationCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác thực'**
  String get verificationCode;

  /// No description provided for @verificationCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'000000'**
  String get verificationCodeHint;

  /// No description provided for @didNotReceiveVerificationCode.
  ///
  /// In vi, this message translates to:
  /// **'Không nhận được mã?'**
  String get didNotReceiveVerificationCode;

  /// No description provided for @resendVerificationCode.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại mã'**
  String get resendVerificationCode;

  /// No description provided for @resendVerificationCodeIn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại mã sau {time}'**
  String resendVerificationCodeIn(String time);

  /// No description provided for @resendingVerificationCode.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi lại...'**
  String get resendingVerificationCode;

  /// No description provided for @verificationCodeResentMessage.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath đã gửi một mã xác thực mới tới email của bạn.'**
  String get verificationCodeResentMessage;

  /// No description provided for @resendVerificationFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể gửi lại mã'**
  String get resendVerificationFailedTitle;

  /// No description provided for @verify.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực'**
  String get verify;

  /// No description provided for @verifying.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác thực...'**
  String get verifying;

  /// No description provided for @verifyEmailSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực email thành công'**
  String get verifyEmailSuccessTitle;

  /// No description provided for @verifyEmailSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của bạn đã sẵn sàng để đăng nhập.'**
  String get verifyEmailSuccessMessage;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email đã đăng ký để nhận hướng dẫn đặt lại mật khẩu.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @registeredEmail.
  ///
  /// In vi, this message translates to:
  /// **'EMAIL ĐÃ ĐĂNG KÝ'**
  String get registeredEmail;

  /// No description provided for @sendRequest.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu'**
  String get sendRequest;

  /// No description provided for @sendingRequest.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi yêu cầu...'**
  String get sendingRequest;

  /// No description provided for @requestSentStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi email'**
  String get requestSentStatus;

  /// No description provided for @requestSentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu đã được gửi'**
  String get requestSentTitle;

  /// No description provided for @requestSentMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra hộp thư {email} để tiếp tục đặt lại mật khẩu.'**
  String requestSentMessage(String email);

  /// No description provided for @resendCountdown.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại ({seconds}s)'**
  String resendCountdown(int seconds);

  /// No description provided for @passwordRecoveryUnavailableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể gửi yêu cầu'**
  String get passwordRecoveryUnavailableTitle;

  /// No description provided for @account.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get account;

  /// No description provided for @accountSecurity.
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật tài khoản'**
  String get accountSecurity;

  /// No description provided for @accountSecuritySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý email đăng nhập, mật khẩu và phiên hiện tại.'**
  String get accountSecuritySubtitle;

  /// No description provided for @changeEmail.
  ///
  /// In vi, this message translates to:
  /// **'Đổi email'**
  String get changeEmail;

  /// No description provided for @changeEmailSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã xác thực tới email mới'**
  String get changeEmailSubtitle;

  /// No description provided for @changePassword.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get changePassword;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu mật khẩu hiện tại'**
  String get changePasswordSubtitle;

  /// No description provided for @logout.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get logout;

  /// No description provided for @newEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email mới'**
  String get newEmail;

  /// No description provided for @newEmailHint.
  ///
  /// In vi, this message translates to:
  /// **'emailmoi@example.com'**
  String get newEmailHint;

  /// No description provided for @updateEmail.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật email'**
  String get updateEmail;

  /// No description provided for @updatingEmail.
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật...'**
  String get updatingEmail;

  /// No description provided for @emailUpdatedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật email'**
  String get emailUpdatedTitle;

  /// No description provided for @emailUpdatedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng kiểm tra email mới để hoàn tất xác thực.'**
  String get emailUpdatedMessage;

  /// No description provided for @currentPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mật khẩu mới'**
  String get confirmNewPassword;

  /// No description provided for @changePasswordAction.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật mật khẩu'**
  String get changePasswordAction;

  /// No description provided for @changingPassword.
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật...'**
  String get changingPassword;

  /// No description provided for @passwordChangedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi mật khẩu'**
  String get passwordChangedTitle;

  /// No description provided for @passwordChangedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu của bạn đã được cập nhật.'**
  String get passwordChangedMessage;

  /// No description provided for @showPassword.
  ///
  /// In vi, this message translates to:
  /// **'Hiện mật khẩu'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn mật khẩu'**
  String get hidePassword;

  /// No description provided for @validationEmailRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập email.'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Email không hợp lệ. Vui lòng kiểm tra lại định dạng.'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mật khẩu.'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordLength.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu phải có ít nhất 6 ký tự.'**
  String get validationPasswordLength;

  /// No description provided for @validationConfirmPasswordRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng xác nhận mật khẩu.'**
  String get validationConfirmPasswordRequired;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu xác nhận không khớp.'**
  String get validationPasswordMismatch;

  /// No description provided for @validationVerificationCodeRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mã xác thực.'**
  String get validationVerificationCodeRequired;

  /// No description provided for @validationVerificationCodeLength.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác thực phải gồm đúng 6 chữ số.'**
  String get validationVerificationCodeLength;

  /// No description provided for @validationTermsRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng đồng ý với điều khoản trước khi đăng ký.'**
  String get validationTermsRequired;

  /// No description provided for @authErrorPasswordRecoveryUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng lấy lại mật khẩu hiện chưa khả dụng trong ứng dụng. Vui lòng liên hệ trung tâm trợ giúp.'**
  String get authErrorPasswordRecoveryUnavailable;

  /// No description provided for @authErrorUnsupportedRole.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng di động hiện chỉ hỗ trợ tài khoản Học viên.'**
  String get authErrorUnsupportedRole;

  /// No description provided for @mentorLandingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không gian cố vấn'**
  String get mentorLandingTitle;

  /// No description provided for @mentorLandingDescription.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi khung giờ trống và các buổi tư vấn sắp tới của bạn.'**
  String get mentorLandingDescription;

  /// No description provided for @mentorHomeGreeting.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng trở lại'**
  String get mentorHomeGreeting;

  /// No description provided for @mentorAvailabilityTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch trống của tôi'**
  String get mentorAvailabilityTitle;

  /// No description provided for @mentorAvailabilityDescription.
  ///
  /// In vi, this message translates to:
  /// **'Các khung giờ đang được hiển thị cho học viên.'**
  String get mentorAvailabilityDescription;

  /// No description provided for @mentorAvailabilityCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} khung giờ'**
  String mentorAvailabilityCount(int count);

  /// No description provided for @mentorAvailabilityEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có khung giờ trống nào.'**
  String get mentorAvailabilityEmpty;

  /// No description provided for @mentorAvailabilityError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải lịch trống. Vui lòng thử lại.'**
  String get mentorAvailabilityError;

  /// No description provided for @mentorAvailabilityReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ chỉ đọc'**
  String get mentorAvailabilityReadOnlyTitle;

  /// No description provided for @mentorAvailabilityReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem lịch trống trên ứng dụng. Tính năng thay đổi lịch sẽ được mở khi cách xử lý múi giờ được thống nhất.'**
  String get mentorAvailabilityReadOnlyMessage;

  /// No description provided for @mentorViewAvailability.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch trống'**
  String get mentorViewAvailability;

  /// No description provided for @mentorMeetingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch tư vấn của tôi'**
  String get mentorMeetingsTitle;

  /// No description provided for @mentorMeetingsDescription.
  ///
  /// In vi, this message translates to:
  /// **'Các buổi tư vấn đã được xác nhận với học viên.'**
  String get mentorMeetingsDescription;

  /// No description provided for @mentorMeetingsCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} buổi tư vấn'**
  String mentorMeetingsCount(int count);

  /// No description provided for @mentorMeetingsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có lịch tư vấn nào.'**
  String get mentorMeetingsEmpty;

  /// No description provided for @mentorMeetingsError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải lịch tư vấn. Vui lòng thử lại.'**
  String get mentorMeetingsError;

  /// No description provided for @mentorViewMeetings.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch tư vấn'**
  String get mentorViewMeetings;

  /// No description provided for @mentorMeetingDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết buổi tư vấn'**
  String get mentorMeetingDetailTitle;

  /// No description provided for @mentorLearnerLabel.
  ///
  /// In vi, this message translates to:
  /// **'Học viên'**
  String get mentorLearnerLabel;

  /// No description provided for @mentorLearnerUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông tin học viên'**
  String get mentorLearnerUnknown;

  /// No description provided for @mentorScheduleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get mentorScheduleLabel;

  /// No description provided for @mentorSchedulePending.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác định thời gian'**
  String get mentorSchedulePending;

  /// No description provided for @mentorStartTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get mentorStartTimeLabel;

  /// No description provided for @mentorEndTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc'**
  String get mentorEndTimeLabel;

  /// No description provided for @mentorStatusLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái'**
  String get mentorStatusLabel;

  /// No description provided for @mentorSlotOpen.
  ///
  /// In vi, this message translates to:
  /// **'Còn trống'**
  String get mentorSlotOpen;

  /// No description provided for @mentorSlotBooked.
  ///
  /// In vi, this message translates to:
  /// **'Đã được đặt'**
  String get mentorSlotBooked;

  /// No description provided for @mentorJoinMeeting.
  ///
  /// In vi, this message translates to:
  /// **'Vào phòng tư vấn'**
  String get mentorJoinMeeting;

  /// No description provided for @mentorMeetingLinkUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Phòng tư vấn chưa sẵn sàng cho lịch hẹn này.'**
  String get mentorMeetingLinkUnavailable;

  /// No description provided for @mentorMeetingNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy buổi tư vấn trong lịch của bạn.'**
  String get mentorMeetingNotFound;

  /// No description provided for @mentorJoinFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể mở phòng tư vấn'**
  String get mentorJoinFailedTitle;

  /// No description provided for @mentorJoinFailedDescription.
  ///
  /// In vi, this message translates to:
  /// **'Không thể mở phòng tư vấn trên thiết bị này.'**
  String get mentorJoinFailedDescription;

  /// No description provided for @mentorStatusAwaitingPayment.
  ///
  /// In vi, this message translates to:
  /// **'Chờ thanh toán'**
  String get mentorStatusAwaitingPayment;

  /// No description provided for @mentorStatusPendingAssignment.
  ///
  /// In vi, this message translates to:
  /// **'Chờ phân công'**
  String get mentorStatusPendingAssignment;

  /// No description provided for @mentorStatusAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận'**
  String get mentorStatusAssigned;

  /// No description provided for @learnerMentorStatusAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận lịch'**
  String get learnerMentorStatusAssigned;

  /// No description provided for @mentorStatusAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận'**
  String get mentorStatusAccepted;

  /// No description provided for @mentorStatusCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn thành'**
  String get mentorStatusCompleted;

  /// No description provided for @mentorStatusCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy'**
  String get mentorStatusCancelled;

  /// No description provided for @mentorStatusUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác định'**
  String get mentorStatusUnknown;

  /// No description provided for @unsupportedRoleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò chưa được hỗ trợ'**
  String get unsupportedRoleTitle;

  /// No description provided for @unsupportedRoleDescription.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này chưa được hỗ trợ trên ứng dụng di động. Vui lòng đăng xuất và đăng nhập bằng tài khoản Học viên hoặc sử dụng RikiPath Web.'**
  String get unsupportedRoleDescription;

  /// No description provided for @authErrorNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối tới RikiPath. Vui lòng kiểm tra mạng và thử lại.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In vi, this message translates to:
  /// **'Email hoặc mật khẩu không đúng. Vui lòng kiểm tra lại.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorSessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập không còn hợp lệ. Vui lòng đăng nhập lại.'**
  String get authErrorSessionExpired;

  /// No description provided for @authErrorForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền thực hiện thay đổi này.'**
  String get authErrorForbidden;

  /// No description provided for @authErrorNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy tài khoản cần cập nhật.'**
  String get authErrorNotFound;

  /// No description provided for @authErrorLoginValidation.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin đăng nhập chưa hợp lệ. Vui lòng kiểm tra lại.'**
  String get authErrorLoginValidation;

  /// No description provided for @authErrorRegisterValidation.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin đăng ký chưa hợp lệ hoặc email đã được sử dụng.'**
  String get authErrorRegisterValidation;

  /// No description provided for @authErrorVerifyValidation.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác thực không hợp lệ, đã hết hạn hoặc đã được sử dụng.'**
  String get authErrorVerifyValidation;

  /// No description provided for @authErrorResendValidation.
  ///
  /// In vi, this message translates to:
  /// **'Không thể gửi lại mã cho email này. Vui lòng kiểm tra và thử lại.'**
  String get authErrorResendValidation;

  /// No description provided for @authErrorResendRateLimited.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã yêu cầu gửi lại mã quá nhiều lần. Vui lòng thử lại sau.'**
  String get authErrorResendRateLimited;

  /// No description provided for @authErrorUpdateEmailValidation.
  ///
  /// In vi, this message translates to:
  /// **'Email mới chưa hợp lệ hoặc đã được sử dụng.'**
  String get authErrorUpdateEmailValidation;

  /// No description provided for @authErrorChangePasswordValidation.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại không đúng hoặc mật khẩu mới chưa hợp lệ.'**
  String get authErrorChangePasswordValidation;

  /// No description provided for @authErrorRecoveryValidation.
  ///
  /// In vi, this message translates to:
  /// **'Email chưa hợp lệ. Vui lòng kiểm tra lại.'**
  String get authErrorRecoveryValidation;

  /// No description provided for @authErrorServer.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath đang gặp sự cố. Vui lòng thử lại sau ít phút.'**
  String get authErrorServer;

  /// No description provided for @authErrorUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Đã có lỗi ngoài dự kiến. Vui lòng thử lại.'**
  String get authErrorUnknown;

  /// No description provided for @authErrorVerifyMissingUserId.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath chưa nhận đủ thông tin tài khoản cần thiết để xác thực email.'**
  String get authErrorVerifyMissingUserId;

  /// No description provided for @authErrorResendMissingEmail.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath chưa nhận được email cần gửi lại mã xác thực.'**
  String get authErrorResendMissingEmail;

  /// No description provided for @authErrorSessionMissingUserId.
  ///
  /// In vi, this message translates to:
  /// **'Phiên hiện tại thiếu thông tin tài khoản cần thiết. Vui lòng đăng nhập lại.'**
  String get authErrorSessionMissingUserId;

  /// No description provided for @profileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cá nhân'**
  String get profileTitle;

  /// No description provided for @learner.
  ///
  /// In vi, this message translates to:
  /// **'Học viên'**
  String get learner;

  /// No description provided for @currentGoal.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu hiện tại'**
  String get currentGoal;

  /// No description provided for @learningStatistics.
  ///
  /// In vi, this message translates to:
  /// **'Thống kê học tập'**
  String get learningStatistics;

  /// No description provided for @latestScore.
  ///
  /// In vi, this message translates to:
  /// **'Điểm gần nhất'**
  String get latestScore;

  /// No description provided for @progressAndHistory.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ & lịch sử học'**
  String get progressAndHistory;

  /// No description provided for @consultation.
  ///
  /// In vi, this message translates to:
  /// **'Học cùng Giáo viên'**
  String get consultation;

  /// No description provided for @settings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settings;

  /// No description provided for @languageSettings.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get languageSettings;

  /// No description provided for @emailVerifiedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Email của bạn đã được xác thực trên RikiPath.'**
  String get emailVerifiedMessage;

  /// No description provided for @verifyEmailInputSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã được gửi tới email của bạn để hoàn tất xác thực.'**
  String get verifyEmailInputSubtitle;

  /// No description provided for @verifyEmailBlockedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tiếp tục từ đăng ký'**
  String get verifyEmailBlockedTitle;

  /// No description provided for @verifyEmailBlockedMessage.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath chưa nhận đủ thông tin tài khoản để gửi mã xác thực một cách an toàn.'**
  String get verifyEmailBlockedMessage;

  /// No description provided for @verificationCodeValidity.
  ///
  /// In vi, this message translates to:
  /// **'Mã gồm 6 chữ số và có hiệu lực trong 30 phút.'**
  String get verificationCodeValidity;

  /// No description provided for @verifyEmailFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xác thực email'**
  String get verifyEmailFailedTitle;

  /// No description provided for @verifiedPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác thực?'**
  String get verifiedPrompt;

  /// No description provided for @forgotPasswordSentBody.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi đã gửi hướng dẫn lấy lại mật khẩu tới {email}.'**
  String forgotPasswordSentBody(String email);

  /// No description provided for @forgotPasswordCheckEmail.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng kiểm tra email để tiếp tục đặt lại mật khẩu.'**
  String get forgotPasswordCheckEmail;

  /// No description provided for @forgotPasswordSpamHint.
  ///
  /// In vi, this message translates to:
  /// **'Nếu không thấy email trong Hộp thư đến, vui lòng kiểm tra Thư rác hoặc Spam.'**
  String get forgotPasswordSpamHint;

  /// No description provided for @forgotPasswordResend.
  ///
  /// In vi, this message translates to:
  /// **'Không nhận được thư? Gửi lại (58s)'**
  String get forgotPasswordResend;

  /// No description provided for @helpDirectPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Cần trợ giúp trực tiếp?'**
  String get helpDirectPrefix;

  /// No description provided for @helpSensei.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ Sensei hỗ trợ'**
  String get helpSensei;

  /// No description provided for @helpAccountPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Cần hỗ trợ về tài khoản?'**
  String get helpAccountPrefix;

  /// No description provided for @helpCenter.
  ///
  /// In vi, this message translates to:
  /// **'Trung tâm trợ giúp'**
  String get helpCenter;

  /// No description provided for @newLoginEmailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Email đăng nhập mới'**
  String get newLoginEmailTitle;

  /// No description provided for @newLoginEmailSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi cập nhật, hệ thống sẽ gửi mã xác thực tới email mới.'**
  String get newLoginEmailSubtitle;

  /// No description provided for @missingSessionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu thông tin phiên'**
  String get missingSessionTitle;

  /// No description provided for @missingSessionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập hiện tại thiếu thông tin cần thiết. Vui lòng đăng xuất rồi đăng nhập lại.'**
  String get missingSessionMessage;

  /// No description provided for @changeEmailFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể đổi email'**
  String get changeEmailFailedTitle;

  /// No description provided for @emailUpdatedVerificationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Email đã được cập nhật. Hãy nhập mã được gửi tới email mới.'**
  String get emailUpdatedVerificationMessage;

  /// No description provided for @enterVerificationCode.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã xác thực'**
  String get enterVerificationCode;

  /// No description provided for @protectAccountTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảo vệ tài khoản'**
  String get protectAccountTitle;

  /// No description provided for @passwordContractHint.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới phải có ít nhất 6 ký tự.'**
  String get passwordContractHint;

  /// No description provided for @currentPasswordHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu hiện tại'**
  String get currentPasswordHint;

  /// No description provided for @newPasswordHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu mới'**
  String get newPasswordHint;

  /// No description provided for @confirmNewPasswordHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu mới'**
  String get confirmNewPasswordHint;

  /// No description provided for @changePasswordFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể đổi mật khẩu'**
  String get changePasswordFailedTitle;

  /// No description provided for @passwordUpdatedSessionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu đã được cập nhật. Phiên đăng nhập hiện tại vẫn được giữ.'**
  String get passwordUpdatedSessionMessage;

  /// No description provided for @dayCount.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {count}'**
  String dayCount(int count);

  /// No description provided for @notifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notifications;

  /// No description provided for @openProfile.
  ///
  /// In vi, this message translates to:
  /// **'Mở trang cá nhân'**
  String get openProfile;

  /// No description provided for @homeToolsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Làm quen với công cụ học tập'**
  String get homeToolsTitle;

  /// No description provided for @homeLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải Trang chủ'**
  String get homeLoadFailed;

  /// No description provided for @checkConnectionRetry.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng kiểm tra kết nối và thử lại.'**
  String get checkConnectionRetry;

  /// No description provided for @greetingName.
  ///
  /// In vi, this message translates to:
  /// **'Xin chào, {name}!'**
  String greetingName(String name);

  /// No description provided for @jlptGoal.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu JLPT {level}'**
  String jlptGoal(String level);

  /// No description provided for @notStarted.
  ///
  /// In vi, this message translates to:
  /// **'Chưa bắt đầu'**
  String get notStarted;

  /// No description provided for @lessonPartsCompleted.
  ///
  /// In vi, this message translates to:
  /// **' • {completed}/{total} phần hoàn thành'**
  String lessonPartsCompleted(int completed, int total);

  /// No description provided for @lessonProgressSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ bài học {percentage} phần trăm'**
  String lessonProgressSemantics(int percentage);

  /// No description provided for @startLearning.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu học'**
  String get startLearning;

  /// No description provided for @stageCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} chặng'**
  String stageCount(int count);

  /// No description provided for @personalizedByAbility.
  ///
  /// In vi, this message translates to:
  /// **'Được cá nhân hóa theo năng lực'**
  String get personalizedByAbility;

  /// No description provided for @viewRoadmap.
  ///
  /// In vi, this message translates to:
  /// **'Xem lộ trình'**
  String get viewRoadmap;

  /// No description provided for @initialSetup.
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập ban đầu'**
  String get initialSetup;

  /// No description provided for @initialSetupSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Các bước khởi đầu cho người mới'**
  String get initialSetupSubtitle;

  /// No description provided for @completedCount.
  ///
  /// In vi, this message translates to:
  /// **'{completed}/{total} hoàn tất'**
  String completedCount(int completed, int total);

  /// No description provided for @leaveSetup.
  ///
  /// In vi, this message translates to:
  /// **'Rời thiết lập'**
  String get leaveSetup;

  /// No description provided for @onboardingPlacementChoiceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách bắt đầu học'**
  String get onboardingPlacementChoiceTitle;

  /// No description provided for @onboardingPlacementChoiceDescription.
  ///
  /// In vi, this message translates to:
  /// **'Bài đánh giá là tùy chọn. Bạn có thể bỏ qua và tự chọn cấp độ đang học.'**
  String get onboardingPlacementChoiceDescription;

  /// No description provided for @onboardingSkipPlacement.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua bài đánh giá'**
  String get onboardingSkipPlacement;

  /// No description provided for @onboardingStudyLevelsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cấp độ và mục tiêu'**
  String get onboardingStudyLevelsTitle;

  /// No description provided for @onboardingStudyLevelsDescription.
  ///
  /// In vi, this message translates to:
  /// **'Hãy cho RikiPath biết trình độ hiện tại và mục tiêu bạn muốn đạt được.'**
  String get onboardingStudyLevelsDescription;

  /// No description provided for @onboardingCurrentStudyLevelTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cấp độ bạn đang học'**
  String get onboardingCurrentStudyLevelTitle;

  /// No description provided for @onboardingCurrentStudyLevelDescription.
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình chuẩn hiện hỗ trợ N5–N3; N2 vẫn có thể chọn làm mục tiêu JLPT.'**
  String get onboardingCurrentStudyLevelDescription;

  /// No description provided for @onboardingTargetJlptTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu JLPT'**
  String get onboardingTargetJlptTitle;

  /// No description provided for @onboardingTargetJlptDescription.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu thi độc lập với cấp độ bạn đang học.'**
  String get onboardingTargetJlptDescription;

  /// No description provided for @onboardingPlacementCanTakeLater.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn có thể làm bài đánh giá sau trong Hồ sơ.'**
  String get onboardingPlacementCanTakeLater;

  /// No description provided for @onboardingCurrentLevelStepTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang học cấp độ nào?'**
  String get onboardingCurrentLevelStepTitle;

  /// No description provided for @onboardingCurrentLevelStepDescription.
  ///
  /// In vi, this message translates to:
  /// **'Chọn trình độ hiện tại để RikiPath gợi ý nội dung phù hợp. Lộ trình chuẩn hỗ trợ N5–N3.'**
  String get onboardingCurrentLevelStepDescription;

  /// No description provided for @onboardingTargetLevelStepTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn đạt JLPT nào?'**
  String get onboardingTargetLevelStepTitle;

  /// No description provided for @onboardingTargetLevelStepDescription.
  ///
  /// In vi, this message translates to:
  /// **'Chọn mục tiêu bạn đang hướng đến. Bạn có thể thay đổi sau.'**
  String get onboardingTargetLevelStepDescription;

  /// No description provided for @onboardingDailyPlanStepTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi ngày, bạn muốn học bao lâu?'**
  String get onboardingDailyPlanStepTitle;

  /// No description provided for @onboardingExamPlanStepTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn dự định thi JLPT vào kỳ nào?'**
  String get onboardingExamPlanStepTitle;

  /// No description provided for @onboardingExamPlanStepDescription.
  ///
  /// In vi, this message translates to:
  /// **'Chọn kỳ thi dự kiến hoặc để trống nếu chưa có kế hoạch.'**
  String get onboardingExamPlanStepDescription;

  /// No description provided for @onboardingExamSessionCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ thi JLPT dự kiến'**
  String get onboardingExamSessionCardTitle;

  /// No description provided for @onboardingExamYear.
  ///
  /// In vi, this message translates to:
  /// **'Năm dự thi'**
  String get onboardingExamYear;

  /// No description provided for @onboardingExamSessionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ thi'**
  String get onboardingExamSessionLabel;

  /// No description provided for @onboardingJulySession.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ tháng 7'**
  String get onboardingJulySession;

  /// No description provided for @onboardingDecemberSession.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ tháng 12'**
  String get onboardingDecemberSession;

  /// No description provided for @onboardingEstimatedDate.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến: {date}'**
  String onboardingEstimatedDate(String date);

  /// No description provided for @onboardingSavedExamDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đã lưu: {date}'**
  String onboardingSavedExamDate(String date);

  /// No description provided for @onboardingExamDisclaimer.
  ///
  /// In vi, this message translates to:
  /// **'Ngày thi chỉ mang tính dự kiến; hãy kiểm tra thông báo chính thức tại nơi bạn đăng ký.'**
  String get onboardingExamDisclaimer;

  /// No description provided for @onboardingSelectedPlan.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch đã chọn'**
  String get onboardingSelectedPlan;

  /// No description provided for @onboardingConfirmExamSession.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận kỳ thi'**
  String get onboardingConfirmExamSession;

  /// No description provided for @onboardingNoExamSession.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác định kỳ thi'**
  String get onboardingNoExamSession;

  /// No description provided for @onboardingClearExamSession.
  ///
  /// In vi, this message translates to:
  /// **'Xóa kỳ thi dự kiến'**
  String get onboardingClearExamSession;

  /// No description provided for @onboardingDefer.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get onboardingDefer;

  /// No description provided for @onboardingStepOfFour.
  ///
  /// In vi, this message translates to:
  /// **'Bước {step} / 4'**
  String onboardingStepOfFour(int step);

  /// No description provided for @onboardingProgressOfFour.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ thiết lập: bước {step} trên 4'**
  String onboardingProgressOfFour(int step);

  /// No description provided for @standardRoadmapTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình học chuẩn'**
  String get standardRoadmapTitle;

  /// No description provided for @standardRoadmapProgress.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ chuẩn: {completed}/{total} bài'**
  String standardRoadmapProgress(int completed, int total);

  /// No description provided for @standardRoadmapNextLesson.
  ///
  /// In vi, this message translates to:
  /// **'Bài tiếp theo'**
  String get standardRoadmapNextLesson;

  /// No description provided for @aiPersonalizedPathTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình cá nhân hóa'**
  String get aiPersonalizedPathTitle;

  /// No description provided for @aiPlacementRequired.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành bài đánh giá năng lực để mở khóa tạo lộ trình cá nhân hóa. Bạn vẫn có thể tiếp tục học theo lộ trình chuẩn.'**
  String get aiPlacementRequired;

  /// No description provided for @aiLearningGoalRequired.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn thành đánh giá năng lực. Hãy lưu mục tiêu JLPT và thông tin học tập hợp lệ để tạo lộ trình cá nhân hóa.'**
  String get aiLearningGoalRequired;

  /// No description provided for @changeStudyLevelTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi cấp độ đang học?'**
  String get changeStudyLevelTitle;

  /// No description provided for @changeStudyLevelConfirmation.
  ///
  /// In vi, this message translates to:
  /// **'Cấp độ lộ trình chuẩn sẽ được cập nhật. Mục tiêu JLPT, ngày thi, thời lượng học, tiến độ và lịch sử vẫn được giữ nguyên.'**
  String get changeStudyLevelConfirmation;

  /// No description provided for @onboardingJlptTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu JLPT của bạn là gì?'**
  String get onboardingJlptTitle;

  /// No description provided for @onboardingJlptDescription.
  ///
  /// In vi, this message translates to:
  /// **'Chọn trình độ bạn muốn hướng tới để RikiPath cá nhân hóa lộ trình học.'**
  String get onboardingJlptDescription;

  /// No description provided for @popular.
  ///
  /// In vi, this message translates to:
  /// **'Phổ biến'**
  String get popular;

  /// No description provided for @mostPopular.
  ///
  /// In vi, this message translates to:
  /// **'Phổ biến nhất'**
  String get mostPopular;

  /// No description provided for @onboardingJlptHelper.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một cấp độ JLPT để tiếp tục.'**
  String get onboardingJlptHelper;

  /// No description provided for @jlptCatalogLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải danh mục cấp độ JLPT.'**
  String get jlptCatalogLoadFailed;

  /// No description provided for @jlptCatalogEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa có cấp độ JLPT khả dụng.'**
  String get jlptCatalogEmpty;

  /// No description provided for @learningLessonsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bài học khả dụng'**
  String get learningLessonsEmptyTitle;

  /// No description provided for @learningLessonsEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa có bài học cho cấp độ JLPT này. Hãy thử lại sau.'**
  String get learningLessonsEmptyMessage;

  /// No description provided for @jlptN5Description.
  ///
  /// In vi, this message translates to:
  /// **'Nền tảng tiếng Nhật cơ bản'**
  String get jlptN5Description;

  /// No description provided for @jlptN4Description.
  ///
  /// In vi, this message translates to:
  /// **'Củng cố kiến thức sơ – trung cấp'**
  String get jlptN4Description;

  /// No description provided for @jlptN3Description.
  ///
  /// In vi, this message translates to:
  /// **'Hướng tới trình độ trung cấp'**
  String get jlptN3Description;

  /// No description provided for @jlptN2Description.
  ///
  /// In vi, this message translates to:
  /// **'Phát triển năng lực tiếng Nhật nâng cao'**
  String get jlptN2Description;

  /// No description provided for @jlptN1Description.
  ///
  /// In vi, this message translates to:
  /// **'Hướng tới năng lực tiếng Nhật chuyên sâu'**
  String get jlptN1Description;

  /// No description provided for @backToGoalSelection.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại bước chọn mục tiêu'**
  String get backToGoalSelection;

  /// No description provided for @onboardingStudyTimeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập kế hoạch học tập'**
  String get onboardingStudyTimeTitle;

  /// No description provided for @onboardingStudyTimeDescription.
  ///
  /// In vi, this message translates to:
  /// **'Chọn thời lượng phù hợp với lịch sinh hoạt của bạn.'**
  String get onboardingStudyTimeDescription;

  /// No description provided for @onboardingCustomMinutesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số phút khác mỗi ngày'**
  String get onboardingCustomMinutesLabel;

  /// No description provided for @onboardingCustomMinutesHelper.
  ///
  /// In vi, this message translates to:
  /// **'Từ 15 đến 480 phút mỗi ngày.'**
  String get onboardingCustomMinutesHelper;

  /// No description provided for @onboardingCustomMinutesError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập từ 15 đến 480 phút.'**
  String get onboardingCustomMinutesError;

  /// No description provided for @studyMinutesPerDay.
  ///
  /// In vi, this message translates to:
  /// **'{minutes} phút/ngày'**
  String studyMinutesPerDay(int minutes);

  /// No description provided for @studyPaceGentle.
  ///
  /// In vi, this message translates to:
  /// **'Nhẹ nhàng'**
  String get studyPaceGentle;

  /// No description provided for @studyPaceBalanced.
  ///
  /// In vi, this message translates to:
  /// **'Cân bằng'**
  String get studyPaceBalanced;

  /// No description provided for @studyPaceActive.
  ///
  /// In vi, this message translates to:
  /// **'Tích cực'**
  String get studyPaceActive;

  /// No description provided for @studyPaceIntensive.
  ///
  /// In vi, this message translates to:
  /// **'Chuyên sâu'**
  String get studyPaceIntensive;

  /// No description provided for @studyPaceFocused.
  ///
  /// In vi, this message translates to:
  /// **'Chuyên tâm'**
  String get studyPaceFocused;

  /// No description provided for @onboardingCustomTimeCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian tùy chỉnh'**
  String get onboardingCustomTimeCardTitle;

  /// No description provided for @onboardingCustomTimeCardSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tự thiết lập số phút học mỗi ngày'**
  String get onboardingCustomTimeCardSubtitle;

  /// No description provided for @finishSetup.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất thiết lập'**
  String get finishSetup;

  /// No description provided for @onboardingAdjustHelper.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại để điều chỉnh các lựa chọn.'**
  String get onboardingAdjustHelper;

  /// No description provided for @setupCompleteStatus.
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập hoàn tất'**
  String get setupCompleteStatus;

  /// No description provided for @readyToStart.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng bắt đầu!'**
  String get readyToStart;

  /// No description provided for @learningPlanReady.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu học tập của bạn đã được lưu thành công.'**
  String get learningPlanReady;

  /// No description provided for @studySummary.
  ///
  /// In vi, this message translates to:
  /// **'{minutes} phút/ngày · {description}'**
  String studySummary(int minutes, String description);

  /// No description provided for @goalPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu:'**
  String get goalPrefix;

  /// No description provided for @stepOfTwo.
  ///
  /// In vi, this message translates to:
  /// **'Bước {step} / 2'**
  String stepOfTwo(int step);

  /// No description provided for @setupProgressSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ thiết lập: bước {step} trên 2'**
  String setupProgressSemantics(int step);

  /// No description provided for @setupCompleteSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập lộ trình hoàn tất'**
  String get setupCompleteSemantics;

  /// No description provided for @mockTestTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thi thử JLPT'**
  String get mockTestTitle;

  /// No description provided for @mockTestSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Mô phỏng cấu trúc từ vựng/ngữ pháp, đọc và nghe'**
  String get mockTestSubtitle;

  /// No description provided for @notAttempted.
  ///
  /// In vi, this message translates to:
  /// **'Chưa làm'**
  String get notAttempted;

  /// No description provided for @latestResult.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả gần nhất'**
  String get latestResult;

  /// No description provided for @view.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get view;

  /// No description provided for @aiGrading.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá bài viết'**
  String get aiGrading;

  /// No description provided for @writingAndKanjiPractice.
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết & Kanji'**
  String get writingAndKanjiPractice;

  /// No description provided for @library.
  ///
  /// In vi, this message translates to:
  /// **'THƯ VIỆN'**
  String get library;

  /// No description provided for @vocabulary.
  ///
  /// In vi, this message translates to:
  /// **'Từ vựng'**
  String get vocabulary;

  /// No description provided for @vocabularyDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết từ vựng'**
  String get vocabularyDetail;

  /// No description provided for @vocabularyAudioFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể phát âm thanh từ vựng.'**
  String get vocabularyAudioFailed;

  /// No description provided for @chooseNotebook.
  ///
  /// In vi, this message translates to:
  /// **'Chọn Sổ từ'**
  String get chooseNotebook;

  /// No description provided for @wordCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} từ'**
  String wordCount(int count);

  /// No description provided for @savedToCollection.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu vào {name}.'**
  String savedToCollection(String name);

  /// No description provided for @vocabularySearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm từ tiếng Nhật, cách đọc hoặc nghĩa...'**
  String get vocabularySearchHint;

  /// No description provided for @clearSearch.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tìm kiếm'**
  String get clearSearch;

  /// No description provided for @illustrationData.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bổ sung'**
  String get illustrationData;

  /// No description provided for @saved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get saved;

  /// No description provided for @audioUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có âm thanh'**
  String get audioUnavailable;

  /// No description provided for @listenPronunciation.
  ///
  /// In vi, this message translates to:
  /// **'Nghe phát âm'**
  String get listenPronunciation;

  /// No description provided for @loadMore.
  ///
  /// In vi, this message translates to:
  /// **'Tải thêm'**
  String get loadMore;

  /// No description provided for @vocabularyEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy từ vựng'**
  String get vocabularyEmptyTitle;

  /// No description provided for @vocabularyEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thử từ khóa khác hoặc bỏ bộ lọc JLPT.'**
  String get vocabularyEmptyMessage;

  /// No description provided for @vocabularyLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải thư viện từ vựng'**
  String get vocabularyLoadFailed;

  /// No description provided for @localFixtureNotice.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bổ sung bên dưới được lưu sẵn trên thiết bị.'**
  String get localFixtureNotice;

  /// No description provided for @meaning.
  ///
  /// In vi, this message translates to:
  /// **'Ý nghĩa'**
  String get meaning;

  /// No description provided for @examples.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ'**
  String get examples;

  /// No description provided for @usageNuance.
  ///
  /// In vi, this message translates to:
  /// **'Sắc thái sử dụng'**
  String get usageNuance;

  /// No description provided for @commonCollocations.
  ///
  /// In vi, this message translates to:
  /// **'Cụm từ thường gặp'**
  String get commonCollocations;

  /// No description provided for @kanjiAnalysis.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích Kanji'**
  String get kanjiAnalysis;

  /// No description provided for @relatedLessons.
  ///
  /// In vi, this message translates to:
  /// **'Bài học liên quan'**
  String get relatedLessons;

  /// No description provided for @wordAlreadySaved.
  ///
  /// In vi, this message translates to:
  /// **'Từ này đã được lưu.'**
  String get wordAlreadySaved;

  /// No description provided for @personalNotebook.
  ///
  /// In vi, this message translates to:
  /// **'Sổ từ cá nhân'**
  String get personalNotebook;

  /// No description provided for @saveWordDescription.
  ///
  /// In vi, this message translates to:
  /// **'Lưu từ này để ôn tập trong danh sách của bạn.'**
  String get saveWordDescription;

  /// No description provided for @saveToNotebook.
  ///
  /// In vi, this message translates to:
  /// **'Lưu vào Sổ từ'**
  String get saveToNotebook;

  /// No description provided for @processing.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý...'**
  String get processing;

  /// No description provided for @kanjiDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết Kanji'**
  String get kanjiDetail;

  /// No description provided for @strokeOrder.
  ///
  /// In vi, this message translates to:
  /// **'Thứ tự nét viết'**
  String get strokeOrder;

  /// No description provided for @kanjiAudioFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể phát âm thanh Kanji.'**
  String get kanjiAudioFailed;

  /// No description provided for @itemCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} mục'**
  String itemCount(int count);

  /// No description provided for @kanjiSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo Kanji hoặc ý nghĩa'**
  String get kanjiSearchHint;

  /// No description provided for @search.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm'**
  String get search;

  /// No description provided for @kanjiCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} Kanji'**
  String kanjiCount(int count);

  /// No description provided for @sampleData.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bổ sung'**
  String get sampleData;

  /// No description provided for @showMore.
  ///
  /// In vi, this message translates to:
  /// **'Xem thêm'**
  String get showMore;

  /// No description provided for @strokeCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} nét'**
  String strokeCount(int count);

  /// No description provided for @onReading.
  ///
  /// In vi, this message translates to:
  /// **'Âm On'**
  String get onReading;

  /// No description provided for @kunReading.
  ///
  /// In vi, this message translates to:
  /// **'Âm Kun'**
  String get kunReading;

  /// No description provided for @listenReading.
  ///
  /// In vi, this message translates to:
  /// **'Nghe cách đọc'**
  String get listenReading;

  /// No description provided for @kanjiEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy Kanji'**
  String get kanjiEmptyTitle;

  /// No description provided for @kanjiLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải thư viện Kanji'**
  String get kanjiLoadFailed;

  /// No description provided for @memoryTip.
  ///
  /// In vi, this message translates to:
  /// **'Mẹo ghi nhớ'**
  String get memoryTip;

  /// No description provided for @commonCompounds.
  ///
  /// In vi, this message translates to:
  /// **'Từ ghép thường gặp'**
  String get commonCompounds;

  /// No description provided for @savedToNotebook.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu vào Sổ từ'**
  String get savedToNotebook;

  /// No description provided for @radicalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bộ {radical}'**
  String radicalLabel(String radical);

  /// No description provided for @stitchFixtureNotice.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bổ sung được lưu sẵn trên thiết bị.'**
  String get stitchFixtureNotice;

  /// No description provided for @reading.
  ///
  /// In vi, this message translates to:
  /// **'Cách đọc'**
  String get reading;

  /// No description provided for @noData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu'**
  String get noData;

  /// No description provided for @viewStrokeOrder.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết thứ tự nét'**
  String get viewStrokeOrder;

  /// No description provided for @sampleBadge.
  ///
  /// In vi, this message translates to:
  /// **'BỔ SUNG'**
  String get sampleBadge;

  /// No description provided for @strokeProgress.
  ///
  /// In vi, this message translates to:
  /// **'Nét {current}/{total}'**
  String strokeProgress(int current, int total);

  /// No description provided for @restartStroke.
  ///
  /// In vi, this message translates to:
  /// **'Phát lại từ đầu'**
  String get restartStroke;

  /// No description provided for @previousStroke.
  ///
  /// In vi, this message translates to:
  /// **'Nét trước'**
  String get previousStroke;

  /// No description provided for @nextStroke.
  ///
  /// In vi, this message translates to:
  /// **'Nét tiếp theo'**
  String get nextStroke;

  /// No description provided for @strokeProgressTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiến trình từng nét'**
  String get strokeProgressTitle;

  /// No description provided for @strokeNumber.
  ///
  /// In vi, this message translates to:
  /// **'Nét {number}'**
  String strokeNumber(int number);

  /// No description provided for @strokeRules.
  ///
  /// In vi, this message translates to:
  /// **'Quy tắc bút thuận'**
  String get strokeRules;

  /// No description provided for @strokeFixtureWarning.
  ///
  /// In vi, this message translates to:
  /// **'Phần minh họa nét viết này được cung cấp để bạn tham khảo.'**
  String get strokeFixtureWarning;

  /// No description provided for @strokeImageOnlyWarning.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chỉ có ảnh thứ tự nét; chưa hỗ trợ phát từng nét.'**
  String get strokeImageOnlyWarning;

  /// No description provided for @backToKanjiDetail.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại chi tiết chữ {character}'**
  String backToKanjiDetail(String character);

  /// No description provided for @grammar.
  ///
  /// In vi, this message translates to:
  /// **'Ngữ pháp'**
  String get grammar;

  /// No description provided for @grammarDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết ngữ pháp'**
  String get grammarDetail;

  /// No description provided for @grammarSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm cấu trúc ngữ pháp hoặc ý nghĩa…'**
  String get grammarSearchHint;

  /// No description provided for @grammarPatternCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} cấu trúc'**
  String grammarPatternCount(int count);

  /// No description provided for @grammarStructureInline.
  ///
  /// In vi, this message translates to:
  /// **'Cấu trúc: {structure}'**
  String grammarStructureInline(String structure);

  /// No description provided for @grammarEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy ngữ pháp'**
  String get grammarEmptyTitle;

  /// No description provided for @grammarLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải thư viện ngữ pháp'**
  String get grammarLoadFailed;

  /// No description provided for @grammarMeaningNature.
  ///
  /// In vi, this message translates to:
  /// **'Ý nghĩa & bản chất'**
  String get grammarMeaningNature;

  /// No description provided for @grammarStructure.
  ///
  /// In vi, this message translates to:
  /// **'Cấu trúc ngữ pháp'**
  String get grammarStructure;

  /// No description provided for @usage.
  ///
  /// In vi, this message translates to:
  /// **'Cách sử dụng'**
  String get usage;

  /// No description provided for @grammarFixtureNotice.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung giải thích bổ sung được lưu sẵn trên thiết bị.'**
  String get grammarFixtureNotice;

  /// No description provided for @practicalExamples.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ thực tế'**
  String get practicalExamples;

  /// No description provided for @usageCautions.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý khi dùng'**
  String get usageCautions;

  /// No description provided for @relatedGrammar.
  ///
  /// In vi, this message translates to:
  /// **'Ngữ pháp liên quan & phân biệt'**
  String get relatedGrammar;

  /// No description provided for @collectionCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo danh sách mới.'**
  String get collectionCreated;

  /// No description provided for @wordAddedToNotebook.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm từ vào Sổ từ.'**
  String get wordAddedToNotebook;

  /// No description provided for @removeFromNotebookQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xóa khỏi Sổ từ?'**
  String get removeFromNotebookQuestion;

  /// No description provided for @removeEntryMessage.
  ///
  /// In vi, this message translates to:
  /// **'“{term}” sẽ bị xóa khỏi danh sách và hàng đợi ôn tập liên kết.'**
  String removeEntryMessage(String term);

  /// No description provided for @delete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get delete;

  /// No description provided for @removedFromNotebook.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa khỏi Sổ từ.'**
  String get removedFromNotebook;

  /// No description provided for @createCollection.
  ///
  /// In vi, this message translates to:
  /// **'Tạo danh sách mới'**
  String get createCollection;

  /// No description provided for @collectionNameRequiredLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên danh sách *'**
  String get collectionNameRequiredLabel;

  /// No description provided for @collectionNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên danh sách.'**
  String get collectionNameRequired;

  /// No description provided for @optionalDescription.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả (tùy chọn)'**
  String get optionalDescription;

  /// No description provided for @createCollectionAction.
  ///
  /// In vi, this message translates to:
  /// **'Tạo danh sách'**
  String get createCollectionAction;

  /// No description provided for @addNewWord.
  ///
  /// In vi, this message translates to:
  /// **'Thêm từ mới'**
  String get addNewWord;

  /// No description provided for @notebookApiFieldsHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập từ, cách đọc, ý nghĩa và ghi chú bạn muốn lưu.'**
  String get notebookApiFieldsHint;

  /// No description provided for @japaneseWordRequiredLabel.
  ///
  /// In vi, this message translates to:
  /// **'Từ tiếng Nhật *'**
  String get japaneseWordRequiredLabel;

  /// No description provided for @wordRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập từ cần lưu.'**
  String get wordRequired;

  /// No description provided for @optionalReading.
  ///
  /// In vi, this message translates to:
  /// **'Cách đọc (tùy chọn)'**
  String get optionalReading;

  /// No description provided for @meaningRequiredLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nghĩa tiếng Việt *'**
  String get meaningRequiredLabel;

  /// No description provided for @meaningRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập nghĩa của từ.'**
  String get meaningRequired;

  /// No description provided for @optionalPersonalNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú cá nhân (tùy chọn)'**
  String get optionalPersonalNote;

  /// No description provided for @yourCollections.
  ///
  /// In vi, this message translates to:
  /// **'Bộ sưu tập của bạn'**
  String get yourCollections;

  /// No description provided for @collectionSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm bộ sưu tập…'**
  String get collectionSearchHint;

  /// No description provided for @noMatchingCollection.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy bộ sưu tập phù hợp'**
  String get noMatchingCollection;

  /// No description provided for @collectionSearchEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thử từ khóa khác hoặc xóa tìm kiếm hiện tại.'**
  String get collectionSearchEmptyMessage;

  /// No description provided for @openCollection.
  ///
  /// In vi, this message translates to:
  /// **'Mở bộ sưu tập {name}'**
  String openCollection(String name);

  /// No description provided for @notebookCollectionUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Bộ sưu tập này không còn khả dụng.'**
  String get notebookCollectionUnavailable;

  /// No description provided for @notebookSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm Kanji, Kana hoặc nghĩa…'**
  String get notebookSearchHint;

  /// No description provided for @savedWords.
  ///
  /// In vi, this message translates to:
  /// **'Từ đã lưu'**
  String get savedWords;

  /// No description provided for @savedItemCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} mục đã lưu'**
  String savedItemCount(int count);

  /// No description provided for @personalCollectionCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} danh sách cá nhân'**
  String personalCollectionCount(int count);

  /// No description provided for @openWordDetail.
  ///
  /// In vi, this message translates to:
  /// **'Mở chi tiết từ {term}'**
  String openWordDetail(String term);

  /// No description provided for @removeFromNotebook.
  ///
  /// In vi, this message translates to:
  /// **'Xóa khỏi Sổ từ'**
  String get removeFromNotebook;

  /// No description provided for @detail.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết'**
  String get detail;

  /// No description provided for @personalWord.
  ///
  /// In vi, this message translates to:
  /// **'Từ cá nhân'**
  String get personalWord;

  /// No description provided for @savedItem.
  ///
  /// In vi, this message translates to:
  /// **'Mục đã lưu'**
  String get savedItem;

  /// No description provided for @personalNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú cá nhân'**
  String get personalNoteLabel;

  /// No description provided for @addedToNotebookLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm vào Sổ từ'**
  String get addedToNotebookLabel;

  /// No description provided for @notebookEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ từ của bạn đang trống'**
  String get notebookEmptyTitle;

  /// No description provided for @notebookEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tạo danh sách đầu tiên để lưu và phân loại từ vựng, Hán tự theo chủ đề học tập của bạn.'**
  String get notebookEmptyMessage;

  /// No description provided for @noMatchingWord.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy từ phù hợp'**
  String get noMatchingWord;

  /// No description provided for @collectionHasNoWords.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách chưa có từ nào'**
  String get collectionHasNoWords;

  /// No description provided for @notebookSearchEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thử từ khóa khác hoặc xóa tìm kiếm hiện tại.'**
  String get notebookSearchEmptyMessage;

  /// No description provided for @notebookCollectionEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thêm từ đầu tiên để bắt đầu ôn tập.'**
  String get notebookCollectionEmptyMessage;

  /// No description provided for @notebookLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải Sổ từ'**
  String get notebookLoadFailed;

  /// No description provided for @checkConnectionShort.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra kết nối rồi thử lại.'**
  String get checkConnectionShort;

  /// No description provided for @loadingRoadmap.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải lộ trình'**
  String get loadingRoadmap;

  /// No description provided for @generateLearningPath.
  ///
  /// In vi, this message translates to:
  /// **'Tạo lộ trình cá nhân hóa'**
  String get generateLearningPath;

  /// No description provided for @regenerateLearningPath.
  ///
  /// In vi, this message translates to:
  /// **'Tạo lại lộ trình'**
  String get regenerateLearningPath;

  /// No description provided for @generatingLearningPath.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo lộ trình cá nhân hóa…'**
  String get generatingLearningPath;

  /// No description provided for @recommendedLearningPathTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình đề xuất'**
  String get recommendedLearningPathTitle;

  /// No description provided for @learningPathRequirements.
  ///
  /// In vi, this message translates to:
  /// **'Để tạo lộ trình cá nhân hóa phù hợp, hãy hoàn thành bài đánh giá đầu vào và thiết lập mục tiêu JLPT (gợi ý lộ trình được tạo tự động có sử dụng AI). Bạn vẫn có thể học theo lộ trình chuẩn mà không cần đánh giá.'**
  String get learningPathRequirements;

  /// No description provided for @learningPathGenerateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tạo lộ trình cá nhân hóa. Vui lòng thử lại.'**
  String get learningPathGenerateFailed;

  /// No description provided for @learningPathDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day}'**
  String learningPathDay(int day);

  /// No description provided for @learningPathLessonCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} bài học'**
  String learningPathLessonCount(int count);

  /// No description provided for @recommendedNextLessonAction.
  ///
  /// In vi, this message translates to:
  /// **'Học bài được đề xuất tiếp theo'**
  String get recommendedNextLessonAction;

  /// No description provided for @lessonAttachment.
  ///
  /// In vi, this message translates to:
  /// **'Mở tài liệu đính kèm'**
  String get lessonAttachment;

  /// No description provided for @openAttachmentFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể mở tài liệu đính kèm.'**
  String get openAttachmentFailed;

  /// No description provided for @roadmapSummary.
  ///
  /// In vi, this message translates to:
  /// **'{chapters} chương • {lessons} bài học'**
  String roadmapSummary(int chapters, int lessons);

  /// No description provided for @jlptRoadmap.
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình JLPT{level}'**
  String jlptRoadmap(String level);

  /// No description provided for @jlptProgress.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ JLPT{level}'**
  String jlptProgress(String level);

  /// No description provided for @fiveSkillBreakdown.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết phân bổ 5 kỹ năng'**
  String get fiveSkillBreakdown;

  /// No description provided for @lesson.
  ///
  /// In vi, this message translates to:
  /// **'Bài học'**
  String get lesson;

  /// No description provided for @completeLesson.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành bài học'**
  String get completeLesson;

  /// No description provided for @lessonNumber.
  ///
  /// In vi, this message translates to:
  /// **'Bài {number}'**
  String lessonNumber(int number);

  /// No description provided for @loadingContent.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải nội dung'**
  String get loadingContent;

  /// No description provided for @chapterLessonSummary.
  ///
  /// In vi, this message translates to:
  /// **'Chương {chapter} • {category} {level}'**
  String chapterLessonSummary(int chapter, String category, String level);

  /// No description provided for @dayShort.
  ///
  /// In vi, this message translates to:
  /// **'{count} ngày'**
  String dayShort(int count);

  /// No description provided for @mainLearningSections.
  ///
  /// In vi, this message translates to:
  /// **'Các phần học chính'**
  String get mainLearningSections;

  /// No description provided for @viewAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get viewAll;

  /// No description provided for @roadmap.
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình'**
  String get roadmap;

  /// No description provided for @lessonPlural.
  ///
  /// In vi, this message translates to:
  /// **'Bài học'**
  String get lessonPlural;

  /// No description provided for @overallProgressUpper.
  ///
  /// In vi, this message translates to:
  /// **'TIẾN ĐỘ TỔNG'**
  String get overallProgressUpper;

  /// No description provided for @overallProgressSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ tổng {percentage} phần trăm'**
  String overallProgressSemantics(int percentage);

  /// No description provided for @completedLessons.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn thành {completed}/{total} bài học'**
  String completedLessons(int completed, int total);

  /// No description provided for @studyStreak.
  ///
  /// In vi, this message translates to:
  /// **'Chuỗi học: {days} ngày'**
  String studyStreak(int days);

  /// No description provided for @continueRoadmap.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục lộ trình'**
  String get continueRoadmap;

  /// No description provided for @inProgressUpper.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG HỌC DỞ'**
  String get inProgressUpper;

  /// No description provided for @chapterAndLesson.
  ///
  /// In vi, this message translates to:
  /// **'Chương {chapter} • Bài {lesson}'**
  String chapterAndLesson(int chapter, int lesson);

  /// No description provided for @durationMinutes.
  ///
  /// In vi, this message translates to:
  /// **'{minutes} phút'**
  String durationMinutes(int minutes);

  /// No description provided for @continueLearning.
  ///
  /// In vi, this message translates to:
  /// **'Học tiếp'**
  String get continueLearning;

  /// No description provided for @learningLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải nội dung học tập'**
  String get learningLoadFailed;

  /// No description provided for @continueStudy.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục học'**
  String get continueStudy;

  /// No description provided for @viewDetailedRoadmap.
  ///
  /// In vi, this message translates to:
  /// **'Xem lộ trình chi tiết'**
  String get viewDetailedRoadmap;

  /// No description provided for @targetLevel.
  ///
  /// In vi, this message translates to:
  /// **'Cấp độ mục tiêu: {level}'**
  String targetLevel(String level);

  /// No description provided for @courseOverallProgress.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tiến độ toàn khóa'**
  String get courseOverallProgress;

  /// No description provided for @courseProgressSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tiến độ toàn khóa {percentage} phần trăm'**
  String courseProgressSemantics(int percentage);

  /// No description provided for @completedOverallLessons.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn thành {completed}/{total} bài học tổng thể'**
  String completedOverallLessons(int completed, int total);

  /// No description provided for @expectedExam.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ thi dự kiến: {date}'**
  String expectedExam(String date);

  /// No description provided for @skillProgressDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết tiến độ kỹ năng'**
  String get skillProgressDetail;

  /// No description provided for @skillCount.
  ///
  /// In vi, this message translates to:
  /// **'{count}/5 kỹ năng'**
  String skillCount(int count);

  /// No description provided for @progressSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ {category} {percentage} phần trăm'**
  String progressSemantics(String category, int percentage);

  /// No description provided for @overallProgressTitle.
  ///
  /// In vi, this message translates to:
  /// **'TIẾN ĐỘ TỔNG THỂ'**
  String get overallProgressTitle;

  /// No description provided for @onTrack.
  ///
  /// In vi, this message translates to:
  /// **'Đang đúng tiến độ'**
  String get onTrack;

  /// No description provided for @completedChapters.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn thành {completed}/{total} chương học'**
  String completedChapters(int completed, int total);

  /// No description provided for @achievedLessons.
  ///
  /// In vi, this message translates to:
  /// **'{completed} / {total} bài đã đạt'**
  String achievedLessons(int completed, int total);

  /// No description provided for @reviewResults.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại kết quả'**
  String get reviewResults;

  /// No description provided for @continueLessonNineteen.
  ///
  /// In vi, this message translates to:
  /// **'Học tiếp bài hiện tại'**
  String get continueLessonNineteen;

  /// No description provided for @chapterNumberUpper.
  ///
  /// In vi, this message translates to:
  /// **'CHƯƠNG {number}'**
  String chapterNumberUpper(int number);

  /// No description provided for @lessonRange.
  ///
  /// In vi, this message translates to:
  /// **'• Bài {first} – Bài {last}'**
  String lessonRange(int first, int last);

  /// No description provided for @skillsAchievedUpper.
  ///
  /// In vi, this message translates to:
  /// **'KỸ NĂNG ĐẠT CHUẨN:'**
  String get skillsAchievedUpper;

  /// No description provided for @fiveSkillProgressUpper.
  ///
  /// In vi, this message translates to:
  /// **'TIẾN ĐỘ 5 KỸ NĂNG:'**
  String get fiveSkillProgressUpper;

  /// No description provided for @lessonCountUpper.
  ///
  /// In vi, this message translates to:
  /// **'{completed}/{total} BÀI HỌC'**
  String lessonCountUpper(int completed, int total);

  /// No description provided for @statusCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành'**
  String get statusCompleted;

  /// No description provided for @statusLearning.
  ///
  /// In vi, this message translates to:
  /// **'Đang học'**
  String get statusLearning;

  /// No description provided for @statusReady.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng'**
  String get statusReady;

  /// No description provided for @statusNotStarted.
  ///
  /// In vi, this message translates to:
  /// **'Chưa bắt đầu'**
  String get statusNotStarted;

  /// No description provided for @lessonContentCount.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bài học ({count} phần)'**
  String lessonContentCount(int count);

  /// No description provided for @totalDuration.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thời lượng ~{minutes}m'**
  String totalDuration(int minutes);

  /// No description provided for @focusVocabulary.
  ///
  /// In vi, this message translates to:
  /// **'Từ vựng trọng tâm trong bài'**
  String get focusVocabulary;

  /// No description provided for @vocabularyCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} từ vựng'**
  String vocabularyCount(int count);

  /// No description provided for @relatedGrammarShort.
  ///
  /// In vi, this message translates to:
  /// **'Ngữ pháp liên quan'**
  String get relatedGrammarShort;

  /// No description provided for @continueLessonProgress.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục bài học ({percentage}%)'**
  String continueLessonProgress(int percentage);

  /// No description provided for @startLesson.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu bài học'**
  String get startLesson;

  /// No description provided for @focusLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trọng tâm:'**
  String get focusLabel;

  /// No description provided for @partProgress.
  ///
  /// In vi, this message translates to:
  /// **'Phần {current} / {total}'**
  String partProgress(int current, int total);

  /// No description provided for @lessonObjective.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu bài học'**
  String get lessonObjective;

  /// No description provided for @streakMotivation.
  ///
  /// In vi, this message translates to:
  /// **'Chuỗi {days} ngày bền bỉ'**
  String streakMotivation(int days);

  /// No description provided for @keepStreakMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành bài này để giữ lửa streak!'**
  String get keepStreakMessage;

  /// No description provided for @done.
  ///
  /// In vi, this message translates to:
  /// **'Đã xong'**
  String get done;

  /// No description provided for @videoLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải video bài giảng'**
  String get videoLoadFailed;

  /// No description provided for @watchingInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem dở'**
  String get watchingInProgress;

  /// No description provided for @hdLecture.
  ///
  /// In vi, this message translates to:
  /// **'Bài giảng HD'**
  String get hdLecture;

  /// No description provided for @pauseVideo.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng video'**
  String get pauseVideo;

  /// No description provided for @resumeVideoFrom.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục video từ {time}'**
  String resumeVideoFrom(String time);

  /// No description provided for @articleFallbackMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn có thể học tiếp bằng phần tóm tắt bên dưới.'**
  String get articleFallbackMessage;

  /// No description provided for @viewArticle.
  ///
  /// In vi, this message translates to:
  /// **'Xem bản chữ'**
  String get viewArticle;

  /// No description provided for @contentTab.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung'**
  String get contentTab;

  /// No description provided for @notesTab.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú ({count})'**
  String notesTab(int count);

  /// No description provided for @vocabularyTab.
  ///
  /// In vi, this message translates to:
  /// **'Từ vựng ({count})'**
  String vocabularyTab(int count);

  /// No description provided for @coreStructure.
  ///
  /// In vi, this message translates to:
  /// **'Cấu trúc cốt lõi'**
  String get coreStructure;

  /// No description provided for @usageAndContext.
  ///
  /// In vi, this message translates to:
  /// **'Cách sử dụng & Ngữ cảnh'**
  String get usageAndContext;

  /// No description provided for @practicalExamplesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Các ví dụ thực tế tiêu biểu'**
  String get practicalExamplesTitle;

  /// No description provided for @importantGrammarNotes.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý ngữ pháp quan trọng'**
  String get importantGrammarNotes;

  /// No description provided for @importantVocabulary.
  ///
  /// In vi, this message translates to:
  /// **'Từ vựng quan trọng trong bài'**
  String get importantVocabulary;

  /// No description provided for @wordsAppearing.
  ///
  /// In vi, this message translates to:
  /// **'{count} từ xuất hiện'**
  String wordsAppearing(int count);

  /// No description provided for @topicUpper.
  ///
  /// In vi, this message translates to:
  /// **'CHUYÊN ĐỀ {category}'**
  String topicUpper(String category);

  /// No description provided for @topicSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Liệt kê hành động và trạng thái tiêu biểu'**
  String get topicSubtitle;

  /// No description provided for @openLessonVideo.
  ///
  /// In vi, this message translates to:
  /// **'Mở video bài học'**
  String get openLessonVideo;

  /// No description provided for @excellentCompletion.
  ///
  /// In vi, this message translates to:
  /// **'Xuất sắc hoàn thành'**
  String get excellentCompletion;

  /// No description provided for @completionCongratulations.
  ///
  /// In vi, this message translates to:
  /// **'Chúc mừng bạn đã hoàn thành!'**
  String get completionCongratulations;

  /// No description provided for @lessonUpper.
  ///
  /// In vi, this message translates to:
  /// **'BÀI {number}'**
  String lessonUpper(int number);

  /// No description provided for @streakConsecutive.
  ///
  /// In vi, this message translates to:
  /// **'Chuỗi học tập: {days} ngày liên tiếp'**
  String streakConsecutive(int days);

  /// No description provided for @masteredContent.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bạn đã nắm vững'**
  String get masteredContent;

  /// No description provided for @masteredItemCount.
  ///
  /// In vi, this message translates to:
  /// **'{count}/{count} mục'**
  String masteredItemCount(int count);

  /// No description provided for @nextLessonAction.
  ///
  /// In vi, this message translates to:
  /// **'Học bài tiếp theo (Bài {number})'**
  String nextLessonAction(int number);

  /// No description provided for @backToLevelRoadmap.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại Lộ trình học {level}'**
  String backToLevelRoadmap(String level);

  /// No description provided for @nextLessonInRoadmap.
  ///
  /// In vi, this message translates to:
  /// **'Bài học tiếp theo trong lộ trình'**
  String get nextLessonInRoadmap;

  /// No description provided for @lockedContentUpper.
  ///
  /// In vi, this message translates to:
  /// **'NỘI DUNG ĐANG CHỜ MỞ'**
  String get lockedContentUpper;

  /// No description provided for @lessonLockedDefault.
  ///
  /// In vi, this message translates to:
  /// **'Bài học này chưa được mở.'**
  String get lessonLockedDefault;

  /// No description provided for @unlockConditionUpper.
  ///
  /// In vi, this message translates to:
  /// **'ĐIỀU KIỆN MỞ KHÓA'**
  String get unlockConditionUpper;

  /// No description provided for @prerequisiteProgress.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ: {completed}/{total} phần'**
  String prerequisiteProgress(int completed, int total);

  /// No description provided for @remainingMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Còn ~{minutes} phút'**
  String remainingMinutes(int minutes);

  /// No description provided for @previewLesson.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước nội dung Bài {number}'**
  String previewLesson(int number);

  /// No description provided for @lessonPartsDuration.
  ///
  /// In vi, this message translates to:
  /// **'{parts} phần học • ~{minutes} phút'**
  String lessonPartsDuration(int parts, int minutes);

  /// No description provided for @continuePrerequisite.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục Bài {number} (còn {remaining}%)'**
  String continuePrerequisite(int number, int remaining);

  /// No description provided for @backToLearningRoadmap.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại lộ trình học tập'**
  String get backToLearningRoadmap;

  /// No description provided for @lessonLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải bài học'**
  String get lessonLoadFailed;

  /// No description provided for @lessonProgressTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ bài học'**
  String get lessonProgressTitle;

  /// No description provided for @completedUpper.
  ///
  /// In vi, this message translates to:
  /// **'100% HOÀN THÀNH'**
  String get completedUpper;

  /// No description provided for @learningProgressValue.
  ///
  /// In vi, this message translates to:
  /// **'{percentage}% • Đang học'**
  String learningProgressValue(int percentage);

  /// No description provided for @notebookShort.
  ///
  /// In vi, this message translates to:
  /// **'Sổ tay'**
  String get notebookShort;

  /// No description provided for @processingSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get processingSemantics;

  /// No description provided for @jlptLevelSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Trình độ JLPT {level}'**
  String jlptLevelSemantics(String level);

  /// No description provided for @vocabularyLoadMoreFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải thêm từ vựng. Vui lòng thử lại.'**
  String get vocabularyLoadMoreFailed;

  /// No description provided for @fixtureDefaultNotebookName.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu từ bài học'**
  String get fixtureDefaultNotebookName;

  /// No description provided for @notebookListsLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải danh sách Sổ từ.'**
  String get notebookListsLoadFailed;

  /// No description provided for @vocabularySaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể lưu từ vựng vào Sổ từ.'**
  String get vocabularySaveFailed;

  /// No description provided for @kanjiLoadMoreFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải thêm Kanji. Vui lòng thử lại.'**
  String get kanjiLoadMoreFailed;

  /// No description provided for @kanjiFixtureNotebookName.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu từ bài học'**
  String get kanjiFixtureNotebookName;

  /// No description provided for @kanjiSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể lưu Kanji vào Sổ từ.'**
  String get kanjiSaveFailed;

  /// No description provided for @grammarLoadMoreFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải thêm ngữ pháp. Vui lòng thử lại.'**
  String get grammarLoadMoreFailed;

  /// No description provided for @grammarBookmark.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu ngữ pháp'**
  String get grammarBookmark;

  /// No description provided for @grammarBookmarked.
  ///
  /// In vi, this message translates to:
  /// **'Đã đánh dấu ngữ pháp'**
  String get grammarBookmarked;

  /// No description provided for @grammarSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể đánh dấu ngữ pháp.'**
  String get grammarSaveFailed;

  /// No description provided for @notebookEntriesLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải nội dung danh sách. Vui lòng thử lại.'**
  String get notebookEntriesLoadFailed;

  /// No description provided for @notebookCreateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tạo danh sách. Vui lòng thử lại.'**
  String get notebookCreateFailed;

  /// No description provided for @notebookAddFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể thêm từ vào Sổ từ. Vui lòng thử lại.'**
  String get notebookAddFailed;

  /// No description provided for @notebookRemoveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xóa mục khỏi Sổ từ. Vui lòng thử lại.'**
  String get notebookRemoveFailed;

  /// No description provided for @notebookLocalRemoveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể cập nhật mục đã lưu trên thiết bị.'**
  String get notebookLocalRemoveFailed;

  /// No description provided for @notebookLocalRestoreUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã lưu trên thiết bị tạm thời không khả dụng. Dữ liệu trực tuyến vẫn được giữ nguyên.'**
  String get notebookLocalRestoreUnavailable;

  /// No description provided for @selectLiveCollectionForManualEntry.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chọn một danh sách có thể đồng bộ để thêm mục thủ công.'**
  String get selectLiveCollectionForManualEntry;

  /// No description provided for @notebookKanjiLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kanji'**
  String get notebookKanjiLabel;

  /// No description provided for @wordAndMeaningRequired.
  ///
  /// In vi, this message translates to:
  /// **'Từ tiếng Nhật và nghĩa tiếng Việt là bắt buộc.'**
  String get wordAndMeaningRequired;

  /// No description provided for @grammarDetailSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Mở chi tiết ngữ pháp {title}'**
  String grammarDetailSemantics(String title);

  /// No description provided for @kanjiDetailSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Mở chi tiết Kanji {character}'**
  String kanjiDetailSemantics(String character);

  /// No description provided for @lessonDetailsComingSoon.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết bài học đang được hoàn thiện'**
  String get lessonDetailsComingSoon;

  /// No description provided for @examDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ thi {date}'**
  String examDateLabel(String date);

  /// No description provided for @mockDurationStatus.
  ///
  /// In vi, this message translates to:
  /// **'{minutes} phút • {status}'**
  String mockDurationStatus(int minutes, String status);

  /// No description provided for @mockScoreReading.
  ///
  /// In vi, this message translates to:
  /// **'{score} / {total} • Đọc hiểu: {percentage}%'**
  String mockScoreReading(int score, int total, int percentage);

  /// No description provided for @successSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Thành công'**
  String get successSemantics;

  /// No description provided for @skillVocabulary.
  ///
  /// In vi, this message translates to:
  /// **'Từ vựng'**
  String get skillVocabulary;

  /// No description provided for @skillKanji.
  ///
  /// In vi, this message translates to:
  /// **'Kanji'**
  String get skillKanji;

  /// No description provided for @skillGrammar.
  ///
  /// In vi, this message translates to:
  /// **'Ngữ pháp'**
  String get skillGrammar;

  /// No description provided for @skillReading.
  ///
  /// In vi, this message translates to:
  /// **'Đọc hiểu'**
  String get skillReading;

  /// No description provided for @skillListening.
  ///
  /// In vi, this message translates to:
  /// **'Nghe hiểu'**
  String get skillListening;

  /// No description provided for @unitWords.
  ///
  /// In vi, this message translates to:
  /// **'từ'**
  String get unitWords;

  /// No description provided for @unitCharacters.
  ///
  /// In vi, this message translates to:
  /// **'chữ'**
  String get unitCharacters;

  /// No description provided for @unitLessons.
  ///
  /// In vi, this message translates to:
  /// **'bài'**
  String get unitLessons;

  /// No description provided for @writing.
  ///
  /// In vi, this message translates to:
  /// **'Viết'**
  String get writing;

  /// No description provided for @mockTestName.
  ///
  /// In vi, this message translates to:
  /// **'Đề thi thử {level} #{number}'**
  String mockTestName(String level, String number);

  /// No description provided for @levelProgress.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ {level}'**
  String levelProgress(String level);

  /// No description provided for @streakMetric.
  ///
  /// In vi, this message translates to:
  /// **'Chuỗi học'**
  String get streakMetric;

  /// No description provided for @authErrorEmailNotVerified.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng xác thực email trước khi đăng nhập.'**
  String get authErrorEmailNotVerified;

  /// No description provided for @profileLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải hồ sơ...'**
  String get profileLoading;

  /// No description provided for @profileLoadFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải hồ sơ'**
  String get profileLoadFailedTitle;

  /// No description provided for @profileLoadFailedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải dữ liệu hồ sơ lúc này. Vui lòng thử lại.'**
  String get profileLoadFailedMessage;

  /// No description provided for @profileEdit.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa hồ sơ'**
  String get profileEdit;

  /// No description provided for @profileEditSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật họ và tên hiển thị của bạn.'**
  String get profileEditSubtitle;

  /// No description provided for @profileProgressSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem lộ trình và tiến độ JLPT của bạn.'**
  String get profileProgressSubtitle;

  /// No description provided for @profileSettingsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý tài khoản, bảo mật và thông báo.'**
  String get profileSettingsSubtitle;

  /// No description provided for @profileServicesSection.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ'**
  String get profileServicesSection;

  /// No description provided for @configure.
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập'**
  String get configure;

  /// No description provided for @firstName.
  ///
  /// In vi, this message translates to:
  /// **'Tên'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In vi, this message translates to:
  /// **'Họ'**
  String get lastName;

  /// No description provided for @firstNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Minh Anh'**
  String get firstNameHint;

  /// No description provided for @lastNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Nguyễn'**
  String get lastNameHint;

  /// No description provided for @validationFirstNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên.'**
  String get validationFirstNameRequired;

  /// No description provided for @validationLastNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập họ.'**
  String get validationLastNameRequired;

  /// No description provided for @saveChanges.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get saveChanges;

  /// No description provided for @savingChanges.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu...'**
  String get savingChanges;

  /// No description provided for @profileUpdateSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ đã được cập nhật.'**
  String get profileUpdateSuccess;

  /// No description provided for @profileUpdateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể cập nhật hồ sơ. Vui lòng thử lại.'**
  String get profileUpdateFailed;

  /// No description provided for @learningProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ học tập'**
  String get learningProfile;

  /// No description provided for @dailyStudyGoal.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu mỗi ngày'**
  String get dailyStudyGoal;

  /// No description provided for @notConfigured.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thiết lập'**
  String get notConfigured;

  /// No description provided for @emailVerification.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực email'**
  String get emailVerification;

  /// No description provided for @verified.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác thực'**
  String get verified;

  /// No description provided for @unverified.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác thực'**
  String get unverified;

  /// No description provided for @editAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Đổi ảnh đại diện'**
  String get editAvatar;

  /// No description provided for @chooseAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh từ thiết bị'**
  String get chooseAvatar;

  /// No description provided for @confirmAvatarTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật ảnh đại diện?'**
  String get confirmAvatarTitle;

  /// No description provided for @confirmAvatarMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh JPEG, PNG hoặc WEBP sẽ được tải lên hồ sơ của bạn.'**
  String get confirmAvatarMessage;

  /// No description provided for @confirmUpload.
  ///
  /// In vi, this message translates to:
  /// **'Tải ảnh lên'**
  String get confirmUpload;

  /// No description provided for @uploadingAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải ảnh...'**
  String get uploadingAvatar;

  /// No description provided for @avatarUploadSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đại diện đã được cập nhật.'**
  String get avatarUploadSuccess;

  /// No description provided for @avatarUploadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể cập nhật ảnh đại diện. Vui lòng thử lại.'**
  String get avatarUploadFailed;

  /// No description provided for @avatarUnsupportedType.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ hỗ trợ ảnh JPEG, PNG hoặc WEBP.'**
  String get avatarUnsupportedType;

  /// No description provided for @avatarTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đại diện phải nhỏ hơn hoặc bằng 5MB.'**
  String get avatarTooLarge;

  /// No description provided for @avatarPickerFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể mở thư viện ảnh trên thiết bị này.'**
  String get avatarPickerFailed;

  /// No description provided for @notificationSettingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt thông báo'**
  String get notificationSettingsTitle;

  /// No description provided for @notificationSettingsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Các tùy chọn khả dụng sẽ được đồng bộ với tài khoản của bạn.'**
  String get notificationSettingsSubtitle;

  /// No description provided for @emailNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo qua email'**
  String get emailNotifications;

  /// No description provided for @emailNotificationsDescription.
  ///
  /// In vi, this message translates to:
  /// **'Nhận cập nhật học tập qua email.'**
  String get emailNotificationsDescription;

  /// No description provided for @systemNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo trong ứng dụng'**
  String get systemNotifications;

  /// No description provided for @systemNotificationsDescription.
  ///
  /// In vi, this message translates to:
  /// **'Nhận thông báo quan trọng từ RikiPath.'**
  String get systemNotificationsDescription;

  /// No description provided for @notificationUpdateSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt thông báo đã được cập nhật.'**
  String get notificationUpdateSuccess;

  /// No description provided for @notificationUpdateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể cập nhật cài đặt thông báo. Thay đổi chưa được lưu.'**
  String get notificationUpdateFailed;

  /// No description provided for @jlptGoalSettings.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu JLPT'**
  String get jlptGoalSettings;

  /// No description provided for @jlptGoalSettingsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem mục tiêu JLPT và thời gian học mỗi ngày.'**
  String get jlptGoalSettingsSubtitle;

  /// No description provided for @jlptGoalMappingUnavailableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể đổi mục tiêu JLPT'**
  String get jlptGoalMappingUnavailableTitle;

  /// No description provided for @jlptGoalMappingUnavailableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể đồng bộ mục tiêu JLPT lúc này. Lựa chọn hiện tại của bạn vẫn được giữ nguyên.'**
  String get jlptGoalMappingUnavailableMessage;

  /// No description provided for @currentJlptGoal.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu hiện tại'**
  String get currentJlptGoal;

  /// No description provided for @currentDailyStudyTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian học hiện tại'**
  String get currentDailyStudyTime;

  /// No description provided for @profileErrorUnauthorized.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập không còn hợp lệ. Vui lòng đăng nhập lại.'**
  String get profileErrorUnauthorized;

  /// No description provided for @profileErrorForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này không có quyền truy cập hồ sơ học viên.'**
  String get profileErrorForbidden;

  /// No description provided for @profileErrorNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối mạng. Vui lòng kiểm tra đường truyền và thử lại.'**
  String get profileErrorNetwork;

  /// No description provided for @profileErrorValidation.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu hồ sơ chưa hợp lệ. Vui lòng kiểm tra lại.'**
  String get profileErrorValidation;

  /// No description provided for @profileErrorServer.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể xử lý yêu cầu hồ sơ lúc này. Vui lòng thử lại sau.'**
  String get profileErrorServer;

  /// No description provided for @profileErrorUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi khi xử lý hồ sơ. Vui lòng thử lại.'**
  String get profileErrorUnknown;

  /// No description provided for @accountSecuritySection.
  ///
  /// In vi, this message translates to:
  /// **'BẢO MẬT'**
  String get accountSecuritySection;

  /// No description provided for @accountOptionsSection.
  ///
  /// In vi, this message translates to:
  /// **'TÙY CHỌN'**
  String get accountOptionsSection;

  /// No description provided for @accountSessionSection.
  ///
  /// In vi, this message translates to:
  /// **'PHIÊN'**
  String get accountSessionSection;

  /// No description provided for @accountVerifiedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đã được xác thực'**
  String get accountVerifiedTitle;

  /// No description provided for @accountUnverifiedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản chưa được xác thực'**
  String get accountUnverifiedTitle;

  /// No description provided for @logoutConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn đăng xuất?'**
  String get logoutConfirmationTitle;

  /// No description provided for @logoutConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ cần đăng nhập lại để tiếp tục học trên thiết bị này.'**
  String get logoutConfirmationMessage;

  /// No description provided for @logoutStay.
  ///
  /// In vi, this message translates to:
  /// **'Ở lại'**
  String get logoutStay;

  /// No description provided for @logoutSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất'**
  String get logoutSuccessTitle;

  /// No description provided for @logoutSuccessDescription.
  ///
  /// In vi, this message translates to:
  /// **'Hẹn gặp lại trên hành trình học tiếng Nhật!'**
  String get logoutSuccessDescription;

  /// No description provided for @logoutFailureTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xóa phiên đăng nhập trên thiết bị. Vui lòng thử lại.'**
  String get logoutFailureTitle;

  /// No description provided for @profileNameSection.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN HIỂN THỊ'**
  String get profileNameSection;

  /// No description provided for @notificationPreferencesSection.
  ///
  /// In vi, this message translates to:
  /// **'TÙY CHỌN THÔNG BÁO'**
  String get notificationPreferencesSection;

  /// No description provided for @currentEmailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Email hiện tại'**
  String get currentEmailLabel;

  /// No description provided for @passwordRequirementsTitle.
  ///
  /// In vi, this message translates to:
  /// **'YÊU CẦU MẬT KHẨU'**
  String get passwordRequirementsTitle;

  /// No description provided for @passwordMinimumRequirement.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới có ít nhất 6 ký tự'**
  String get passwordMinimumRequirement;

  /// No description provided for @jlptSelectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'CHỌN MỤC TIÊU JLPT'**
  String get jlptSelectionTitle;

  /// No description provided for @dailyStudySelectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'THỜI GIAN HỌC MỖI NGÀY'**
  String get dailyStudySelectionTitle;

  /// No description provided for @jlptSelectionSafeHint.
  ///
  /// In vi, this message translates to:
  /// **'Lựa chọn được lưu trên thiết bị này và bạn có thể thay đổi sau.'**
  String get jlptSelectionSafeHint;

  /// No description provided for @profileConsultationSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá các gói tư vấn và lịch hẹn của bạn.'**
  String get profileConsultationSubtitle;

  /// No description provided for @savedFromLessons.
  ///
  /// In vi, this message translates to:
  /// **'Từ đã lưu trong bài học'**
  String get savedFromLessons;

  /// No description provided for @localJlptPreferenceSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu mục tiêu học trên thiết bị'**
  String get localJlptPreferenceSaved;

  /// No description provided for @dailyReviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ôn tập hôm nay'**
  String get dailyReviewTitle;

  /// No description provided for @reviewLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath đang chuẩn bị thẻ ôn tập...'**
  String get reviewLoadingTitle;

  /// No description provided for @reviewProgress.
  ///
  /// In vi, this message translates to:
  /// **'{current} / {total} thẻ'**
  String reviewProgress(int current, int total);

  /// No description provided for @reviewRecallPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Bạn còn nhớ nội dung này không?'**
  String get reviewRecallPrompt;

  /// No description provided for @revealAnswer.
  ///
  /// In vi, this message translates to:
  /// **'Hiện đáp án'**
  String get revealAnswer;

  /// No description provided for @reviewAgain.
  ///
  /// In vi, this message translates to:
  /// **'Học lại'**
  String get reviewAgain;

  /// No description provided for @reviewHard.
  ///
  /// In vi, this message translates to:
  /// **'Khó'**
  String get reviewHard;

  /// No description provided for @reviewGood.
  ///
  /// In vi, this message translates to:
  /// **'Tốt'**
  String get reviewGood;

  /// No description provided for @reviewEasy.
  ///
  /// In vi, this message translates to:
  /// **'Dễ'**
  String get reviewEasy;

  /// No description provided for @reviewCompleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành phiên ôn tập'**
  String get reviewCompleteTitle;

  /// No description provided for @reviewCompleteCount.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã ôn {count} thẻ trong phiên này.'**
  String reviewCompleteCount(int count);

  /// No description provided for @reviewResponseCount.
  ///
  /// In vi, this message translates to:
  /// **'{label}: {count}'**
  String reviewResponseCount(String label, int count);

  /// No description provided for @reviewAgainAction.
  ///
  /// In vi, this message translates to:
  /// **'Ôn lại phiên này'**
  String get reviewAgainAction;

  /// No description provided for @backToPractice.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại Luyện tập'**
  String get backToPractice;

  /// No description provided for @reviewQueueEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay chưa có thẻ cần ôn.'**
  String get reviewQueueEmpty;

  /// No description provided for @reviewLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải phiên ôn tập'**
  String get reviewLoadFailed;

  /// No description provided for @reviewDueCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} thẻ đang chờ bạn ôn lại'**
  String reviewDueCount(int count);

  /// No description provided for @mockLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath đang chuẩn bị đề thi...'**
  String get mockLoadingTitle;

  /// No description provided for @mockLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải đề thi thử.'**
  String get mockLoadFailed;

  /// No description provided for @mockTestUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Đề thi thử này hiện không khả dụng.'**
  String get mockTestUnavailable;

  /// No description provided for @mockTargetLevelRequired.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chọn cấp độ mục tiêu trong hồ sơ để xem đề thi phù hợp.'**
  String get mockTargetLevelRequired;

  /// No description provided for @mockNoTestsAvailable.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa có đề thi thử được phát hành cho cấp độ mục tiêu của bạn.'**
  String get mockNoTestsAvailable;

  /// No description provided for @leaveMockTitle.
  ///
  /// In vi, this message translates to:
  /// **'Rời khỏi bài thi?'**
  String get leaveMockTitle;

  /// No description provided for @leaveMockMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các đáp án trong phiên hiện tại vẫn được giữ khi bạn quay lại.'**
  String get leaveMockMessage;

  /// No description provided for @continueAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục làm bài'**
  String get continueAction;

  /// No description provided for @leaveAction.
  ///
  /// In vi, this message translates to:
  /// **'Rời bài thi'**
  String get leaveAction;

  /// No description provided for @submitMockTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nộp bài thi thử?'**
  String get submitMockTitle;

  /// No description provided for @submitMockMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể nộp dù vẫn còn câu chưa trả lời. RikiPath sẽ chấm điểm và hoàn tất lượt thi.'**
  String get submitMockMessage;

  /// No description provided for @submitAction.
  ///
  /// In vi, this message translates to:
  /// **'Nộp bài'**
  String get submitAction;

  /// No description provided for @mockStarting.
  ///
  /// In vi, this message translates to:
  /// **'Đang bắt đầu...'**
  String get mockStarting;

  /// No description provided for @mockSubmitting.
  ///
  /// In vi, this message translates to:
  /// **'Đang nộp bài...'**
  String get mockSubmitting;

  /// No description provided for @mockMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian: {minutes} phút'**
  String mockMinutes(int minutes);

  /// No description provided for @mockQuestionCount.
  ///
  /// In vi, this message translates to:
  /// **'Số câu: {count}'**
  String mockQuestionCount(int count);

  /// No description provided for @mockLocalScoringNotice.
  ///
  /// In vi, this message translates to:
  /// **'Đề luyện tập được chấm trên thiết bị và không phải kết quả JLPT chính thức.'**
  String get mockLocalScoringNotice;

  /// No description provided for @mockBackendScoringNotice.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian và điểm số được xác định bởi hệ thống RikiPath.'**
  String get mockBackendScoringNotice;

  /// No description provided for @mockMediaAvailable.
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi này có nội dung media từ đề thi.'**
  String get mockMediaAvailable;

  /// No description provided for @mockActionFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể hoàn tất thao tác'**
  String get mockActionFailed;

  /// No description provided for @mockExpired.
  ///
  /// In vi, this message translates to:
  /// **'Lượt thi đã hết thời gian theo đồng hồ của hệ thống.'**
  String get mockExpired;

  /// No description provided for @mockAlreadyCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Lượt thi này đã được nộp trước đó.'**
  String get mockAlreadyCompleted;

  /// No description provided for @mockNetworkUncertain.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối bị gián đoạn nên chưa thể xác nhận trạng thái nộp bài. Hãy thử tải lại kết quả.'**
  String get mockNetworkUncertain;

  /// No description provided for @mockAttemptConflict.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu lượt thi không còn hợp lệ. Hãy quay lại và bắt đầu một lượt mới.'**
  String get mockAttemptConflict;

  /// No description provided for @mockValidationFailed.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống không chấp nhận dữ liệu bài làm. Vui lòng kiểm tra và thử lại.'**
  String get mockValidationFailed;

  /// No description provided for @mockSubmitFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi khi xử lý lượt thi. Vui lòng thử lại.'**
  String get mockSubmitFailed;

  /// No description provided for @startMockTest.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu làm bài'**
  String get startMockTest;

  /// No description provided for @questionProgress.
  ///
  /// In vi, this message translates to:
  /// **'Câu {current} / {total}'**
  String questionProgress(int current, int total);

  /// No description provided for @previousQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Câu trước'**
  String get previousQuestion;

  /// No description provided for @nextQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Câu tiếp'**
  String get nextQuestion;

  /// No description provided for @mockResultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả thi thử'**
  String get mockResultTitle;

  /// No description provided for @mockResultUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có kết quả cho đề thi này.'**
  String get mockResultUnavailable;

  /// No description provided for @mockCorrectCount.
  ///
  /// In vi, this message translates to:
  /// **'Đúng {correct} / {total} câu'**
  String mockCorrectCount(int correct, int total);

  /// No description provided for @mockLocalResultNotice.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả này dùng để luyện tập và không phải điểm JLPT chính thức.'**
  String get mockLocalResultNotice;

  /// No description provided for @mockBackendResultNotice.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả này được chấm và trả về từ hệ thống RikiPath.'**
  String get mockBackendResultNotice;

  /// No description provided for @sectionBreakdown.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả theo phần'**
  String get sectionBreakdown;

  /// No description provided for @mockSectionResult.
  ///
  /// In vi, this message translates to:
  /// **'{correct}/{total} đúng • {percentage}%'**
  String mockSectionResult(int correct, int total, int percentage);

  /// No description provided for @detailedReview.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết đáp án'**
  String get detailedReview;

  /// No description provided for @retakeMockTest.
  ///
  /// In vi, this message translates to:
  /// **'Làm lại đề'**
  String get retakeMockTest;

  /// No description provided for @questionNumber.
  ///
  /// In vi, this message translates to:
  /// **'Câu {number}'**
  String questionNumber(int number);

  /// No description provided for @selectedAnswer.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chọn: {answer}'**
  String selectedAnswer(String answer);

  /// No description provided for @correctAnswer.
  ///
  /// In vi, this message translates to:
  /// **'Đáp án đúng: {answer}'**
  String correctAnswer(String answer);

  /// No description provided for @notAnswered.
  ///
  /// In vi, this message translates to:
  /// **'Chưa trả lời'**
  String get notAnswered;

  /// No description provided for @mockAnswerUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Không có dữ liệu'**
  String get mockAnswerUnavailable;

  /// No description provided for @practiceLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath đang chuẩn bị nội dung luyện tập...'**
  String get practiceLoadingTitle;

  /// No description provided for @practiceJourneyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Luyện tập theo nhịp của bạn'**
  String get practiceJourneyTitle;

  /// No description provided for @practiceJourneySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Thử sức với đề thi JLPT và theo dõi kết quả.'**
  String get practiceJourneySubtitle;

  /// No description provided for @mockSummary.
  ///
  /// In vi, this message translates to:
  /// **'{level} • {minutes} phút • {count} câu'**
  String mockSummary(String level, int minutes, int count);

  /// No description provided for @mockInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang làm {answered}/{total} câu'**
  String mockInProgress(int answered, int total);

  /// No description provided for @mockCompletedStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn thành • {percentage}%'**
  String mockCompletedStatus(int percentage);

  /// No description provided for @additionalPractice.
  ///
  /// In vi, this message translates to:
  /// **'Luyện tập bổ sung'**
  String get additionalPractice;

  /// No description provided for @aiWritingPractice.
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết bài'**
  String get aiWritingPractice;

  /// No description provided for @practiceAnswerLabel.
  ///
  /// In vi, this message translates to:
  /// **'Câu trả lời luyện tập'**
  String get practiceAnswerLabel;

  /// No description provided for @gradePractice.
  ///
  /// In vi, this message translates to:
  /// **'Chấm bài luyện tập'**
  String get gradePractice;

  /// No description provided for @gradingPractice.
  ///
  /// In vi, this message translates to:
  /// **'Đang chấm...'**
  String get gradingPractice;

  /// No description provided for @aiGradingResult.
  ///
  /// In vi, this message translates to:
  /// **'Điểm {score}/100 • {feedback}'**
  String aiGradingResult(int score, String feedback);

  /// No description provided for @mentorConsultation.
  ///
  /// In vi, this message translates to:
  /// **'Tư vấn 1-1'**
  String get mentorConsultation;

  /// No description provided for @openDemoBooking.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước lịch học'**
  String get openDemoBooking;

  /// No description provided for @confirmDemoBooking.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận xem trước'**
  String get confirmDemoBooking;

  /// No description provided for @demoBookingConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã hoàn tất phần xem trước lịch học.'**
  String get demoBookingConfirmed;

  /// No description provided for @practiceLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải nội dung luyện tập'**
  String get practiceLoadFailed;

  /// No description provided for @learningAnalyticsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ học tập'**
  String get learningAnalyticsTitle;

  /// No description provided for @analyticsLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath đang tổng hợp tiến độ của bạn...'**
  String get analyticsLoadingTitle;

  /// No description provided for @analyticsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu học tập để hiển thị.'**
  String get analyticsEmpty;

  /// No description provided for @studyStreakLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chuỗi ngày học'**
  String get studyStreakLabel;

  /// No description provided for @streakDaysValue.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày'**
  String streakDaysValue(int days);

  /// No description provided for @completedLessonsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bài đã học'**
  String get completedLessonsLabel;

  /// No description provided for @weeklyActivityNoDailyData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có chi tiết học từng ngày'**
  String get weeklyActivityNoDailyData;

  /// No description provided for @analyticsPercentComplete.
  ///
  /// In vi, this message translates to:
  /// **'{percent}% hoàn thành'**
  String analyticsPercentComplete(int percent);

  /// No description provided for @analyticsRemainingLessons.
  ///
  /// In vi, this message translates to:
  /// **'Còn {remaining} bài chưa hoàn thành'**
  String analyticsRemainingLessons(int remaining);

  /// No description provided for @analyticsNoLessons.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bài học trong lộ trình'**
  String get analyticsNoLessons;

  /// No description provided for @analyticsInvalidProgress.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu tiến độ cần được kiểm tra'**
  String get analyticsInvalidProgress;

  /// No description provided for @analyticsCompletedLessons.
  ///
  /// In vi, this message translates to:
  /// **'{completed} / {total} bài'**
  String analyticsCompletedLessons(int completed, int total);

  /// No description provided for @skillBreakdown.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ theo kỹ năng'**
  String get skillBreakdown;

  /// No description provided for @analyticsSkillsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu kỹ năng.'**
  String get analyticsSkillsEmpty;

  /// No description provided for @analyticsSectionUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Phần dữ liệu này tạm thời chưa tải được.'**
  String get analyticsSectionUnavailable;

  /// No description provided for @analyticsLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải tiến độ học tập'**
  String get analyticsLoadFailed;

  /// No description provided for @markAllNotificationsRead.
  ///
  /// In vi, this message translates to:
  /// **'Đọc tất cả'**
  String get markAllNotificationsRead;

  /// No description provided for @notificationsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo trong ứng dụng.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải thông báo'**
  String get notificationsLoadFailed;

  /// No description provided for @notebookEntryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ đã lưu'**
  String get notebookEntryTitle;

  /// No description provided for @notebookEntryUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Mục đã lưu này không còn khả dụng.'**
  String get notebookEntryUnavailable;

  /// No description provided for @homeChooseJlptTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn mục tiêu JLPT để bắt đầu'**
  String get homeChooseJlptTitle;

  /// No description provided for @homeChooseJlptDescription.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath sẽ chuẩn bị lộ trình phù hợp sau khi bạn chọn N5, N4 hoặc N3.'**
  String get homeChooseJlptDescription;

  /// No description provided for @homeChooseJlptAction.
  ///
  /// In vi, this message translates to:
  /// **'Chọn mục tiêu'**
  String get homeChooseJlptAction;

  /// No description provided for @homeContinueLearningTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục học'**
  String get homeContinueLearningTitle;

  /// No description provided for @homeCurrentLessonMeta.
  ///
  /// In vi, this message translates to:
  /// **'Bài {lesson} • {minutes} phút'**
  String homeCurrentLessonMeta(int lesson, int minutes);

  /// No description provided for @homeRoadmapProgressTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ lộ trình'**
  String get homeRoadmapProgressTitle;

  /// No description provided for @homeRoadmapProgressDescription.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ bài học được lưu trên thiết bị này.'**
  String get homeRoadmapProgressDescription;

  /// No description provided for @homeRoadmapProgressValue.
  ///
  /// In vi, this message translates to:
  /// **'{completed}/{total} bài • {percentage}%'**
  String homeRoadmapProgressValue(int completed, int total, int percentage);

  /// No description provided for @homeLiveProgressTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thống kê học tập'**
  String get homeLiveProgressTitle;

  /// No description provided for @homeLiveProgressDescription.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu tổng hợp từ tài khoản RikiPath của bạn.'**
  String get homeLiveProgressDescription;

  /// No description provided for @homeViewProgress.
  ///
  /// In vi, this message translates to:
  /// **'Xem tiến độ'**
  String get homeViewProgress;

  /// No description provided for @homeAnalyticsUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Thống kê trực tuyến tạm thời chưa tải được.'**
  String get homeAnalyticsUnavailable;

  /// No description provided for @homeReviewDescription.
  ///
  /// In vi, this message translates to:
  /// **'Ôn lại kiến thức theo nhịp học của bạn.'**
  String get homeReviewDescription;

  /// No description provided for @homeResumeReview.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục ôn tập'**
  String get homeResumeReview;

  /// No description provided for @homeReviewNow.
  ///
  /// In vi, this message translates to:
  /// **'Ôn tập ngay'**
  String get homeReviewNow;

  /// No description provided for @homePracticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Luyện đề'**
  String get homePracticeTitle;

  /// No description provided for @homeStartPractice.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu luyện tập'**
  String get homeStartPractice;

  /// No description provided for @homeResumeMock.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục đề thi thử'**
  String get homeResumeMock;

  /// No description provided for @homeResumeMockDescription.
  ///
  /// In vi, this message translates to:
  /// **'Bài làm trên thiết bị vẫn đang được lưu.'**
  String get homeResumeMockDescription;

  /// No description provided for @homeRecentMockResult.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả gần đây'**
  String get homeRecentMockResult;

  /// No description provided for @homeRecentMockScore.
  ///
  /// In vi, this message translates to:
  /// **'Đúng {score}/{total} câu • {percentage}%'**
  String homeRecentMockScore(int score, int total, int percentage);

  /// No description provided for @homeViewResult.
  ///
  /// In vi, this message translates to:
  /// **'Xem kết quả'**
  String get homeViewResult;

  /// No description provided for @homeNotebookShortcutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ từ cá nhân'**
  String get homeNotebookShortcutTitle;

  /// No description provided for @homeNotebookShortcutDescription.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại từ vựng và nội dung bạn đã lưu.'**
  String get homeNotebookShortcutDescription;

  /// No description provided for @homeSectionUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Phần này tạm thời chưa tải được.'**
  String get homeSectionUnavailable;

  /// No description provided for @homeRefreshSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Làm mới thống kê và thông báo'**
  String get homeRefreshSemantics;

  /// No description provided for @homeAlphabetShortcutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảng chữ cái'**
  String get homeAlphabetShortcutTitle;

  /// No description provided for @homeAlphabetShortcutSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hiragana • Katakana'**
  String get homeAlphabetShortcutSubtitle;

  /// No description provided for @homeGrammarShortcutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngữ pháp'**
  String get homeGrammarShortcutTitle;

  /// No description provided for @homeGrammarShortcutSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ cơ bản đến nâng cao'**
  String get homeGrammarShortcutSubtitle;

  /// No description provided for @homeLearningCategories.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục học tập'**
  String get homeLearningCategories;

  /// No description provided for @homeQuickStudy.
  ///
  /// In vi, this message translates to:
  /// **'Học tập'**
  String get homeQuickStudy;

  /// No description provided for @homeQuickVocabulary.
  ///
  /// In vi, this message translates to:
  /// **'Từ vựng'**
  String get homeQuickVocabulary;

  /// No description provided for @homeQuickGrammar.
  ///
  /// In vi, this message translates to:
  /// **'Ngữ pháp'**
  String get homeQuickGrammar;

  /// No description provided for @homeQuickListening.
  ///
  /// In vi, this message translates to:
  /// **'Luyện nghe'**
  String get homeQuickListening;

  /// No description provided for @homeDailyMotivation.
  ///
  /// In vi, this message translates to:
  /// **'Học mỗi ngày'**
  String get homeDailyMotivation;

  /// No description provided for @homeDailyMotivationSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi ngày một chút, chạm mục tiêu JLPT.'**
  String get homeDailyMotivationSubtitle;

  /// No description provided for @homeTargetGoalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu JLPT'**
  String get homeTargetGoalTitle;

  /// No description provided for @commonErrorNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đang tạm thời không thể kết nối.'**
  String get commonErrorNetwork;

  /// No description provided for @commonErrorNoInternet.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng kiểm tra kết nối Internet.'**
  String get commonErrorNoInternet;

  /// No description provided for @commonErrorServerUnreachable.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đang tạm thời không thể kết nối.'**
  String get commonErrorServerUnreachable;

  /// No description provided for @commonErrorTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối quá thời gian, vui lòng thử lại.'**
  String get commonErrorTimeout;

  /// No description provided for @commonErrorUnauthorized.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'**
  String get commonErrorUnauthorized;

  /// No description provided for @commonErrorForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền thực hiện thao tác này.'**
  String get commonErrorForbidden;

  /// No description provided for @commonErrorNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung này không còn khả dụng.'**
  String get commonErrorNotFound;

  /// No description provided for @commonErrorConflict.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã thay đổi. Vui lòng tải lại và thử lại.'**
  String get commonErrorConflict;

  /// No description provided for @commonErrorValidation.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chưa hợp lệ. Vui lòng kiểm tra lại.'**
  String get commonErrorValidation;

  /// No description provided for @commonErrorServer.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath đang gặp sự cố. Vui lòng thử lại sau.'**
  String get commonErrorServer;

  /// No description provided for @commonErrorUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể hoàn tất thao tác. Vui lòng thử lại.'**
  String get commonErrorUnknown;

  /// No description provided for @notificationsUpdateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể cập nhật thông báo'**
  String get notificationsUpdateFailed;

  /// No description provided for @notificationsCountUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Số thông báo chưa đọc tạm thời chưa cập nhật.'**
  String get notificationsCountUnavailable;

  /// No description provided for @analyticsSkillScore.
  ///
  /// In vi, this message translates to:
  /// **'{score}% • {attempts} lượt'**
  String analyticsSkillScore(String score, int attempts);

  /// No description provided for @learnerMentorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tư vấn 1-1'**
  String get learnerMentorTitle;

  /// No description provided for @learnerMentorSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn gói và khung giờ phù hợp với hành trình học của bạn.'**
  String get learnerMentorSubtitle;

  /// No description provided for @learnerMentorExplore.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá'**
  String get learnerMentorExplore;

  /// No description provided for @learnerMentorPlansTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gói tư vấn'**
  String get learnerMentorPlansTitle;

  /// No description provided for @learnerMentorPlansEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa có gói tư vấn khả dụng.'**
  String get learnerMentorPlansEmpty;

  /// No description provided for @learnerMentorPlansError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải các gói tư vấn.'**
  String get learnerMentorPlansError;

  /// No description provided for @learnerMentorMyMeetings.
  ///
  /// In vi, this message translates to:
  /// **'Lịch tư vấn của tôi'**
  String get learnerMentorMyMeetings;

  /// No description provided for @learnerMentorPlanDuration.
  ///
  /// In vi, this message translates to:
  /// **'Hiệu lực {days} ngày'**
  String learnerMentorPlanDuration(int days);

  /// No description provided for @learnerMentorPlanSessions.
  ///
  /// In vi, this message translates to:
  /// **'{count} vé tư vấn'**
  String learnerMentorPlanSessions(int count);

  /// No description provided for @learnerMentorChoosePlan.
  ///
  /// In vi, this message translates to:
  /// **'Chọn gói'**
  String get learnerMentorChoosePlan;

  /// No description provided for @learnerMentorAvailabilityTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn lịch tư vấn'**
  String get learnerMentorAvailabilityTitle;

  /// No description provided for @learnerMentorAvailabilitySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Các khung giờ trống trong 30 ngày tới.'**
  String get learnerMentorAvailabilitySubtitle;

  /// No description provided for @learnerMentorAvailabilityEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có khung giờ trống trong ngày đã chọn.'**
  String get learnerMentorAvailabilityEmpty;

  /// No description provided for @learnerMentorAvailabilityError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải lịch trống của cố vấn.'**
  String get learnerMentorAvailabilityError;

  /// No description provided for @mentorFinderTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tìm lịch tư vấn'**
  String get mentorFinderTitle;

  /// No description provided for @mentorFinderChooseDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày phù hợp với bạn'**
  String get mentorFinderChooseDate;

  /// No description provided for @mentorFinderPickDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày trên lịch'**
  String get mentorFinderPickDate;

  /// No description provided for @mentorFinderJlptLevel.
  ///
  /// In vi, this message translates to:
  /// **'Trình độ JLPT'**
  String get mentorFinderJlptLevel;

  /// No description provided for @mentorFinderChooseLevel.
  ///
  /// In vi, this message translates to:
  /// **'Chọn trình độ JLPT để xem lịch phù hợp.'**
  String get mentorFinderChooseLevel;

  /// No description provided for @mentorFinderNoSlotsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch tư vấn phù hợp'**
  String get mentorFinderNoSlotsTitle;

  /// No description provided for @mentorFinderNoSlotsDescription.
  ///
  /// In vi, this message translates to:
  /// **'Hãy thử chọn ngày khác hoặc thay đổi bộ lọc.'**
  String get mentorFinderNoSlotsDescription;

  /// No description provided for @mentorFinderChooseAnotherDate.
  ///
  /// In vi, this message translates to:
  /// **'Xem ngày khác'**
  String get mentorFinderChooseAnotherDate;

  /// No description provided for @mentorFinderViewMyBookings.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch của tôi'**
  String get mentorFinderViewMyBookings;

  /// No description provided for @mentorFinderBackToCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại Lịch học'**
  String get mentorFinderBackToCalendar;

  /// No description provided for @mentorFinderAvailableSlots.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ còn trống · 90 phút'**
  String get mentorFinderAvailableSlots;

  /// No description provided for @mentorFinderCreditError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được số lượt tư vấn. Vui lòng thử lại.'**
  String get mentorFinderCreditError;

  /// No description provided for @mentorFinderAvailableTickets.
  ///
  /// In vi, this message translates to:
  /// **'{count} lượt JLPT {level} khả dụng'**
  String mentorFinderAvailableTickets(int count, String level);

  /// No description provided for @mentorFinderNeedCredit.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần có lượt tư vấn JLPT {level} để đặt lịch này.'**
  String mentorFinderNeedCredit(String level);

  /// No description provided for @mentorFinderChooseSlot.
  ///
  /// In vi, this message translates to:
  /// **'Chọn khung giờ'**
  String get mentorFinderChooseSlot;

  /// No description provided for @mentorFinderReviewBooking.
  ///
  /// In vi, this message translates to:
  /// **'Xem và xác nhận đặt lịch'**
  String get mentorFinderReviewBooking;

  /// No description provided for @mentorFinderChoosePlan.
  ///
  /// In vi, this message translates to:
  /// **'Chọn gói tư vấn'**
  String get mentorFinderChoosePlan;

  /// No description provided for @mentorFinderNoPlans.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có gói tư vấn phù hợp. Vui lòng tải lại danh sách gói.'**
  String get mentorFinderNoPlans;

  /// No description provided for @mentorFinderPlansError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được các gói tư vấn. Vui lòng thử lại.'**
  String get mentorFinderPlansError;

  /// No description provided for @mentorFinderPlanSummary.
  ///
  /// In vi, this message translates to:
  /// **'{count} lượt · {days} ngày'**
  String mentorFinderPlanSummary(int count, int days);

  /// No description provided for @mentorFinderTimeAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả giờ'**
  String get mentorFinderTimeAll;

  /// No description provided for @mentorFinderTimeMorning.
  ///
  /// In vi, this message translates to:
  /// **'Buổi sáng'**
  String get mentorFinderTimeMorning;

  /// No description provided for @mentorFinderTimeAfternoon.
  ///
  /// In vi, this message translates to:
  /// **'Buổi chiều'**
  String get mentorFinderTimeAfternoon;

  /// No description provided for @mentorFinderTimeEvening.
  ///
  /// In vi, this message translates to:
  /// **'Buổi tối'**
  String get mentorFinderTimeEvening;

  /// No description provided for @learnerMentorSlotTime.
  ///
  /// In vi, this message translates to:
  /// **'{start} – {end}'**
  String learnerMentorSlotTime(String start, String end);

  /// No description provided for @learnerMentorSelectSlot.
  ///
  /// In vi, this message translates to:
  /// **'Chọn khung giờ'**
  String get learnerMentorSelectSlot;

  /// No description provided for @learnerMentorPurchase.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục thanh toán'**
  String get learnerMentorPurchase;

  /// No description provided for @learnerMentorPurchaseBlockedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lịch đang tạm khóa'**
  String get learnerMentorPurchaseBlockedTitle;

  /// No description provided for @learnerMentorPurchaseBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn có thể xem gói và khung giờ trống. Tính năng thanh toán sẽ mở khi việc đặt lịch được bảo đảm an toàn.'**
  String get learnerMentorPurchaseBlocked;

  /// No description provided for @learnerMentorBookingsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có lịch tư vấn nào.'**
  String get learnerMentorBookingsEmpty;

  /// No description provided for @learnerMentorBookingsError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải lịch tư vấn của bạn.'**
  String get learnerMentorBookingsError;

  /// No description provided for @learnerMentorMeetingDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết buổi tư vấn'**
  String get learnerMentorMeetingDetailTitle;

  /// No description provided for @learnerMentorMeetingNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy buổi tư vấn này.'**
  String get learnerMentorMeetingNotFound;

  /// No description provided for @learnerMentorMentorLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cố vấn'**
  String get learnerMentorMentorLabel;

  /// No description provided for @learnerMentorPaymentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán'**
  String get learnerMentorPaymentLabel;

  /// No description provided for @learnerMentorJoin.
  ///
  /// In vi, this message translates to:
  /// **'Vào phòng tư vấn'**
  String get learnerMentorJoin;

  /// No description provided for @learnerMentorJoinUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Phòng tư vấn chưa sẵn sàng hoặc liên kết không an toàn.'**
  String get learnerMentorJoinUnavailable;

  /// No description provided for @learnerMentorPurchaseStatus.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái gói tư vấn'**
  String get learnerMentorPurchaseStatus;

  /// No description provided for @learnerMentorPurchaseStatusError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải trạng thái thanh toán.'**
  String get learnerMentorPurchaseStatusError;

  /// No description provided for @learnerMentorPaymentPending.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ thanh toán'**
  String get learnerMentorPaymentPending;

  /// No description provided for @learnerMentorPaymentPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã thanh toán'**
  String get learnerMentorPaymentPaid;

  /// No description provided for @learnerMentorPaymentFailed.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán thất bại'**
  String get learnerMentorPaymentFailed;

  /// No description provided for @learnerMentorPaymentRefunded.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tiền'**
  String get learnerMentorPaymentRefunded;

  /// No description provided for @learnerMentorPaymentUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác định'**
  String get learnerMentorPaymentUnknown;

  /// No description provided for @learnerMentorSessionsUsage.
  ///
  /// In vi, this message translates to:
  /// **'Đã dùng {used}/{included} vé tư vấn'**
  String learnerMentorSessionsUsage(int used, int included);

  /// No description provided for @learnerMentorRefreshStatus.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lại trạng thái'**
  String get learnerMentorRefreshStatus;

  /// No description provided for @learnerMentorStatusPolling.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath đang kiểm tra trạng thái thanh toán. Việc quay lại ứng dụng không có nghĩa là thanh toán đã thành công.'**
  String get learnerMentorStatusPolling;

  /// No description provided for @learnerMentorUnknownMentor.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác định cố vấn'**
  String get learnerMentorUnknownMentor;

  /// No description provided for @learnerMentorCheckoutExpired.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết thanh toán đã hết hạn'**
  String get learnerMentorCheckoutExpired;

  /// No description provided for @learnerMentorBookingReadOnly.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin lịch tư vấn được cập nhật từ RikiPath.'**
  String get learnerMentorBookingReadOnly;

  /// No description provided for @learnerMentorConfirmBookingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đặt lịch tư vấn 1-1'**
  String get learnerMentorConfirmBookingTitle;

  /// No description provided for @learnerMentorConfirmPackage.
  ///
  /// In vi, this message translates to:
  /// **'Gói tư vấn'**
  String get learnerMentorConfirmPackage;

  /// No description provided for @learnerMentorConfirmMentor.
  ///
  /// In vi, this message translates to:
  /// **'Cố vấn hỗ trợ'**
  String get learnerMentorConfirmMentor;

  /// No description provided for @learnerMentorConfirmTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian tư vấn dự kiến'**
  String get learnerMentorConfirmTime;

  /// No description provided for @learnerMentorConfirmPrice.
  ///
  /// In vi, this message translates to:
  /// **'Giá gói tư vấn'**
  String get learnerMentorConfirmPrice;

  /// No description provided for @learnerMentorConfirmNote.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ đã chọn sẽ được xác nhận sau khi hoàn tất thanh toán.'**
  String get learnerMentorConfirmNote;

  /// No description provided for @learnerMentorPayWithPayOs.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục thanh toán'**
  String get learnerMentorPayWithPayOs;

  /// No description provided for @learnerMentorOpenPayOs.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục thanh toán'**
  String get learnerMentorOpenPayOs;

  /// No description provided for @learnerMentorBookingSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lịch thành công!'**
  String get learnerMentorBookingSuccess;

  /// No description provided for @learnerMentorBookingSuccessDesc.
  ///
  /// In vi, this message translates to:
  /// **'Buổi tư vấn 1-1 với cố vấn đã được đặt thành công.'**
  String get learnerMentorBookingSuccessDesc;

  /// No description provided for @learnerMentorSlotConflict.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ này vừa có người đặt. Vé tư vấn của bạn vẫn được bảo lưu; vui lòng chọn khung giờ khác.'**
  String get learnerMentorSlotConflict;

  /// No description provided for @learnerMentorChooseAnotherSlot.
  ///
  /// In vi, this message translates to:
  /// **'Chọn khung giờ khác'**
  String get learnerMentorChooseAnotherSlot;

  /// No description provided for @learnerMentorViewBookingDetail.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết buổi tư vấn'**
  String get learnerMentorViewBookingDetail;

  /// No description provided for @learnerMentorBookNow.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lịch ngay'**
  String get learnerMentorBookNow;

  /// No description provided for @learnerMentorIncludedSession.
  ///
  /// In vi, this message translates to:
  /// **'Dùng 1 vé tư vấn trong gói'**
  String get learnerMentorIncludedSession;

  /// No description provided for @learnerMentorConfirmBooking.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đặt lịch'**
  String get learnerMentorConfirmBooking;

  /// No description provided for @learnerMentorSelectedSlot.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ đã chọn'**
  String get learnerMentorSelectedSlot;

  /// No description provided for @learnerMentorPleaseSelectSlot.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn khung giờ tư vấn'**
  String get learnerMentorPleaseSelectSlot;

  /// No description provided for @practiceSpeechTitle.
  ///
  /// In vi, this message translates to:
  /// **'Luyện nói tiếng Nhật'**
  String get practiceSpeechTitle;

  /// No description provided for @practiceSpeechDescription.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển giọng nói tiếng Nhật thành văn bản để luyện đọc.'**
  String get practiceSpeechDescription;

  /// No description provided for @practiceSpeechStatus.
  ///
  /// In vi, this message translates to:
  /// **'Nhận dạng trực tiếp'**
  String get practiceSpeechStatus;

  /// No description provided for @practiceTextScanTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quét văn bản tiếng Nhật'**
  String get practiceTextScanTitle;

  /// No description provided for @practiceTextScanDescription.
  ///
  /// In vi, this message translates to:
  /// **'Quét bài viết từ hình ảnh để chỉnh sửa.'**
  String get practiceTextScanDescription;

  /// No description provided for @practiceTextScanStatus.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh → Văn bản'**
  String get practiceTextScanStatus;

  /// No description provided for @speechPracticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Luyện nói'**
  String get speechPracticeTitle;

  /// No description provided for @speechPracticeHeading.
  ///
  /// In vi, this message translates to:
  /// **'Biến giọng nói thành văn bản'**
  String get speechPracticeHeading;

  /// No description provided for @speechPracticeSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đọc một câu tiếng Nhật thật tự nhiên. RikiPath sẽ hiển thị nội dung nhận dạng ngay khi bạn nói.'**
  String get speechPracticeSubtitle;

  /// No description provided for @speechSampleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Câu gợi ý'**
  String get speechSampleLabel;

  /// No description provided for @speechSampleSentence.
  ///
  /// In vi, this message translates to:
  /// **'日本語の話し方を練習しています。'**
  String get speechSampleSentence;

  /// No description provided for @speechTranscriptLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung nhận dạng'**
  String get speechTranscriptLabel;

  /// No description provided for @speechTranscriptEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Văn bản tiếng Nhật sẽ xuất hiện tại đây khi bạn bắt đầu nói.'**
  String get speechTranscriptEmpty;

  /// No description provided for @speechStart.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu nói'**
  String get speechStart;

  /// No description provided for @speechStop.
  ///
  /// In vi, this message translates to:
  /// **'Dừng ghi âm'**
  String get speechStop;

  /// No description provided for @speechConnecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuẩn bị micro...'**
  String get speechConnecting;

  /// No description provided for @speechRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get speechRetry;

  /// No description provided for @speechSpeakAgain.
  ///
  /// In vi, this message translates to:
  /// **'Luyện nói lại'**
  String get speechSpeakAgain;

  /// No description provided for @speechCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép văn bản'**
  String get speechCopy;

  /// No description provided for @speechClear.
  ///
  /// In vi, this message translates to:
  /// **'Xóa nội dung'**
  String get speechClear;

  /// No description provided for @speechCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép văn bản'**
  String get speechCopied;

  /// No description provided for @speechPermissionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần quyền sử dụng micro'**
  String get speechPermissionTitle;

  /// No description provided for @speechPermissionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy cho phép RikiPath sử dụng micro trong cài đặt thiết bị rồi thử lại.'**
  String get speechPermissionMessage;

  /// No description provided for @speechNetworkTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể kết nối'**
  String get speechNetworkTitle;

  /// No description provided for @speechNetworkMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra kết nối mạng rồi bắt đầu lại buổi luyện nói.'**
  String get speechNetworkMessage;

  /// No description provided for @speechProviderTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhận dạng giọng nói bị gián đoạn'**
  String get speechProviderTitle;

  /// No description provided for @speechProviderMessage.
  ///
  /// In vi, this message translates to:
  /// **'Dừng lại một chút rồi thử bắt đầu lại. Nội dung đã nhận dạng vẫn được giữ nguyên.'**
  String get speechProviderMessage;

  /// No description provided for @speechListeningTitle.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath đang lắng nghe'**
  String get speechListeningTitle;

  /// No description provided for @speechListeningMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nói rõ ràng và giữ thiết bị gần bạn.'**
  String get speechListeningMessage;

  /// No description provided for @speechReadyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Micro chỉ hoạt động khi bạn nhấn bắt đầu và sẽ dừng khi rời màn hình.'**
  String get speechReadyMessage;

  /// No description provided for @textScanTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quét văn bản'**
  String get textScanTitle;

  /// No description provided for @textScanHeading.
  ///
  /// In vi, this message translates to:
  /// **'Nhận dạng chữ viết tiếng Nhật'**
  String get textScanHeading;

  /// No description provided for @textScanSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh JPG, PNG hoặc WEBP rõ nét. Bạn có thể chỉnh sửa và sao chép kết quả ngay trên thiết bị.'**
  String get textScanSubtitle;

  /// No description provided for @textScanChooseImage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh từ thư viện'**
  String get textScanChooseImage;

  /// No description provided for @textScanSelecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở thư viện...'**
  String get textScanSelecting;

  /// No description provided for @textScanDropTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh bài viết tiếng Nhật'**
  String get textScanDropTitle;

  /// No description provided for @textScanRequirements.
  ///
  /// In vi, this message translates to:
  /// **'JPG, PNG hoặc WEBP • tối đa 10 MB'**
  String get textScanRequirements;

  /// No description provided for @textScanPrivacyNote.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh được gửi tới dịch vụ RikiPath để nhận dạng văn bản và không được hiển thị như một bài đã lưu.'**
  String get textScanPrivacyNote;

  /// No description provided for @textScanAction.
  ///
  /// In vi, this message translates to:
  /// **'Quét văn bản'**
  String get textScanAction;

  /// No description provided for @textScanScanning.
  ///
  /// In vi, this message translates to:
  /// **'Đang nhận dạng...'**
  String get textScanScanning;

  /// No description provided for @textScanChooseAnother.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh khác'**
  String get textScanChooseAnother;

  /// No description provided for @textScanClear.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ảnh và kết quả'**
  String get textScanClear;

  /// No description provided for @textScanResultLabel.
  ///
  /// In vi, this message translates to:
  /// **'Văn bản nhận dạng'**
  String get textScanResultLabel;

  /// No description provided for @textScanResultHint.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả nhận dạng sẽ xuất hiện tại đây.'**
  String get textScanResultHint;

  /// No description provided for @textScanLocalEditNote.
  ///
  /// In vi, this message translates to:
  /// **'Các chỉnh sửa trên màn hình này chưa được lưu vào lịch sử tài khoản.'**
  String get textScanLocalEditNote;

  /// No description provided for @textScanCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép kết quả'**
  String get textScanCopy;

  /// No description provided for @textScanCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép kết quả'**
  String get textScanCopied;

  /// No description provided for @textScanUnsupportedType.
  ///
  /// In vi, this message translates to:
  /// **'RikiPath chỉ hỗ trợ ảnh JPG, PNG hoặc WEBP.'**
  String get textScanUnsupportedType;

  /// No description provided for @textScanTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh vượt quá giới hạn 10 MB. Hãy chọn ảnh nhỏ hơn.'**
  String get textScanTooLarge;

  /// No description provided for @textScanPickerFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể mở thư viện ảnh'**
  String get textScanPickerFailedTitle;

  /// No description provided for @textScanPickerError.
  ///
  /// In vi, this message translates to:
  /// **'Hãy kiểm tra quyền truy cập ảnh rồi thử lại.'**
  String get textScanPickerError;

  /// No description provided for @textScanFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể quét ảnh'**
  String get textScanFailedTitle;

  /// No description provided for @textScanNetworkError.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra kết nối mạng rồi thử quét lại.'**
  String get textScanNetworkError;

  /// No description provided for @textScanProviderError.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ nhận dạng văn bản hiện chưa sẵn sàng. Ảnh của bạn vẫn được giữ để thử lại.'**
  String get textScanProviderError;

  /// No description provided for @textScanCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận dạng xong. Bạn có thể kiểm tra, chỉnh sửa hoặc sao chép văn bản.'**
  String get textScanCompleted;

  /// No description provided for @practiceStudioTitle.
  ///
  /// In vi, this message translates to:
  /// **'Studio Riki'**
  String get practiceStudioTitle;

  /// No description provided for @practiceStudioSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Luyện nói, luyện viết và khám phá tiếng Nhật bằng các công cụ tương tác.'**
  String get practiceStudioSubtitle;

  /// No description provided for @practiceWritingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết Kana & Kanji'**
  String get practiceWritingTitle;

  /// No description provided for @practiceWritingDescription.
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết nét và theo dõi tiến độ ôn tập.'**
  String get practiceWritingDescription;

  /// No description provided for @practiceWritingStatus.
  ///
  /// In vi, this message translates to:
  /// **'Nét chữ tương tác'**
  String get practiceWritingStatus;

  /// No description provided for @writingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết'**
  String get writingTitle;

  /// No description provided for @writingSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một ký tự rồi luyện theo đúng thứ tự và hướng nét.'**
  String get writingSubtitle;

  /// No description provided for @writingHiragana.
  ///
  /// In vi, this message translates to:
  /// **'Hiragana'**
  String get writingHiragana;

  /// No description provided for @writingKatakana.
  ///
  /// In vi, this message translates to:
  /// **'Katakana'**
  String get writingKatakana;

  /// No description provided for @writingKanji.
  ///
  /// In vi, this message translates to:
  /// **'Kanji'**
  String get writingKanji;

  /// No description provided for @writingDue.
  ///
  /// In vi, this message translates to:
  /// **'Đến hạn'**
  String get writingDue;

  /// No description provided for @writingAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get writingAll;

  /// No description provided for @writingQueueHint.
  ///
  /// In vi, this message translates to:
  /// **'Ký tự đến hạn được ưu tiên trước, sau đó là nội dung mới đã được duyệt.'**
  String get writingQueueHint;

  /// No description provided for @writingSelectCharacter.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ký tự để bắt đầu'**
  String get writingSelectCharacter;

  /// No description provided for @writingEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ký tự để luyện'**
  String get writingEmptyTitle;

  /// No description provided for @writingKanaEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa có ký tự {script} phù hợp cho tài khoản này.'**
  String writingKanaEmptyMessage(String script);

  /// No description provided for @writingKanjiEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay chưa có Kanji phù hợp trong danh sách này.'**
  String get writingKanjiEmptyMessage;

  /// No description provided for @writingLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải danh sách luyện viết'**
  String get writingLoadFailed;

  /// No description provided for @writingStrokeCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} nét'**
  String writingStrokeCount(int count);

  /// No description provided for @writingNewCharacter.
  ///
  /// In vi, this message translates to:
  /// **'Mới'**
  String get writingNewCharacter;

  /// No description provided for @writingReviewCharacter.
  ///
  /// In vi, this message translates to:
  /// **'Ôn lại'**
  String get writingReviewCharacter;

  /// No description provided for @writingLastScore.
  ///
  /// In vi, this message translates to:
  /// **'Điểm gần nhất {score}/100'**
  String writingLastScore(int score);

  /// No description provided for @writingMeaningUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật nghĩa'**
  String get writingMeaningUnavailable;

  /// No description provided for @writingTargetLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ký tự mục tiêu'**
  String get writingTargetLabel;

  /// No description provided for @writingOnReading.
  ///
  /// In vi, this message translates to:
  /// **'Âm On'**
  String get writingOnReading;

  /// No description provided for @writingKunReading.
  ///
  /// In vi, this message translates to:
  /// **'Âm Kun'**
  String get writingKunReading;

  /// No description provided for @writingReadingUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật'**
  String get writingReadingUnavailable;

  /// No description provided for @writingGuidedMode.
  ///
  /// In vi, this message translates to:
  /// **'Theo nét mẫu'**
  String get writingGuidedMode;

  /// No description provided for @writingFreeMode.
  ///
  /// In vi, this message translates to:
  /// **'Tự viết'**
  String get writingFreeMode;

  /// No description provided for @writingGuidedHint.
  ///
  /// In vi, this message translates to:
  /// **'Nét mờ sẽ hướng dẫn vị trí. Hãy viết đúng thứ tự và hướng nét.'**
  String get writingGuidedHint;

  /// No description provided for @writingFreeHint.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu được ẩn để bạn tự nhớ thứ tự và hướng nét.'**
  String get writingFreeHint;

  /// No description provided for @writingGestureHint.
  ///
  /// In vi, this message translates to:
  /// **'Vuốt trong khung để viết • Vuốt bên ngoài để cuộn'**
  String get writingGestureHint;

  /// No description provided for @writingShowStrokes.
  ///
  /// In vi, this message translates to:
  /// **'Xem nét mẫu'**
  String get writingShowStrokes;

  /// No description provided for @writingStart.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu viết'**
  String get writingStart;

  /// No description provided for @writingRewrite.
  ///
  /// In vi, this message translates to:
  /// **'Viết lại'**
  String get writingRewrite;

  /// No description provided for @writingNext.
  ///
  /// In vi, this message translates to:
  /// **'Ký tự tiếp theo'**
  String get writingNext;

  /// No description provided for @writingLoadingStrokeData.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuẩn bị dữ liệu nét chữ...'**
  String get writingLoadingStrokeData;

  /// No description provided for @writingStrokeDataFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được nét chữ'**
  String get writingStrokeDataFailedTitle;

  /// No description provided for @writingStrokeDataFailedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra kết nối rồi thử lại. Dữ liệu đã tải trước đó vẫn có thể dùng khi ngoại tuyến.'**
  String get writingStrokeDataFailedMessage;

  /// No description provided for @writingQuizInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang viết • hoàn thành từng nét theo thứ tự'**
  String get writingQuizInProgress;

  /// No description provided for @writingAnimationInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang trình diễn thứ tự nét...'**
  String get writingAnimationInProgress;

  /// No description provided for @writingCompleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành bài viết'**
  String get writingCompleteTitle;

  /// No description provided for @writingMistakeCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} nét sai'**
  String writingMistakeCount(int count);

  /// No description provided for @writingResultScore.
  ///
  /// In vi, this message translates to:
  /// **'Điểm {score}/100'**
  String writingResultScore(int score);

  /// No description provided for @writingSavingResult.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu tiến độ...'**
  String get writingSavingResult;

  /// No description provided for @writingResultSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu lịch ôn tiếp theo'**
  String get writingResultSaved;

  /// No description provided for @writingResultSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả vẫn được giữ trên thiết bị nhưng chưa lưu được lên RikiPath.'**
  String get writingResultSaveFailed;

  /// No description provided for @writingRetrySave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu lại'**
  String get writingRetrySave;

  /// No description provided for @writingProgress.
  ///
  /// In vi, this message translates to:
  /// **'{current}/{total}'**
  String writingProgress(int current, int total);

  /// No description provided for @meetingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phòng họp'**
  String get meetingTitle;

  /// No description provided for @meetingJoinTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tham gia cuộc họp'**
  String get meetingJoinTitle;

  /// No description provided for @meetingJoinAction.
  ///
  /// In vi, this message translates to:
  /// **'Tham gia cuộc họp'**
  String get meetingJoinAction;

  /// No description provided for @meetingContinueAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get meetingContinueAction;

  /// No description provided for @meetingLandingDescription.
  ///
  /// In vi, this message translates to:
  /// **'Tham gia bằng mã phòng hoặc liên kết RikiPath được chia sẻ với bạn.'**
  String get meetingLandingDescription;

  /// No description provided for @meetingJoinDescription.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã phòng hoặc dán liên kết RikiPath để tham gia.'**
  String get meetingJoinDescription;

  /// No description provided for @meetingLinkLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã phòng hoặc liên kết'**
  String get meetingLinkLabel;

  /// No description provided for @meetingLinkHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã phòng hoặc dán liên kết'**
  String get meetingLinkHint;

  /// No description provided for @meetingLinkRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mã phòng hoặc liên kết.'**
  String get meetingLinkRequired;

  /// No description provided for @meetingLinkInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Mã phòng không hợp lệ. Vui lòng kiểm tra lại.'**
  String get meetingLinkInvalid;

  /// No description provided for @meetingPasteAction.
  ///
  /// In vi, this message translates to:
  /// **'Dán'**
  String get meetingPasteAction;

  /// No description provided for @meetingRoomCodeHelper.
  ///
  /// In vi, this message translates to:
  /// **'Mã phòng nằm ở cuối liên kết cuộc họp.'**
  String get meetingRoomCodeHelper;

  /// No description provided for @meetingErrorRoomNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy phòng họp này. Vui lòng kiểm tra lại mã phòng.'**
  String get meetingErrorRoomNotFound;

  /// No description provided for @meetingErrorNotAuthorized.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của bạn không có quyền tham gia phòng họp này.'**
  String get meetingErrorNotAuthorized;

  /// No description provided for @meetingErrorAuthRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng đăng nhập để tham gia phòng họp.'**
  String get meetingErrorAuthRequired;

  /// No description provided for @meetingErrorNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối tới phòng họp. Vui lòng kiểm tra mạng và thử lại.'**
  String get meetingErrorNetwork;

  /// No description provided for @meetingAuthorizationNotice.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết không tự động cấp quyền truy cập. Phòng họp sẽ kiểm tra tài khoản và quyền tham gia của bạn.'**
  String get meetingAuthorizationNotice;

  /// No description provided for @meetingAuthRequiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để tham gia cuộc họp'**
  String get meetingAuthRequiredTitle;

  /// No description provided for @meetingAuthRequiredDescription.
  ///
  /// In vi, this message translates to:
  /// **'Mã phòng đã được giữ tạm thời trên thiết bị này. Sau khi đăng nhập, bạn sẽ tự động quay lại phòng họp.'**
  String get meetingAuthRequiredDescription;

  /// No description provided for @meetingReadyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng mở phòng họp'**
  String get meetingReadyTitle;

  /// No description provided for @meetingEnterRoom.
  ///
  /// In vi, this message translates to:
  /// **'Vào phòng họp'**
  String get meetingEnterRoom;

  /// No description provided for @meetingOpenFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể mở phòng họp'**
  String get meetingOpenFailedTitle;

  /// No description provided for @meetingOpenFailedDescription.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng kiểm tra trình duyệt và kết nối mạng rồi thử lại.'**
  String get meetingOpenFailedDescription;

  /// No description provided for @meetingDetailsAction.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết'**
  String get meetingDetailsAction;

  /// No description provided for @meetingNativeParticipantsCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} người tham gia'**
  String meetingNativeParticipantsCount(int count);

  /// No description provided for @meetingNativeConnecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối phòng họp...'**
  String get meetingNativeConnecting;

  /// No description provided for @meetingNativeJoining.
  ///
  /// In vi, this message translates to:
  /// **'Đang vào phòng...'**
  String get meetingNativeJoining;

  /// No description provided for @meetingNativeReconnecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối lại...'**
  String get meetingNativeReconnecting;

  /// No description provided for @meetingNativeFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối phòng họp'**
  String get meetingNativeFailedTitle;

  /// No description provided for @meetingNativeFailedDescription.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng kiểm tra kết nối và quyền tham gia phòng rồi thử lại.'**
  String get meetingNativeFailedDescription;

  /// No description provided for @meetingNativeRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get meetingNativeRetry;

  /// No description provided for @meetingNativeOpenWeb.
  ///
  /// In vi, this message translates to:
  /// **'Mở phiên bản web'**
  String get meetingNativeOpenWeb;

  /// No description provided for @meetingNativeMicrophone.
  ///
  /// In vi, this message translates to:
  /// **'Mic'**
  String get meetingNativeMicrophone;

  /// No description provided for @meetingNativeCamera.
  ///
  /// In vi, this message translates to:
  /// **'Camera'**
  String get meetingNativeCamera;

  /// No description provided for @meetingNativeSwitchCamera.
  ///
  /// In vi, this message translates to:
  /// **'Đổi camera'**
  String get meetingNativeSwitchCamera;

  /// No description provided for @meetingNativeRaiseHand.
  ///
  /// In vi, this message translates to:
  /// **'Giơ tay'**
  String get meetingNativeRaiseHand;

  /// No description provided for @meetingNativeLowerHand.
  ///
  /// In vi, this message translates to:
  /// **'Hạ tay'**
  String get meetingNativeLowerHand;

  /// No description provided for @meetingNativeChat.
  ///
  /// In vi, this message translates to:
  /// **'Trò chuyện'**
  String get meetingNativeChat;

  /// No description provided for @meetingNativeParticipants.
  ///
  /// In vi, this message translates to:
  /// **'Người tham gia'**
  String get meetingNativeParticipants;

  /// No description provided for @meetingNativeMoreActions.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn khác'**
  String get meetingNativeMoreActions;

  /// No description provided for @meetingNativeMinimize.
  ///
  /// In vi, this message translates to:
  /// **'Thu nhỏ'**
  String get meetingNativeMinimize;

  /// No description provided for @meetingNativeLeave.
  ///
  /// In vi, this message translates to:
  /// **'Rời phòng'**
  String get meetingNativeLeave;

  /// No description provided for @meetingNativeLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Rời cuộc họp?'**
  String get meetingNativeLeaveTitle;

  /// No description provided for @meetingNativeLeaveDescription.
  ///
  /// In vi, this message translates to:
  /// **'Camera và microphone sẽ được tắt khi bạn rời phòng.'**
  String get meetingNativeLeaveDescription;

  /// No description provided for @meetingNativeStay.
  ///
  /// In vi, this message translates to:
  /// **'Ở lại'**
  String get meetingNativeStay;

  /// No description provided for @meetingNativeNoParticipants.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ người khác tham gia'**
  String get meetingNativeNoParticipants;

  /// No description provided for @meetingNativeChatEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tin nhắn nào.'**
  String get meetingNativeChatEmpty;

  /// No description provided for @meetingNativeChatHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tin nhắn...'**
  String get meetingNativeChatHint;

  /// No description provided for @meetingNativeSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get meetingNativeSend;

  /// No description provided for @meetingNativeYou.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get meetingNativeYou;

  /// No description provided for @meetingNativeMentor.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên'**
  String get meetingNativeMentor;

  /// No description provided for @meetingNativeLearner.
  ///
  /// In vi, this message translates to:
  /// **'Học viên'**
  String get meetingNativeLearner;

  /// No description provided for @meetingNativePermissionDenied.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể tiếp tục nghe/xem. Hãy cấp quyền Camera và Microphone trong Cài đặt để phát hình và âm thanh.'**
  String get meetingNativePermissionDenied;

  /// No description provided for @meetingNativeCameraDenied.
  ///
  /// In vi, this message translates to:
  /// **'Camera chưa được cấp quyền. Bạn vẫn có thể tham gia bằng âm thanh.'**
  String get meetingNativeCameraDenied;

  /// No description provided for @meetingNativeMicrophoneDenied.
  ///
  /// In vi, this message translates to:
  /// **'Microphone chưa được cấp quyền. Bạn vẫn có thể tham gia ở chế độ nghe.'**
  String get meetingNativeMicrophoneDenied;

  /// No description provided for @meetingNativeMediaUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Không thể mở Camera hoặc Microphone. Bạn vẫn có thể xem và trò chuyện.'**
  String get meetingNativeMediaUnavailable;

  /// No description provided for @meetingNativeScreenShareDeferred.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ màn hình hiện dùng phiên bản web.'**
  String get meetingNativeScreenShareDeferred;

  /// No description provided for @homeMeetingFallbackTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phòng họp'**
  String get homeMeetingFallbackTitle;

  /// No description provided for @homeMeetingFallbackDescription.
  ///
  /// In vi, this message translates to:
  /// **'Tham gia bằng mã phòng hoặc liên kết.'**
  String get homeMeetingFallbackDescription;

  /// No description provided for @homeUpcomingMeetingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Buổi học sắp tới'**
  String get homeUpcomingMeetingTitle;

  /// No description provided for @homeMeetingSchedule.
  ///
  /// In vi, this message translates to:
  /// **'{date} • {time}'**
  String homeMeetingSchedule(String date, String time);

  /// No description provided for @placementTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá năng lực JLPT'**
  String get placementTitle;

  /// No description provided for @placementLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải thông tin bài kiểm tra năng lực...'**
  String get placementLoading;

  /// No description provided for @placementLoadErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải bài kiểm tra năng lực'**
  String get placementLoadErrorTitle;

  /// No description provided for @placementLoadErrorDescription.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng kiểm tra kết nối và thử lại.'**
  String get placementLoadErrorDescription;

  /// No description provided for @placementIntroTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra trình độ đầu vào'**
  String get placementIntroTitle;

  /// No description provided for @placementIntroDescription.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá nhanh năng lực từ N5 đến N3 để hệ thống đề xuất mục tiêu JLPT và mở khóa lộ trình học cá nhân hóa.'**
  String get placementIntroDescription;

  /// No description provided for @placementLatestScore.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả đánh giá gần nhất: {score}%'**
  String placementLatestScore(String score);

  /// No description provided for @placementLatestLevels.
  ///
  /// In vi, this message translates to:
  /// **'Trình độ hiện tại: {assessed} · Đề xuất mục tiêu: {recommended}'**
  String placementLatestLevels(String assessed, String recommended);

  /// No description provided for @placementStarting.
  ///
  /// In vi, this message translates to:
  /// **'Đang khởi tạo đề kiểm tra...'**
  String get placementStarting;

  /// No description provided for @placementRecoverResult.
  ///
  /// In vi, this message translates to:
  /// **'Thử khôi phục kết quả'**
  String get placementRecoverResult;

  /// No description provided for @placementRetake.
  ///
  /// In vi, this message translates to:
  /// **'Làm lại bài đánh giá'**
  String get placementRetake;

  /// No description provided for @placementStart.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu kiểm tra ngay'**
  String get placementStart;

  /// No description provided for @placementQuestionProgress.
  ///
  /// In vi, this message translates to:
  /// **'Câu {current}/{total} · Đã chọn {answered}/{total}'**
  String placementQuestionProgress(int current, int total, int answered);

  /// No description provided for @placementPreviousQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Câu trước'**
  String get placementPreviousQuestion;

  /// No description provided for @placementNextQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Câu tiếp theo'**
  String get placementNextQuestion;

  /// No description provided for @placementGrading.
  ///
  /// In vi, this message translates to:
  /// **'Đang chấm điểm...'**
  String get placementGrading;

  /// No description provided for @placementSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Nộp bài đánh giá'**
  String get placementSubmit;

  /// No description provided for @placementQuestionImageSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Hình minh họa cho câu hỏi'**
  String get placementQuestionImageSemantics;

  /// No description provided for @placementQuestionImageUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải hình ảnh câu hỏi.'**
  String get placementQuestionImageUnavailable;

  /// No description provided for @placementAudioUnavailableSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Âm thanh câu hỏi hiện không được hỗ trợ hoặc không khả dụng'**
  String get placementAudioUnavailableSemantics;

  /// No description provided for @placementAudioUnavailableDescription.
  ///
  /// In vi, this message translates to:
  /// **'Âm thanh của câu hỏi này chưa được hỗ trợ hoặc hiện không khả dụng.'**
  String get placementAudioUnavailableDescription;

  /// No description provided for @placementResultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả đánh giá năng lực'**
  String get placementResultTitle;

  /// No description provided for @placementResultScore.
  ///
  /// In vi, this message translates to:
  /// **'Điểm tổng: {score}% ({correct}/{total} câu đúng)'**
  String placementResultScore(String score, int correct, int total);

  /// No description provided for @placementAssessedLevel.
  ///
  /// In vi, this message translates to:
  /// **'Trình độ hiện tại'**
  String get placementAssessedLevel;

  /// No description provided for @placementRecommendedLevel.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu đề xuất'**
  String get placementRecommendedLevel;

  /// No description provided for @placementBreakdownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết theo cấp độ JLPT'**
  String get placementBreakdownTitle;

  /// No description provided for @placementApplyingGoal.
  ///
  /// In vi, this message translates to:
  /// **'Đang áp dụng mục tiêu JLPT...'**
  String get placementApplyingGoal;

  /// No description provided for @placementGeneratingPath.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo lộ trình học...'**
  String get placementGeneratingPath;

  /// No description provided for @placementRefreshingPath.
  ///
  /// In vi, this message translates to:
  /// **'Đang làm mới lộ trình...'**
  String get placementRefreshingPath;

  /// No description provided for @placementApplyGoalAndPath.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng JLPT {level} và tạo lộ trình'**
  String placementApplyGoalAndPath(String level);

  /// No description provided for @placementIssueValidation.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu bài kiểm tra chưa hợp lệ. Vui lòng kiểm tra lại.'**
  String get placementIssueValidation;

  /// No description provided for @placementIssueExpired.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian làm bài đã kết thúc. Vui lòng bắt đầu lượt đánh giá mới.'**
  String get placementIssueExpired;

  /// No description provided for @placementIssueBankNotReady.
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng câu hỏi N5–N3 chưa sẵn sàng. Vui lòng thử lại sau.'**
  String get placementIssueBankNotReady;

  /// No description provided for @placementIssueInvalidAnswer.
  ///
  /// In vi, this message translates to:
  /// **'Một đáp án không còn hợp lệ. Vui lòng kiểm tra lựa chọn và nộp lại.'**
  String get placementIssueInvalidAnswer;

  /// No description provided for @placementIssueNotCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Lượt đánh giá chưa hoàn tất. Vui lòng tiếp tục hoặc thử đồng bộ lại.'**
  String get placementIssueNotCompleted;

  /// No description provided for @placementIssueAlreadyCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Bài đánh giá này đã được nộp trước đó.'**
  String get placementIssueAlreadyCompleted;

  /// No description provided for @placementIssueConflict.
  ///
  /// In vi, this message translates to:
  /// **'Không thể đồng bộ bộ câu hỏi. Vui lòng bắt đầu lại.'**
  String get placementIssueConflict;

  /// No description provided for @placementIssueNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy lượt làm bài đánh giá.'**
  String get placementIssueNotFound;

  /// No description provided for @placementIssueNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối mạng không ổn định. Vui lòng thử lại.'**
  String get placementIssueNetwork;

  /// No description provided for @placementIssuePersistence.
  ///
  /// In vi, this message translates to:
  /// **'Không thể lưu tạm câu trả lời trên thiết bị. Vui lòng thử lại.'**
  String get placementIssuePersistence;

  /// No description provided for @placementIssueUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi khi xử lý bài đánh giá năng lực.'**
  String get placementIssueUnknown;

  /// No description provided for @onboardingPlacementTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ trình độ hiện tại?'**
  String get onboardingPlacementTitle;

  /// No description provided for @onboardingPlacementDescription.
  ///
  /// In vi, this message translates to:
  /// **'Làm bài kiểm tra đánh giá năng lực đầu vào để nhận đề xuất cấp độ JLPT phù hợp.'**
  String get onboardingPlacementDescription;

  /// No description provided for @onboardingPlacementAction.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra trình độ đầu vào'**
  String get onboardingPlacementAction;

  /// No description provided for @onboardingStartingLevel.
  ///
  /// In vi, this message translates to:
  /// **'Trình độ bắt đầu'**
  String get onboardingStartingLevel;

  /// No description provided for @onboardingSkipComplete.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ qua. Bạn vẫn có thể làm bài đánh giá sau trong Hồ sơ.'**
  String get onboardingSkipComplete;

  /// No description provided for @onboardingSkipRequired.
  ///
  /// In vi, this message translates to:
  /// **'Chọn làm bài đánh giá hoặc bỏ qua để tiếp tục.'**
  String get onboardingSkipRequired;

  /// No description provided for @onboardingSupportedLevels.
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình tự động hiện hỗ trợ N5–N3.'**
  String get onboardingSupportedLevels;

  /// No description provided for @pathAdjustTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh lộ trình'**
  String get pathAdjustTitle;

  /// No description provided for @pathAdjustIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chọn trình độ bắt đầu và mục tiêu mới. Xem trước trước khi thay đổi lộ trình đang học.'**
  String get pathAdjustIntro;

  /// No description provided for @pathStartingLevel.
  ///
  /// In vi, this message translates to:
  /// **'Trình độ bắt đầu'**
  String get pathStartingLevel;

  /// No description provided for @pathTargetLevel.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu JLPT'**
  String get pathTargetLevel;

  /// No description provided for @pathPreviewAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước lộ trình'**
  String get pathPreviewAction;

  /// No description provided for @pathPreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bản xem trước'**
  String get pathPreviewTitle;

  /// No description provided for @pathConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lộ trình mới'**
  String get pathConfirmAction;

  /// No description provided for @pathCancelPreviewAction.
  ///
  /// In vi, this message translates to:
  /// **'Hủy bản xem trước'**
  String get pathCancelPreviewAction;

  /// No description provided for @pathKeepsProgress.
  ///
  /// In vi, this message translates to:
  /// **'Bài đã hoàn thành, Sổ từ và lịch sử học vẫn được giữ nguyên khi đổi lộ trình.'**
  String get pathKeepsProgress;

  /// No description provided for @pathHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử lộ trình'**
  String get pathHistoryTitle;

  /// No description provided for @pathNoHistory.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lộ trình đã xác nhận.'**
  String get pathNoHistory;

  /// No description provided for @pathVersionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình #{version}'**
  String pathVersionLabel(int version);

  /// No description provided for @pathStatusActive.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng'**
  String get pathStatusActive;

  /// No description provided for @pathStatusSuperseded.
  ///
  /// In vi, this message translates to:
  /// **'Trước đây'**
  String get pathStatusSuperseded;

  /// No description provided for @pathPreviewError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xem trước lộ trình. Kiểm tra cấp độ và nội dung học rồi thử lại.'**
  String get pathPreviewError;

  /// No description provided for @pathConfirmError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xác nhận bản xem trước. Lộ trình hiện tại vẫn được giữ nguyên.'**
  String get pathConfirmError;

  /// No description provided for @pathCancelError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể hủy bản xem trước. Vui lòng thử lại.'**
  String get pathCancelError;

  /// No description provided for @pathChooseDifferentLevels.
  ///
  /// In vi, this message translates to:
  /// **'Chọn trình độ hoặc mục tiêu khác với lộ trình hiện tại.'**
  String get pathChooseDifferentLevels;

  /// No description provided for @pathInitialRequired.
  ///
  /// In vi, this message translates to:
  /// **'Hãy hoàn tất thiết lập ban đầu trước khi điều chỉnh lộ trình.'**
  String get pathInitialRequired;

  /// No description provided for @placementSectionBreakdownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả theo phần'**
  String get placementSectionBreakdownTitle;

  /// No description provided for @placementWrongQuestionsSummary.
  ///
  /// In vi, this message translates to:
  /// **'Câu cần ôn lại ({count}): {questions}'**
  String placementWrongQuestionsSummary(int count, String questions);

  /// No description provided for @learningPathPreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bản xem trước lộ trình học'**
  String get learningPathPreviewTitle;

  /// No description provided for @learningPathPreviewVersion.
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình mới #{version} sẽ chỉ thay thế lộ trình hiện tại sau khi bạn xác nhận. Lịch sử học tập vẫn được giữ nguyên.'**
  String learningPathPreviewVersion(int version);

  /// No description provided for @learningPathPreviewFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xem trước hoặc xác nhận lộ trình học. Lộ trình hiện tại được giữ nguyên.'**
  String get learningPathPreviewFailed;

  /// No description provided for @lessonMaterialsUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Bài học này chưa có nội dung chi tiết. Vui lòng quay lại sau khi nội dung được cập nhật.'**
  String get lessonMaterialsUnavailable;

  /// No description provided for @homeCurrentLessonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bài học {lesson}'**
  String homeCurrentLessonLabel(int lesson);

  /// No description provided for @placementIssueExamDateRequired.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả đánh giá năng lực đã được lưu. Trước khi tạo lộ trình cá nhân hóa, vui lòng chọn ngày thi dự kiến trong mục Mục tiêu JLPT tại trang cá nhân.'**
  String get placementIssueExamDateRequired;

  /// No description provided for @placementSetExamDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày thi trong trang cá nhân'**
  String get placementSetExamDate;

  /// No description provided for @placementOpenStandardRoadmap.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục lộ trình học tiêu chuẩn'**
  String get placementOpenStandardRoadmap;

  /// No description provided for @greetingGeneric.
  ///
  /// In vi, this message translates to:
  /// **'Xin chào bạn!'**
  String get greetingGeneric;

  /// No description provided for @homeEduBannerTag.
  ///
  /// In vi, this message translates to:
  /// **'Thói quen học'**
  String get homeEduBannerTag;

  /// No description provided for @homeEduBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Duy trì nhịp học đều đặn'**
  String get homeEduBannerTitle;

  /// No description provided for @homeEduBannerMessage.
  ///
  /// In vi, this message translates to:
  /// **'Duy trì thói quen học mỗi ngày 15–20 phút giúp não bộ củng cố trí nhớ và chuyển hóa kiến thức tiếng Nhật thành phản xạ tự nhiên. Hãy bắt đầu ngay!'**
  String get homeEduBannerMessage;

  /// No description provided for @roadmapEduBannerTag.
  ///
  /// In vi, this message translates to:
  /// **'Bí quyết JLPT'**
  String get roadmapEduBannerTag;

  /// No description provided for @roadmapEduBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học theo chặng kiến thức'**
  String get roadmapEduBannerTitle;

  /// No description provided for @roadmapEduBannerMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nắm vững ngữ pháp và từ vựng cốt lõi từng chặng trước khi bước sang chặng tiếp theo để giữ kiến thức lâu dài.'**
  String get roadmapEduBannerMessage;

  /// No description provided for @kanaEduBannerTag.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viết'**
  String get kanaEduBannerTag;

  /// No description provided for @kanaEduBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quy tắc thuận bút tiếng Nhật'**
  String get kanaEduBannerTitle;

  /// No description provided for @kanaEduBannerMessage.
  ///
  /// In vi, this message translates to:
  /// **'Viết nét từ trên xuống dưới, từ trái sang phải để hình thành nét chữ cân đối và kích hoạt trí nhớ cơ bắp.'**
  String get kanaEduBannerMessage;

  /// No description provided for @grammarEduBannerTag.
  ///
  /// In vi, this message translates to:
  /// **'Ngữ cảnh'**
  String get grammarEduBannerTag;

  /// No description provided for @grammarEduBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học ngữ pháp qua ví dụ thực tế'**
  String get grammarEduBannerTitle;

  /// No description provided for @grammarEduBannerMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đặt câu với ngữ cảnh hội thoại hàng ngày thay vì chỉ ghi nhớ công thức khô khan.'**
  String get grammarEduBannerMessage;

  /// No description provided for @notebookEduBannerTag.
  ///
  /// In vi, this message translates to:
  /// **'Phương pháp SRS'**
  String get notebookEduBannerTag;

  /// No description provided for @notebookEduBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại ngắt quãng thông minh'**
  String get notebookEduBannerTitle;

  /// No description provided for @notebookEduBannerMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lưu các từ khó vào sổ từ và ôn lại sau 1, 3, và 7 ngày để chuyển hóa vào trí nhớ dài hạn.'**
  String get notebookEduBannerMessage;

  /// No description provided for @vocabularyEduBannerTag.
  ///
  /// In vi, this message translates to:
  /// **'Mẹo từ vựng'**
  String get vocabularyEduBannerTag;

  /// No description provided for @vocabularyEduBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học từ theo ngữ cảnh & Collocation'**
  String get vocabularyEduBannerTitle;

  /// No description provided for @vocabularyEduBannerMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhớ từ vựng kết hợp trợ từ và động từ đi kèm để hình thành phản xạ tự nhiên khi giao tiếp.'**
  String get vocabularyEduBannerMessage;

  /// No description provided for @practiceEduBannerTag.
  ///
  /// In vi, this message translates to:
  /// **'Chiến lược ôn luyện'**
  String get practiceEduBannerTag;

  /// No description provided for @practiceEduBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Luyện đề có chủ đích'**
  String get practiceEduBannerTitle;

  /// No description provided for @practiceEduBannerMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết hợp làm đề thi thử có bấm giờ cùng ôn tập ngắt quãng (SRS) mỗi ngày giúp bạn quen áp lực phòng thi và củng cố phản xạ tự nhiên.'**
  String get practiceEduBannerMessage;

  /// No description provided for @homeGreetingLearningLevel.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang học JLPT {level} · Cùng tiến bộ mỗi ngày!'**
  String homeGreetingLearningLevel(String level);

  /// No description provided for @homeGreetingCurrentAndTargetLevel.
  ///
  /// In vi, this message translates to:
  /// **'Đang học {current} · Hướng đến {target}'**
  String homeGreetingCurrentAndTargetLevel(String current, String target);

  /// No description provided for @homeGreetingNoLevel.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá lộ trình học phù hợp với bạn.'**
  String get homeGreetingNoLevel;

  /// No description provided for @heroBannerTag.
  ///
  /// In vi, this message translates to:
  /// **'がんばろう！'**
  String get heroBannerTag;

  /// No description provided for @heroBannerMorningTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi sáng!'**
  String get heroBannerMorningTitle;

  /// No description provided for @heroBannerMorningSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Khởi đầu một ngày học thật vui.'**
  String get heroBannerMorningSubtitle;

  /// No description provided for @heroBannerNoonTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học một chút nhé!'**
  String get heroBannerNoonTitle;

  /// No description provided for @heroBannerNoonSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nạp thêm kiến thức mới.'**
  String get heroBannerNoonSubtitle;

  /// No description provided for @heroBannerAfternoonTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục cố gắng!'**
  String get heroBannerAfternoonTitle;

  /// No description provided for @heroBannerAfternoonSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi bước nhỏ đều đáng giá.'**
  String get heroBannerAfternoonSubtitle;

  /// No description provided for @heroBannerEveningTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cùng ôn tập nào!'**
  String get heroBannerEveningTitle;

  /// No description provided for @heroBannerEveningSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Củng cố những điều đã học.'**
  String get heroBannerEveningSubtitle;

  /// No description provided for @heroBannerLateNightTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ ngơi thật tốt!'**
  String get heroBannerLateNightTitle;

  /// No description provided for @heroBannerLateNightSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngày mai mình lại tiếp tục nhé.'**
  String get heroBannerLateNightSubtitle;

  /// No description provided for @mockLibraryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đề thi thử JLPT'**
  String get mockLibraryTitle;

  /// No description provided for @mockLibraryDescription.
  ///
  /// In vi, this message translates to:
  /// **'Luyện đề theo trình độ và theo dõi kết quả.'**
  String get mockLibraryDescription;

  /// No description provided for @mockLibraryAvailableCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} đề khả dụng'**
  String mockLibraryAvailableCount(int count);

  /// No description provided for @mockLibraryOpenFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể mở đề thi lúc này. Vui lòng thử lại.'**
  String get mockLibraryOpenFailed;

  /// No description provided for @mockLibraryActiveAttempt.
  ///
  /// In vi, this message translates to:
  /// **'Hãy hoàn thành đề đang làm trước khi chọn đề khác.'**
  String get mockLibraryActiveAttempt;

  /// No description provided for @essayWritingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết tiếng Nhật'**
  String get essayWritingTitle;

  /// No description provided for @essayWritingDescription.
  ///
  /// In vi, this message translates to:
  /// **'Viết bài và nhận đánh giá.'**
  String get essayWritingDescription;

  /// No description provided for @essayWritingIntro.
  ///
  /// In vi, this message translates to:
  /// **'Viết một đoạn tiếng Nhật. Bài chỉ được gửi khi bạn nhấn nút chấm.'**
  String get essayWritingIntro;

  /// No description provided for @essayWritingNoLevel.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có cấp độ JLPT để luyện viết.'**
  String get essayWritingNoLevel;

  /// No description provided for @essayWritingLevelLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được cấp độ JLPT. Thử lại'**
  String get essayWritingLevelLoadError;

  /// No description provided for @essayWritingLevelLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cấp độ JLPT'**
  String get essayWritingLevelLabel;

  /// No description provided for @essayWritingInputHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập bài viết tiếng Nhật của bạn'**
  String get essayWritingInputHint;

  /// No description provided for @essayWritingSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Chấm bài luyện tập'**
  String get essayWritingSubmit;

  /// No description provided for @essayWritingSubmitting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chấm bài...'**
  String get essayWritingSubmitting;

  /// No description provided for @essayWritingSubmitUncertain.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xác nhận bài nộp. Vui lòng kiểm tra trước khi gửi lại.'**
  String get essayWritingSubmitUncertain;

  /// No description provided for @essayWritingSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu bài nộp #{id}'**
  String essayWritingSaved(int id);

  /// No description provided for @essayWritingNew.
  ///
  /// In vi, this message translates to:
  /// **'Viết bài mới'**
  String get essayWritingNew;

  /// No description provided for @essayWritingScore.
  ///
  /// In vi, this message translates to:
  /// **'Điểm: {score}/100'**
  String essayWritingScore(String score);

  /// No description provided for @essayWritingStrengths.
  ///
  /// In vi, this message translates to:
  /// **'Điểm mạnh'**
  String get essayWritingStrengths;

  /// No description provided for @essayWritingImprovements.
  ///
  /// In vi, this message translates to:
  /// **'Cần cải thiện'**
  String get essayWritingImprovements;

  /// No description provided for @essayWritingCorrections.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý sửa lỗi'**
  String get essayWritingCorrections;

  /// No description provided for @practiceHeroBadge.
  ///
  /// In vi, this message translates to:
  /// **'がんばろう！'**
  String get practiceHeroBadge;

  /// No description provided for @practiceHeroTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng luyện tập?'**
  String get practiceHeroTitle;

  /// No description provided for @practiceHeroSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi bài tập, thêm một bước tiến.'**
  String get practiceHeroSubtitle;

  /// No description provided for @profilePlacementSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá năng lực và gợi ý cấp độ phù hợp.'**
  String get profilePlacementSubtitle;

  /// No description provided for @profileLogoutSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất tài khoản khỏi thiết bị này.'**
  String get profileLogoutSubtitle;

  /// No description provided for @profileMentorApplicationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký trở thành Giáo viên'**
  String get profileMentorApplicationTitle;

  /// No description provided for @profileMentorApplicationSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nộp hồ sơ chuyên môn để xét duyệt.'**
  String get profileMentorApplicationSubtitle;

  /// No description provided for @notebookEmptyHeroBadge.
  ///
  /// In vi, this message translates to:
  /// **'がんばろう！'**
  String get notebookEmptyHeroBadge;

  /// No description provided for @notebookEmptyHeroTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu sổ từ của bạn!'**
  String get notebookEmptyHeroTitle;

  /// No description provided for @notebookEmptyHeroDescription.
  ///
  /// In vi, this message translates to:
  /// **'Lưu lại những từ vựng và mẫu câu yêu thích.'**
  String get notebookEmptyHeroDescription;

  /// No description provided for @createFirstCollectionAction.
  ///
  /// In vi, this message translates to:
  /// **'Tạo danh sách đầu tiên'**
  String get createFirstCollectionAction;

  /// No description provided for @addFirstWordAction.
  ///
  /// In vi, this message translates to:
  /// **'Thêm từ đầu tiên'**
  String get addFirstWordAction;

  /// No description provided for @loadingOverlayProcessingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get loadingOverlayProcessingTitle;

  /// No description provided for @loadingOverlayWaitSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trong giây lát'**
  String get loadingOverlayWaitSubtitle;

  /// No description provided for @loadingOverlayCompletingSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đang hoàn tất yêu cầu'**
  String get loadingOverlayCompletingSubtitle;

  /// No description provided for @loadingOverlaySavingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu thay đổi'**
  String get loadingOverlaySavingTitle;

  /// No description provided for @loadingOverlayOnboardingSavingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu thông tin'**
  String get loadingOverlayOnboardingSavingTitle;

  /// No description provided for @loadingOverlayUpdatingSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật thông tin mới nhất'**
  String get loadingOverlayUpdatingSubtitle;

  /// No description provided for @loadingOverlayRoadmapTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo lộ trình'**
  String get loadingOverlayRoadmapTitle;

  /// No description provided for @onboardingPlacementSyncErrorMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu mục tiêu học tập nhưng chưa thể đồng bộ trạng thái thiết lập. Vui lòng nhấn thử lại.'**
  String get onboardingPlacementSyncErrorMessage;

  /// No description provided for @loadingOverlayDataTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải dữ liệu'**
  String get loadingOverlayDataTitle;

  /// No description provided for @loadingOverlayListTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải danh sách'**
  String get loadingOverlayListTitle;

  /// No description provided for @loadingOverlayBookingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác nhận lịch hẹn'**
  String get loadingOverlayBookingTitle;

  /// No description provided for @loadingOverlaySyncTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang đồng bộ dữ liệu'**
  String get loadingOverlaySyncTitle;

  /// No description provided for @loadingOverlayLoggingOutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang đăng xuất'**
  String get loadingOverlayLoggingOutTitle;

  /// No description provided for @loadingOverlaySubmittingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi yêu cầu'**
  String get loadingOverlaySubmittingTitle;

  /// No description provided for @meetingPresentationForceStopped.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên hoặc chủ phòng đã dừng chia sẻ màn hình.'**
  String get meetingPresentationForceStopped;

  /// No description provided for @mentorNavHome.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get mentorNavHome;

  /// No description provided for @mentorNavCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Lịch dạy'**
  String get mentorNavCalendar;

  /// No description provided for @mentorNavMeetings.
  ///
  /// In vi, this message translates to:
  /// **'Buổi tư vấn'**
  String get mentorNavMeetings;

  /// No description provided for @mentorNavAvailability.
  ///
  /// In vi, this message translates to:
  /// **'Lịch trống'**
  String get mentorNavAvailability;

  /// No description provided for @mentorNavProfile.
  ///
  /// In vi, this message translates to:
  /// **'Cá nhân'**
  String get mentorNavProfile;

  /// No description provided for @mentorHomeAttentionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần xử lý ngay'**
  String get mentorHomeAttentionTitle;

  /// No description provided for @mentorHomeAttentionEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Mọi việc đều ổn định. Không có mục nào đang chờ xử lý.'**
  String get mentorHomeAttentionEmpty;

  /// No description provided for @mentorHomeQuickActionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Truy cập nhanh nghiệp vụ'**
  String get mentorHomeQuickActionsTitle;

  /// No description provided for @mentorHomeMetricUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Sắp diễn ra'**
  String get mentorHomeMetricUpcoming;

  /// No description provided for @mentorHomeMetricUnreadChat.
  ///
  /// In vi, this message translates to:
  /// **'Tin chưa đọc'**
  String get mentorHomeMetricUnreadChat;

  /// No description provided for @mentorHomeMetricOpenDisputes.
  ///
  /// In vi, this message translates to:
  /// **'Khiếu nại mở'**
  String get mentorHomeMetricOpenDisputes;

  /// No description provided for @mentorHomeMetricUnrepliedReviews.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá chờ reply'**
  String get mentorHomeMetricUnrepliedReviews;

  /// No description provided for @mentorHomeMetricOpenSlots.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ trống'**
  String get mentorHomeMetricOpenSlots;

  /// No description provided for @mentorHomeMetricCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn thành'**
  String get mentorHomeMetricCompleted;

  /// No description provided for @mentorHomePartialFailureBanner.
  ///
  /// In vi, this message translates to:
  /// **'Một số dữ liệu phụ tạm thời chưa tải được. Vẫn hiển thị dữ liệu hiện có.'**
  String get mentorHomePartialFailureBanner;

  /// No description provided for @mentorHomeHeroTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng đồng hành cùng học viên hôm nay'**
  String get mentorHomeHeroTitle;

  /// No description provided for @mentorHomeHeroSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý lịch dạy, chuẩn bị giáo án và giữ chất lượng 1-1 ổn định.'**
  String get mentorHomeHeroSubtitle;

  /// No description provided for @mentorHomeNextSessionCta.
  ///
  /// In vi, this message translates to:
  /// **'Vào phòng chuẩn bị'**
  String get mentorHomeNextSessionCta;

  /// No description provided for @mentorActionChat.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn 1-1'**
  String get mentorActionChat;

  /// No description provided for @mentorActionReviews.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá'**
  String get mentorActionReviews;

  /// No description provided for @mentorActionDisputes.
  ///
  /// In vi, this message translates to:
  /// **'Khiếu nại'**
  String get mentorActionDisputes;

  /// No description provided for @mentorActionCompensation.
  ///
  /// In vi, this message translates to:
  /// **'Thù lao'**
  String get mentorActionCompensation;

  /// No description provided for @mentorActionBankAccount.
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng'**
  String get mentorActionBankAccount;

  /// No description provided for @mentorActionSchedulePolicy.
  ///
  /// In vi, this message translates to:
  /// **'Lịch làm việc định kỳ'**
  String get mentorActionSchedulePolicy;

  /// No description provided for @mentorActionSessionPrep.
  ///
  /// In vi, this message translates to:
  /// **'Chuẩn bị buổi'**
  String get mentorActionSessionPrep;

  /// No description provided for @mentorMeetingsSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo học viên, câu hỏi hoặc mã #ID...'**
  String get mentorMeetingsSearchHint;

  /// No description provided for @mentorMeetingsFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get mentorMeetingsFilterAll;

  /// No description provided for @mentorMeetingsFilterUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới'**
  String get mentorMeetingsFilterUpcoming;

  /// No description provided for @mentorMeetingsFilterCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành'**
  String get mentorMeetingsFilterCompleted;

  /// No description provided for @mentorMeetingsFilterCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy'**
  String get mentorMeetingsFilterCancelled;

  /// No description provided for @mentorMeetingsCancelledApiNotice.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý: Danh sách hiện tại chỉ hiển thị các buổi tư vấn đang hoạt động (chưa bao gồm buổi đã hủy).'**
  String get mentorMeetingsCancelledApiNotice;

  /// No description provided for @mentorMeetingsSortSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp: Giờ hẹn'**
  String get mentorMeetingsSortSchedule;

  /// No description provided for @mentorMeetingsSortNewest.
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp: Mới nhất'**
  String get mentorMeetingsSortNewest;

  /// No description provided for @mentorMeetingsFilterEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy buổi tư vấn phù hợp bộ lọc hiện tại.'**
  String get mentorMeetingsFilterEmpty;

  /// No description provided for @mentorMeetingJlptLevel.
  ///
  /// In vi, this message translates to:
  /// **'Trình độ JLPT'**
  String get mentorMeetingJlptLevel;

  /// No description provided for @mentorMeetingLearnerQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi chuẩn bị của học viên'**
  String get mentorMeetingLearnerQuestion;

  /// No description provided for @mentorMeetingNoQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Học viên chưa gửi câu hỏi trước buổi học.'**
  String get mentorMeetingNoQuestion;

  /// No description provided for @mentorMeetingAttendanceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi điểm danh phòng họp'**
  String get mentorMeetingAttendanceTitle;

  /// No description provided for @mentorMeetingAttendanceEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận dữ liệu điểm danh vào phòng.'**
  String get mentorMeetingAttendanceEmpty;

  /// No description provided for @mentorMeetingCancellationPolicyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách hủy lịch hẹn'**
  String get mentorMeetingCancellationPolicyTitle;

  /// No description provided for @mentorMeetingCancellationAllowed.
  ///
  /// In vi, this message translates to:
  /// **'Có thể hủy lịch theo chính sách hiện hành.'**
  String get mentorMeetingCancellationAllowed;

  /// No description provided for @mentorMeetingCancellationBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Không thể hủy lúc này.'**
  String get mentorMeetingCancellationBlocked;

  /// No description provided for @mentorMeetingReplyReviewButton.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi đánh giá'**
  String get mentorMeetingReplyReviewButton;

  /// No description provided for @mentorMeetingRespondDisputeButton.
  ///
  /// In vi, this message translates to:
  /// **'Giải trình khiếu nại'**
  String get mentorMeetingRespondDisputeButton;

  /// No description provided for @mentorMeetingReviewNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tìm thấy đánh giá cho buổi tư vấn này.'**
  String get mentorMeetingReviewNotFound;

  /// No description provided for @mentorMeetingDisputeNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tìm thấy hồ sơ khiếu nại cho buổi tư vấn này.'**
  String get mentorMeetingDisputeNotFound;

  /// No description provided for @mentorMeetingOpenChat.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn tin 1-1 với học viên'**
  String get mentorMeetingOpenChat;

  /// No description provided for @mentorMeetingOpenPrep.
  ///
  /// In vi, this message translates to:
  /// **'Chuẩn bị buổi tư vấn'**
  String get mentorMeetingOpenPrep;

  /// No description provided for @mentorMeetingOpenDisputeDetail.
  ///
  /// In vi, this message translates to:
  /// **'Xem hồ sơ khiếu nại'**
  String get mentorMeetingOpenDisputeDetail;

  /// No description provided for @mentorPrepScreenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuẩn bị buổi tư vấn'**
  String get mentorPrepScreenTitle;

  /// No description provided for @mentorPrepSelectBookingHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một buổi tư vấn sắp tới để xem câu hỏi học viên và kiểm tra phòng học.'**
  String get mentorPrepSelectBookingHint;

  /// No description provided for @mentorPrepChecklistTitle.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách kiểm tra trước giờ dạy'**
  String get mentorPrepChecklistTitle;

  /// No description provided for @mentorPrepCheckAudio.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra micro và kết nối mạng ổn định'**
  String get mentorPrepCheckAudio;

  /// No description provided for @mentorPrepCheckQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Đọc kỹ câu hỏi JLPT của học viên bên dưới'**
  String get mentorPrepCheckQuestion;

  /// No description provided for @mentorPrepCheckRoomReady.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận quyền vào phòng tư vấn trực tuyến sẵn sàng'**
  String get mentorPrepCheckRoomReady;

  /// No description provided for @mentorPrepRoomAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái phòng họp'**
  String get mentorPrepRoomAccessTitle;

  /// No description provided for @mentorPrepRoomReady.
  ///
  /// In vi, this message translates to:
  /// **'Phòng đã sẵn sàng truy cập'**
  String get mentorPrepRoomReady;

  /// No description provided for @mentorPrepRoomNotReady.
  ///
  /// In vi, this message translates to:
  /// **'Phòng chưa mở hoặc chưa đến khung giờ'**
  String get mentorPrepRoomNotReady;

  /// No description provided for @mentorPrepNotesReadOnlyBanner.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa hỗ trợ lưu ghi chú chuẩn bị trực tuyến; màn hình chỉ hiển thị thông tin đặt lịch từ học viên.'**
  String get mentorPrepNotesReadOnlyBanner;

  /// No description provided for @mentorScheduleV3Title.
  ///
  /// In vi, this message translates to:
  /// **'Lịch làm việc định kỳ'**
  String get mentorScheduleV3Title;

  /// No description provided for @mentorScheduleV3Subtitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập ca cố định hằng tuần (khung giờ 90 phút + 15 phút nghỉ) và công bố tự động.'**
  String get mentorScheduleV3Subtitle;

  /// No description provided for @mentorScheduleV3ApprovalRequired.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ Cố vấn cần ở trạng thái Đã phê duyệt mới có thể xem trước và công bố lịch trống.'**
  String get mentorScheduleV3ApprovalRequired;

  /// No description provided for @mentorScheduleV3AddRule.
  ///
  /// In vi, this message translates to:
  /// **'Thêm quy tắc ca'**
  String get mentorScheduleV3AddRule;

  /// No description provided for @mentorScheduleV3SaveRules.
  ///
  /// In vi, this message translates to:
  /// **'Lưu lịch làm việc'**
  String get mentorScheduleV3SaveRules;

  /// No description provided for @mentorScheduleV3Preview.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước 7 ngày'**
  String get mentorScheduleV3Preview;

  /// No description provided for @mentorScheduleV3Publish.
  ///
  /// In vi, this message translates to:
  /// **'Công bố 7 ngày tới'**
  String get mentorScheduleV3Publish;

  /// No description provided for @mentorScheduleV3AutoPublish.
  ///
  /// In vi, this message translates to:
  /// **'Tự động công bố lịch định kỳ'**
  String get mentorScheduleV3AutoPublish;

  /// No description provided for @mentorScheduleV3DisableSlot.
  ///
  /// In vi, this message translates to:
  /// **'Đóng khung giờ này'**
  String get mentorScheduleV3DisableSlot;

  /// No description provided for @mentorScheduleV3DeleteSlot.
  ///
  /// In vi, this message translates to:
  /// **'Xóa khung giờ'**
  String get mentorScheduleV3DeleteSlot;

  /// No description provided for @mentorScheduleV3RequestCancel.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu hủy khung giờ'**
  String get mentorScheduleV3RequestCancel;

  /// No description provided for @mentorScheduleV3RequestChange.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu đổi ca tuần'**
  String get mentorScheduleV3RequestChange;

  /// No description provided for @mentorScheduleV3ReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lý do chi tiết (tối thiểu 5 ký tự)...'**
  String get mentorScheduleV3ReasonHint;

  /// No description provided for @mentorScheduleSlotApproved.
  ///
  /// In vi, this message translates to:
  /// **'Đã duyệt'**
  String get mentorScheduleSlotApproved;

  /// No description provided for @mentorScheduleSlotPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ duyệt'**
  String get mentorScheduleSlotPending;

  /// No description provided for @mentorScheduleSlotRejected.
  ///
  /// In vi, this message translates to:
  /// **'Bị từ chối'**
  String get mentorScheduleSlotRejected;

  /// No description provided for @mentorScheduleSlotCancelRequested.
  ///
  /// In vi, this message translates to:
  /// **'Đang xin hủy'**
  String get mentorScheduleSlotCancelRequested;

  /// No description provided for @mentorScheduleSlotBookedCount.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt'**
  String get mentorScheduleSlotBookedCount;

  /// No description provided for @mentorProfileViewDocument.
  ///
  /// In vi, this message translates to:
  /// **'Xem chứng chỉ đã tải lên'**
  String get mentorProfileViewDocument;

  /// No description provided for @mentorProfileDocumentLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải chứng chỉ bảo vệ...'**
  String get mentorProfileDocumentLoading;

  /// No description provided for @mentorProfileDocumentError.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được chứng chỉ lúc này. Vui lòng thử lại sau.'**
  String get mentorProfileDocumentError;

  /// No description provided for @mentorProfileDocumentPdfReady.
  ///
  /// In vi, this message translates to:
  /// **'Chứng chỉ PDF đã sẵn sàng ({sizeKb} KB).'**
  String mentorProfileDocumentPdfReady(int sizeKb);

  /// No description provided for @mentorProfileDocumentOpenExternal.
  ///
  /// In vi, this message translates to:
  /// **'Mở bằng trình xem tài liệu'**
  String get mentorProfileDocumentOpenExternal;

  /// No description provided for @mentorProfilePendingLockedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ đang chờ xét duyệt. Tạm thời không thể chỉnh sửa cho đến khi có kết quả.'**
  String get mentorProfilePendingLockedNotice;

  /// No description provided for @mentorProfileApprovedLockedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ đã được phê duyệt. Chuyên môn, trình độ JLPT, kinh nghiệm, nơi công tác và chứng chỉ được khóa để bảo toàn xác minh.'**
  String get mentorProfileApprovedLockedNotice;

  /// No description provided for @mentorProfileAccountReadOnlyNote.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin tài khoản cơ bản (họ tên, số điện thoại, ảnh đại diện) và cài đặt thông báo được quản lý ở cấp tài khoản, chưa hỗ trợ chỉnh sửa trực tiếp tại hồ sơ Cố vấn.'**
  String get mentorProfileAccountReadOnlyNote;

  /// No description provided for @mentorChatThreadsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn 1-1 với học viên'**
  String get mentorChatThreadsTitle;

  /// No description provided for @mentorChatThreadsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có cuộc trò chuyện nào gắn với lịch hẹn tư vấn.'**
  String get mentorChatThreadsEmpty;

  /// No description provided for @mentorChatReadOnlyBanner.
  ///
  /// In vi, this message translates to:
  /// **'Phiên tư vấn đã kết thúc hoặc bị hủy — cuộc trò chuyện hiện ở chế độ chỉ đọc.'**
  String get mentorChatReadOnlyBanner;

  /// No description provided for @mentorChatInputHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tin nhắn gửi học viên...'**
  String get mentorChatInputHint;

  /// No description provided for @mentorChatLoadOlder.
  ///
  /// In vi, this message translates to:
  /// **'Tải tin nhắn cũ hơn'**
  String get mentorChatLoadOlder;

  /// No description provided for @mentorChatReconnect.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối lại'**
  String get mentorChatReconnect;

  /// No description provided for @mentorChatConnecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối trò chuyện...'**
  String get mentorChatConnecting;

  /// No description provided for @mentorChatReconnecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang khôi phục kết nối...'**
  String get mentorChatReconnecting;

  /// No description provided for @mentorChatDisconnected.
  ///
  /// In vi, this message translates to:
  /// **'Mất kết nối — bấm để thử lại'**
  String get mentorChatDisconnected;

  /// No description provided for @mentorChatEmptyMessages.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tin nhắn nào. Hãy gửi lời chào hoặc hướng dẫn chuẩn bị cho học viên.'**
  String get mentorChatEmptyMessages;

  /// No description provided for @mentorReviewsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá từ học viên'**
  String get mentorReviewsTitle;

  /// No description provided for @mentorReviewsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đánh giá nào từ học viên.'**
  String get mentorReviewsEmpty;

  /// No description provided for @mentorReviewsAverageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Điểm trung bình'**
  String get mentorReviewsAverageLabel;

  /// No description provided for @mentorReviewsTotalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng đánh giá'**
  String get mentorReviewsTotalLabel;

  /// No description provided for @mentorReviewsPositiveRate.
  ///
  /// In vi, this message translates to:
  /// **'Tỷ lệ tích cực'**
  String get mentorReviewsPositiveRate;

  /// No description provided for @mentorReviewsReplyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi của Giáo viên'**
  String get mentorReviewsReplyLabel;

  /// No description provided for @mentorReviewsEditReplyAction.
  ///
  /// In vi, this message translates to:
  /// **'Sửa phản hồi'**
  String get mentorReviewsEditReplyAction;

  /// No description provided for @mentorReviewsReplyHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập phản hồi chuyên nghiệp (1–1000 ký tự)...'**
  String get mentorReviewsReplyHint;

  /// No description provided for @mentorReviewsSubmitReply.
  ///
  /// In vi, this message translates to:
  /// **'Gửi phản hồi'**
  String get mentorReviewsSubmitReply;

  /// No description provided for @mentorDisputesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý khiếu nại'**
  String get mentorDisputesTitle;

  /// No description provided for @mentorDisputesEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có khiếu nại nào liên quan đến bạn.'**
  String get mentorDisputesEmpty;

  /// No description provided for @mentorDisputeDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết khiếu nại #{id}'**
  String mentorDisputeDetailTitle(int id);

  /// No description provided for @mentorDisputeLearnerReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do từ học viên'**
  String get mentorDisputeLearnerReason;

  /// No description provided for @mentorDisputeEvidenceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bằng chứng đính kèm'**
  String get mentorDisputeEvidenceTitle;

  /// No description provided for @mentorDisputeAttendanceEvidence.
  ///
  /// In vi, this message translates to:
  /// **'Bằng chứng điểm danh phòng họp'**
  String get mentorDisputeAttendanceEvidence;

  /// No description provided for @mentorDisputeTimelineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký xử lý tranh chấp'**
  String get mentorDisputeTimelineTitle;

  /// No description provided for @mentorDisputeYourResponse.
  ///
  /// In vi, this message translates to:
  /// **'Bản giải trình của bạn'**
  String get mentorDisputeYourResponse;

  /// No description provided for @mentorDisputeResponseHint.
  ///
  /// In vi, this message translates to:
  /// **'Trình bày rõ bối cảnh buổi học và bằng chứng (1–2000 ký tự)...'**
  String get mentorDisputeResponseHint;

  /// No description provided for @mentorDisputeSubmitResponse.
  ///
  /// In vi, this message translates to:
  /// **'Gửi giải trình'**
  String get mentorDisputeSubmitResponse;

  /// No description provided for @mentorDisputeLockedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ khiếu nại đã đóng hoặc đã có giải trình trước đó.'**
  String get mentorDisputeLockedNotice;

  /// No description provided for @mentorDisputeAdminDecision.
  ///
  /// In vi, this message translates to:
  /// **'Kết luận của Quản trị viên'**
  String get mentorDisputeAdminDecision;

  /// No description provided for @mentorCompHourlyRatesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảng mức thù lao theo giờ'**
  String get mentorCompHourlyRatesTitle;

  /// No description provided for @mentorCompQualificationsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ năng lực được công nhận'**
  String get mentorCompQualificationsTitle;

  /// No description provided for @mentorCompPayrollDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết kỳ lương'**
  String get mentorCompPayrollDetailTitle;

  /// No description provided for @mentorCompPayoutDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết lần chi trả'**
  String get mentorCompPayoutDetailTitle;

  /// No description provided for @mentorBankPopularPresetsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhanh ngân hàng Việt Nam'**
  String get mentorBankPopularPresetsTitle;

  /// No description provided for @mentorBankCustomCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'Hoặc nhập mã BIN / ngân hàng khác'**
  String get mentorBankCustomCodeHint;

  /// No description provided for @mentorCommonCancel.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get mentorCommonCancel;

  /// No description provided for @mentorCommonSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get mentorCommonSave;

  /// No description provided for @mentorCommonConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get mentorCommonConfirm;

  /// No description provided for @mentorCommonRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get mentorCommonRetry;

  /// No description provided for @onboardingPlanPreviewEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'KẾ HOẠCH HỌC TẬP CỦA BẠN'**
  String get onboardingPlanPreviewEyebrow;

  /// No description provided for @onboardingPlanHeroTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chinh phục JLPT {level}'**
  String onboardingPlanHeroTitle(String level);

  /// No description provided for @onboardingPlanHeroSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Một hành trình mới đang chờ bạn!'**
  String get onboardingPlanHeroSubtitle;

  /// No description provided for @onboardingPlanCurrentLevelLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trình độ hiện tại'**
  String get onboardingPlanCurrentLevelLabel;

  /// No description provided for @onboardingPlanTargetLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu'**
  String get onboardingPlanTargetLabel;

  /// No description provided for @onboardingPlanDailyStudyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Học mỗi ngày'**
  String get onboardingPlanDailyStudyLabel;

  /// No description provided for @onboardingPlanDailyMinutesValue.
  ///
  /// In vi, this message translates to:
  /// **'{minutes} phút'**
  String onboardingPlanDailyMinutesValue(int minutes);

  /// No description provided for @onboardingPlanCertificateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chứng chỉ đã đạt'**
  String get onboardingPlanCertificateLabel;

  /// No description provided for @onboardingPlanCertificateNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có'**
  String get onboardingPlanCertificateNone;

  /// No description provided for @onboardingPlanCertificateUnspecified.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cung cấp thông tin'**
  String get onboardingPlanCertificateUnspecified;

  /// No description provided for @onboardingPlanExamSummaryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ thi dự kiến'**
  String get onboardingPlanExamSummaryLabel;

  /// No description provided for @onboardingPlanExamMonthYear.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}, {year}'**
  String onboardingPlanExamMonthYear(int month, int year);

  /// No description provided for @onboardingPlanNoExamTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn kỳ thi'**
  String get onboardingPlanNoExamTitle;

  /// No description provided for @onboardingPlanNoExamSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể bổ sung sau.'**
  String get onboardingPlanNoExamSubtitle;

  /// No description provided for @discardChangesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hủy thay đổi?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thay đổi chưa lưu. Nếu rời khỏi màn hình này, các thay đổi sẽ bị hủy.'**
  String get discardChangesMessage;

  /// No description provided for @discardChangesStay.
  ///
  /// In vi, this message translates to:
  /// **'Ở lại'**
  String get discardChangesStay;

  /// No description provided for @discardChangesLeave.
  ///
  /// In vi, this message translates to:
  /// **'Rời đi'**
  String get discardChangesLeave;

  /// No description provided for @mentorRoleBadge.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên'**
  String get mentorRoleBadge;

  /// No description provided for @mentorProfileSectionProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get mentorProfileSectionProfile;

  /// No description provided for @mentorProfileEditSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thông tin cá nhân và chuyên môn.'**
  String get mentorProfileEditSubtitle;

  /// No description provided for @mentorProfileSectionActivity.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động cố vấn'**
  String get mentorProfileSectionActivity;

  /// No description provided for @mentorProfileChatSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Trao đổi trực tiếp 1-1 theo từng lịch hẹn.'**
  String get mentorProfileChatSubtitle;

  /// No description provided for @mentorProfileReviewsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem điểm đánh giá và phản hồi từ học viên.'**
  String get mentorProfileReviewsSubtitle;

  /// No description provided for @mentorProfileDisputesSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi khiếu nại và gửi giải trình.'**
  String get mentorProfileDisputesSubtitle;

  /// No description provided for @mentorProfilePrepSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra câu hỏi học viên và chuẩn bị buổi tư vấn.'**
  String get mentorProfilePrepSubtitle;

  /// No description provided for @mentorProfileSectionServices.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ & Thù lao'**
  String get mentorProfileSectionServices;

  /// No description provided for @mentorProfileEarningsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thu nhập của tôi'**
  String get mentorProfileEarningsTitle;

  /// No description provided for @mentorProfileEarningsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem kỳ lương, buổi tư vấn và lịch sử chi trả.'**
  String get mentorProfileEarningsSubtitle;

  /// No description provided for @mentorProfileBankTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản nhận thù lao'**
  String get mentorProfileBankTitle;

  /// No description provided for @mentorProfileBankSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật và theo dõi trạng thái xác minh ngân hàng.'**
  String get mentorProfileBankSubtitle;

  /// No description provided for @mentorVerificationApproved.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác minh'**
  String get mentorVerificationApproved;

  /// No description provided for @mentorVerificationApprovedDetail.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác minh (Hoạt động)'**
  String get mentorVerificationApprovedDetail;

  /// No description provided for @mentorVerificationPending.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ duyệt'**
  String get mentorVerificationPending;

  /// No description provided for @mentorVerificationChangesRequested.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu bổ sung'**
  String get mentorVerificationChangesRequested;

  /// No description provided for @mentorVerificationRejected.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ bị từ chối'**
  String get mentorVerificationRejected;

  /// No description provided for @mentorVerificationUnverified.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nộp hồ sơ'**
  String get mentorVerificationUnverified;

  /// No description provided for @mentorVerificationPendingNote.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ của bạn đã được gửi tới Quản trị viên và đang trong quá trình xét duyệt.'**
  String get mentorVerificationPendingNote;

  /// No description provided for @mentorVerificationRejectionReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do từ chối: {reason}'**
  String mentorVerificationRejectionReason(String reason);

  /// No description provided for @mentorVerificationReviewNotes.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú yêu cầu: {notes}'**
  String mentorVerificationReviewNotes(String notes);

  /// No description provided for @mentorProfileErrorLoad.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải thông tin hồ sơ chuyên gia.'**
  String get mentorProfileErrorLoad;

  /// No description provided for @mentorProfilePersonalNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get mentorProfilePersonalNameLabel;

  /// No description provided for @mentorProfilePersonalEmailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get mentorProfilePersonalEmailLabel;

  /// No description provided for @mentorProfilePersonalPhoneLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get mentorProfilePersonalPhoneLabel;

  /// No description provided for @mentorProfileBioLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giới thiệu bản thân *'**
  String get mentorProfileBioLabel;

  /// No description provided for @mentorProfileBioHint.
  ///
  /// In vi, this message translates to:
  /// **'Kinh nghiệm giảng dạy, phương pháp hướng dẫn...'**
  String get mentorProfileBioHint;

  /// No description provided for @mentorProfileExpertiseLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lĩnh vực chuyên môn *'**
  String get mentorProfileExpertiseLabel;

  /// No description provided for @mentorProfileExpertiseHint.
  ///
  /// In vi, this message translates to:
  /// **'JLPT N1, N2, Giao tiếp thương mại...'**
  String get mentorProfileExpertiseHint;

  /// No description provided for @mentorProfileJlptLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trình độ tiếng Nhật *'**
  String get mentorProfileJlptLabel;

  /// No description provided for @mentorProfileJlptNativeOption.
  ///
  /// In vi, this message translates to:
  /// **'Bản ngữ (Native)'**
  String get mentorProfileJlptNativeOption;

  /// No description provided for @mentorProfileExpLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số năm kinh nghiệm'**
  String get mentorProfileExpLabel;

  /// No description provided for @mentorProfileExpHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: 5'**
  String get mentorProfileExpHint;

  /// No description provided for @mentorProfileExpErrorInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Số năm kinh nghiệm phải là số nguyên từ 0 đến 50.'**
  String get mentorProfileExpErrorInvalid;

  /// No description provided for @mentorProfileWorkplaceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nơi công tác / Đơn vị hiện tại'**
  String get mentorProfileWorkplaceLabel;

  /// No description provided for @mentorProfileWorkplaceHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Đại học FPT / Riki Nihongo'**
  String get mentorProfileWorkplaceHint;

  /// No description provided for @mentorProfileVideoLabel.
  ///
  /// In vi, this message translates to:
  /// **'Link video giới thiệu (YouTube / Drive)'**
  String get mentorProfileVideoLabel;

  /// No description provided for @mentorProfileVideoErrorInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Link video cần là URL http(s) hợp lệ.'**
  String get mentorProfileVideoErrorInvalid;

  /// No description provided for @mentorProfileCertificateSection.
  ///
  /// In vi, this message translates to:
  /// **'Chứng chỉ xác minh *'**
  String get mentorProfileCertificateSection;

  /// No description provided for @mentorProfileDocumentUploadedNote.
  ///
  /// In vi, this message translates to:
  /// **'Đã tải chứng chỉ xác minh lên kho riêng tư.'**
  String get mentorProfileDocumentUploadedNote;

  /// No description provided for @mentorProfileDocumentRequiredNote.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc: tải chứng chỉ PDF, JPEG hoặc PNG (tối đa 5 MB) trước khi gửi.'**
  String get mentorProfileDocumentRequiredNote;

  /// No description provided for @mentorProfileDocumentReplace.
  ///
  /// In vi, this message translates to:
  /// **'Chọn lại chứng chỉ khác'**
  String get mentorProfileDocumentReplace;

  /// No description provided for @mentorProfileSaveButton.
  ///
  /// In vi, this message translates to:
  /// **'Lưu cập nhật hồ sơ'**
  String get mentorProfileSaveButton;

  /// No description provided for @mentorProfileSaveDraftButton.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thông tin'**
  String get mentorProfileSaveDraftButton;

  /// No description provided for @mentorProfileSavingButton.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu...'**
  String get mentorProfileSavingButton;

  /// No description provided for @mentorProfileSaveSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thành công'**
  String get mentorProfileSaveSuccessTitle;

  /// No description provided for @mentorProfileSaveSuccessDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ chuyên gia của bạn đã được lưu.'**
  String get mentorProfileSaveSuccessDesc;

  /// No description provided for @mentorProfileSaveErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thất bại'**
  String get mentorProfileSaveErrorTitle;

  /// No description provided for @mentorProfileSaveErrorDesc.
  ///
  /// In vi, this message translates to:
  /// **'Không thể lưu hồ sơ. Vui lòng kiểm tra lại.'**
  String get mentorProfileSaveErrorDesc;

  /// No description provided for @mentorProfileSubmitDialogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nộp hồ sơ xét duyệt'**
  String get mentorProfileSubmitDialogTitle;

  /// No description provided for @mentorProfileSubmitDialogBody.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chuyên môn và chứng chỉ đã tải lên sẽ được gửi để Quản trị viên xét duyệt.'**
  String get mentorProfileSubmitDialogBody;

  /// No description provided for @mentorProfileSubmitDialogNotesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú cho Quản trị viên'**
  String get mentorProfileSubmitDialogNotesLabel;

  /// No description provided for @mentorProfileSubmitDialogNotesHint.
  ///
  /// In vi, this message translates to:
  /// **'Chứng chỉ JLPT N1 năm 2024, kinh nghiệm 3 năm...'**
  String get mentorProfileSubmitDialogNotesHint;

  /// No description provided for @mentorProfileSubmitConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Gửi xét duyệt'**
  String get mentorProfileSubmitConfirmAction;

  /// No description provided for @mentorProfileSubmitSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nộp hồ sơ thành công'**
  String get mentorProfileSubmitSuccessTitle;

  /// No description provided for @mentorProfileSubmitSuccessDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ của bạn đã được gửi tới Quản trị viên để xét duyệt.'**
  String get mentorProfileSubmitSuccessDesc;

  /// No description provided for @mentorProfileSubmitErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nộp hồ sơ thất bại'**
  String get mentorProfileSubmitErrorTitle;

  /// No description provided for @mentorProfileSubmitErrorDesc.
  ///
  /// In vi, this message translates to:
  /// **'Không thể gửi hồ sơ xét duyệt. Vui lòng thử lại.'**
  String get mentorProfileSubmitErrorDesc;

  /// No description provided for @mentorProfileValidationMissingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa điền thông tin'**
  String get mentorProfileValidationMissingTitle;

  /// No description provided for @mentorProfileValidationBioRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập Giới thiệu bản thân (*).'**
  String get mentorProfileValidationBioRequired;

  /// No description provided for @mentorProfileValidationExpertiseRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập Lĩnh vực chuyên môn (*).'**
  String get mentorProfileValidationExpertiseRequired;

  /// No description provided for @mentorProfileValidationJlptRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn Trình độ tiếng Nhật (*).'**
  String get mentorProfileValidationJlptRequired;

  /// No description provided for @mentorProfileValidationCertRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn và tải chứng chỉ trước khi gửi hồ sơ.'**
  String get mentorProfileValidationCertRequired;

  /// No description provided for @mentorProfileDocInvalidTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu không hợp lệ'**
  String get mentorProfileDocInvalidTitle;

  /// No description provided for @mentorProfileDocTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Chứng chỉ phải nhỏ hơn 5 MB.'**
  String get mentorProfileDocTooLarge;

  /// No description provided for @mentorProfileDocUploadedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã tải chứng chỉ'**
  String get mentorProfileDocUploadedTitle;

  /// No description provided for @mentorProfileDocUploadedDesc.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu được lưu trong kho riêng tư.'**
  String get mentorProfileDocUploadedDesc;

  /// No description provided for @mentorProfileDocUploadFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải chứng chỉ'**
  String get mentorProfileDocUploadFailedTitle;

  /// No description provided for @mentorProfileDocUploadFailedDesc.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng thử lại hoặc liên hệ hỗ trợ.'**
  String get mentorProfileDocUploadFailedDesc;

  /// No description provided for @mentorProfileDocOpenFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể mở tài liệu'**
  String get mentorProfileDocOpenFailedTitle;

  /// No description provided for @mentorProfileDocOpenFailedDesc.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn lại PDF, JPEG hoặc PNG.'**
  String get mentorProfileDocOpenFailedDesc;

  /// No description provided for @mentorNotificationChannelUnsupportedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ hiện chưa hỗ trợ bật/tắt riêng từng kênh thông báo (Email/Hệ thống) cho tài khoản Cố vấn. Các thông báo lịch hẹn mới, hủy lịch, duyệt lịch trống và tin nhắn học viên vẫn được gửi qua Trung tâm thông báo.'**
  String get mentorNotificationChannelUnsupportedNotice;

  /// No description provided for @mentorOpenNotificationCenter.
  ///
  /// In vi, this message translates to:
  /// **'Trung tâm thông báo'**
  String get mentorOpenNotificationCenter;

  /// No description provided for @mentorOpenNotificationCenterSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch hẹn mới, duyệt lịch, khiếu nại và tin nhắn từ học viên.'**
  String get mentorOpenNotificationCenterSubtitle;

  /// No description provided for @placementIssueAttemptLimitReached.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã dùng hết 2 lượt đánh giá cho phạm vi đang chọn. Hãy xem lại kết quả hoặc đổi phạm vi đánh giá.'**
  String get placementIssueAttemptLimitReached;

  /// No description provided for @learnTabRoadmap.
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình'**
  String get learnTabRoadmap;

  /// No description provided for @learnTabLibrary.
  ///
  /// In vi, this message translates to:
  /// **'Thư viện'**
  String get learnTabLibrary;

  /// No description provided for @kanaKanjiDictionaryTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Từ điển Kana → Kanji'**
  String get kanaKanjiDictionaryTooltip;

  /// No description provided for @sharedBankTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng kiến thức'**
  String get sharedBankTitle;

  /// No description provided for @sharedBankSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tài nguyên bạn muốn khám phá'**
  String get sharedBankSubtitle;

  /// No description provided for @sharedBankVocabularyDesc.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá và ghi nhớ từ mới.'**
  String get sharedBankVocabularyDesc;

  /// No description provided for @sharedBankKanjiDesc.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá chữ Hán và cách viết.'**
  String get sharedBankKanjiDesc;

  /// No description provided for @sharedBankGrammarDesc.
  ///
  /// In vi, this message translates to:
  /// **'Nắm vững các cấu trúc tiếng Nhật.'**
  String get sharedBankGrammarDesc;

  /// No description provided for @srsAddToReview.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào SRS'**
  String get srsAddToReview;

  /// No description provided for @srsAddedToReview.
  ///
  /// In vi, this message translates to:
  /// **'Đã có trong SRS'**
  String get srsAddedToReview;

  /// No description provided for @srsEnrollFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể thêm thẻ vào SRS.'**
  String get srsEnrollFailed;

  /// No description provided for @notebookV3WorkspaceTab.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get notebookV3WorkspaceTab;

  /// No description provided for @notebookV3FavoritesTab.
  ///
  /// In vi, this message translates to:
  /// **'Yêu thích'**
  String get notebookV3FavoritesTab;

  /// No description provided for @notebookV3SavedTab.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get notebookV3SavedTab;

  /// No description provided for @notebookV3CollectionsTab.
  ///
  /// In vi, this message translates to:
  /// **'Sổ từ'**
  String get notebookV3CollectionsTab;

  /// No description provided for @notebookV3QuickSave.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhanh'**
  String get notebookV3QuickSave;

  /// No description provided for @notebookV3SearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm ghi chú, thư mục hoặc từ vựng'**
  String get notebookV3SearchHint;

  /// No description provided for @notebookV3NewFolder.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục mới'**
  String get notebookV3NewFolder;

  /// No description provided for @notebookV3NewFile.
  ///
  /// In vi, this message translates to:
  /// **'Tệp mới'**
  String get notebookV3NewFile;

  /// No description provided for @notebookV3NewPage.
  ///
  /// In vi, this message translates to:
  /// **'Trang mới'**
  String get notebookV3NewPage;

  /// No description provided for @srsV2OverviewTab.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get srsV2OverviewTab;

  /// No description provided for @srsV2StudyTab.
  ///
  /// In vi, this message translates to:
  /// **'Phiên học'**
  String get srsV2StudyTab;

  /// No description provided for @srsV2CardsTab.
  ///
  /// In vi, this message translates to:
  /// **'Kho thẻ'**
  String get srsV2CardsTab;

  /// No description provided for @srsV2ModeFlip.
  ///
  /// In vi, this message translates to:
  /// **'Lật thẻ'**
  String get srsV2ModeFlip;

  /// No description provided for @srsV2ModeTyping.
  ///
  /// In vi, this message translates to:
  /// **'Gõ đáp án'**
  String get srsV2ModeTyping;

  /// No description provided for @srsV2ModeMcq.
  ///
  /// In vi, this message translates to:
  /// **'Trắc nghiệm'**
  String get srsV2ModeMcq;

  /// No description provided for @srsV2ModeMixed.
  ///
  /// In vi, this message translates to:
  /// **'Kết hợp'**
  String get srsV2ModeMixed;

  /// No description provided for @practiceSetsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bộ bài luyện tập'**
  String get practiceSetsTitle;

  /// No description provided for @textScanTakePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get textScanTakePhoto;

  /// No description provided for @aiCreditRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Lượt luyện tập còn lại'**
  String get aiCreditRemaining;

  /// No description provided for @homeTeacherLearningTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học cùng Giáo viên'**
  String get homeTeacherLearningTitle;

  /// No description provided for @homeTeacherLearningDescription.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá lớp học, quản lý lịch học và kết nối với giáo viên.'**
  String get homeTeacherLearningDescription;

  /// No description provided for @teacherLearningSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý lớp học nhóm, bài tập, lịch học và kết nối với giáo viên.'**
  String get teacherLearningSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ja', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ja':
      return AppLocalizationsJa();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
