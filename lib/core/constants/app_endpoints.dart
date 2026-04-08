class AppEndpoints {
  // static const baseUrl = 'http://10.0.2.2:8000/api';
  // For physical device use your PC IP:
  static const baseUrl = 'http://192.168.21.17:8000/api';

  // Auth
  static const sendOtp    = '/auth/send-otp';
  static const verifyOtp  = '/auth/verify-otp';
  static const logout     = '/auth/logout';
  static const me         = '/me';

  // Onboarding
  static const languages        = '/languages';
  static const goals            = '/goals';
  static const saveLanguage     = '/onboarding/language';
  static const saveBasicInfo    = '/onboarding/basic-info';
  static const saveDob          = '/onboarding/dob';
  static const saveWeight       = '/onboarding/weight';
  static const saveHeight       = '/onboarding/height';
  static const saveGoals        = '/onboarding/goals';
  static const saveNotification = '/onboarding/notifications';
  static const saveMicrophone   = '/onboarding/microphone';
  static const saveCamera       = '/onboarding/camera';
  static const completeOnboarding = '/onboarding/complete';
  static const onboardingStatus   = '/onboarding/status';

  // Subscription
  static const subscriptionPlans  = '/subscription-plans';
  static const startTrial         = '/subscription/start-trial';
  static const createOrder        = '/subscription/create-order';
  static const verifyPayment      = '/subscription/verify-payment';
  static const subscriptionStatus = '/subscription/status';

  // Chat
  static const startSession  = '/chat/session/start';
  static const sendMessage   = '/chat/send';
  static const chatHistory   = '/chat/history';
  static const chatSessions  = '/chat/sessions';

  // Voice
  static const startVoice  = '/voice/session/start';
  static const sendVoice   = '/voice/send';
  static const endVoice    = '/voice/session/end';

  // Meal
  static const analyzeMeal  = '/meal/analyze';
  static const mealHistory  = '/meal/history';
  static const dailySummary = '/meal/daily-summary';

  // Progress
  static const checkin     = '/progress/checkin';
  static const streak      = '/progress/streak';
  static const summary     = '/progress/summary';

  // Plans PDF
  static const userPlans = '/plans';

  // FAQ
  static const faq = '/faq';
}
