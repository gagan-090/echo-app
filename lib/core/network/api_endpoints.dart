class ApiEndpoints {
  // Use 10.0.2.2 for Android emulator localhost, or your computer's IP for physical devices
  static const String baseUrl = 'http://10.0.2.2:4000/api'; 
  
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String register = '/auth/register';
  static const String getMe = '/auth/me';
  
  static const String qrConfirm = '/auth/qr-confirm';
  static const String linkedDevices = '/auth/linked-devices';
  
  static const String conversations = '/conversations';
  static String messages(String convId) => '/conversations/$convId/messages';
  static String conversationKey(String convId) => '/conversations/$convId/key';
  
  static const String upload = '/upload';
}
