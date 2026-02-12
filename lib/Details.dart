import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'Notifications.dart';

class EventDetailPage extends StatefulWidget {
  final Map<String, dynamic> event;
  final int userId;
  final Function(Map<String, dynamic>)? onEdit;
  
  // --- AJOUT : Un callback pour informer la HomePage qu'une notif doit poper ---
  final Function(String)? onNotificationTriggered;

  EventDetailPage({
    required this.event, 
    required this.userId, 
    this.onEdit, 
    this.onNotificationTriggered // Optionnel
  });

  @override
  _EventDetailPageState createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  bool isRegistered = false; 
  bool isLoading = true; 

  @override
  void initState() {
    super.initState();
    checkInscription();
  }

  Future<void> checkInscription() async {
    try {
      final response = await http.get(
        Uri.parse("http://localhost/app_flutter/check_inscription.php?user_id=${widget.userId}&event_id=${widget.event["id"]}"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          isRegistered = data["registered"];
          isLoading = false;
        });
      }
    } catch (e) {
      print("Erreur check : $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> participer() async {
    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("http://localhost/app_flutter/participer.php"),
        body: jsonEncode({
          "user_id": widget.userId,
          "event_id": widget.event["id"],
        }),
      );

      final data = jsonDecode(response.body);

      if (data["status"] == "success") {
        setState(() {
          isRegistered = true;
          isLoading = false;
        });

        // 1. Notification système (Push locale)
        NotificationService.showNotification(
          "Succès !",
          "Vous êtes inscrit à : ${widget.event['titre']}"
        );

        // 2. --- AJOUT : Notification visuelle dans la cloche de l'accueil ---
        if (widget.onNotificationTriggered != null) {
          widget.onNotificationTriggered!("Inscription confirmée pour ${widget.event['titre']}");
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Inscription réussie !")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"])),
        );
      }
    } catch (e) {
      print("Erreur : $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Détails")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ... (Garde ton code pour l'image ici) ...
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.event["titre"], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const Divider(),
                  Text(widget.event["description"] ?? "Pas de description"),
                  const SizedBox(height: 30),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isRegistered ? Colors.grey : Colors.blue, 
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade400,
                        disabledForegroundColor: Colors.white70,
                      ),
                      onPressed: (isRegistered || isLoading) ? null : () => participer(),
                      icon: Icon(isRegistered ? Icons.check : Icons.check_circle),
                      label: Text(
                        isLoading 
                          ? "CHARGEMENT..." 
                          : (isRegistered ? "DÉJÀ INSCRIT" : "JE PARTICIPE"),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}