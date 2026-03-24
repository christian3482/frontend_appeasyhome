import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xfff5f6fa),

      appBar: AppBar(
        title: const Text("Crear cuenta"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(25),

        child: Column(
          children: [

            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Nombre",
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height:15),

            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: "Correo",
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height:15),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Contraseña",
                prefixIcon: const Icon(Icons.lock),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height:20),

            SizedBox(
              width:double.infinity,
              height:50,

              child: ElevatedButton(

                onPressed: isLoading ? null : registerUser,

                child: isLoading
                    ? const CircularProgressIndicator(color:Colors.white)
                    : const Text("Registrarse"),

              ),
            )

          ],
        ),
      ),
    );
  }

  void registerUser() async {

    if(nameController.text.isEmpty ||
       emailController.text.isEmpty ||
       passwordController.text.isEmpty){

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa todos los campos"))
      );

      return;
    }

    setState(() {
      isLoading = true;
    });

    try{

      var response = await ApiService.register(
        nameController.text,
        emailController.text,
        passwordController.text,
      );

      print(response);

      if(!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cuenta creada correctamente"))
      );

      Navigator.pop(context);

    }
    catch(e){

      if(!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"))
      );

    }

    setState(() {
      isLoading = false;
    });

  }
}