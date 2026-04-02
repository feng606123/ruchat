import 'package:get/get.dart';
import '../ui/pages/splash_page.dart';
import '../ui/pages/login_page.dart';
import '../ui/pages/home_page.dart';
import '../ui/pages/chat_page.dart';
import '../ui/pages/contacts_page.dart';
import '../ui/pages/profile_page.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String home = '/home';
  static const String chat = '/chat';
  static const String contacts = '/contacts';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String newGroup = '/new-group';
  static const String groupInfo = '/group-info';

  static List<GetPage> get pages => [
    GetPage(
      name: splash,
      page: () => const SplashPage(),
    ),
    GetPage(
      name: login,
      page: () => const LoginPage(),
    ),
    GetPage(
      name: home,
      page: () => const HomePage(),
    ),
    GetPage(
      name: chat,
      page: () => const ChatPage(),
    ),
    GetPage(
      name: contacts,
      page: () => const ContactsPage(),
    ),
    GetPage(
      name: profile,
      page: () => const ProfilePage(),
    ),
  ];
}
