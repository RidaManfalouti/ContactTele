import 'dart:convert'; // Indispensable pour transformer l'image en texte
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Base de données
import 'package:firebase_auth/firebase_auth.dart'; // Authentification
import 'package:image_picker/image_picker.dart'; // Pour ouvrir la galerie

class AddContactPage extends StatefulWidget {
  const AddContactPage({super.key});

  @override
  State<AddContactPage> createState() => _AddContactPageState();
}

class _AddContactPageState extends State<AddContactPage> {
  // Contrôleurs pour récupérer le texte
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  File? _imageFile; // L'image sur le téléphone
  String? _imageBase64; // L'image convertie en texte pour Firebase
  bool _isLoading = false; // Pour montrer le chargement

  // Fonction pour choisir l'image
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    // imageQuality: 20 est TRÈS IMPORTANT pour ne pas bloquer la base de données gratuite
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 20);

    if (pickedFile != null) {
      final bytes = await File(pickedFile.path).readAsBytes();
      final String base64String = base64Encode(bytes); // On transforme l'image en texte

      setState(() {
        _imageFile = File(pickedFile.path);
        _imageBase64 = base64String;
      });
    }
  }

  // Fonction pour envoyer dans Firebase
  Future<void> _saveContact() async {
    // 1. Vérifier que les champs texte sont remplis
    if (nameController.text.isEmpty || phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Nom et téléphone obligatoires")));
      return;
    }

    setState(() { _isLoading = true; }); // On lance le chargement

    try {
      final user = FirebaseAuth.instance.currentUser!;

      // 2. Envoi des données (Nom + Tel + ImageTexte + isFavorite)
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('contacts')
          .add({
        'nom': nameController.text,
        'telephone': phoneController.text,
        'imageBase64': _imageBase64, // Peut être null si pas d'image
        'dateAjout': FieldValue.serverTimestamp(),
        'isFavorite': false, // <--- C'EST AJOUTÉ ICI !
      });

      // 3. Retour à la liste
      if (mounted) Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur: $e")));
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nouveau Contact")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // --- 1. LE CERCLE POUR LA PHOTO ---
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey[200],
                  // Si on a choisi une image, on l'affiche, sinon icône
                  backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
                  child: _imageFile == null
                      ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo, size: 30, color: Colors.grey),
                      Text("Ajouter photo", style: TextStyle(fontSize: 10, color: Colors.grey))
                    ],
                  )
                      : null,
                ),
              ),

              const SizedBox(height: 30),

              // --- 2. CHAMPS NOM ---
              TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                      labelText: "Nom complet",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person)
                  )
              ),

              const SizedBox(height: 15),

              // --- 3. CHAMPS TELEPHONE ---
              TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(
                      labelText: "Numéro de téléphone",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone)
                  ),
                  keyboardType: TextInputType.phone
              ),

              const SizedBox(height: 30),

              // --- 4. BOUTON ENREGISTRER ---
              SizedBox(
                width: double.infinity, // Bouton large
                height: 50,
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                  onPressed: _saveContact,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("ENREGISTRER LE CONTACT", style: TextStyle(fontSize: 16)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}