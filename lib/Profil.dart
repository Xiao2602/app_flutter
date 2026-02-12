import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io'; // Nécessaire pour File
import 'package:image_picker/image_picker.dart';

class ProfilPage extends StatefulWidget {
  final int userId;
  ProfilPage({required this.userId});

  @override
  _ProfilPageState createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final ImagePicker _picker = ImagePicker(); // Initialisé ici
  File? _imageFile; // Utilisation de File
  late Future<Map<String, dynamic>> userFuture;

  @override
  void initState() {
    super.initState();
    userFuture = getUser();
  }

  Future<Map<String, dynamic>> getUser() async {
    var url = Uri.parse("http://localhost/app_flutter/get_profil.php?id=${widget.userId}");
    var response = await http.get(url);
    return json.decode(response.body);
  }

  Future<void> _pickImage(StateSetter setDialogState) async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setDialogState(() {
        _imageFile = File(pickedFile.path); // Conversion XFile -> File
      });
    }
  }

  Future<void> updateProfil(String nom, String prenom, String mail) async {
    // FORCE la sélection de l'image
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez sélectionner une photo obligatoire"), backgroundColor: Colors.orange)
      );
      return;
    }

    // Conversion de l'image File en Base64
    String base64Image = base64Encode(_imageFile!.readAsBytesSync());

    var url = Uri.parse("http://localhost/app_flutter/update_profil.php");
    var response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "id": widget.userId,
        "nom": nom,
        "prenom": prenom,
        "mail": mail,
        "image": base64Image,
      }),
    );

    if (response.statusCode == 200) {
      setState(() {
        _imageFile = null; // Reset après succès
        userFuture = getUser();
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profil mis à jour !")));
    }
  }

  void editProfilDialog(Map user) {
    final nomController = TextEditingController(text: user['nom']);
    final prenomController = TextEditingController(text: user['prenom']);
    final mailController = TextEditingController(text: user['mail']);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Modifier mon profil"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => _pickImage(setDialogState),
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
                    child: _imageFile == null 
                        ? const Icon(Icons.add_a_photo, size: 30, color: Colors.blue) 
                        : null,
                  ),
                ),
                const Text("Photo obligatoire", style: TextStyle(fontSize: 10, color: Colors.red)),
                TextField(controller: prenomController, decoration: const InputDecoration(labelText: "Prénom")),
                TextField(controller: nomController, decoration: const InputDecoration(labelText: "Nom")),
                TextField(controller: mailController, decoration: const InputDecoration(labelText: "Email")),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
            ElevatedButton(
              onPressed: () {
                if (_imageFile != null) {
                  updateProfil(nomController.text, prenomController.text, mailController.text);
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sélectionnez une photo !")));
                }
              },
              child: const Text("Enregistrer"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: userFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        var user = snapshot.data!;
        String imageUrl = user['photo_url'] != null && user['photo_url'].toString().isNotEmpty
            ? "http://localhost/app_flutter/${user['photo_url']}"
            : "";

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 60,
                backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                child: imageUrl.isEmpty ? const Icon(Icons.person, size: 60) : null,
              ),
              const SizedBox(height: 20),
              Text("${user['prenom']} ${user['nom']}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text(user['mail'] ?? "", style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => editProfilDialog(user),
                icon: const Icon(Icons.edit),
                label: const Text("Modifier le profil"),
              )
            ],
          ),
        );
      },
    );
  }
}