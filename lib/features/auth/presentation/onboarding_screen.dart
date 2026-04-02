import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final roles = ref.watch(userRolesProvider);
    final activeRole = ref.watch(activeRoleProvider);
    final userName = ref.watch(userNameProvider);
    final currentRole =
        activeRole ?? (roles.isNotEmpty ? roles.first : 'VENDOR');

    final slides = _getSlidesForRole(currentRole, isDark, userName);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF09101C) : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getRoleColor(currentRole).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getRoleName(currentRole),
                      style: TextStyle(
                        color: _getRoleColor(currentRole),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(
                      'Saltar',
                      style: TextStyle(
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Text(
                    '${_currentPage + 1}',
                    style: TextStyle(
                      color: _getRoleColor(currentRole),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    ' / ${slides.length}',
                    style: TextStyle(
                      color:
                          isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (_currentPage + 1) / slides.length,
                        backgroundColor: isDark
                            ? Colors.grey.shade800
                            : Colors.grey.shade300,
                        valueColor:
                            AlwaysStoppedAnimation(_getRoleColor(currentRole)),
                        minHeight: 6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) => slides[index],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    TextButton.icon(
                      onPressed: () => _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      ),
                      icon: Icon(
                        Icons.arrow_back,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                      label: Text(
                        'Anterior',
                        style: TextStyle(
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 80),
                  if (_currentPage < slides.length - 1)
                    ElevatedButton.icon(
                      onPressed: () => _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getRoleColor(currentRole),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Siguiente'),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: () => context.pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getRoleColor(currentRole),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      icon: const Icon(Icons.check),
                      label: const Text('Entendido'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _getSlidesForRole(String role, bool isDark, String? userName) {
    final primaryColor = _getRoleColor(role);

    switch (role) {
      case 'VENDOR':
      case 'VENDEDOR':
        return _getVendorSlides(isDark, primaryColor, userName);
      case 'TECHNICIAN':
      case 'TECNICO':
        return _getTechnicianSlides(isDark, primaryColor, userName);
      case 'MINORISTA':
      case 'RETAILER':
        return _getRetailerSlides(isDark, primaryColor, userName);
      case 'DRIVER':
      case 'TRANSPORTISTA':
      case 'CARRIER':
        return _getCarrierSlides(isDark, primaryColor, userName);
      default:
        return _getVendorSlides(isDark, primaryColor, userName);
    }
  }

  // ==================== VENDEDOR ====================
  List<Widget> _getVendorSlides(
      bool isDark, Color primaryColor, String? userName) {
    final welcomeName = userName ?? 'Vendedor';
    return [
      _buildSlide(
        icon: Icons.store,
        title: 'Bienvenido, $welcomeName',
        description:
            'Con FrioCheck podrás gestionar tus visitas a clientes, escanear equipos, tomar pedidos y reportar mermas de manera eficiente.',
        color: primaryColor,
        isDark: isDark,
        tip:
            'Este tutorial te guiará paso a paso por las funciones principales.',
      ),
      _buildSlide(
        icon: Icons.nfc,
        title: 'Escanear un Activo',
        description:
            'Para iniciar una visita, necesitas escanear el código NFC del cliente.',
        steps: [
          '1. Ve al menú lateral y selecciona "Escanear Activo"',
          '2. Busca la etiqueta NFC en el equipo del cliente (generalmente cerca del display)',
          '3. Acerca la parte superior de tu celular a la etiqueta',
          '4. Mantén quieto hasta que escuches una vibración o sonido',
        ],
        tip:
            'La etiqueta NFC suele estar en la parte frontal o lateral del equipo.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.person,
        title: 'Registrar Visita',
        description:
            'Después de escanear, verás la información del cliente y sus máquinas.',
        steps: [
          'Podrás ver el nombre del cliente y su dirección',
          'Revisa las máquinas asociadas a ese cliente',
          'Verás el historial de visitas anteriores',
          'Podrás iniciar el registro de la visita',
        ],
        tip:
            'Si no puedes escanear, usa "Entrada Manual" en la parte inferior.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.receipt_long,
        title: 'Realizar un Pedido',
        description: 'Registra los productos que el cliente necesita.',
        steps: [
          'Navega por el catálogo de productos',
          'Agrega productos a la orden con el botón +',
          'Ajusta las cantidades según lo solicitado',
          'Revisa el resumen antes de confirmar',
        ],
        tip: 'Puedes agregar notas especiales a cada producto.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.draw,
        title: 'Firma del Cliente',
        description: 'El cliente debe firmar para confirmar el pedido.',
        steps: [
          'Muestra la pantalla al cliente',
          'El cliente puede firmar con el dedo',
          'Usa "Limpiar" si necesita borrar',
          'Confirma la firma para guardar',
        ],
        tip: 'La firma es obligatoria para validar el pedido.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.trending_up,
        title: 'Tus Métricas',
        description: 'Tu dashboard muestra tu desempeño y objetivos.',
        color: primaryColor,
        isDark: isDark,
        sections: [
          _buildMetricSection(
              'Ventas Hoy', 'El total de ventas realizadas hoy'),
          _buildMetricSection(
              'Objetivo Mensual', 'Tu meta de ventas del mes en curso'),
          _buildMetricSection(
              'Clientes Visitados', 'Cantidad de clientes atendidos hoy'),
        ],
      ),
      _buildSlide(
        icon: Icons.inventory_2,
        title: 'Reportar Mermas',
        description: 'Registra productos vencidos o dañados.',
        steps: [
          'Selecciona la máquina donde encontraste la merma',
          'Agrega los productos afectados',
          'Indica la cantidad y razón (vencido, dañado, otro)',
          'Toma foto si es necesario',
          'Confirma el reporte',
        ],
        tip: 'Las mermas ayudan a mejorar el inventario.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.map,
        title: 'Planificar tu Ruta',
        description: 'Usa el mapa para organizar tus visitas.',
        steps: [
          'Ve a "Mapa de Clientes" desde el menú',
          'Verás todos tus clientes marcados',
          'Filtra por zona o prioridad',
          'Usa la navegación para llegar',
        ],
        tip: 'Organiza tu ruta para optimizar tiempo y combustible.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.history,
        title: 'Historial de Visitas',
        description: 'Revisa todas tus visitas anteriores.',
        color: primaryColor,
        isDark: isDark,
        sections: [
          _buildMetricSection(
              'Por Cliente', 'Historial de visitas a cada cliente'),
          _buildMetricSection(
              'Por Fecha', 'Todas las visitas organizadas por día'),
          _buildMetricSection(
              'Por Estado', 'Pendientes, completadas, canceladas'),
        ],
      ),
      _buildSlide(
        icon: Icons.check_circle,
        title: '¡Listo para Comenzar!',
        description:
            'Ya conoces las funciones principales. Si necesitas ayuda, usa el "Centro de Ayuda" en el menú lateral.',
        color: primaryColor,
        isDark: isDark,
        tip: 'Recuerda: siempre escanea antes de iniciar una visita.',
      ),
    ];
  }

  // ==================== TÉCNICO ====================
  List<Widget> _getTechnicianSlides(
      bool isDark, Color primaryColor, String? userName) {
    final welcomeName = userName ?? 'Técnico';
    return [
      _buildSlide(
        icon: Icons.build_circle,
        title: 'Bienvenido, $welcomeName',
        description:
            'Con FrioCheck podrás gestionar tickets de servicio, escanear equipos y registrar el mantenimiento realizado.',
        color: primaryColor,
        isDark: isDark,
        tip:
            'Este tutorial te guiará paso a paso por las funciones principales.',
      ),
      _buildSlide(
        icon: Icons.nfc,
        title: 'Escanear un Activo',
        description:
            'Para registrar una visita técnica, necesitas escanear el código NFC del equipo.',
        steps: [
          '1. Ve al menú lateral y selecciona "Escanear Activo"',
          '2. Busca la etiqueta NFC en el equipo (parte frontal o lateral)',
          '3. Acerca la parte superior de tu celular a la etiqueta',
          '4. Mantén quieto hasta la confirmación',
        ],
        tip: 'El escaneo te dará acceso al historial del equipo.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.info,
        title: 'Información del Equipo',
        description: 'Después de escanear, verás todos los datos del activo.',
        steps: [
          'Datos del cliente al que pertenece',
          'Modelo y serie del equipo',
          'Historial de mantenimientos anteriores',
          'Garantía y estado actual',
        ],
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.assignment,
        title: 'Gestionar Tickets',
        description:
            'Los tickets son las solicitudes de servicio asignadas a ti.',
        steps: [
          'Ve a "Tickets" desde el menú o el dashboard',
          'Verás tickets: Pendientes, En Progreso, Completados',
          'Selecciona uno para ver detalles',
          'Actualiza el estado conforme avanzas',
        ],
        tip:
            'Mantén los tickets actualizados para que el cliente sepa el progreso.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.build,
        title: 'Registrar Intervención',
        description: 'Documenta el trabajo realizado en cada equipo.',
        steps: [
          'Selecciona el tipo de intervención',
          'Describe el problema encontrado',
          'Documenta la solución aplicada',
          'Agrega repuestos utilizados (si aplica)',
          'Toma fotos del antes y después',
        ],
        tip: 'Un buen registro ayuda en futuras intervenciones.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.inventory,
        title: 'Control de Inventario',
        description: 'Registra los repuestos que uses en cada intervención.',
        steps: [
          'Busca el repuesto en el inventario',
          'Indica la cantidad utilizada',
          'El sistema descontará del stock',
          'Se asocia al ticket correspondiente',
        ],
        tip: 'Mantén el inventario actualizado para un mejor control.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.check_circle,
        title: '¡Listo para Comenzar!',
        description:
            'Ya conoces las funciones principales. Si necesitas ayuda, usa el "Centro de Ayuda" en el menú lateral.',
        color: primaryColor,
        isDark: isDark,
        tip:
            'Recuerda: siempre escanea el equipo antes de iniciar el servicio.',
      ),
    ];
  }

  // ==================== MINORISTA ====================
  List<Widget> _getRetailerSlides(
      bool isDark, Color primaryColor, String? userName) {
    final welcomeName = userName ?? 'Minorista';
    return [
      _buildSlide(
        icon: Icons.storefront,
        title: 'Bienvenido, $welcomeName',
        description:
            'Con FrioCheck podrás ver el estado de tus máquinas, solicitar visitas de vendedores y técnicos, y consultar tu cuenta.',
        color: primaryColor,
        isDark: isDark,
        tip:
            'Este tutorial te guiará paso a paso por las funciones principales.',
      ),
      _buildSlide(
        icon: Icons.build,
        title: 'Tus Máquinas',
        description: 'Consulta el estado de todas tus máquinas FrioCheck.',
        steps: [
          'Ve a "Mis Máquinas" desde el menú',
          'Verás un listado con todas tus máquinas',
          'Cada una muestra: tipo, modelo, estado, última revisión',
          'Estados posibles: Operativa, En Mantenimiento, Alerta',
        ],
        tip: 'Revisa periódicamente el estado de tus máquinas.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.store,
        title: 'Solicitar Vendedor',
        description:
            'Pide la visita de un vendedor para gestionar tus pedidos.',
        steps: [
          'Ve a "Solicitar Vendedor" desde el menú',
          'Selecciona el motivo de tu solicitud',
          'Agrega comentarios adicionales si lo necesitas',
          'Adjunta una foto si es necesario',
          'Envía la solicitud',
        ],
        tip: 'El vendedor se pondrá en contacto contigo pronto.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.support_agent,
        title: 'Solicitar Técnico',
        description: 'Reporta problemas técnicos y solicita mantenimiento.',
        steps: [
          'Ve a "Solicitar Técnico" desde el menú',
          'Describe el problema que detectaste',
          'Selecciona la máquina afectada (si aplica)',
          'Agrega fotos del problema',
          'Envía la solicitud',
        ],
        tip: 'Entre más detalles proporciones, mejor podrán ayudarte.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.receipt,
        title: 'Mis Pedidos',
        description: 'Consulta el historial y estado de tus pedidos.',
        steps: [
          'Ve a "Mis Pedidos" desde el menú',
          'Verás pedidos: Pendientes, En Proceso, Entregados',
          'Toca un pedido para ver los detalles',
          'Puedes ver los productos y fechas',
        ],
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.account_balance_wallet,
        title: 'Estado de Cuenta',
        description: 'Consulta tu información financiera.',
        sections: [
          _buildMetricSection('Por Pagar', 'Monto pendiente de pago'),
          _buildMetricSection('Historial', 'Facturas y pagos anteriores'),
          _buildMetricSection('Vencimientos', 'Próximas fechas de pago'),
        ],
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.check_circle,
        title: '¡Listo para Comenzar!',
        description:
            'Ya conoces las funciones principales. Si necesitas ayuda, usa el "Centro de Ayuda" en el menú lateral.',
        color: primaryColor,
        isDark: isDark,
        tip: 'Recuerda: puedes solicitar vendedor o técnico según necesites.',
      ),
    ];
  }

  // ==================== TRANSPORTISTA ====================
  List<Widget> _getCarrierSlides(
      bool isDark, Color primaryColor, String? userName) {
    final welcomeName = userName ?? 'Transportista';
    return [
      _buildSlide(
        icon: Icons.local_shipping,
        title: 'Bienvenido, $welcomeName',
        description:
            'Con FrioCheck podrás gestionar tus rutas de entrega, confirmar entregas y registrar el estado de la mercancía.',
        color: primaryColor,
        isDark: isDark,
        tip:
            'Este tutorial te guiará paso a paso por las funciones principales.',
      ),
      _buildSlide(
        icon: Icons.route,
        title: 'Tu Ruta de Hoy',
        description: 'Consulta las entregas programadas para el día.',
        steps: [
          'Ve a "Mi Ruta" desde el menú o dashboard',
          'Verás un mapa con todas las entregas',
          'Cada punto muestra: cliente, dirección, hora',
          'Usa la navegación para llegar',
        ],
        tip: 'Organiza tu ruta para optimizar el tiempo de entrega.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.inventory_2,
        title: 'Tu Carga',
        description: 'Consulta los productos que debes entregar.',
        steps: [
          'Ve a "Mi Camión" desde el menú',
          'Verás la lista de productos cargados',
          'Cada item muestra: cantidad, descripción, destino',
          'Confirma la carga al iniciar',
        ],
        tip: 'Verifica que todo esté completo antes de partir.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.check_circle,
        title: 'Confirmar Entregas',
        description: 'Registra cada entrega completada.',
        steps: [
          'Al llegar al destino, confirma la entrega',
          'Escanea el código del cliente si lo hay',
          'Si no hay escaneo, confirma manualmente',
          'El sistema registra hora y ubicación',
        ],
        tip: 'Confirma cada entrega para llevar un registro preciso.',
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.history,
        title: 'Historial de Entregas',
        description: 'Revisa todas las entregas realizadas.',
        steps: [
          'Ve a "Historial" desde el menú',
          'Verás entregas organizadas por fecha',
          'Cada una muestra: cliente, productos, hora',
          'Puedes consultar detalles de entregas pasadas',
        ],
        color: primaryColor,
        isDark: isDark,
      ),
      _buildSlide(
        icon: Icons.check_circle,
        title: '¡Listo para Comenzar!',
        description:
            'Ya conoces las funciones principales. Si necesitas ayuda, usa el "Centro de Ayuda" en el menú lateral.',
        color: primaryColor,
        isDark: isDark,
        tip:
            'Recuerda: confirma cada entrega para mantener un registro preciso.',
      ),
    ];
  }

  Widget _buildSlide({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required bool isDark,
    List<String>? steps,
    List<Widget>? sections,
    String? tip,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: color),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1E232C),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(
              fontSize: 15,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          if (steps != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: steps.map((step) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle, size: 18, color: color),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            step,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1E232C),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          if (sections != null) ...[
            const SizedBox(height: 20),
            ...sections,
          ],
          if (tip != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: color, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tip,
                      style: TextStyle(
                        fontSize: 13,
                        color: color,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildMetricSection(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: _getRoleColor(ref.watch(activeRoleProvider) ?? 'VENDOR'),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'VENDOR':
      case 'VENDEDOR':
        return const Color(0xFF60A5FA);
      case 'TECHNICIAN':
      case 'TECNICO':
        return const Color(0xFF00E5FF);
      case 'MINORISTA':
      case 'RETAILER':
        return const Color(0xFF22D3EE);
      case 'DRIVER':
      case 'TRANSPORTISTA':
      case 'CARRIER':
        return const Color(0xFF3B82F6);
      default:
        return const Color(0xFF00E5FF);
    }
  }

  String _getRoleName(String role) {
    switch (role) {
      case 'VENDOR':
      case 'VENDEDOR':
        return 'VENDEDOR';
      case 'TECHNICIAN':
      case 'TECNICO':
        return 'TECNICO';
      case 'MINORISTA':
      case 'RETAILER':
        return 'MINORISTA';
      case 'DRIVER':
      case 'TRANSPORTISTA':
      case 'CARRIER':
        return 'TRANSPORTISTA';
      default:
        return 'USUARIO';
    }
  }
}
