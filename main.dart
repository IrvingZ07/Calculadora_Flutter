import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculadora Flutter',
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      home: const Calculadora(),
    );
  }
}

class Calculadora extends StatefulWidget {
  const Calculadora({super.key});

  @override
  State<Calculadora> createState() => _CalculadoraState();
}

class _CalculadoraState extends State<Calculadora> {
  String inputExpression = '';
  String result = '0';
  bool isDarkMode = false;

  void onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        inputExpression = '';
        result = '0';
      } else if (value == '=') {
        evaluarOperacion();
      } else {
        if (esOperador(value) &&
            inputExpression.isNotEmpty &&
            esOperador(inputExpression.substring(inputExpression.length - 1))) {
          inputExpression = inputExpression.substring(0, inputExpression.length - 1) + value;
          return;
        }
        if (inputExpression.isEmpty && (value == '*' || value == '/')) return;
        inputExpression += value;
      }
    });
  }

  bool esOperador(String x) {
    return x == '+' || x == '-' || x == '*' || x == '/';
  }

  void evaluarOperacion() {
    if (inputExpression.isEmpty) return;
    if (esOperador(inputExpression.substring(inputExpression.length - 1))) return;

    try {
      Parser p = Parser();
      Expression exp = p.parse(inputExpression);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      if (eval.isInfinite || eval.isNaN) {
        result = "Error";
      } else {
        result = (eval % 1 == 0) ? eval.toInt().toString() : eval.toStringAsFixed(2);
      }
    } catch (e) {
      result = "Error";
    }
  }

  // --- COLORES ---
  Color get bgColor => isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
  Color get displayColor => isDarkMode ? Colors.white : Colors.black;
  Color get btnBg => isDarkMode ? const Color(0xFF2C2C2C) : const Color(0xFFBBD1DC); // Color azulito de tu imagen
  Color get btnText => isDarkMode ? Colors.white : const Color(0xFF1D3248);
  Color get btnOpBg => isDarkMode ? const Color(0xFF4B5EFC) : const Color(0xFF1D3248); // Azul oscuro para operadores
  Color get btnOpText => Colors.white;

  Widget buildDisplay() {
    return Expanded(
      flex: 1, // El display ocupa menos espacio proporcionalmente
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        color: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              inputExpression,
              style: TextStyle(fontSize: 24, color: displayColor.withOpacity(0.6)),
              maxLines: 1,
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                result,
                style: TextStyle(fontSize: 55, fontWeight: FontWeight.bold, color: displayColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget de Botón Rectangular Redondeado (Como tu imagen)
  Widget boton(String text, bool isLandscape) {
    Color fondo = btnBg;
    Color texto = btnText;
    FontWeight peso = FontWeight.bold;

    // Estilos especiales
    if (esOperador(text) || text == '=') {
      fondo = btnOpBg;
      texto = btnOpText;
    } else if (text == 'C') {
      fondo = Colors.redAccent.shade100;
      texto = Colors.red.shade900;
    }

    return Container(
      margin: EdgeInsets.all(isLandscape ? 4 : 8), // Menos margen en horizontal para que quepan
      child: ElevatedButton(
        onPressed: () => onButtonPressed(text),
        style: ElevatedButton.styleFrom(
          backgroundColor: fondo,
          foregroundColor: texto,
          padding: const EdgeInsets.all(0), // Quitar padding interno para centrar
          elevation: 2,
          // AQUÍ ESTÁ LA CLAVE: RoundedRectangleBorder
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16), 
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: isLandscape ? 20 : 32, // Letra un poco más chica en landscape
            fontWeight: peso,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Definimos el orden de los botones.
    // Para landscape, usamos una lista que se adapte al flujo horizontal.
    final List<String> botones = [
      'C', '(', ')', '/', 
      '7', '8', '9', '*', 
      '4', '5', '6', '-', 
      '1', '2', '3', '+', 
      '0', '.', '=', '' 
    ];

    // Lista reordenada específicamente para Landscape si quieres que se vea "largo"
    // Usaremos la misma lista pero el GridView hará la magia de acomodarlos en filas largas.

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Calculadora", style: TextStyle(color: displayColor)),
        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode, color: displayColor),
            onPressed: () => setState(() => isDarkMode = !isDarkMode),
          ),
        ],
      ),
      body: OrientationBuilder(
        builder: (context, orientation) {
          final isLandscape = orientation == Orientation.landscape;
          
          // Lógica de columnas:
          // Vertical: 4 columnas (Estándar)
          // Horizontal: 10 columnas (Para que queden en 2 filas largas abajo)
          final int crossAxisCount = isLandscape ? 10 : 4; 
          
          // Aspect Ratio (Ancho / Alto de cada botón):
          // En landscape queremos botones más anchos (rectangulares)
          final double ratio = isLandscape ? 2.0 : 1.1;

          return Column(
            children: [
              buildDisplay(),
              // Area de botones
              Expanded(
                flex: isLandscape ? 1 : 2, // En landscape los botones ocupan menos altura proporcional
                child: Container(
                  padding: const EdgeInsets.all(10),
                  child: GridView.builder(
                    itemCount: botones.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: ratio,
                      crossAxisSpacing: 5,
                      mainAxisSpacing: 5,
                    ),
                    itemBuilder: (context, index) {
                      if (botones[index].isEmpty) return const SizedBox();
                      return boton(botones[index], isLandscape);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}