import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/presensi/presensi_screen.dart';
import 'screens/kpi/kpi_dashboard_screen.dart';
import 'screens/project/project_list_screen.dart';
import 'screens/project/kanban_screen.dart';
import 'screens/project/submit_progress_screen.dart';
import 'screens/project/review_submit_task_screen.dart';
import 'screens/approval/atasan_approval_screen.dart';
import 'screens/approval/hrd_approval_screen.dart';
import 'screens/tl/create_project_screen.dart';
import 'screens/tl/create_sprint_screen.dart';
import 'screens/tl/create_task_screen.dart';
import 'screens/tl/sprint_task_screen.dart';
import 'screens/tl/evaluate_kpi_screen.dart';
import 'screens/profile/edit_profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const MobileKpiApp());
}

class MobileKpiApp extends StatelessWidget {
  const MobileKpiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cybers Blitz Nusantara',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryDark),
        textTheme: GoogleFonts.interTextTheme(),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bgLight,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const HomeScreen(),
        '/presensi': (_) => const PresensiScreen(),
        '/kpi': (_) => const KpiDashboardScreen(),
        '/project-list': (_) => const ProjectListScreen(),
        '/kanban': (_) => const KanbanScreen(),
        '/submit-progress': (_) => const SubmitProgressScreen(),
        '/review-submit-task': (_) => const ReviewSubmitTaskScreen(),
        '/atasan-approval': (_) => const AtasanApprovalScreen(),
        '/hrd-approval': (_) => const HrdApprovalScreen(),
        '/create-project': (_) => const CreateProjectScreen(),
        '/create-sprint': (_) => const CreateSprintScreen(),
        '/create-task': (_) => const CreateTaskScreen(),
        '/sprint-task': (_) => const SprintTaskScreen(),
        '/evaluate-kpi': (_) => const EvaluateKpiScreen(),
        '/edit-profile': (_) => const EditProfileScreen(),
      },
    );
  }
}
