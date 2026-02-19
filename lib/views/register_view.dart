import 'package:flutter/material.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  
  // Controladores para capturar los datos
  final _cedulaController = TextEditingController();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController(); // NUEVO CONTROLADOR

  AutovalidateMode _autoValidate = AutovalidateMode.disabled;

  // --- VALIDACIÓN DE CÉDULA ECUATORIANA (Módulo 10) ---
  String? _validarCedulaEcuador(String? cedula) {
    if (cedula == null || cedula.isEmpty) return 'La cédula es obligatoria';
    if (cedula.length != 10) return 'Debe tener 10 dígitos';
    if (int.tryParse(cedula) == null) return 'Solo se permiten números';

    int provincia = int.parse(cedula.substring(0, 2));
    if (provincia < 1 || (provincia > 24 && provincia != 30)) {
      return 'Código de provincia inválido';
    }

    int tercerDigito = int.parse(cedula[2]);
    if (tercerDigito >= 6) return 'Cédula no válida para persona natural';

    List<int> coeficientes = [2, 1, 2, 1, 2, 1, 2, 1, 2];
    int suma = 0;
    for (int i = 0; i < coeficientes.length; i++) {
      int d = int.parse(cedula[i]);
      int p = d * coeficientes[i];
      if (p >= 10) p -= 9;
      suma += p;
    }

    int digitoVerificador = int.parse(cedula[9]);
    int decenaSuperior = ((suma + 9) ~/ 10) * 10;
    int resultado = decenaSuperior - suma;
    if (resultado == 10) resultado = 0;

    if (resultado != digitoVerificador) return 'Cédula inválida';
    
    return null;
  }

  // --- LÓGICA DE REGISTRO DIRECTO AL DASHBOARD ---
  void _finalizarRegistro() {
    setState(() {
      _autoValidate = AutovalidateMode.always;
    });

    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Registro Exitoso'),
          content: Text('¡Bienvenido ${_nombreController.text}!\nInformación validada correctamente.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Cierra el diálogo
                Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
              },
              child: const Text('ENTRAR AL SISTEMA'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro Oficial PUCE'),
        backgroundColor: const Color.fromARGB(255, 58, 152, 183),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Form(
          key: _formKey,
          autovalidateMode: _autoValidate,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Formulario de Inscripción',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              // CAMPO: CÉDULA
              TextFormField(
                controller: _cedulaController,
                keyboardType: TextInputType.number,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: 'Cédula de Identidad',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                ),
                validator: _validarCedulaEcuador,
              ),
              const SizedBox(height: 15),

              // CAMPO: NOMBRE COMPLETO
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombres y Apellidos Completos',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Ingrese sus nombres';
                  if (value.trim().split(' ').length < 2) return 'Ingrese al menos un nombre y un apellido';
                  return null;
                },
              ),
              const SizedBox(height: 15),

              // CAMPO: CORREO
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correo Electrónico',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Ingrese su correo';
                  if (!value.contains('@')) return 'El correo debe contener @';
                  return null;
                },
              ),
              const SizedBox(height: 15),

              // CAMPO: CONTRASEÑA
              TextFormField(
                controller: _passController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                  helperText: 'Debe contener: "pucetec", Mayúscula, Número y Símbolo',
                  helperMaxLines: 2,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Ingrese contraseña';
                  if (value.contains(' ')) return 'No se permiten espacios';
                  if (!value.contains('pucetec')) return 'Debe contener "pucetec"';
                  if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) return 'Falta una Mayúscula';
                  if (!RegExp(r'(?=.*[0-9])').hasMatch(value)) return 'Falta un número';
                  if (!RegExp(r'(?=.*[!@#\$&*~])').hasMatch(value)) return 'Falta un símbolo';
                  return null;
                },
              ),
              const SizedBox(height: 15),

              // CAMPO: REPETIR CONTRASEÑA (AÑADIDO)
              TextFormField(
                controller: _confirmPassController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirmar Contraseña',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock_reset),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Repita su contraseña';
                  if (value != _passController.text) {
                    return 'Las contraseñas no coinciden';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 35),

              // BOTÓN DE ACCIÓN
              ElevatedButton(
                onPressed: _finalizarRegistro,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: const Color.fromARGB(255, 58, 152, 183),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('VALIDAR Y FINALIZAR', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cedulaController.dispose();
    _nombreController.dispose();
    _emailController.dispose();
    _passController.dispose();
    _confirmPassController.dispose(); // IMPORTANTE: También se debe liberar
    super.dispose();
  }
}