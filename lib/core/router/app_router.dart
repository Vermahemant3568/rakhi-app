import 'package:go_router/go_router.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/auth/welcome_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/otp_screen.dart';
import '../../screens/onboarding/rakhi_intro_screen.dart';
import '../../screens/onboarding/language_screen.dart';
import '../../screens/onboarding/basic_info_screen.dart';
import '../../screens/onboarding/dob_screen.dart';
import '../../screens/onboarding/weight_screen.dart';
import '../../screens/onboarding/height_screen.dart';
import '../../screens/onboarding/goals_screen.dart';
import '../../screens/onboarding/notification_screen.dart';
import '../../screens/onboarding/microphone_screen.dart';
import '../../screens/onboarding/camera_screen.dart';
import '../../screens/subscription/trial_screen.dart';
import '../../screens/subscription/premium_screen.dart';
import '../../screens/subscription/payment_success_screen.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/chat/voice_screen.dart';
import '../../screens/chat/meal_vision_screen.dart';
import '../../screens/progress/progress_screen.dart';
import '../../screens/progress/checkin_screen.dart';
import '../../screens/plans/plans_screen.dart';
import '../../screens/plans/pdf_viewer_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/settings/faq_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash',     builder: (c, s) => const SplashScreen()),
    GoRoute(path: '/welcome',    builder: (c, s) => const WelcomeScreen()),
    GoRoute(path: '/login',      builder: (c, s) => const LoginScreen()),
    GoRoute(path: '/otp',        builder: (c, s) => OtpScreen(
      mobile: s.extra as String,
    )),
    GoRoute(path: '/intro',      builder: (c, s) => const RakhiIntroScreen()),
    GoRoute(path: '/language',   builder: (c, s) => const LanguageScreen()),
    GoRoute(path: '/basic-info', builder: (c, s) => const BasicInfoScreen()),
    GoRoute(path: '/dob',        builder: (c, s) => const DobScreen()),
    GoRoute(path: '/weight',     builder: (c, s) => const WeightScreen()),
    GoRoute(path: '/height',     builder: (c, s) => const HeightScreen()),
    GoRoute(path: '/goals',      builder: (c, s) => const GoalsScreen()),
    GoRoute(path: '/notifications', builder: (c, s) => const NotificationScreen()),
    GoRoute(path: '/microphone', builder: (c, s) => const MicrophoneScreen()),
    GoRoute(path: '/camera',     builder: (c, s) => const CameraScreen()),
    GoRoute(path: '/trial',      builder: (c, s) => const TrialScreen()),
    GoRoute(path: '/premium',    builder: (c, s) => const PremiumScreen()),
    GoRoute(path: '/payment-success',
      builder: (c, s) => const PaymentSuccessScreen()),
    GoRoute(path: '/chat',       builder: (c, s) => const ChatScreen()),
    GoRoute(path: '/voice',      builder: (c, s) => const VoiceScreen()),
    GoRoute(path: '/meal-vision', builder: (c, s) => const MealVisionScreen()),
    GoRoute(path: '/progress',   builder: (c, s) => const ProgressScreen()),
    GoRoute(path: '/checkin',    builder: (c, s) => const CheckinScreen()),
    GoRoute(path: '/plans',      builder: (c, s) => const PlansScreen()),
    GoRoute(
      path: '/plans/pdf',
      builder: (c, s) => PdfViewerScreen(url: s.uri.queryParameters['url'] ?? ''),
    ),
    GoRoute(path: '/settings',   builder: (c, s) => const SettingsScreen()),
    GoRoute(path: '/faq',        builder: (c, s) => const FaqScreen()),
  ],
);
