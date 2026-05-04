import "../entities/usuario.dart";
import "package:mysql1/mysql1.dart";
import "utils.dart";

abstract class Sesion {
  static Usuario? usuario;

  static Future<bool> login(String nick, String password) async {
    MySqlConnection conn = await DataBase.obtenerConexion();

    var respuesta = await conn.query('SELECT * FROM users WHERE nick = ?', [
      nick,
    ]);
    bool noExiste = respuesta.isEmpty;

    if (noExiste || respuesta.first[3] != password) {
      //Como el usuario no existe o la contraseña no coincida, devolvemos false
      await conn.close();
      return false;
    }
    //Como el usuario existe y la contraseña coincide, devuelvo truwe
    await conn.close();
    Sesion.usuario = Usuario(
      respuesta.first[0],
      respuesta.first[1],
      respuesta.first[2],
      respuesta.first[3],
    );
    return true;
  }
}
