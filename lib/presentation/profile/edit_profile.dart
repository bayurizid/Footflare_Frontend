import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../auth/auth_controller.dart'; // Sesuaikan arah letak file AuthController Anda

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final AuthController _authController = AuthController();
  
  // Controller untuk menangkap teks input form
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  // Variabel Manajemen State Keadaan Halaman
  bool _isLoadingData = true; // Loading saat membaca data awal dari Laravel
  bool _isUpdating = false;   // Loading saat tombol Update Profile ditekan
  
  // Variabel untuk menyimpan gambar yang dipilih
  XFile? _pickedImage;
  Uint8List? _webImageBytes; // Menyimpan data gambar mentah khusus Web agar bisa dirender langsung

  @override
  void initState() {
    super.initState();
    _loadUserProfile(); // Ambil data profil dari database Laravel saat halaman dibuka
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // Fungsi mengambil data user ke Laravel / Sinkronisasi Data Awal
  Future<void> _loadUserProfile() async {
    // Pertama, coba cek apakah ada data user di penyimpanan lokal agar UI terasa cepat
    final localUser = await _authController.getUserLocal();
    if (localUser != null) {
      _nameController.text = localUser['name'] ?? '';
      _emailController.text = localUser['email'] ?? '';
      _phoneController.text = localUser['phone'] ?? '';
      _locationController.text = localUser['location'] ?? '';
      setState(() => _isLoadingData = false);
    }

    // Tetap panggil API server untuk memastikan data benar-benar mutakhir (Up-to-date)
    final result = await _authController.getProfile();
    
    if (mounted) {
      if (result['success'] == true) {
        final userData = result['user'];
        setState(() {
          _nameController.text = userData['name'] ?? '';
          _emailController.text = userData['email'] ?? '';
          _phoneController.text = userData['phone'] ?? '';
          _locationController.text = userData['location'] ?? '';
          _isLoadingData = false;
        });
        // Perbarui cache data lokal jika ada perbedaan dari server
        await _authController.saveUserLocal(userData);
      } else if (localUser == null) {
        // Jika data lokal kosong dan server gagal, baru tampilkan error
        setState(() => _isLoadingData = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Gagal mengambil data dari server')),
        );
      }
    }
  }

  // Fungsi memicu aksi pemilihan gambar dari galeri perangkat
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      var f = await image.readAsBytes();
      setState(() {
        _pickedImage = image;
        _webImageBytes = f; // Konversi byte agar Flutter Web bisa membaca file lokal tanpa skema path 'file://'
      });
    }
  }

  // Fungsi mengirimkan hasil suntingan ke server backend
  Future<void> _updateProfileData() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan Email tidak boleh kosong!')),
      );
      return;
    }

    setState(() => _isUpdating = true);

    final response = await _authController.updateProfile(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      location: _locationController.text,
      pickedFile: _pickedImage, // Menyertakan file gambar baru (null jika tidak diganti)
    );

    setState(() => _isUpdating = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message']),
          backgroundColor: response['success'] ? Colors.green : Colors.red,
        ),
      );

      if (response['success'] == true) {
        // Kembali ke halaman sebelumnya dengan sinyal 'true' pertanda data berubah sukses
        Navigator.pop(context, true); 
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        
                        // Foto Profil Dinamis dengan Preview File Baru
                        Center(
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.black, width: 1.5),
                                ),
                                child: CircleAvatar(
                                  radius: 80,
                                  backgroundColor: Colors.grey.shade200,
                                  backgroundImage: _webImageBytes != null
                                      ? MemoryImage(_webImageBytes!) as ImageProvider
                                      : const NetworkImage('https://i.pravatar.cc/300'), // Silakan sesuaikan rute URL gambar server Anda jika ada
                                ),
                              ),
                              // Tombol Edit Foto Lingkaran Hitam
                              GestureDetector(
                                onTap: _pickImage,
                                child: Container(
                                  height: 40,
                                  width: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 3),
                                  ),
                                  child: const Icon(Icons.edit_outlined, color: Colors.white, size: 20),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 40),

                        // Form Inputs yang terikat dengan controller
                        _buildInputField(
                          controller: _nameController,
                          icon: Icons.person_outline, 
                          label: "Full Name", 
                          hint: "Enter your full name"
                        ),
                        const SizedBox(height: 15),
                        _buildInputField(
                          controller: _emailController,
                          icon: Icons.mail_outline, 
                          label: "Email Address", 
                          hint: "Enter your email address",
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 15),
                        _buildInputField(
                          controller: _phoneController,
                          icon: Icons.phone_outlined, 
                          label: "Phone Number", 
                          hint: "Enter your mobile number",
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 15),
                        _buildInputField(
                          controller: _locationController,
                          icon: Icons.location_on_outlined, 
                          label: "Location", 
                          hint: "Enter your location"
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom Button (Update Profile / Loading indicator)
                Padding(
                  padding: const EdgeInsets.all(25.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: _isUpdating ? null : _updateProfileData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        disabledBackgroundColor: Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isUpdating
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                            )
                          : const Text(
                              "Update Profile",
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // Widget Helper untuk Input Field (Dibuat adaptif mendukung Controller)
  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon, 
    required String label, 
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Icon(icon, color: Colors.black, size: 24),
          ),
          Container(
            height: 60,
            width: 1,
            color: Colors.grey.shade300,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: TextFormField(
                controller: controller,
                keyboardType: keyboardType,
                decoration: InputDecoration(
                  labelText: label,
                  labelStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                  hintText: hint,
                  border: InputBorder.none,
                  floatingLabelBehavior: FloatingLabelBehavior.auto,
                ),
                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}