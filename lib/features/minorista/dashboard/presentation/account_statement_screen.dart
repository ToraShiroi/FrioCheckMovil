import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:FrioCheck/features/shared/presentation/widgets/app_user_avatar.dart';

class AccountStatementScreen extends StatelessWidget {
  const AccountStatementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF131B2A) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E232C);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryCyan =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final greenColor = const Color(0xFF10B981);
    final redColor = const Color(0xFFEF4444);

    // MOCK DATA: Facturas del cliente
    final List<Map<String, dynamic>> pendingInvoices = [
      {
        'id': 'FAC-0992',
        'date': '15 Oct 2023',
        'dueDate': '30 Oct 2023',
        'amount': 45000,
        'isOverdue': false
      },
      {
        'id': 'FAC-0841',
        'date': '01 Oct 2023',
        'dueDate': '15 Oct 2023',
        'amount': 12500,
        'isOverdue': true
      },
    ];

    final List<Map<String, dynamic>> paidInvoices = [
      {
        'id': 'FAC-0773',
        'date': '15 Sep 2023',
        'paidDate': '28 Sep 2023',
        'amount': 85000
      },
      {
        'id': 'FAC-0612',
        'date': '01 Sep 2023',
        'paidDate': '12 Sep 2023',
        'amount': 42000
      },
    ];

    // Cálculo de deuda total
    double totalDebt =
        pendingInvoices.fold(0, (sum, item) => sum + item['amount']);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: primaryCyan),
            onPressed: () => context.pop(),
          ),
          title: Text('Estado de Cuenta',
              style: TextStyle(
                  color: primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          actions: [
            AppUserAvatar(),
            const SizedBox(width: 16),
          ],
          bottom: TabBar(
            indicatorColor: primaryCyan,
            labelColor: primaryCyan,
            unselectedLabelColor: secondaryText,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(text: 'POR PAGAR'),
              Tab(text: 'HISTORIAL'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // --- PESTAÑA 1: POR PAGAR ---
            SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TARJETA DE RESUMEN DE DEUDA
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: redColor.withOpacity(0.3)),
                      boxShadow: isDark
                          ? []
                          : [
                              BoxShadow(
                                  color: Colors.red.withOpacity(0.05),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5))
                            ],
                    ),
                    child: Column(
                      children: [
                        Text('DEUDA TOTAL VIGENTE',
                            style: TextStyle(
                                color: secondaryText,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5)),
                        const SizedBox(height: 8),
                        Text('\$${totalDebt.toStringAsFixed(0)}',
                            style: TextStyle(
                                color: primaryText,
                                fontSize: 40,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                              color: redColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20)),
                          child: Text('Tienes 1 factura vencida',
                              style: TextStyle(
                                  color: redColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  Text('FACTURAS PENDIENTES',
                      style: TextStyle(
                          color: secondaryText,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5)),
                  const SizedBox(height: 16),

                  ...pendingInvoices.map((invoice) {
                    final isOverdue = invoice['isOverdue'] as bool;
                    return _buildInvoiceCard(
                        context: context,
                        invoiceId: invoice['id'],
                        dateText: 'Vence el ${invoice['dueDate']}',
                        amount: '\$${invoice['amount']}',
                        iconColor: isOverdue ? redColor : primaryCyan,
                        statusText: isOverdue ? 'VENCIDA' : 'PENDIENTE',
                        statusColor: isOverdue ? redColor : primaryCyan,
                        cardColor: cardColor,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        isDark: isDark,
                        actionText: 'Pagar',
                        onTapAction: () {
                          // TODO: Lógica de pasarela de pago o reporte
                        });
                  }),
                ],
              ),
            ),

            // --- PESTAÑA 2: HISTORIAL DE PAGOS ---
            SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ÚLTIMOS PAGOS REALIZADOS',
                      style: TextStyle(
                          color: secondaryText,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5)),
                  const SizedBox(height: 16),
                  ...paidInvoices.map((invoice) {
                    return _buildInvoiceCard(
                        context: context,
                        invoiceId: invoice['id'],
                        dateText: 'Pagado el ${invoice['paidDate']}',
                        amount: '\$${invoice['amount']}',
                        iconColor: greenColor,
                        statusText: 'PAGADO',
                        statusColor: greenColor,
                        cardColor: cardColor,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        isDark: isDark,
                        actionText: 'Ver Recibo',
                        onTapAction: () {
                          // TODO: Descargar PDF
                        });
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET REUTILIZABLE PARA LAS TARJETAS DE FACTURA
  Widget _buildInvoiceCard({
    required BuildContext context,
    required String invoiceId,
    required String dateText,
    required String amount,
    required Color iconColor,
    required String statusText,
    required Color statusColor,
    required Color cardColor,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
    required String actionText,
    required VoidCallback onTapAction,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color:
                isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 4))
              ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.receipt_long, color: iconColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Factura $invoiceId',
                        style: TextStyle(
                            color: primaryText,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(dateText,
                        style: TextStyle(color: secondaryText, fontSize: 12)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(amount,
                      style: TextStyle(
                          color: primaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(statusText,
                      style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () {}, // Descargar detalle
                icon: Icon(Icons.picture_as_pdf_outlined,
                    color: secondaryText, size: 18),
                label: Text('Descargar',
                    style: TextStyle(color: secondaryText, fontSize: 13)),
              ),
              ElevatedButton(
                onPressed: onTapAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: statusColor,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
                child: Text(actionText,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          )
        ],
      ),
    );
  }
}
