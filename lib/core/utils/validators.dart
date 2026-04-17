import 'package:flutter/services.dart';

class Validators {
  /// Valida si un email es sintácticamente correcto
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor, ingresa un correo electrónico.';
    }
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Ingresa un formato de correo válido (ej: usuario@ejemplo.com).';
    }
    return null;
  }

  /// Valida si un RUT es válido (formato y dígito verificador)
  static String? validateRut(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor, ingresa un RUT.';
    }
    
    // Limpiar puntos y guiones para el cálculo
    final cleanRut = value.replaceAll('.', '').replaceAll('-', '').toUpperCase();
    
    if (cleanRut.length < 8) {
      return 'RUT demasiado corto.';
    }

    final numbers = cleanRut.substring(0, cleanRut.length - 1);
    final dv = cleanRut.substring(cleanRut.length - 1);

    if (_calculateDV(numbers) != dv) {
      return 'El RUT ingresado no es válido.';
    }

    return null;
  }

  static String _calculateDV(String rut) {
    int suma = 0;
    int multiplicador = 2;
    for (int i = rut.length - 1; i >= 0; i--) {
      suma += int.parse(rut[i]) * multiplicador;
      multiplicador = multiplicador == 7 ? 2 : multiplicador + 1;
    }
    int resto = 11 - (suma % 11);
    if (resto == 11) return '0';
    if (resto == 10) return 'K';
    return resto.toString();
  }
}

/// Formateador para campos de RUT que añade puntos y guion en tiempo real
class RutFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue.copyWith(text: '');

    // 1. Limpiar caracteres no permitidos (solo números y K)
    String input = newValue.text.replaceAll(RegExp(r'[^0-9kK]'), '').toUpperCase();

    // 2. Filtrar para que la K solo esté al final
    String cleanText = "";
    for (int i = 0; i < input.length; i++) {
      if (RegExp(r'[0-9]').hasMatch(input[i])) {
        cleanText += input[i];
      } else if (input[i] == 'K' && i == input.length - 1) {
        cleanText += input[i];
      }
    }

    // 3. Limitar a 9 caracteres (máximo RUT chileno)
    if (cleanText.length > 9) cleanText = cleanText.substring(0, 9);

    // 4. Aplicar formato XX.XXX.XXX-X
    String formatted = '';
    if (cleanText.length > 1) {
      String dv = cleanText.substring(cleanText.length - 1);
      String numbers = cleanText.substring(0, cleanText.length - 1);

      String formattedNumbers = '';
      for (int i = numbers.length - 1, j = 1; i >= 0; i--, j++) {
        formattedNumbers = numbers[i] + formattedNumbers;
        if (j % 3 == 0 && i != 0) {
          formattedNumbers = '.$formattedNumbers';
        }
      }
      formatted = '$formattedNumbers-$dv';
    } else {
      formatted = cleanText;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
