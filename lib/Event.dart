import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EventPage extends StatefulWidget {
  final String userRole;
  final int userId;
  final Function(String) onNewNotification;

  EventPage({Key? key, required this.userRole, required this.userId, required this.onNewNotification}) : super(key: key);

  @override
  EventPageState createState() => EventPageState();
}

class EventPageState extends State<EventPage> {
  List events = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse("http://localhost/app_flutter/event.php?action=list"));
      if (res.statusCode == 200) {
        setState(() {
          events = jsonDecode(res.body);
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // --- 1. CONSULTATION (Détails) ---
  void _showEventDetails(Map ev) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            SizedBox(height: 20),
            Text(ev['titre'], style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.indigo[900])),
            SizedBox(height: 10),
            Text("Date : ${ev['date_event']}", style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
            Divider(height: 30),
            Text(ev['description'], style: TextStyle(fontSize: 16, height: 1.5)),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- 2. MODIFICATION (Dialogue) ---
  void _editEventDialog(Map ev) {
    final t = TextEditingController(text: ev['titre']);
    final d = TextEditingController(text: ev['description']);
    final dateController = TextEditingController(text: ev['date_event']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Modifier l'événement"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: t, decoration: InputDecoration(labelText: "Titre")),
            TextField(controller: d, maxLines: 3, decoration: InputDecoration(labelText: "Description")),
            TextField(controller: dateController, decoration: InputDecoration(labelText: "Date")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Annuler")),
          ElevatedButton(
            onPressed: () async {
              await _sendUpdate(int.parse(ev['id'].toString()), t.text, d.text, dateController.text, ev['image_url']);
              Navigator.pop(context);
            },
            child: Text("Enregistrer"),
          )
        ],
      ),
    );
  }

  Future<void> _sendUpdate(int id, String titre, String desc, String date, String image) async {
    final response = await http.post(
      Uri.parse("http://localhost/app_flutter/event.php?action=update&role=${widget.userRole}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"id": id, "titre": titre, "description": desc, "date_event": date, "image_url": image}),
    );
    if (response.statusCode == 200) refresh();
  }

  // --- 3. SUPPRESSION AVEC CONFIRMATION ---
  Future<void> _confirmDelete(int id, String titre) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Confirmer la suppression"),
        content: Text("Voulez-vous vraiment supprimer l'événement '$titre' ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Annuler")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text("Supprimer", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      final res = await http.post(
        Uri.parse("http://localhost/app_flutter/event.php?action=delete&role=${widget.userRole}"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id})
      );
      if (res.statusCode == 200) {
        refresh();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Événement supprimé")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return Center(child: CircularProgressIndicator());

    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView.builder(
        itemCount: events.length,
        padding: EdgeInsets.all(15),
        itemBuilder: (context, i) {
          final ev = events[i];
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => _showEventDetails(ev),
              child: Card(
                margin: EdgeInsets.only(bottom: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Image.network(ev['image_url'], height: 180, width: double.infinity, fit: BoxFit.cover),
                        if (widget.userRole == "Admin")
                          Positioned(
                            top: 10,
                            left: 10,
                            child: Row(
                              children: [
                                _adminIcon(Icons.edit, Colors.blue, () => _editEventDialog(ev)),
                                SizedBox(width: 8),
                                _adminIcon(Icons.delete, Colors.red, () => _confirmDelete(int.parse(ev['id'].toString()), ev['titre'])),
                              ],
                            ),
                          ),
                      ],
                    ),
                    ListTile(
                      title: Text(ev['titre'], style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(ev['description'], maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _adminIcon(IconData icon, Color color, VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }
}