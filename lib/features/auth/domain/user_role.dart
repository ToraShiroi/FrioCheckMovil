enum UserRole {
  vendor,
  technician,
  carrier,
  retailer;

  /// Normaliza un string del backend a un UserRole enum.
  /// Maneja variaciones como "TECNICO", "TECHNICIAN", "DRIVER", "TRANSPORTISTA", etc.
  static UserRole? fromString(String? role) {
    if (role == null) return null;
    final r = role.toUpperCase().trim();

    if (r == 'VENDOR' || r == 'VENDEDOR' || r == 'SELLER') {
      return UserRole.vendor;
    }
    if (r == 'TECHNICIAN' || r == 'TECNICO') {
      return UserRole.technician;
    }
    if (r == 'CARRIER' || r == 'DRIVER' || r == 'TRANSPORTISTA') {
      return UserRole.carrier;
    }
    if (r == 'RETAILER' || r == 'MINORISTA') {
      return UserRole.retailer;
    }

    return null;
  }

  /// Retorna el nombre legible para mostrar en la UI.
  String get displayName {
    switch (this) {
      case UserRole.vendor:
        return 'Vendedor';
      case UserRole.technician:
        return 'Técnico';
      case UserRole.carrier:
        return 'Transportista';
      case UserRole.retailer:
        return 'Minorista';
    }
  }

  /// Retorna una etiqueta completa y formal para credenciales.
  String get fullLabel {
    switch (this) {
      case UserRole.vendor:
        return 'VENDEDOR AUTORIZADO';
      case UserRole.technician:
        return 'SERVICIO TÉCNICO AUTORIZADO';
      case UserRole.carrier:
        return 'TRANSPORTISTA AUTORIZADO';
      case UserRole.retailer:
        return 'MINORISTA AUTORIZADO';
    }
  }

  /// Retorna la ruta inicial para cada rol.
  String get initialRoute {
    switch (this) {
      case UserRole.vendor:
        return '/home';
      case UserRole.technician:
        return '/technician-dashboard';
      case UserRole.carrier:
        return '/carrier-dashboard';
      case UserRole.retailer:
        return '/retailer-dashboard';
    }
  }
}
