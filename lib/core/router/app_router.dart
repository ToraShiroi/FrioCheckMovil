import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/domain/user_role.dart';
import '../services/navigation_observer.dart';

// Importaciones de las pantallas reales
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/nfc_scan/presentation/nfc_scan_screen.dart';
import '../../features/asset/presentation/asset_screen.dart';
import '../../features/auth/presentation/recovery_request_screen.dart';
import '../../features/auth/presentation/recovery_success_screen.dart';
import '../../features/auth/presentation/support_center_screen.dart';
import '../../features/auth/presentation/nfc_diagnostic_screen.dart';
import '../../features/auth/presentation/login_diagnostic_screen.dart';
import '../../features/auth/presentation/account_diagnostic_screen.dart';
import '../../features/auth/presentation/app_diagnostic_screen.dart';
import '../../features/auth/presentation/role_selection_screen.dart';
import '../../features/vendedor/dashboard/presentation/seller_dashboard_screen.dart';
import '../../features/shared/presentation/shared_credential_screen.dart';
import '../../features/shared/presentation/profile_screen.dart';
import '../../features/nfc_scan/presentation/nfc_writer_screen.dart'; // Añadido
import '../../features/shared/presentation/change_password_screen.dart';
import '../../features/vendedor/visit/presentation/customer_visit_screen.dart';
import '../../features/nfc_scan/presentation/manual_entry_screen.dart';
import '../../features/maps/presentation/customer_map_screen.dart';
import '../../features/mermas/presentation/mermas_management_screen.dart';
import '../../features/mermas/presentation/mermas_history_screen.dart';
import '../../features/mermas/presentation/mermas_report_screen.dart';
import '../../features/vendedor/visit/presentation/customer_history_screen.dart';
import '../../features/vendedor/orders/presentation/catalog_screen.dart';
import '../../features/vendedor/orders/presentation/order_detail_screen.dart';
import '../../features/vendedor/orders/presentation/order_summary_screen.dart';
import '../../features/vendedor/dashboard/presentation/daily_route_screen.dart';
import '../../features/vendedor/dashboard/presentation/simple_customer_profile_screen.dart';
import '../../features/vendedor/dashboard/presentation/portfolio_metrics_screen.dart';
import '../../features/minorista/dashboard/presentation/retailer_dashboard_screen.dart';
import '../../features/minorista/dashboard/presentation/credential_scanner_screen.dart';
import '../../features/minorista/dashboard/presentation/verification_result_screen.dart';
import '../../features/minorista/dashboard/presentation/request_seller_screen.dart';
import '../../features/minorista/dashboard/presentation/request_support_screen.dart';
import '../../features/minorista/dashboard/presentation/account_statement_screen.dart';
import '../../features/minorista/dashboard/presentation/my_machines_screen.dart';
import '../../features/shared/presentation/report_scan_issue_screen.dart';
import '../../features/shared/presentation/report_incident_screen.dart';
import '../../features/shared/presentation/digital_signature_screen.dart';
import '../../features/tecnico/dashboard/presentation/technician_dashboard_screen.dart';
import '../../features/tecnico/dashboard/presentation/technician_map_screen.dart';
import '../../features/tecnico/dashboard/presentation/technician_visit_screen.dart';
import '../../features/tecnico/dashboard/presentation/technician_daily_route_screen.dart';
import '../../features/tecnico/dashboard/presentation/technician_history_screen.dart';
import '../../features/tecnico/dashboard/presentation/technician_visit_summary_screen.dart';
import '../../features/tecnico/dashboard/presentation/technician_machine_detail_screen.dart';
import '../../features/asset/presentation/asset_history_screen.dart';
import '../../features/tecnico/dashboard/presentation/maintenance_report_screen.dart';
import '../../features/tecnico/dashboard/presentation/repair_report_screen.dart';
import '../../features/carrier/presentation/carrier_dashboard_screen.dart';
// import '../../features/carrier/presentation/driver_profile_screen.dart'; // Removido por ProfileScreen compartido
// import '../../features/carrier/presentation/carrier_identity_screen.dart'; // Removido por SharedCredentialScreen
import '../../features/carrier/presentation/carrier_route_list_screen.dart';
// import '../../features/carrier/presentation/carrier_client_profile_screen.dart'; // Removido
import '../../features/carrier/presentation/carrier_truck_screen.dart';
import '../../features/carrier/presentation/carrier_route_screen.dart';
import '../../features/carrier/presentation/carrier_visit_screen.dart';

