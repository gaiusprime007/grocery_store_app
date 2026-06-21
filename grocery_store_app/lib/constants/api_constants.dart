/// Constants for API-related operations
class ApiConstants {
  /// Base URL for API requests
  ///
  /// This should match the hostname in the server's SSL certificate
// Live server
  static const String baseUrl = 'http://13.50.252.177:3000';
  // static const String mediaUrl = 'https://media.gwaipro.com';
  // Device
  // static const String baseUrl = 'https://39cc-154-161-104-104.ngrok-free.app';
  // Emulator
  // static const String baseUrl = 'http://127.0.0.1:3000';

  // static const String testBaseUrl = 'http://172.20.10.3:3000';

  // users
  static const String getAllUsers = '/users';
  static const String getCurrentUser = '/users/me';
  static const String getUserById = '/users';
  static const String updateUser = '/users/{id}';
  static const String deleteUsersId = '/users/{id}';

  /// Auth API endpoints

  // Request OTP for both sign-up and login (server will determine based on email existence)
  // static const String signupRequestOtp = '/auth/signup-request-otp';
  // static const String loginRequestOtp = '/auth/login-request-otp';

  // ****************** OTP Endpoints *****************
  // static const String requestOtp = '/auth/request-otp';
  static const String requestOtp = '/auth/request-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resendOtp = '/auth/resend-otp';
  static const String requestSms = '/auth/request-sms-otp';

  // OAuth endpoints
  static const String firebaseAuth = '/auth/firebase';
  static const String googleAuth = '/auth/google';
  static const String appleAuth = '/auth/apple';

  // Token refresh endpoint (if needed)
  static const String refreshToken = '/auth/refresh-tokens';

  static const String notifications = '/users/fcm-token';

  // User endpoints by role
  static const String musicianUsers = '/musicians';
  static const String clientUsers = '/clients';
  static const String studioUsers = '/studios';

  //Feed endpoints
  // Create
  static const String createPost = '/posts';

// Get posts
  static const String getGeneralPost = '/posts';
  static const String getFollowingPosts = '/posts/following-feed';
  static const String getSinglePost = '/posts/{id}';
  static const String getFollowers = '/posts/follows/followers';
  static const String getFollowing = '/posts/follows/following';

// Follow/Unfollow
  static String followUser(String userId) => '/posts/follows/$userId';
  static String unfollowUser(String userId) => '/posts/follows/$userId';

// toggle like/unlike (server will determine action based on current state)
  static const String likePost = '/posts/{id}/likes/toggle';
  static const String unlikePost = '/posts/{id}/likes/toggle';

// Commenting & replying to comments
  static const String commentOnPost = '/posts/{id}/comments';

// Donwload and reporting
  static const String downloadPost = '/posts/{id}/download';
  static const String reportPost = '/posts/{id}/report';

//  Update and delete
  static const String updatePost = '/posts/{id}';
  static const String deletePost = '/posts/{id}';

// Payment
  static const String payments = '/payments';
  static const String getPaymentId = '/payments/{id}';
  static const String updatePaymentId = '/payments/{id}';
  static const String paymentInitialize = '/payments/initialize';
  static const String paymentCallback = '/payments/callback';
  static const String paymentWebhook = '/payments/webhook';

  // bookings
  static const String bookings = '/bookings';
  static const String getBookings = '/bookings/';
  static const String getBookingsId = '/bookings/{id}';
  static const String updateBookingsId = '/bookings/{id}';
  static const String deleteBookingsId = '/bookings/{id}';

  // Chatr
  static const String getAllChats = '/chat/conversations';
  static const String bookingConversation = '/chat/conversations/booking';
  static const String connectionConversation = '/chat/conversations/musician';
  
  static const String getMessagedById = '/chat/conversations/{id}';
  static const String messages =
      '/chat/conversations/{conversationId}/messages';
  static const String markAsRead = '/chat/conversations/{conversationId}/read';
  static const String unreadChatCount = '/chat/unread';

  // Helper method to get user endpoint by role
  static String getUserEndpoint(String role) {
    switch (role.toLowerCase()) {
      case 'musicians':
        return musicianUsers;
      case 'clients':
        return clientUsers;
      case 'studios':
      case 'venues':
        return studioUsers;
      default:
        throw Exception('Invalid user role: $role');
    }
  }
}
