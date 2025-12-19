import 'dart:convert'; // Pour les images
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'AddContactPage.dart';
import 'DetailsPage.dart';
import 'FavoritesPage.dart';

// On change en StatefulWidget pour gérer le texte de recherche
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Variable pour stocker le texte tapé
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Contacts", style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesPage()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddContactPage())),
      ),
      body: Column(
        children: [
          // --- 1. BARRE DE RECHERCHE ---
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: TextField(
              decoration: InputDecoration(
                labelText: "Rechercher un contact...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              // À chaque lettre tapée, on met à jour la variable _searchQuery
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase(); // On met tout en minuscule pour comparer
                });
              },
            ),
          ),

          // --- 2. LISTE DES CONTACTS ---
          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .collection('contacts')
                  .orderBy('nom') // On trie par nom alphabétique
                  .snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                if (snapshot.hasError) return const Center(child: Text('Erreur'));
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allContacts = snapshot.requireData.docs;

                // --- 3. FILTRAGE DES DONNÉES ---
                // On garde seulement les contacts qui contiennent le texte recherché
                final filteredContacts = allContacts.where((contact) {
                  final data = contact.data() as Map<String, dynamic>;
                  final nom = data['nom'].toString().toLowerCase();
                  final phone = data['telephone'].toString().toLowerCase();

                  // Vrai si le nom OU le téléphone contient le texte cherché
                  return nom.contains(_searchQuery) || phone.contains(_searchQuery);
                }).toList();

                // Si la recherche ne donne rien
                if (filteredContacts.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 60, color: Colors.grey),
                        Text("Aucun contact trouvé"),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  itemCount: filteredContacts.length,
                  itemBuilder: (context, index) {
                    var contact = filteredContacts[index]; // On utilise la liste filtrée
                    var contactData = contact.data() as Map<String, dynamic>;
                    String? base64Image = contactData['imageBase64'];

                    // Gestion du favori
                    bool isFavorite = contactData.containsKey('isFavorite') ? contactData['isFavorite'] : false;

                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        leading: Hero(
                          tag: contact.id,
                          child: CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.blueAccent,
                            backgroundImage: base64Image != null ? MemoryImage(base64Decode(base64Image)) : null,
                            child: base64Image == null
                                ? Text(contactData['nom'][0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                                : null,
                          ),
                        ),
                        title: Text(contactData['nom'], style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(contactData['telephone']),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: isFavorite ? Colors.red : Colors.grey),
                              onPressed: () {
                                FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(user.uid)
                                    .collection('contacts')
                                    .doc(contact.id)
                                    .update({'isFavorite': !isFavorite});
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.more_vert),
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsPage(docId: contact.id, data: contactData)));
                              },
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsPage(docId: contact.id, data: contactData)));
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}