import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'Event.dart';
import 'Profil.dart';

class HomePage extends StatefulWidget {
  final String role;
  final int userId;
  HomePage({required this.role, required this.userId});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;
  // --- LA CLÉ POUR RAFRAÎCHIR L'AUTRE PAGE ---
  final GlobalKey<EventPageState> _eventPageKey = GlobalKey<EventPageState>();

  String getImageUrl(String categorie) {
    switch (categorie) {
      case 'Soirée': return "https://picsum.photos/id/158/800/600";
      case 'Atelier': return "https://picsum.photos/id/352/800/600";
      case 'Conférence': return "https://picsum.photos/id/442/800/600";
      case 'Sport': return "https://picsum.photos/id/73/800/600";
      default: return "https://picsum.photos/id/20/800/600";
    }
  }

Future<void> updateEvent(int id, String titre, String desc, String date, String categorie) async {
  try {
    var response = await http.post(
      Uri.parse("http://localhost/app_flutter/event.php?action=update&role=${widget.role}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "id": id,
        "titre": titre.contains('[') ? titre : "[$categorie] $titre",
        "description": desc,
        "date_event": date,
        "image_url": getImageUrl(categorie),
      }),
    );
    
    if (response.statusCode == 200) {
      _eventPageKey.currentState?.refresh(); // Rafraîchit la liste direct
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Événement mis à jour !"), backgroundColor: Colors.blue)
      );
    }
  } catch (e) {
    print("Erreur update: $e");
  }
}

  Future<void> saveEvent(String titre, String desc, String date, String categorie) async {
    try {
      final response = await http.post(
        Uri.parse("http://localhost/app_flutter/event.php?action=add&role=${widget.role}"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "titre": "[$categorie] $titre",
          "description": desc,
          "date_event": date,
          "image_url": getImageUrl(categorie)
        }),
      );

      if (response.statusCode == 200) {
        // --- ICI ON FORCE LE REFRESH ---
        _eventPageKey.currentState?.refresh();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Événement ajouté avec succès !"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      print("Erreur : $e");
    }
  }

  void addEventDialog() {
    final t = TextEditingController();
    final d = TextEditingController();
    final dateController = TextEditingController();
    String selectedCategory = 'Soirée';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Nouveau Projet"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedCategory,
                items: ['Soirée', 'Atelier', 'Conférence', 'Sport', 'Autre']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => selectedCategory = val!,
                decoration: InputDecoration(labelText: "Catégorie"),
              ),
              TextField(controller: t, decoration: InputDecoration(labelText: "Titre")),
              TextField(controller: d, decoration: InputDecoration(labelText: "Description"), maxLines: 3),
              TextField(
                controller: dateController,
                readOnly: true,
                decoration: InputDecoration(labelText: "Date", suffixIcon: Icon(Icons.calendar_today)),
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context, initialDate: DateTime.now(), 
                    firstDate: DateTime.now(), lastDate: DateTime(2101)
                  );
                  if (picked != null) dateController.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Annuler")),
          ElevatedButton(
            onPressed: () {
              saveEvent(t.text, d.text, dateController.text, selectedCategory);
              Navigator.pop(context);
            },
            child: Text("Créer"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("EventsHub", style: TextStyle(color: Colors.indigo[900], fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: index == 0 
        ? EventPage(key: _eventPageKey, userRole: widget.role, userId: widget.userId, onNewNotification: (m) => {})
        : ProfilPage(userId: widget.userId),
      floatingActionButton: widget.role == "Admin" && index == 0
          ? FloatingActionButton.extended(
              onPressed: addEventDialog,
              backgroundColor: Colors.indigo[900],
              label: Text("Ajouter"),
              icon: Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Accueil"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
        ],
      ),
    );
  }
}