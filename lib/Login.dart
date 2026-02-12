import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'Home.dart';
import 'main.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String? selectedRole;
  final mailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> login() async {
    if (selectedRole == null || mailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs'))
      );
      return;
    }

    try {
      var url = Uri.parse("http://localhost/app_flutter/login.php");

      var response = await http.post(url, body: {
        "mail": mailController.text.trim(),
        "password": passwordController.text,
        "role": selectedRole,
      });

      String res = response.body.trim();

      // Si la réponse est un chiffre (l'ID), alors c'est un succès
      if (res != "Échec" && int.tryParse(res) != null) {
        int idObtenu = int.parse(res); // On convertit l'ID reçu en nombre
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(
              role: selectedRole!, 
              userId: idObtenu, // On passe le vrai ID au lieu de null
            )
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Identifiants ou rôle incorrects'))
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de connexion : $e'))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Connexion")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(controller: mailController, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Mot de passe")),
            RadioListTile(title: const Text("Admin"), value: "Admin", groupValue: selectedRole, onChanged: (v) => setState(() => selectedRole = v as String)),
            RadioListTile(title: const Text("Étudiant"), value: "Étudiant", groupValue: selectedRole, onChanged: (v) => setState(() => selectedRole = v as String)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: login, child: const Text("Se connecter")),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FormulairePage())), 
              child: const Text("Créer un compte")
            )
          ],
        ),
      ),
    );
  }
}