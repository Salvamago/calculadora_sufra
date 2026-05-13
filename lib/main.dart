import 'package:flutter/material.dart';

void main() => runApp(const CalculadoraToxicaApp());

class CalculadoraToxicaApp extends StatelessWidget {
  const CalculadoraToxicaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const CalculadoraToxica(),
    );
  }
}

class CalculadoraToxica extends StatefulWidget {
  const CalculadoraToxica({super.key});
  @override
  State<CalculadoraToxica> createState() => _CalculadoraToxicaState();
}

class _CalculadoraToxicaState extends State<CalculadoraToxica> {
  String pantalla = "0";          
  String historial = "";          
  double resultadoAcumulado = 0;  // El resultado real de lo que el espectador hizo
  String ultimaOperacion = "";    
  
  String numeroForzadoStr = "";   // Tu secreto (ej: "1000")
  String numeroNecesarioStr = ""; // Lo que falta para llegar al secreto (ej: "970")
  
  int contadorOperadores = 0;     
  int indiceForzado = 0;          
  bool operacionTerminada = false;

  void logicaBotones(String label) {
    setState(() {
      // 1. GRABAR EL SECRETO
      if (label == "C") {
        if (pantalla != "0" && contadorOperadores == 0) {
          numeroForzadoStr = pantalla;
        }
        _reiniciarTodo();
      } 
      
      // 2. OPERADORES (+, -, x, ÷)
      else if (["+", "-", "x", "÷"].contains(label)) {
        double valorActual = double.tryParse(pantalla) ?? 0;
        
        if (contadorOperadores == 0) {
          resultadoAcumulado = valorActual;
        } else {
          _ejecutarCalculoReal(valorActual);
        }

        contadorOperadores++;
        ultimaOperacion = label;
        historial = "${_formatear(resultadoAcumulado)} $label";
        pantalla = "0";

        // Al llegar al SEGUNDO operador, calculamos qué número "necesitamos"
        if (contadorOperadores == 2 && numeroForzadoStr.isNotEmpty) {
          double secreto = double.parse(numeroForzadoStr);
          double diferencia = 0;

          // Calculamos según la última operación elegida
          if (ultimaOperacion == "+") diferencia = secreto - resultadoAcumulado;
          if (ultimaOperacion == "-") diferencia = resultadoAcumulado - secreto;
          if (ultimaOperacion == "x") diferencia = secreto / (resultadoAcumulado == 0 ? 1 : resultadoAcumulado);
          if (ultimaOperacion == "÷") diferencia = resultadoAcumulado / (secreto == 0 ? 1 : secreto);

          numeroNecesarioStr = _formatear(diferencia).replaceAll("-", ""); // Guardamos el valor absoluto para escribirlo
          indiceForzado = 0;
        }
      } 
      
      // 3. IGUAL
      else if (label == "=") {
        if (numeroForzadoStr.isNotEmpty && contadorOperadores >= 2) {
          pantalla = numeroForzadoStr;
        } else {
          _ejecutarCalculoReal(double.tryParse(pantalla) ?? 0);
          pantalla = _formatear(resultadoAcumulado);
        }
        historial = "";
        operacionTerminada = true;
        contadorOperadores = 0;
      }

      // 4. NÚMEROS
      else {
        if (operacionTerminada) {
          pantalla = label;
          operacionTerminada = false;
          return;
        }

        // LÓGICA DE FORZAJE MATEMÁTICO (En el tercer número)
        if (contadorOperadores >= 2 && numeroForzadoStr.isNotEmpty) {
          if (indiceForzado < numeroNecesarioStr.length) {
            String digito = numeroNecesarioStr[indiceForzado];
            pantalla = (pantalla == "0") ? digito : pantalla + digito;
            indiceForzado++;
          }
        } else {
          // Escritura libre
          if (pantalla == "0") {
            pantalla = label;
          } else {
            pantalla += label;
          }
        }
      }
    });
  }

  void _ejecutarCalculoReal(double valor) {
    if (ultimaOperacion == "+") resultadoAcumulado += valor;
    if (ultimaOperacion == "-") resultadoAcumulado -= valor;
    if (ultimaOperacion == "x") resultadoAcumulado *= valor;
    if (ultimaOperacion == "÷") {
      if (valor != 0) resultadoAcumulado /= valor;
    }
  }

  String _formatear(double n) {
    if (n == n.toInt()) return n.toInt().toString();
    return n.toStringAsFixed(2);
  }

  void _reiniciarTodo() {
    pantalla = "0";
    historial = "";
    resultadoAcumulado = 0;
    ultimaOperacion = "";
    contadorOperadores = 0;
    indiceForzado = 0;
    operacionTerminada = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.all(24),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(historial, style: const TextStyle(fontSize: 30, color: Colors.grey)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(pantalla, style: const TextStyle(fontSize: 90, color: Colors.white, fontWeight: FontWeight.w300)),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: crearFila(["C", "+/-", "%", "÷"])),
            Expanded(child: crearFila(["7", "8", "9", "x"])),
            Expanded(child: crearFila(["4", "5", "6", "-"])),
            Expanded(child: crearFila(["1", "2", "3", "+"])),
            Expanded(child: crearFila(["0", ".", "="])),
          ],
        ),
      ),
    );
  }

  Widget crearFila(List<String> etiquetas) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: etiquetas.map((label) => Expanded(
        flex: label == "0" ? 2 : 1,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton(
            onPressed: () => logicaBotones(label),
            style: ElevatedButton.styleFrom(
              backgroundColor: _obtenerColor(label),
              shape: label == "0" ? const StadiumBorder() : const CircleBorder(),
            ),
            child: Text(label, style: TextStyle(fontSize: 32, color: label == "C" ? Colors.black : Colors.white)),
          ),
        ),
      )).toList(),
    );
  }

  Color _obtenerColor(String l) {
    if (l == "C") return const Color(0xFFA5A5A5);
    if (["÷", "x", "-", "+", "="].contains(l)) return const Color(0xFFFF9F0A);
    return const Color(0xFF333333);
  }
}