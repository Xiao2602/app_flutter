import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'Login.dart'; 

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FormulairePage(), 
    );
  }
}

class FormulairePage extends StatefulWidget {
  @override
  _FormulairePageState createState() => _FormulairePageState();
}

class _FormulairePageState extends State<FormulairePage> {
  final TextEditingController nom = TextEditingController();
  final TextEditingController prenom = TextEditingController();
  final TextEditingController mail = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController confirmpassword = TextEditingController();
  String? selectedRole;
  String? message;
  Color? messageColor;

  // --- LA LOGIQUE DE VÉRIFICATION RENFORCÉE ---
  void verification() {
    setState(() {
      // 1. Vérification des champs vides
      if (nom.text.isEmpty || prenom.text.isEmpty || mail.text.isEmpty || password.text.isEmpty || selectedRole == null) {
        message = "⚠️ Tous les champs sont obligatoires.";
        messageColor = Colors.red;
      } 
      // 2. Vérification du format de l'email (Regex)
      else if (!RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(mail.text)) {
        message = "📧 Le format de l'adresse mail est invalide.";
        messageColor = Colors.red;
      }
      // 3. Vérification de la longueur du mot de passe (ex: 6 caractères min)
      else if (password.text.length < 6) {
        message = "🔐 Le mot de passe doit contenir au moins 6 caractères.";
        messageColor = Colors.red;
      }
      // 4. Vérification de la correspondance des mots de passe
      else if (password.text != confirmpassword.text) {
        message = "❌ Les mots de passe ne correspondent pas.";
        messageColor = Colors.red;
      } 
      // Si tout est OK
      else {
        message = "✅ Conditions remplies. Vous pouvez enregistrer.";
        messageColor = Colors.green;
      }
    });
  }

  // --- LA LOGIQUE D'ENREGISTREMENT MYSQL ---
  Future<void> enregistrer() async {
  try {
    // L'URL de ton fichier PHP sur ton PC
    var url = Uri.parse("http://localhost/app_flutter/inscription.php");

    // Envoi des données au format "Formulaire"
    var response = await http.post(url, body: {
      "nom": nom.text,
      "prenom": prenom.text,
      "mail": mail.text,
      "password": password.text,
      "role": selectedRole,
    });

    if (response.body == "Succès") {
      print("Utilisateur créé avec succès dans MySQL !");
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (context) => LoginPage())
      );
    } else {
      setState(() {
        message = "Erreur serveur : ${response.body}";
        messageColor = Colors.red;
      });
    }
  } catch (e) {
    setState(() {
      message = "Erreur de connexion : $e";
      messageColor = Colors.red;
    });
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Création de compte")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nom, decoration: InputDecoration(labelText: "Nom")),
              TextField(controller: prenom, decoration: InputDecoration(labelText: "Prénom")),
              TextField(controller: mail, decoration: InputDecoration(labelText: "Mail")),
              TextField(controller: password, decoration: InputDecoration(labelText: "Mot de passe"), obscureText: true),
              TextField(controller: confirmpassword, decoration: InputDecoration(labelText: "Confirmer mot de passe"), obscureText: true),
              
              DropdownButtonFormField<String>(
                value: selectedRole,
                items: ["Admin", "Étudiant"].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                onChanged: (v) => setState(() => selectedRole = v),
                decoration: InputDecoration(labelText: "Rôle"),
              ),

              SizedBox(height: 20),

              // LE BOUTON DE VÉRIFICATION EST ICI
              ElevatedButton(
                onPressed: verification, 
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey),
                child: Text("1. Vérifier les conditions"),
              ),

              if (message != null) 
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(message!, style: TextStyle(color: messageColor, fontWeight: FontWeight.bold)),
                ),

              SizedBox(height: 10),

              // LE BOUTON D'ENREGISTREMENT
              ElevatedButton(
                onPressed: () {
                  verification(); // On re-vérifie au cas où
                  if (messageColor == Colors.green) {
                    enregistrer();
                  }
                },
                child: Text("2. Enregistrer dans MySQL"),
              ),
              
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LoginPage())),
                child: Text("Déjà un compte ? Se connecter"),
              )
            ],
          ),
        ),
      ),
    );
  }
}