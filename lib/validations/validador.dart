import '../validations/validador.dart';

class MyValidators {
  static String? validarCedula(String? value) {
    if (value == null || value.isEmpty) return "La cédula es obligatoria";
    if (value.length != 10) return "Debe tener 10 dígitos";

    try {
      int provincia = int.parse(value.substring(0, 2));
      if (provincia < 1 || provincia > 24) return "Provincia inválida";

      int d10 = int.parse(value.substring(9, 10));
      int suma = 0;
      List<int> coeficientes = [2, 1, 2, 1, 2, 1, 2, 1, 2];

      for (int i = 0; i < 9; i++) {
        int valor = int.parse(value.substring(i, i + 1)) * coeficientes[i];
        suma += (valor >= 10) ? valor - 9 : valor;
      }

      int verificador = (suma % 10 == 0) ? 0 : 10 - (suma % 10);
      
      if (verificador != d10) return "Cédula incorrecta";
    } catch (e) {
      return "Solo se admiten números";
    }

    return null; 
  }

  static String? validarEmail(String? value) {
    if (value == null || !value.contains('@')) return "Email inválido";
    return null;
  }
}