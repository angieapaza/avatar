import './utils/utils.dart';

void main() async {
  await DataBase.instalacion();

  print("-------Entrando en el mundo de Avatar--------");
  String menu = Navegacion.inicio;
  while (true) {
    switch (menu) {
      case "principal":
        menu = Navegacion.principal();
        break;

      case "registro":
        menu = await Navegacion.registro();
        break;

      case "login":
        menu = await Navegacion.login();
        break;
      case "home":
        menu = Navegacion.home();
        break;
      case "buscar":
        menu = await Navegacion.buscar();
        break;
      case "mapaNaciones":
        menu = await Navegacion.mapaNaciones();
        break;

      case "miEquipo":
        menu = await Navegacion.miEquipo();
        break;
      case "adivinar":
        menu = await Navegacion.adivinar();
        break;
    }

    if (menu == "salir") {
      print("Has elegido salir. Adiós.");
      break;
    }
  }
}
