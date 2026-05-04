import 'dart:io';
import 'sesion.dart';
import '../entities/entities.dart';
import '../utils/database.dart';

abstract class Navegacion {
  static String inicio = "principal";
  static String principal() {
    String opcion;
    do {
      stdout.writeln("""Bienvenido. Elige una opción.
  1. Iniciar sesión
  2. Registrarse
  3. Salir""");
      opcion = stdin.readLineSync() ?? "Error";
      if (_opcionInvalida(opcion, 3)) {
        stdout.writeln("Opcion no válida");
      }
    } while (opcion != "1" && opcion != "2" && opcion != "3");
    if (opcion == "1") {
      return "login";
    } else if (opcion == "2") {
      return "registro";
    } else {
      return "salir";
    }
  }

  static Future<String> registro() async {
    String nombre;
    String nick;
    String password;
    Map<String, String> datos = {};
    do {
      stdout.writeln("""Registro:
    Introduce tu nombre""");
      nombre = stdin.readLineSync() ?? "Error";
      stdout.writeln("Introduce tu usuario");
      nick = stdin.readLineSync() ?? "Error";
      stdout.writeln("Introduce tu contraseña");
      password = stdin.readLineSync() ?? "Error";

      if (nombre.isEmpty || nick.isEmpty || password.isEmpty) {
        stdout.writeln("Ningún campo puede estar vacío");
      }
      if (password.length < 6) {
        stdout.writeln("La contraseña debe tener más de 6 caracteres");
      }
    } while (nombre.isEmpty ||
        nick.isEmpty ||
        password.isEmpty ||
        password.length < 6);

    datos = {"nombre": nombre, "nick": nick, "password": password};
    bool registrado = await Usuario.registro(datos);
    if (registrado) {
      print("Te has registrado correctamente");
      return "principal";
    } else {
      print("El usuario ya existe, vuelve a intentarlo");
    }
    return "registro";
  }

  static Future<String> login() async {
    String nick;
    String password;
    bool datosValidos = false;
    do {
      stdout.writeln("""Inicia sesión:
    Introduce tu usuario""");
      nick = stdin.readLineSync() ?? "Error";
      stdout.writeln("Introduce tu contraseña");
      password = stdin.readLineSync() ?? "Error";

      if (nick.isEmpty || password.isEmpty) {
        stdout.writeln("Ningún campo puede estar vacío");
      } else if (password.length < 6) {
        stdout.writeln("La contraseña no puede tener menos de 6 caracteres.");
      } else {
        datosValidos = true;
      }
    } while (!datosValidos);

    bool esValido = await Sesion.login(nick, password);
    if (esValido) {
      print("Bienvenido ${Sesion.usuario!.nombre}");
      print("¿Qué quieres hacer?");
      return "home";
    } else {
      print("Tu nick o contraseña son incorrectos, adiós");
      return "principal";
    }
  }

  static String home() {
    String opcion;
    do {
      stdout.writeln("""------- INICIO--------
      Elige una opción.
  1. Buscar personaje y reclutar
  2. Adivina el personaje
  3. Mi equipo
  4. Mapa de Naciones
  5. Salir""");
      opcion = stdin.readLineSync() ?? "Error";
      if (_opcionInvalida(opcion, 5)) {
        stdout.writeln("Opcion no válida");
      }
    } while (_opcionInvalida(opcion, 5));

    switch (opcion) {
      case "1":
        return "buscar";
      case "2":
        return "adivinar";
      case "3":
        return "miEquipo";
      case "4":
        return "mapaNaciones";
      default:
        return "principal";
    }
  }

