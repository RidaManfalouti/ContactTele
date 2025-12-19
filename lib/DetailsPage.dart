import 'dart:convert'; // Indispensable
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'EditContactPage.dart';

class DetailsPage extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;

  const DetailsPage({super.key, required this.docId, required this.data});

  @override
  Widget build(BuildContext context) {
    // Récupération de l'image (peut être null)
    String? base64Image = data['imageBase64'];

    return Scaffold(
      appBar: AppBar(
        title: Text(data['nom']),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Navigation vers Page Edit
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditContactPage(
                    docId: docId,
                    currentName: data['nom'],
                    currentPhone: data['telephone'],
                    currentImageBase64: base64Image, // <--- ON PASSE L'IMAGE ACTUELLE ICI
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              final user = FirebaseAuth.instance.currentUser!;
              FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .collection('contacts')
                  .doc(docId)
                  .delete();

              Navigator.pop(context); // Retour
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 50),
            // --- IMAGE EN GRAND ---
            CircleAvatar(
              radius: 80,
              backgroundColor: Colors.grey[200],
              // Affichage : Si image existe on décode, sinon icône
              backgroundImage: base64Image != null
                  ? MemoryImage(base64Decode(base64Image))
                  : null,
              child: base64Image == null
                  ? const Icon(Icons.person, size: 80, color: Colors.blue)
                  : null,
            ),
            const SizedBox(height: 30),

            // --- INFOS ---
            Text(
                data['nom'],
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 10),
            Text(
                data['telephone'],
                style: const TextStyle(fontSize: 20, color: Colors.grey)
            ),
          ],
        ),
      ),
    );
  }
}