@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("EventsHub", 
          style: TextStyle(color: Colors.indigo[900], fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        // --- LE BOUTON DE DÉCONNEXION EST ICI ---
        actions: [
          IconButton(
            icon: Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: "Déconnexion",
            onPressed: () {
              // On demande confirmation avant de quitter
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text("Déconnexion"),
                  content: Text("Voulez-vous vraiment vous déconnecter ?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context), 
                      child: Text("Annuler")
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                      onPressed: () {
                        Navigator.pop(context); // Ferme le dialogue
                        Navigator.pop(context); // Quitte la HomePage vers le Login
                      },
                      child: Text("Quitter", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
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
        selectedItemColor: Colors.indigo[900],
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Accueil"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
        ],
      ),
    );
  }
}
