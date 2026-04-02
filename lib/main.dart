import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'app/routes/app_routes.dart';
import 'app/ui/theme/app_theme.dart';
import 'app/services/api_service.dart';
import 'app/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化服务
  await StorageService().init();

  runApp(const RuChatApp());
}

class RuChatApp extends StatelessWidget {
  const RuChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 初始化 API 服务
    final api = ApiService();
    final storage = StorageService();

    // 检查本地存储的登录信息
    if (storage.isLoggedIn()) {
      api.setToken(storage.getToken()!);
      api.setUserId(storage.getUserId()!);
    }

    return GetMaterialApp(
      title: 'РуЧат',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ru', 'RU'),
      ],
      locale: const Locale('ru', 'RU'),
      initialRoute: AppRoutes.login,
      getPages: AppRoutes.pages,
      defaultTransition: Transition.noTransition,
      fallbackLocale: const Locale('ru', 'RU'),
    );
  }
}