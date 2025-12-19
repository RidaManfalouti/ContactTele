import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'DetailsPage.dart'; // Assure-toi d'importer ta page de détails

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return Scaffold(
      appBar: AppBar(title: const Text("Mes Favoris ❤️")),
      body: StreamBuilder(
        // LE FILTRE EST ICI : .where('isFavorite', isEqualTo: true)
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('contacts')
            .where('isFavorite', isEqualTo: true)
            .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Erreur'));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.requireData;

          if (data.size == 0) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 60, color: Colors.grey),
                  SizedBox(height: 10),
                  Text("Aucun favori pour l'instant"),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: data.size,
            itemBuilder: (context, index) {
              var contact = data.docs[index];
              var contactData = contact.data() as Map<String, dynamic>;
              String? base64Image = contactData['imageBase64'];

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue,
                  backgroundImage: base64Image != null
                      ? MemoryImage(base64Decode(base64Image))
                      : null,
                  child: base64Image == null
                      ? Text(contactData['nom'][0].toUpperCase(), style: const TextStyle(color: Colors.white))
                      : null,
                ),
                title: Text(contactData['nom']),
                subtitle: Text(contactData['telephone']),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.red),
                  onPressed: () {
                    // Retirer des favoris
                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .collection('contacts')
                        .doc(contact.id)
                        .update({'isFavorite': false});
                  },
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailsPage(docId: contact.id, data: contactData),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}