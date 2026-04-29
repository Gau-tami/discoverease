import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'login_page.dart';
import '../theme.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? userData;
  bool isLoading = true;
  bool isEditing = false;
  File? _selectedImage;

  late TextEditingController nameController;
  late TextEditingController emailController;

  String selectedTravelStyle = 'Solo';

  final List<String> travelStyles = [
    'Solo',
    'Adventure',
    'Family',
    'Couple',
    'Luxury',
  ];

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  // =========================================================
  // FETCH USER
  // =========================================================
  Future<void> _fetchUserData() async {
    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();

    if (doc.exists) {
      userData = doc.data();

      nameController = TextEditingController(
        text:
            "${userData?['first_name'] ?? ''} ${userData?['last_name'] ?? ''}",
      );

      emailController = TextEditingController(text: userData?['email'] ?? '');

      selectedTravelStyle = (userData?['travel_style'] as String?) ?? 'Solo';
    }

    if (mounted) setState(() => isLoading = false);
  }

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  // =========================================================
  // UI
  // =========================================================
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (userData == null) {
      return const Scaffold(
        body: Center(child: Text("User data not found")),
      );
    }

    final firstName = userData!['first_name'] ?? '';
    final lastName = userData!['last_name'] ?? '';
    final email = userData!['email'] ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Manage your account settings", style: AppTextStyles.bodyM),

            const SizedBox(height: 16),

            // =========================================================
            // ACCOUNT CARD
            // =========================================================
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Account Information",
                            style: AppTextStyles.bodyL
                                .copyWith(fontWeight: FontWeight.bold)),
                        _buildEditButtons(),
                      ],
                    ),

                    const SizedBox(height: 16),

                    _buildAvatarRow(firstName, lastName, email),

                    const Divider(height: 28),

                    _fieldLabel("Name"),
                    _nameField(),

                    const SizedBox(height: 14),

                    _fieldLabel("Email"),
                    _emailField(),

                    const SizedBox(height: 14),

                    _fieldLabel("Travel Style"),
                    _styleField(),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // =========================================================
            // STATS CARD
            // =========================================================
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Travel Statistics",
                        style: AppTextStyles.bodyL
                            .copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _liveStat("trips", "Total Trips"),
                    const SizedBox(height: 10),
                    _liveStat("bookings", "Bookings Made"),
                    const SizedBox(height: 10),
                    _totalSpentStat(),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // LOGOUT
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text("Logout"),
                onPressed: _logout,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // WIDGETS
  // =========================================================

  Widget _buildEditButtons() {
    if (!isEditing) {
      return IconButton(
        icon: const Icon(Icons.edit),
        onPressed: () => setState(() => isEditing = true),
      );
    }

    return Row(
      children: [
        TextButton(
          onPressed: () {
            nameController.text =
                "${userData!['first_name']} ${userData!['last_name']}";
            selectedTravelStyle = userData!['travel_style'] ?? 'Solo';
            setState(() => isEditing = false);
          },
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: _saveProfileChanges,
          child: const Text("Save"),
        )
      ],
    );
  }

  Widget _buildAvatarRow(first, last, email) {
    ImageProvider? imageProvider;

    if (_selectedImage != null) {
      imageProvider = FileImage(_selectedImage!);
    } else if (userData!['profile_image'] != null) {
      imageProvider = NetworkImage(userData!['profile_image']);
    }

    return Row(
      children: [
        Stack(
          children: [
            GestureDetector(
              onTap: _pickProfileImage,
              child: CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.surfaceAlt,
                backgroundImage: imageProvider,
                child: imageProvider == null
                    ? Text(first.isNotEmpty ? first[0] : "?",
                        style: AppTextStyles.headingM)
                    : null,
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: _pickProfileImage,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.primary,
                  child: const Icon(Icons.camera_alt,
                      size: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("$first $last",
                style:
                    AppTextStyles.bodyL.copyWith(fontWeight: FontWeight.w600)),
            Text(email, style: AppTextStyles.bodyM),
          ],
        )
      ],
    );
  }

  Widget _fieldLabel(String text) => Text(text, style: AppTextStyles.label);

  Widget _nameField() {
    if (!isEditing) {
      return Text(nameController.text, style: AppTextStyles.bodyL);
    }
    return TextField(
      controller: nameController,
      decoration: const InputDecoration(border: OutlineInputBorder()),
    );
  }

  Widget _emailField() {
    if (!isEditing) {
      return Text(emailController.text, style: AppTextStyles.bodyM);
    }
    return TextField(
      controller: emailController,
      enabled: false,
      decoration: const InputDecoration(border: OutlineInputBorder()),
    );
  }

  Widget _styleField() {
    if (!isEditing) {
      return Text(selectedTravelStyle, style: AppTextStyles.bodyL);
    }
    return DropdownButtonFormField<String>(
      value: selectedTravelStyle,
      items: travelStyles
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) => setState(() => selectedTravelStyle = v!),
      decoration: const InputDecoration(border: OutlineInputBorder()),
    );
  }

  Widget _liveStat(collection, label) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection(collection)
          .snapshots(),
      builder: (_, snap) {
        final count = snap.data?.docs.length ?? 0;
        return _statTile(count.toString(), label);
      },
    );
  }

  Widget _totalSpentStat() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('trips')
          .snapshots(),
      builder: (_, tripSnap) {
        if (!tripSnap.hasData) {
          return _statTile("\$0.00", "Total Spent");
        }

        return FutureBuilder<double>(
          future: _calculateTotalSpent(tripSnap.data!.docs),
          builder: (_, snap) {
            final value = snap.data ?? 0;
            return _statTile("\$${value.toStringAsFixed(2)}", "Total Spent");
          },
        );
      },
    );
  }

  Widget _statTile(String value, String label) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(value,
              style:
                  AppTextStyles.headingM.copyWith(fontWeight: FontWeight.bold)),
          Text(label, style: AppTextStyles.bodyM),
        ],
      ),
    );
  }

  // =========================================================
  // LOGIC
  // =========================================================

  Future<void> _saveProfileChanges() async {
    final parts = nameController.text.trim().split(' ');
    final first = parts.first;
    final last = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'first_name': first,
      'last_name': last,
      'travel_style': selectedTravelStyle,
    });

    setState(() => isEditing = false);
    _fetchUserData();
  }

  Future<void> _pickProfileImage() async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

    if (picked == null) return;

    setState(() => _selectedImage = File(picked.path));
    await _uploadProfileImage();
  }

  Future<void> _uploadProfileImage() async {
    if (_selectedImage == null) return;

    final ref = FirebaseStorage.instance.ref().child('profile_images/$uid.jpg');

    await ref.putFile(_selectedImage!);
    final url = await ref.getDownloadURL();

    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'profile_image': url,
    });

    _fetchUserData();
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  Future<double> _calculateTotalSpent(List<QueryDocumentSnapshot> trips) async {
    double total = 0;

    for (final trip in trips) {
      final expenses = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('trips')
          .doc(trip.id)
          .collection('expenses')
          .get();

      for (final e in expenses.docs) {
        final amt = e['amount'];
        if (amt is num) total += amt.toDouble();
      }
    }

    return total;
  }
}
