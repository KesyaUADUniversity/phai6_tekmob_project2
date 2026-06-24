import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'pages/main_page.dart';
import 'utils/app_colors.dart';

void main() {
  runApp(const EduTrackify());
}

class EduTrackify extends StatelessWidget {
  const EduTrackify({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EduTrackify',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorSchemeSeed: AppColors.primary,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const MainPage(),
    );
  }
}