/// Pantallas temporales para el setup inicial.
class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => context.push('/nfc-scan'),
                child: const Text('Ir a Escanear Activo (CORE)'),
              ),
            ],
          ),
        ),
      );
}

/// Proveedor global de enrutamiento.
// Aquí centralizamos todas las rutas de la app usando GoRouter.
// Es el mapa maestro que sabe qué pantalla mostrar según la URL.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login', // Siempre arrancamos en la pantalla de login por seguridad.

    //initialLocation: '/role-selection', // Para pruebas rápidas, inicia en selección de rol. Cambiar a '/login' para producción.

    routes: [
      GoRoute(
        path: '/login',
        name: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/home',
        name: '/home',
        builder: (context, state) => const SellerDashboardScreen(),
      ),
      GoRoute(
        path: '/seller-credential',
        builder: (context, state) => const SharedCredentialScreen(),
      ),
      GoRoute(
        path: '/technician-credential',
        builder: (context, state) => const SharedCredentialScreen(),
      ),
      GoRoute(
        path: '/recovery-request',
        builder: (context, state) => const RecoveryRequestScreen(),
      ),
      GoRoute(
        path: '/recovery-success',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return RecoverySuccessScreen(
            identifier: extra['identifier'] as String? ?? '',
            userEmail: extra['email'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: '/support',
        builder: (context, state) => const SupportCenterScreen(),
      ),
      GoRoute(
        path: '/role-selection',
        name: '/role-selection',
        builder: (context, state) {
          final roles = state.extra as List<UserRole>? ?? [];
          return RoleSelectionScreen(availableRoles: roles);
        },
      ),
      GoRoute(
        path: '/nfc-diagnostic',
        builder: (context, state) => const NfcDiagnosticScreen(),
      ),
      GoRoute(
        path: '/login-diagnostic',
        builder: (context, state) => const LoginDiagnosticScreen(),
      ),
      GoRoute(
        path: '/account-diagnostic',
        builder: (context, state) => const AccountDiagnosticScreen(),
      ),
      GoRoute(
        path: '/app-diagnostic',
        builder: (context, state) => const AppDiagnosticScreen(),
      ),
      GoRoute(
        path: '/nfc-writer',
        builder: (context, state) => const NfcWriterScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/credential',
        builder: (context, state) => const SharedCredentialScreen(),
      ),

      // --- RUTAS CRÍTICAS: ESCANEO NFC Y VISITAS ---
      // Estas rutas son complejas porque pasan datos pesados (objetos machine, roles, etc.) 
      // entre pantallas para evitar peticiones repetidas al backend.

      GoRoute(
        path: '/nfc-scan',
        builder: (context, state) {
          // Extraemos el mapa de datos que enviamos desde el dashboard
          final extra = state.extra as Map<String, dynamic>?;

          return NfcScanScreen(
            isEndingVisit: extra?['isEndingVisit'] ?? false,
            expectedNfcId: extra?['expectedNfcId'],
            extra: extra, // <--- PASAMOS EL MAPA COMPLETO AL WIDGET
          );
        },
      ),
      GoRoute(
        path: '/customer-visit',
        name: '/customer-visit',
        builder: (context, state) {
          // Soporta tanto un Map con datos como un String simple (retrocompatibilidad)
          if (state.extra is Map<String, dynamic>) {
            final data = state.extra as Map<String, dynamic>;
            return CustomerVisitScreen(
              nfcId: data['nfcId'] ?? 'INGRESO_MANUAL',
              preFetchedMachine: data['machine'],
            );
          }
          
          final nfcId = state.extra as String? ?? 'INGRESO_MANUAL';
          return CustomerVisitScreen(nfcId: nfcId);
        },
      ),
      GoRoute(
        path: '/manual-entry',
        builder: (context, state) {
          // Recibe la instrucción de si estamos finalizando o no y el rol
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final isEndingVisit = extra['isEndingVisit'] as bool? ?? false;
          final role = extra['role'] as String? ?? 'vendedor';

          return ManualEntryScreen(
            isEndingVisit: isEndingVisit,
            role: role,
            nextRoute: extra['nextRoute'] as String?,
            isMachineExit: extra['isMachineExit'] as bool? ?? false,
            machineId: extra['machineId'] as String?,
            expectedStoreId: extra['expectedStoreId'] as String?, // PASAR ANCLA
          );
        },
      ),
      GoRoute(
        path: '/customer-map',
        builder: (context, state) {
          // Atrapamos los datos que vienen de la ruta
          final lat = double.tryParse(state.uri.queryParameters['lat'] ?? '');
          final lng = double.tryParse(state.uri.queryParameters['lng'] ?? '');
          final name = state.uri.queryParameters['name'] ?? 'Cliente';

          // Se los pasamos a tu pantalla del mapa
          return CustomerMapScreen(
              targetLat: lat, targetLng: lng, targetName: name);
        },
      ),
      GoRoute(
        path: '/mermas',
        builder: (context, state) => const MermasManagementScreen(),
      ),
      GoRoute(
        path: '/mermas/history',
        builder: (context, state) => const MermasHistoryScreen(),
      ),
      GoRoute(
        path: '/mermas/new',
        builder: (context, state) => const MermasReportScreen(),
      ),
      GoRoute(
        path: '/customer-history',
        builder: (context, state) => const CustomerHistoryScreen(),
      ),
      GoRoute(
        path: '/catalog',
        builder: (context, state) => const CatalogScreen(),
      ),
      GoRoute(
        path: '/order-detail/:id',
        builder: (context, state) {
          // Extraemos el ID que viene en la ruta
          final orderId = state.pathParameters['id'] ?? 'Desconocido';
          return OrderDetailScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: '/order-summary',
        builder: (context, state) => const OrderSummaryScreen(),
      ),
      GoRoute(
        path: '/daily-route',
        builder: (context, state) => const DailyRouteScreen(),
      ),
      GoRoute(
        path: '/simple-profile/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return SimpleCustomerProfileScreen(clientId: id);
        },
      ),
      GoRoute(
        path: '/metrics',
        builder: (context, state) => const PortfolioMetricsScreen(),
      ),
      GoRoute(
        path: '/retailer-dashboard',
        name: '/retailer-dashboard',
        builder: (context, state) => const RetailerDashboardScreen(),
      ),
      GoRoute(
        path: '/request-seller',
        builder: (context, state) => const RequestSellerScreen(),
      ),
      GoRoute(
        path: '/request-support',
        builder: (context, state) => const RequestSupportScreen(),
      ),
      GoRoute(
        path: '/minorista/scan-credential',
        builder: (context, state) => const CredentialScannerScreen(),
      ),
      GoRoute(
        path: '/minorista/verification-result',
        builder: (context, state) {
          final data = state.extra as String?;
          return VerificationResultScreen(qrData: data);
        },
      ),
      GoRoute(
        path: '/account-statement',
        builder: (context, state) => const AccountStatementScreen(),
      ),
      GoRoute(
        path: '/my-machines',
        builder: (context, state) => const MyMachinesScreen(),
      ),
      GoRoute(
        path: '/report-scan-issue',
        builder: (context, state) => const ReportScanIssueScreen(),
      ),
      GoRoute(
        path: '/report-incident',
        builder: (context, state) => const ReportIncidentScreen(),
      ),
      GoRoute(
        path: '/digital-signature',
        builder: (context, state) {
          // Extraemos los datos enviados. Si no hay, ponemos valores por defecto.
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final title = extra['title'] as String? ?? 'Firma de Conformidad';
          final documentId = extra['documentId'] as String? ?? 'Documento';
          return DigitalSignatureScreen(title: title, documentId: documentId);
        },
      ),
      // --- SECCIÓN TÉCNICO ---
      // Todo lo relacionado con el flujo de trabajo de reparación y mantenimiento.
      GoRoute(
        path: '/technician-dashboard',
        name: '/technician-dashboard',
        builder: (context, state) => const TechnicianDashboardScreen(),
      ),
      GoRoute(
        path: '/technician-profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/technician-map',
        builder: (context, state) {
          final filterName = state.uri.queryParameters['name'];
          return TechnicianMapScreen(filterName: filterName);
        },
      ),
      GoRoute(
        path: '/technician-visit/:clientId',
        name: '/technician-visit',
        builder: (context, state) {
          final clientId = state.pathParameters['clientId'] ?? '';
          final extra = state.extra as Map<String, dynamic>?; // Capturar datos pre-cargados
          return TechnicianVisitScreen(
            clientId: clientId,
            preFetchedMachine: extra?['machine'],
          );
        },
      ),
      GoRoute(
        path: '/technician-route',
        builder: (context, state) => const TechnicianDailyRouteScreen(),
      ),
      GoRoute(
        path: '/technician-history',
        builder: (context, state) => const TechnicianHistoryScreen(),
      ),
      GoRoute(
        path: '/technician-visit-summary/:visitId',
        builder: (context, state) {
          final visitId = state.pathParameters['visitId'] ?? '';
          return TechnicianVisitSummaryScreen(visitId: visitId);
        },
      ),
      GoRoute(
        path: '/technician-machine/:machineId',
        builder: (context, state) {
          final machineId = state.pathParameters['machineId'] ?? '';
          return TechnicianMachineDetailScreen(machineId: machineId);
        },
      ),
      GoRoute(
        path: '/asset/:id',
        builder: (context, state) {
          final assetId = state.pathParameters['id'] ?? '';
          return AssetScreen(assetId: assetId);
        },
      ),
      GoRoute(
        path: '/asset-history/:id',
        builder: (context, state) {
          final assetId = state.pathParameters['id'] ?? '';
          return AssetHistoryScreen(assetId: assetId);
        },
      ),
      GoRoute(
        path: '/maintenance-report/:id',
        builder: (context, state) {
          final assetId = state.pathParameters['id'] ?? '';
          return MaintenanceReportScreen(assetId: assetId);
        },
      ),
      GoRoute(
        path: '/repair-report/:id',
        builder: (context, state) {
          final assetId = state.pathParameters['id'] ?? '';
          return RepairReportScreen(assetId: assetId);
        },
      ),
      GoRoute(
        path: '/carrier-dashboard',
        name: '/carrier-dashboard',
        builder: (context, state) => const DriverDashboardScreen(),
      ),
      GoRoute(
        path: '/driver-profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/carrier-identity',
        builder: (context, state) => const SharedCredentialScreen(),
      ),
      GoRoute(
        path: '/carrier-route-list',
        builder: (context, state) => const CarrierRouteListScreen(),
      ),
      GoRoute(
        path: '/carrier-truck',
        builder: (context, state) => const CarrierTruckScreen(),
      ),
      GoRoute(
        path: '/carrier-route-map',
        builder: (context, state) => const CarrierRouteScreen(),
      ),
      GoRoute(
        path: '/carrier-client-profile/:id',
        builder: (context, state) {
          final clientId = state.pathParameters['id'] ?? '';
          return SimpleCustomerProfileScreen(clientId: clientId);
        },
      ),
      GoRoute(
        path: '/carrier-visit/:id',
        name: '/carrier-visit',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return CarrierVisitScreen(assetId: id);
        },
      ),
    ],
    // El observer nos ayuda a rastrear la navegación y aplicar seguridad (como bloquear el botón atrás).
    observers: [AppNavigationObserver()],
  );
});
