import 'package:mysql1/mysql1.dart';
import '../utils/utils.dart';

class Usuario {
  int? idusuario;
  String? nombre;
  String? nick;
  String? password;

  Usuario(this.idusuario, this.nombre, this.nick, this.password);

  static Future<bool> registro(Map<String, String> datos) async {
    MySqlConnection conn = await DataBase.obtenerConexion();

    var respuesta = await conn.query('SELECT * FROM users WHERE nick = ?', [
      datos['nick'],
    ]);
    bool existe = respuesta.isNotEmpty;
    if (existe) {
      //Como el usuario ya existe, no lo registramos
      await conn.close();
      return false;
    }
    //Como el usuario no existe, lo registramos
    await conn.query(
      "INSERT INTO users (nombre, nick, password) VALUES(?,?,?)",
      [datos['nombre'], datos['nick'], datos['password']],
    );
    await conn.close();
    return true;
  }
}
