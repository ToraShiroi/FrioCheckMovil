import 'package:flutter/material.dart';

class CredentialWidget extends StatelessWidget {
  const CredentialWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Colores dinámicos
    final cardColor = isDark ? const Color(0xFF0D131C) : Colors.white;
    final textColor = colorScheme.onSurface;
    final tagBackgroundColor = isDark ? const Color(0xFF2A201A) : const Color(0xFFF6D6C4);
    final tagTextColor = isDark ? const Color(0xFFFBBF24) : const Color(0xFF8B5A2B);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF09101C) : const Color(0xFFF8F9FA),
      
      // 1. APP BAR LIMPIO (Sin flecha)
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, // Esto asegura que Flutter no dibuje una flecha por defecto
        title: Text('CREDENCIAL', 
          style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
        centerTitle: true,
      ),
      
      // 2. CUERPO (La tarjeta central)
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : null,
                  boxShadow: isDark ? [] : [
                    BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10)),
                  ],
                ),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('ICE CREAM CORP', 
                        style: TextStyle(color: isDark ? Colors.grey : Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Pedro Check', 
                        style: TextStyle(color: textColor, fontSize: 28, fontWeight: FontWeight.bold, height: 1.1)),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10)
                            ],
                          ),
                          child: CircleAvatar(
                            backgroundColor: Colors.grey.shade200,
                            child: const Icon(Icons.person_outline, size: 40, color: Colors.grey),
                          ),
                        ),
                        const SizedBox(width: 16),
                        
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: tagBackgroundColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text('VENDEDOR AUTORIZADO', 
                                  style: TextStyle(color: tagTextColor, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                              ),
                              const SizedBox(height: 8),
                              const Text('SECTOR', style: TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              Text('Zona Sur.', 
                                style: TextStyle(color: isDark ? Colors.grey.shade300 : const Color(0xFF1E232C), fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Icon(Icons.badge_outlined, color: Colors.grey.shade400, size: 18),
                        const SizedBox(width: 8),
                        Text('ID: ICC-7729-PT', style: TextStyle(color: isDark ? Colors.grey.shade300 : const Color(0xFF1E232C), fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.calendar_today_outlined, color: Colors.grey.shade400, size: 18),
                        const SizedBox(width: 8),
                        Text('Expira: 12/2026', style: TextStyle(color: isDark ? Colors.grey.shade300 : const Color(0xFF1E232C), fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text('DOCUMENTO DIGITAL AUTÉNTICO', 
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // 3. CÓDIGO QR
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                  border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : null,
                ),
                child: Center(
                  child: Icon(Icons.qr_code_2, size: 80, color: isDark ? Colors.grey : Colors.grey.shade400),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}