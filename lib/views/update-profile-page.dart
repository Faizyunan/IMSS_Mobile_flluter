import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:imssmobile/util/constants.dart';
import 'package:imssmobile/models/update-profile-response.dart';
import 'package:imssmobile/views/camera-overlay.dart';
import 'package:http/http.dart' as myHttp;
import 'package:imssmobile/views/home-page.dart';
import 'dart:math' as math;

class UpdateProfilePage extends StatefulWidget {
  const UpdateProfilePage({Key? key}) : super(key: key);
  @override
  _UpdateProfileFormState createState() => _UpdateProfileFormState();
}

class _UpdateProfileFormState extends State<UpdateProfileForm> {
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  late Future<String> _token;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordConfirmationController =
  TextEditingController(); // Tambahkan controller untuk password konfirmasi

  bool isObscureTextPassword = true;
  bool isObscureTextConfirmation = true;
  late bool _isPhotoUploaded;

  late String _id = '';
  late String _name = '';
  late String _nip = '';
  late String _divisi = '';
  late String _jabatan = '';
  late String _photoUrl = '';
  File? _image;

  @override
  void initState() {
    super.initState();
    _token = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("token") ?? "";
    });
    _isPhotoUploaded = false;
    _loadProfileInfo();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // Metode untuk memuat informasi profil dari SharedPreferences
  void _loadProfileInfo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id = prefs.getString('id') ?? '';
      _name = prefs.getString('name') ?? '';
      _nip = prefs.getString('nip') ?? '';
      _divisi = prefs.getString('divisi') ?? '';
      _jabatan = prefs.getString('jabatan') ?? '';
      _photoUrl = prefs.getString('photoUrl') ?? '';
      _isPhotoUploaded = _photoUrl.isNotEmpty;
    });
  }

  Future<void> _pickImage() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CameraOverlay()),
    );

    if (result != null) {
      setState(() {
        _image = File(result);
        _isPhotoUploaded = true; // Setel ke true ketika gambar telah dipilih
      });
    }
  }

  Future updateProfile(BuildContext context, String id, String email,
      String noTelp, String password, String imagePath) async {
    constants.showLoadingDialog(context); // Show loading dialog

    final String token = await _token;
    print('Token: $token'); // Log token untuk debugging

    try {
      var imageFile = File(imagePath);
      Uint8List imageBytesCompressed = await compressImage(imageFile);

      final Map<String, String> headers = {
        'Authorization': 'Bearer ' + await _token
      };

      var request = myHttp.MultipartRequest(
          'POST', Uri.parse('${constants.url}/api/update-profile'));
      request.headers.addAll(headers); // Add headers to the request
      request.fields['id'] = id;
      request.fields['email'] = email;
      request.fields['no_telp'] = noTelp;
      request.fields['password'] = password;
      request.files.add(myHttp.MultipartFile.fromBytes(
          'foto_profil', imageBytesCompressed,
          filename: 'photo.jpg'));

      var response = await myHttp.Response.fromStream(await request.send());
      print('Status Code: ${response.statusCode}'); // Tambahkan log ini untuk debugging
      print('Response body: ${response.body}'); // Tambahkan log ini untuk debugging
      var updateProfileResponseModel = json.decode(response.body);

      if (updateProfileResponseModel.success) {
        var email = updateProfileResponseModel.data?.email;
        var phone = updateProfileResponseModel.data?.noTelp;
        var photoUrl = updateProfileResponseModel.data?.fotoProfil;
        await _saveUserInfo(
            email.toString(), phone.toString(), photoUrl.toString());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sukses update profil')),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
              (Route<dynamic> route) => false,
        );
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal update profil')));
      }
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal update profil')));
    }
  }

  Future<Uint8List> compressImage(File imageFile) async {
    final int maxSize = 500; // Ukuran maksimum dalam kB
    final int quality = 60; // Kualitas kompresi (0-100)

    // Baca bytes dari file gambar
    List<int> imageBytes = await imageFile.readAsBytes();

    // Periksa ukuran gambar
    int imageSizeInKB = imageBytes.length ~/ 1024; // Konversi byte ke kilobyte
    if (imageSizeInKB <= maxSize) {
      // Jika ukuran gambar sudah kurang dari maksimum, kembalikan bytes asli
      return Uint8List.fromList(imageBytes);
    }

    // Kompresi gambar jika ukurannya melebihi maksimum
    List<int> compressedBytes = await FlutterImageCompress.compressWithList(
      Uint8List.fromList(imageBytes),
      quality: quality,
    );

    // Periksa ukuran gambar yang telah dikompresi
    int compressedSizeInKB =
        compressedBytes.length ~/ 1024; // Konversi byte ke kilobyte
    print('Ukuran gambar setelah kompresi: $compressedSizeInKB kB');

    return Uint8List.fromList(compressedBytes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Update Profile",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold, // Mengatur teks menjadi tebal (bold)
          ),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Data Pegawai',
                style: TextStyle(
                  fontSize: 18, // Ukuran font lebih besar
                  fontWeight: FontWeight.bold, // Teks tebal
                  color: Colors.black87,
                ),
              ),
              Divider(height: 20, thickness: 2),
              SizedBox(height: 6),
              // Menampilkan informasi profil
              _buildProfileInfo('Nama', _name),
              _buildProfileInfo('NIP', _nip),
              _buildProfileInfo('Divisi', _divisi),
              _buildProfileInfo('Jabatan', _jabatan),
              Divider(height: 30, thickness: 2),
              SizedBox(height: 6),
              // Teks "Lengkapi data"
              Text(
                'Lengkapi Data',
                style: TextStyle(
                  fontSize: 18, // Ukuran font lebih besar
                  fontWeight: FontWeight.bold, // Teks tebal
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 16),
              GestureDetector(
                onTap: _pickImage,
                child: Align(
                  alignment: Alignment.center,
                  child: Stack(
                    children: [
                      ClipOval(
                        child: Container(
                          width: 100,
                          height: 100,
                          color: Colors.grey.shade200,
                          child: _image != null
                              ? Transform.scale(
                            scale: 1.0,
                            child: Transform(
                              alignment: Alignment.topCenter,
                              transform: Matrix4.rotationY(math.pi),
                              child: AspectRatio(
                                aspectRatio: 1.0,
                                child: Image.file(
                                  _image!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          )
                              : Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue,
                          ),
                          child: Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),
              // Form isian email dan password
              _buildTextFormField(
                  _emailController, 'Email', 'Masukkan email Anda', Icons.email,
                  onTapShowHide: () {}, keyboardType: TextInputType.text),
              SizedBox(height: 16),
              _buildTextFormField(
                _phoneController,
                'No HP',
                'Masukkan no HP Anda',
                Icons.phone,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 16),
              _buildTextFormField(
                _passwordController,
                'Buat password baru',
                'Masukkan password baru',
                Icons.lock,
                isPassword: true,
                isObscureText: isObscureTextPassword,
                onTapShowHide: () {
                  setState(() {
                    isObscureTextPassword = !isObscureTextPassword;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 8) {
                    return 'Password must be at least 8 characters';
                  }
                  if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,}$')
                      .hasMatch(value)) {
                    return 'Password must contain both letters and numbers';
                  }
                  return null;
                },
                keyboardType: TextInputType.text,
              ),
              SizedBox(height: 16),
              _buildTextFormField(
                _passwordConfirmationController,
                'Konfirmasi password baru',
                'Masukkan password baru lagi',
                Icons.lock,
                isPassword: true,
                isObscureText: isObscureTextConfirmation,
                // Gunakan status untuk field konfirmasi password
                onTapShowHide: () {
                  // Tambahkan callback untuk toggle show/hide
                  setState(() {
                    isObscureTextConfirmation = !isObscureTextConfirmation;
                  });
                },
                isConfirmPassword: true,
                keyboardType: TextInputType.text,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  print('_image: $_image'); // Tambahkan log ini untuk debugging
                  if (!_isPhotoUploaded || _image == null) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content:
                        Text('Harap unggah foto profil terlebih dahulu.')));
                    return;
                  }
                  if (_formKey.currentState!.validate() && _isPhotoUploaded) {
                    // Menyimpan email dan URL foto ke SharedPreferences
                    updateProfile(
                        context,
                        _id,
                        _emailController.text,
                        _phoneController.text,
                        _passwordController.text,
                        _image!.path);
                  }
                },
                child: Text('Save'),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.red[400],
                  // Warna teks di atas tombol
                  padding: EdgeInsets.symmetric(vertical: 12.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileInfo(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text(
            '$title: ',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextFormField(
      TextEditingController controller,
      String label,
      String hint,
      IconData icon, {
        bool isPassword = false,
        bool isConfirmPassword = false,
        bool isObscureText = false,
        VoidCallback? onTapShowHide,
        FormFieldValidator<String>? validator,
        required TextInputType keyboardType,
      }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.red[400]),
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Colors.red[400]!, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Colors.red[700]!, width: 2.0),
        ),
        suffixIcon: isPassword
            ? IconButton(
          onPressed: onTapShowHide,
          icon: Icon(
            isObscureText ? Icons.visibility : Icons.visibility_off,
          ),
        )
            : null,
      ),
      obscureText: isPassword && isObscureText,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please input $label';
        }
        if (isConfirmPassword && controller.text != _passwordController.text) {
          return 'Passwords do not match';
        }
        if (hint.toLowerCase() == 'email') {
          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
            return 'Please enter a valid email address';
          }
        } else {
          if (isPassword) {
            if (value.length < 8) {
              return 'Password must be at least 8 characters';
            }
            if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,}$')
                .hasMatch(value)) {
              return 'Password must contain both letters and numbers';
            }
          }
        }
        return null;
      },
    );
  }

  Future<void> _saveUserInfo(
      String email, String phone, String photoUrl) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('email', email);
    await prefs.setString('noTelp', phone);
    // Asumsi bahwa URL foto diperoleh setelah mengunggah foto
    await prefs.setString(
        'photoUrl', "${constants.url}/storage/foto_profil/$photoUrl");
  }
}
