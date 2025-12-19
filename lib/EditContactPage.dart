import 'dart:convert'; // Pour encoder/décoder l'image
import 'dart:io'; // Pour gérer le fichier choisi
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Pour ouvrir la galerie

class EditContactPage extends StatefulWidget {
  final String docId;
  final String currentName;
  final String currentPhone;
  final String? currentImageBase64; // On reçoit l'image actuelle

  const EditContactPage({
    super.key,
    required this.docId,
    required this.currentName,
    required this.currentPhone,
    this.currentImageBase64,
  });

  @override
  State<EditContactPage> createState() => _EditContactPageState();
}

class _EditContactPageState extends State<EditContactPage> {
  late TextEditingController nameController;
  late TextEditingController phoneController;

  File? _newImageFile; // Si l'utilisateur choisit une nouvelle image
  String? _imageBase64; // La chaîne de caractères de l'image (ancienne ou nouvelle)

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.currentName);
    phoneController = TextEditingController(text: widget.currentPhone);
    _imageBase64 = widget.currentImageBase64; // On initialise avec l'ancienne image
  }

  // Fonction pour changer l'image
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    // Toujours qualité 20 pour Firestore
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 20);

    if (pickedFile != null) {
      final bytes = await File(pickedFile.path).readAsBytes();
      final String base64String = base64Encode(bytes);

      setState(() {
        _newImageFile = File(pickedFile.path);
        _imageBase64 = base64String; // On remplace par la nouvelle image
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Modifier le contact")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView( // Pour éviter le débordement clavier
          child: Column(
            children: [
              // --- GESTION DE L'IMAGE ---
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey[200],
                  // Logique d'affichage :
                  // 1. Si nouvelle image choisie -> Affiche le fichier
                  // 2. Si pas de nouvelle, mais ancienne existe -> Affiche l'ancienne décodée
                  // 3. Sinon -> null
                  backgroundImage: _newImageFile != null
                      ? FileImage(_newImageFile!)
                      : (_imageBase64 != null ? MemoryImage(base64Decode(_imageBase64!)) : null) as ImageProvider?,
                  child: (_newImageFile == null && _imageBase64 == null)
                      ? const Icon(Icons.add_a_photo, size: 30, color: Colors.grey)
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              const Text("Appuyer pour changer la photo"),
              const SizedBox(height: 30),

              // --- CHAMPS TEXTE ---
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nom", border: OutlineInputBorder())),
              const SizedBox(height: 15),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Téléphone", border: OutlineInputBorder()), keyboardType: TextInputType.phone),
              const SizedBox(height: 30),

              // --- BOUTON SAUVEGARDER ---
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    final user = FirebaseAuth.instance.currentUser!;

                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .collection('contacts')
                        .doc(widget.docId)
                        .update({
                      'nom': nameController.text,
                      'telephone': phoneController.text,
                      'imageBase64': _imageBase64, // On met à jour l'image aussi
                    });

                    Navigator.pop(context); // Ferme page modif
                    Navigator.pop(context); // Ferme page détails
                  },
                  child: const Text("Mettre à jour"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}