import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../ui/screens/chat_home_screen.dart';

class ChatboxApp extends StatelessWidget {
  const ChatboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chatbox',
      theme: AppTheme.light,
      home: const ChatHomeScreen(),
    );
  }
}
