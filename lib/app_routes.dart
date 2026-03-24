import 'package:flutter/material.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/perfil/ver_perfil_screen.dart';
import 'screens/perfil/configuracion_screen.dart';
import 'screens/propiedad/crear_propiedad_screen.dart';



class AppRoutes {

   static Map<String, WidgetBuilder> routes = {

   
    "/login": (context) => const LoginScreen(),
    "/register": (context) => const RegisterScreen(),
    "/home": (context) => const HomeScreen(),
    "/verPerfil": (context) => const VerPerfilScreen(),
    "/configuracion": (context) => const ConfiguracionScreen(),
    "/crearPropiedad": (context) => const CrearPropiedadScreen(),

  };

}