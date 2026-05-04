import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mysql1/mysql1.dart';
import '../utils/utils.dart';

class Personaje {
  String? idPersonaje;
  String? nombre;
  String? afiliacion;
  late List<String> aliados;
  late List<String> enemigos;

  //Constructor
  Personaje({
    required this.idPersonaje,
    required this.nombre,
    required this.afiliacion,
    required this.aliados,
    required this.enemigos,
  });

  //Constructor que solo obtiene nombre y nación para la opción Mapas de Naciones
  Personaje.segunNacion({required this.nombre, required this.afiliacion});
  //Constructor que solo obtiene nombre para el Adivina el personaje
  Personaje.soloNombre({required this.nombre});

  //Obtiene el personaje de la API
  Personaje.fromApi(Map<String, dynamic> data) {
    idPersonaje = data['_id'] ?? "";
    nombre = data['name'] ?? "Desconocido";
    afiliacion = data['affiliation'] ?? "Nómada";
    if (data['allies'] != null) {
      aliados = List<String>.from(data['allies']);
    }
    if (data['enemies'] != null) {
      enemigos = List<String>.from(data['enemies']);
    }
  }
  //Obtiene personaje de la BBDD
  Personaje.fromDataBase(ResultRow row) {
    idPersonaje = row['idPersonaje'].toString();
    nombre = row['nombre'];
    afiliacion = row['afiliacion'];
    aliados = (row['aliados'] as String).split(', ');
    enemigos = (row['enemigos'] as String).split(', ');
  }

  //Método para obtener el personaje por nombre de la API
  static Future<Personaje?> obtenerPersonaje(String nombreBuscado) async {
    var url = Uri.parse(
      "https://last-airbender-api.fly.dev/api/v1/characters?name=$nombreBuscado",
    );
    try {
      var response = await http.get(url);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data is List && data.isNotEmpty) {
          return Personaje.fromApi(data[0]);
        }
      }
    } catch (error) {
      print("Error de conexión: $error");
    }
    return null;
  }

  //Obtiene todos los personajes filtrados por nombre y nación
  static Future<List<Personaje>> all() async {
    var url = Uri.parse(
      "https://last-airbender-api.fly.dev/api/v1/characters?perPage=300",
    );
    try {
      var response = await http.get(url);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        List<Personaje> listadePersonajes = [];

        for (var elemento in data) {
          String nombre = elemento['name'] ?? "";
          String? nacion = elemento['affiliation'];

          listadePersonajes.add(
            Personaje.segunNacion(nombre: nombre, afiliacion: nacion),
          );
        }
        return listadePersonajes;
      }
    } catch (error) {
      print("Error de conexión: $error");
    }
    return [];
  }

  static Future<bool> insertarPersonaje(Personaje personaje) async {
    MySqlConnection conn = await DataBase.obtenerConexion();
    try {
      await conn.query(
        'INSERT INTO personajes (nombre, afiliacion) VALUES (?, ?)',
        [personaje.nombre, personaje.afiliacion],
      );
      return true;
    } catch (error) {
      print("Error al guardar reclutar: $error");
      return false;
    } finally {
      await conn.close();
    }
  }

  static Future<Personaje?> obtenerAleatorio() async {
    var url = Uri.parse(
      "https://last-airbender-api.fly.dev/api/v1/characters/random",
    );
    try {
      var response = await http.get(url);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        if (data.isNotEmpty) {
          var elemento = data[0];
          return Personaje.soloNombre(nombre: elemento['name'] ?? "");
        }
      }
    } catch (error) {
      print("Error de conexión: $error");
    }
    return null;
  }
}
