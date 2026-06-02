/// Application-wide string constants
/// 
/// This file contains all the string literals used throughout the application
/// for UI text, labels, and messages.
library;

class AppStrings {
  // Private constructor to prevent instantiation
  AppStrings._();

  // App Name
  static const String appName = 'ChatApp';
  
  // Authentication
  static const String welcomeBack = 'Welcome Back';
  static const String loginTitle = 'Login to your account';
  static const String registerTitle = 'Create your account';
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Password';
  static const String confirmPasswordLabel = 'Confirm Password';
  static const String nameLabel = 'Name';
  static const String phoneLabel = 'Phone Number';
  static const String loginButton = 'Login';
  static const String registerButton = 'Register';
  static const String forgotPassword = 'Forgot Password?';
  static const String noAccount = "Don't have an account?";
  static const String haveAccount = 'Already have an account?';
  static const String signUp = 'Sign Up';
  static const String signIn = 'Sign In';
  static const String logout = 'Logout';
  
  // Validation Messages
  static const String emailRequired = 'Email is required';
  static const String emailInvalid = 'Please enter a valid email';
  static const String passwordRequired = 'Password is required';
  static const String passwordTooShort = 'Password must be at least 6 characters';
  static const String passwordMismatch = 'Passwords do not match';
  static const String nameRequired = 'Name is required';
  static const String phoneRequired = 'Phone number is required';
  static const String phoneInvalid = 'Please enter a valid phone number';
  
  // Home Screen
  static const String chats = 'Chats';
  static const String searchChats = 'Search chats...';
  static const String noChats = 'No chats yet';
  static const String startChatting = 'Start chatting with your friends';
  static const String online = 'Online';
  static const String offline = 'Offline';
  static const String lastSeen = 'Last seen';
  static const String typing = 'typing...';
  
  // Chat Screen
  static const String chat = 'Chat';
  static const String typeMessage = 'Type a message...';
  static const String sendMessage = 'Send';
  static const String attachFile = 'Attach';
  static const String takePhoto = 'Camera';
  static const String chooseFromGallery = 'Gallery';
  static const String chooseFile = 'File';
  static const String recordVoice = 'Voice';
  static const String cancel = 'Cancel';
  static const String today = 'Today';
  static const String yesterday = 'Yesterday';
  static const String noMessages = 'No messages yet';
  static const String startConversation = 'Start a conversation';
  
  // Profile
  static const String profile = 'Profile';
  static const String editProfile = 'Edit Profile';
  static const String save = 'Save';
  static const String about = 'About';
  static const String status = 'Status';
  static const String changePhoto = 'Change Photo';
  static const String removePhoto = 'Remove Photo';
  static const String updateInfo = 'Update Information';
  
  // Settings
  static const String settings = 'Settings';
  static const String darkMode = 'Dark Mode';
  static const String notifications = 'Notifications';
  static const String privacy = 'Privacy';
  static const String security = 'Security';
  static const String help = 'Help';
  static const String aboutApp = 'About App';
  static const String clearCache = 'Clear Cache';
  static const String deleteAccount = 'Delete Account';
  
  // Search
  static const String search = 'Search';
  static const String searchUsers = 'Search users...';
  static const String searchMessages = 'Search messages...';
  static const String noResults = 'No results found';
  static const String tryDifferentSearch = 'Try a different search term';
  
  // Media
  static const String imagePreview = 'Image Preview';
  static const String filePreview = 'File Preview';
  static const String voiceMessage = 'Voice Message';
  static const String download = 'Download';
  static const String share = 'Share';
  static const String delete = 'Delete';
  static const String forward = 'Forward';
  static const String reply = 'Reply';
  
  // Notifications
  static const String notificationsTitle = 'Notifications';
  static const String noNotifications = 'No notifications';
  static const String newMessage = 'New message';
  static const String messageFrom = 'Message from';
  
  // Group Chat
  static const String createGroup = 'Create Group';
  static const String groupName = 'Group Name';
  static const String addParticipants = 'Add Participants';
  static const String groupInfo = 'Group Info';
  static const String leaveGroup = 'Leave Group';
  static const String addMembers = 'Add Members';
  static const String removeMembers = 'Remove Members';
  
  // Loading States
  static const String loading = 'Loading...';
  static const String sending = 'Sending...';
  static const String uploading = 'Uploading...';
  static const String downloading = 'Downloading...';
  static const String pleaseWait = 'Please wait...';
  
  // Error Messages
  static const String error = 'Error';
  static const String somethingWentWrong = 'Something went wrong';
  static const String tryAgain = 'Try Again';
  static const String noInternet = 'No internet connection';
  static const String checkConnection = 'Please check your internet connection';
  
  // Success Messages
  static const String success = 'Success';
  static const String done = 'Done';
  static const String completed = 'Completed';
  
  // Permissions
  static const String cameraPermission = 'Camera Permission';
  static const String microphonePermission = 'Microphone Permission';
  static const String storagePermission = 'Storage Permission';
  static const String grantPermission = 'Grant Permission';
  static const String permissionDenied = 'Permission Denied';
  static const String permissionRequired = 'This permission is required to continue';
  static const String openSettings = 'Open Settings';
  
  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'MMM dd, yyyy HH:mm';
}
