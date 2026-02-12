import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';

class EditProfilePage extends StatefulWidget {
  final int userId;
  const EditProfilePage({super.key, required this.userId});

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final nomController = TextEditingController();
  final prenomController = TextEditingController();
  final mailController = TextEditingController();
  String? imagePath;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final url = Uri.parse("http://localhost/app_flutter/update_profil.php?id=${widget.userId}");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data is Map && data.containsKey('nom')) {
          setState(() {
            nomController.text = data['nom'] ?? '';
            prenomController.text = data['prenom'] ?? '';
            mailController.text = data['mail'] ?? '';
            imagePath = data['image_path'];
            isLoading = false;
          });
        } else {
          throw Exception(data['message'] ?? "Format de données invalide");
        }
      } else {
        throw Exception("Erreur serveur : ${response.statusCode}");
      }
    } catch (e) {
      setState(() => isLoading = false);
      print("Détails de l'erreur : $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors du chargement : $e")),
      );
    }
  }

  Future<void> sauvegarder() async {
    try {
      final url = Uri.parse("http://localhost/app_flutter/update_profil.php");
      final response = await http.post(url, body: {
        "id": widget.userId.toString(),
        "nom": nomController.text,
        "prenom": prenomController.text,
        "mail": mailController.text,
        "image_path": imagePath ?? "",
      });

      final res = json.decode(response.body);

      if (res['status'] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profil mis à jour !"), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true);
      } else {
        throw Exception(res['message']);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Modifier le profil")),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildAvatar(),
                  const SizedBox(height: 30),
                  TextField(controller: nomController, decoration: const InputDecoration(labelText: "Nom")),
                  TextField(controller: prenomController, decoration: const InputDecoration(labelText: "Prénom")),
                  TextField(controller: mailController, decoration: const InputDecoration(labelText: "Email")),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: sauvegarder,
                    child: const Text("Enregistrer les modifications"),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildAvatar() {
    return GestureDetector(
      onTap: () async {
        final picker = ImagePicker();
        final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
        if (picked != null) setState(() => imagePath = picked.path);
      },
      child: CircleAvatar(
        radius: 55,
        backgroundColor: Colors.grey[300],
        backgroundImage: (imagePath != null && imagePath!.isNotEmpty)
            ? (imagePath!.startsWith('http') || imagePath!.startsWith('blob'))
                ? NetworkImage(imagePath!)
                : null 
            : null,
        child: (imagePath == null || imagePath!.isEmpty)
            ? const Icon(Icons.camera_alt, size: 30)
            : null,
      ),
    );
  }
}