  static Future<String> buscar() async {
    print("Escribe el nombre del personaje que quieres buscar");
    String respuesta = stdin.readLineSync() ?? "Error";
    //Busca el personaje según el String que introduce el usuario.
    Personaje? personaje = await Personaje.obtenerPersonaje(respuesta);
    //Si no existe, salta el error. Si existe, imprime el personaje
    if (personaje == null) {
      print("Error: algo ha ido mal al obtener el personaje");
      return "buscar";
    } else {
      print("""¡Has encontrado el personaje! 
    Nombre: ${personaje.nombre}
    Afiliación: ${personaje.afiliacion}
    Aliados: ${personaje.aliados}
    Enemigos: ${personaje.enemigos}
    """);
      print("¿Quieres reclutarlo?");
      print("""Elige una opción:
      1. Sí.
      2. No.""");
      String opcion = stdin.readLineSync() ?? "";
      if (opcion == "1") {
        bool estaReclutado = await Personaje.insertarPersonaje(personaje);
        if (estaReclutado) {
          print("${personaje.nombre} se ha unido a tu equipo");
        }
      }
      return "home";
    }
  }

  //Elegimos una nación y nos imprime los personajes que pertenecen a ella.
  static Future<String> mapaNaciones() async {
    stdout.writeln("""
\n--- Mapa de Naciones ---
Selecciona una nación para ver sus personajes:
1. Nación del Fuego.
2. Tribu del Agua.
3. Reino de Tierra.
4. Nómadas del Agua.
5. Salir.""");

    String opcion = stdin.readLineSync() ?? "";
    String? nacionSeleccionada;

    switch (opcion) {
      case "1":
        nacionSeleccionada = "Fire Nation";
        break;
      case "2":
        nacionSeleccionada = "Water Tribe";
        break;
      case "3":
        nacionSeleccionada = "Earth Kingdom";
        break;
      case "4":
        nacionSeleccionada = "Air Nomads";
        break;
      default:
        print("Opción no válida.");
        return "mapaNaciones";
    }
    //Llamamos al método que obtiene a todos los personajes con nombre y nación
    List<Personaje> listaPersonajes = await Personaje.all();
    //Filtramos los personajes que coincidan con la nación elegida
    List<Personaje> listaPersonajesFiltrados = listaPersonajes.where((
      personaje,
    ) {
      String afiliacionPersonaje = personaje.afiliacion?.toLowerCase() ?? "";
      String nacionBuscada = nacionSeleccionada?.toLowerCase() ?? "";

      return afiliacionPersonaje.contains(nacionBuscada);
    }).toList();

    print("--- Personajes de la nación: $nacionSeleccionada ---");
    if (listaPersonajesFiltrados.isEmpty) {
      print("No se encontraron personajes en esta nación.");
    } else {
      for (var personaje in listaPersonajesFiltrados) {
        print("${personaje.nombre}");
      }
    }
    return "home";
  }

  static Future<String> miEquipo() async {
    print("----Mi equipo--------");
    var conn = await DataBase.obtenerConexion();
    var resultados = await conn.query(
      'SELECT nombre, afiliacion FROM personajes',
    );
    await conn.close();

    if (resultados.isEmpty) {
      print("Tu equipo está vacío. ¡Ve a reclutar personajes!");
    } else {
      for (var elemento in resultados) {
        print(
          "Personaje: ${elemento['nombre']} | Nación: ${elemento['afiliacion']}",
        );
      }
    }
    return "home";
  }

  static Future<String> adivinar() async {
    print("Bienvenido. Intenta adivinar el personaje en tres intentos");

    Personaje? personajeSecreto = await Personaje.obtenerAleatorio();

    if (personajeSecreto == null) {
      print("Error al obtener personaje");
      return "home";
    }

    int intentos = 3;
    bool correcto = false;

    while (intentos > 0 && !correcto) {
      print("Intentos restantes: $intentos. ¿Quién será?: ");
      String respuesta = stdin.readLineSync() ?? "";

      if (respuesta == personajeSecreto.nombre) {
        print("Has acertado. Era ${personajeSecreto.nombre}.");
        correcto = true;
      } else {
        intentos--;
        print("El personaje tiene ${personajeSecreto.nombre!.length} letras");
        if (intentos > 0) {
          print("Fallaste. ¡Intenta otra vez!");
        }
      }
    }
    if (!correcto) {
      print(
        "Se acabaron los intentos. El personaje era: ${personajeSecreto.nombre}",
      );
    }

    return "home";
  }

  static bool _opcionInvalida(String opcion, int maximo) {
    int? valor = int.tryParse(opcion);
    return valor == null || valor < 1 || valor > maximo;
  }
}
