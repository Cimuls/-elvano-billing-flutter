import 'package:go_router/go_router.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/reports/presentation/daily_report_screen.dart';
import '../../features/payments/presentation/demo_payment_screen.dart';
final appRouter=GoRouter(initialLocation:'/',routes:[
  GoRoute(path:'/',builder:(_,__)=>const DashboardScreen()),
  GoRoute(path:'/reports',builder:(_,__)=>const DailyReportScreen()),
  GoRoute(path:'/payments/demo',builder:(_,__)=>const DemoPaymentScreen()),
]);
