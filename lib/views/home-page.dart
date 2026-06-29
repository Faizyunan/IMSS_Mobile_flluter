import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:imssmobile/views/calendar-presensi-page.dart';
import 'package:imssmobile/views/camera-overlay.dart';
import 'package:imssmobile/views/cuti-page.dart';
import 'package:imssmobile/views/detail-history-page.dart';
import 'package:imssmobile/models/get-history-response.dart';
import 'package:imssmobile/models/get-news-response.dart';
import 'package:imssmobile/views/detail-notifikasi-page.dart';
import 'package:imssmobile/views/izin-page.dart';
import 'package:imssmobile/views/presensi-home-page.dart';
import 'package:imssmobile/views/presensi-home.dart';
import 'package:imssmobile/views/presensi-page.dart';
import 'package:imssmobile/views/dinas-page.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:imssmobile/util/constants.dart';
import 'package:http/http.dart' as myHttp;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:cached_network_image/cached_network_image.dart';

enum FilterOption { today, thisMonth, selectDate, all, lastSevenDays }

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  int notificationCount = 0; // Variabel untuk menyimpan jumlah notifikasi

  late final List<Widget> _children;

  @override
  void initState() {
    super.initState();
    _children = [
      HomeScreen(
        onNotificationCountChange: (count) {
          // Callback untuk mengupdate badge
          setState(() {
            notificationCount = count;
          });
        },
      ),
      HistoryScreen(),
      NotificationScreen(
        onNotificationCountChange: (count) {
          // Callback untuk mengupdate badge
          setState(() {
            notificationCount = count;
          });
        },
      ),
      ProfileScreen(),
    ];
  }

  void onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _children[_currentIndex],
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          // Set the background color of the BottomNavigationBar
          canvasColor: Colors.white,
          // Set the color of the selected and unselected items
          primaryColor: Colors.red,
          textTheme: Theme.of(context).textTheme.copyWith(
            bodySmall: TextStyle(color: Colors.grey), // Unselected color
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: onTabTapped,
          selectedItemColor: Colors.red,
          // Warna ikon dan teks ketika dipilih
          unselectedItemColor: Colors.grey,
          // Warna ikon dan teks ketika tidak dipilih
          showUnselectedLabels: true,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none, // Allow the badge to overflow
                children: [
                  Icon(Icons.notifications),
                  if (notificationCount > 0)
                    Positioned(
                      left: 12, // Move the badge to the right
                      top: 0,
                      child: Container(
                        padding: EdgeInsets.all(0), // Adjust padding as needed
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white, // Transparent border color
                            width: 1.0, // Border width
                          ),
                        ),
                        constraints: BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        child: Center(
                          child: Text(
                            '$notificationCount',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              label: 'Notification',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

  class ProfileGreeting extends StatelessWidget {
    final String greetingMessage;
    final String name;
    final String photoUrl;

    const ProfileGreeting({
      Key? key,
      required this.greetingMessage,
      required this.name,
      required this.photoUrl,
    }) : super(key: key);

    @override
    Widget build(BuildContext context) {
      final List<MessageData> dummyMessages = [
        MessageData(
          id: 1,
          title: 'Selamat datang!',
          content: 'Terima kasih telah bergabung dengan kami.',
          timestamp: DateTime.now().subtract(Duration(minutes: 5)),
        ),
        MessageData(
          id: 2,
          title: 'Update terbaru',
          content: 'Kami memiliki fitur baru yang dapat Anda coba.',
          timestamp: DateTime.now().subtract(Duration(hours: 1)),
        ),
        MessageData(
          id: 3,
          title: 'Pesan dari Admin',
          content: 'Jangan lupa untuk memperbarui profil Anda.',
          timestamp: DateTime.now().subtract(Duration(days: 1)),
        ),
      ];



      String formatName(String fullName) {
        if (fullName.length <= 16) return fullName;

        List<String> parts = fullName.split(" ");
        if (parts.length == 1) {
          return fullName.substring(0, 16); // Nama satu kata dan panjang
        }

        String result = parts[0];
        int totalLength = result.length;

        // Tambahkan kata kedua jika masih muat
        if (parts.length > 1 && (totalLength + 1 + parts[1].length) <= 16) {
          result += ' ' + parts[1];
          totalLength = result.length;

          // Tambahkan inisial kata ke-3 dst
          for (int i = 2; i < parts.length; i++) {
            if (totalLength + 2 <= 16) {
              result += ' ' + parts[i][0];
              totalLength += 2;
            } else {
              break;
            }
          }
        } else {
          // Jika kata kedua tidak muat, langsung pakai inisial
          for (int i = 1; i < parts.length; i++) {
            if (totalLength + 2 <= 16) {
              result += ' ' + parts[i][0];
              totalLength += 2;
            } else {
              break;
            }
          }
        }

        return result;
      }

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0)
            .copyWith(bottom: 16.0), // Menambahkan jarak di bawah
        child: Card(
          color: Colors.white,
          elevation: 2.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    showGeneralDialog(
                      context: context,
                      barrierDismissible: true,
                      barrierLabel: MaterialLocalizations.of(context)
                          .modalBarrierDismissLabel,
                      barrierColor: Colors.black54,
                      transitionDuration: const Duration(milliseconds: 200),
                      pageBuilder: (BuildContext context, Animation animation,
                          Animation secondaryAnimation) {
                        return Center(
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.rotationY(math.pi),
                            child: photoUrl.isNotEmpty
                                ? CachedNetworkImage(
                              imageUrl: photoUrl,
                              fit: BoxFit.contain,
                              placeholder: (context, url) =>
                                  CircularProgressIndicator(),
                              errorWidget: (context, url, error) =>
                                  Icon(Icons.error),
                            )
                                : Icon(
                              Icons.person,
                              size: 100,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        );
                      },
                      transitionBuilder:
                          (context, animation, secondaryAnimation, child) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: animation,
                            child: child,
                          ),
                        );
                      },
                    );
                  },
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: photoUrl.isNotEmpty
                          ? CachedNetworkImageProvider(photoUrl)
                          : null,
                      child: photoUrl.isEmpty
                          ? Icon(
                        Icons.person,
                        size: 40,
                        color: Colors.grey.shade800,
                      )
                          : null,
                    ),
                  ),
                ),
                SizedBox(width: 10),

                // Expanded untuk teks agar tidak overflow
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width *
                            0.5, // Lebar lebih besar
                        child: Text(
                          greetingMessage,
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width *
                            0.5, // Lebar lebih besar
                        child: Text(
                          formatName(name),
                          // Gunakan fungsi untuk singkatkan nama
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),

                // Pesan Icon dengan Flexible agar tidak overflow
                Flexible(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Stack(
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      MessageListPage(messages: dummyMessages),
                                ),
                              );
                            },
                            child: SvgPicture.asset(
                              'assets/icons/ic_pesan.svg',
                              width: 42,
                              height: 42,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.red,
                              child: Text(
                                dummyMessages.length.toString(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

class HomeScreen extends StatefulWidget {
  final Function(int) onNotificationCountChange; // Tambahkan parameter

  HomeScreen({required this.onNotificationCountChange});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  late Future<String> _token;
  GetNewsResponseModel? getNewsResponseModel;
  late String _name = '';
  late String _email = '';
  late String _photoUrl = '';
  late String _noTelp = '';
  List<NewsData> _newsList = [];
  bool isLoading = true;
  String? errorMessage;
  late PageController _pageController;
  Timer? _timer;

  GetHistoryResponseModel? getHistoryResponseModel;
  List<Data> riwayat = []; // Semua data notifikasi

  @override
  void initState() {
    super.initState();
    _token = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("token") ?? "";
    });
    _loadUserInfo();
    _fetchNews();
    getData();

    // Initialize PageController
    _pageController = PageController(viewportFraction: 0.85); // Adjust fraction

    // Set up automatic page switching
    _timer = Timer.periodic(Duration(seconds: 4), (Timer timer) {
      if (_pageController.hasClients) {
        final page = (_pageController.page ?? 0).toInt();
        if (page < _newsList.length - 1) {
          _pageController.nextPage(
            duration: Duration(milliseconds: 500),
            // Tambahkan durasi lebih lama
            curve: Curves.easeInOutCubic, // Gunakan curve yang lebih smooth
          );
        } else {
          _pageController.animateToPage(
            0,
            duration: Duration(milliseconds: 500),
            // Tambahkan durasi lebih lama
            curve: Curves.easeInOutCubic, // Gunakan curve yang lebih smooth
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadUserInfo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('name') ?? '';
      _email = prefs.getString('email') ?? '';
      _photoUrl = prefs.getString('photoUrl') ?? '';
      _noTelp = prefs.getString('noTelp') ?? '';
    });

    if (_photoUrl == constants.urlStorage + "/storage/foto_profil/") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => UpdateProfileForm()),
      );
    }
  }

  Future<void> _fetchNews() async {
    setState(() {
      isLoading = true; // Show the progress indicator
    });

    await initializeDateFormatting('id', null);
    final Map<String, String> headers = {
      'Authorization': 'Bearer ' + await _token
    };

    try {
      var response = await myHttp.get(
        Uri.parse('${constants.url}/api/get-news'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        setState(() {
          getNewsResponseModel =
              GetNewsResponseModel.fromJson(json.decode(response.body));
          if (getNewsResponseModel!.success) {
            _newsList = getNewsResponseModel!.data;
          } else {
            errorMessage = getNewsResponseModel!.message;
          }
          isLoading = false; // Hide the progress indicator
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load data.';
          isLoading = false; // Hide the progress indicator
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'An error occurred: $e';
        isLoading = false; // Hide the progress indicator
      });
    }
  }

  Future<void> getData() async {
    await initializeDateFormatting('id', null);
    final Map<String, String> headers = {
      'Authorization': 'Bearer ' + await _token
    };
    var response = await myHttp.get(
        Uri.parse('${constants.url}/api/get-notification'),
        headers: headers);
    if (response.statusCode == 200) {
      setState(() {
        getHistoryResponseModel =
            GetHistoryResponseModel.fromJson(json.decode(response.body));
        if (getHistoryResponseModel!.success) {
          // Mendapatkan semua data riwayat notifikasi
          riwayat = getHistoryResponseModel!.data
              .where((item) =>
          item.status == "Menunggu approval" ||
              item.statusExtend == "Menunggu approval")
              .toList();

          // Kirim jumlah total notifikasi tanpa filter ke HomePage
          widget.onNotificationCountChange(riwayat.length);
        } else {
          errorMessage = getHistoryResponseModel!.message;
        }
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = 'Failed to load data.';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh, // Fungsi untuk refresh
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/home_bg.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 16.0,
                        right: 16.0,
                        top: 16.0,
                      ),
                      child: Container(
                        width: 80,
                        child: Image.asset(
                          'assets/icons/app_icon.png',
                        ),
                      ),
                    ),
                    SizedBox(height: 23),
                    ProfileGreeting(
                      greetingMessage: getGreetingMessage(),
                      name: _name,
                      photoUrl: _photoUrl,
                    ),
                    SizedBox(height: 23),
                    GridView.count(
                      physics: NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      crossAxisCount: 3,
                      padding: EdgeInsets.all(16.0),
                      childAspectRatio: 0.9,
                      // Sesuaikan agar tidak overflow
                      mainAxisSpacing: 8.0,
                      crossAxisSpacing: 8.0,
                      children: [
                        RoundedMenuButton(
                          pngAsset: 'assets/icons/ic_presensi.png',
                          label: 'Presensi',
                          locked: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => PresensiHomePage()),
                            );
                          },
                        ),
                        RoundedMenuButton(
                          pngAsset: 'assets/icons/ic_cuti.png',
                          label: 'Cuti',
                          locked: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => CutiPage()),
                            );
                          },
                        ),
                        RoundedMenuButton(
                          pngAsset: 'assets/icons/ic_dinas.png',
                          label: 'Dinas',
                          locked: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => DinasPage()),
                            );
                          },
                        ),
                        RoundedMenuButton(
                          pngAsset: 'assets/icons/ic_calendar.png',
                          label: 'Kalender Presensi',
                          locked: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => CalendarPresensiPage()),
                            );
                          },
                        ),
                        RoundedMenuButton(
                          pngAsset: 'assets/icons/ic_penilaian.png',
                          label: 'Perizinan',
                          locked: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => IzinPage()),
                            );
                          },
                        ),
                        RoundedMenuButton(
                          pngAsset: 'assets/icons/ic_lembur.png',
                          label: 'Lembur',
                          locked: true,
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'Informasi Berita',
                        style: TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 2),
                    SizedBox(
                      height: 180, // Tinggi tetap untuk semua kondisi
                      child: isLoading
                          ? Center(
                        child:
                        CircularProgressIndicator(), // Indikator loading
                      )
                          : _newsList.isNotEmpty
                          ? ClipRect(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _newsList.length,
                          itemBuilder: (context, index) {
                            final news = _newsList[index];
                            return _buildNewsCard(news);
                          },
                        ),
                      )
                          : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'Tidak ada berita yang tersedia',
                            style: TextStyle(fontSize: 16.0),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleRefresh() async {
    // Panggil fungsi yang diperlukan untuk me-refresh halaman
    await _loadUserInfo();
    await _fetchNews();
    await getData();

    // Indikator refresh akan hilang secara otomatis setelah fungsi ini selesai
  }

  Widget _buildNewsCard(NewsData news) {
    final String imageUrl = '${constants.urlStorage}/storage/${news.imageUrl}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewsDetailPage(news: news),
            ),
          );
        },
        child: Card(
          elevation: 4.0, // Add shadow to the card
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              imageBuilder: (context, imageProvider) => Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: imageProvider,
                    fit:
                    BoxFit.cover, // Ensure the image covers the entire card
                  ),
                ),
              ),
              placeholder: (context, url) => Center(
                child: CircularProgressIndicator(),
              ),
              errorWidget: (context, url, error) => Icon(Icons.error),
            ),
          ),
        ),
      ),
    );
  }

  String getGreetingMessage() {
    final int hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Selamat Pagi!';
    } else if (hour < 17) {
      return 'Selamat Siang!';
    } else {
      return 'Selamat Malam!';
    }
  }
}

class MessageData {
  final int id;
  final String title;
  final String content;
  final DateTime timestamp;
  // bool isRead;

  MessageData({
    required this.id,
    required this.title,
    required this.content,
    required this.timestamp,
    // this.isRead = false,
  });
}

class MessageListPage extends StatelessWidget {
  final List<MessageData> messages;

  const MessageListPage({Key? key, required this.messages}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Pesan Masuk",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
        // Padding at the start and end of the list
        child: ListView.builder(
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            return Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
              // Reduce vertical padding between items
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 16.0, vertical: 5.0),
                  leading: CircleAvatar(
                    backgroundColor: Colors.red[400],
                    child: Icon(Icons.message, color: Colors.white),
                  ),
                  title: Text(
                    message.title,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    message.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    '${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class NewsDetailPage extends StatelessWidget {
  final NewsData news;

  NewsDetailPage({required this.news});

  String formatDate(String dateTimeString) {
    initializeDateFormatting('id', null);
    final DateTime dateTime = DateTime.parse(dateTimeString);
    final DateFormat formatter = DateFormat('EEEE, dd MMMM yyyy HH:mm', 'id');
    final String formatted = formatter.format(dateTime);
    return '$formatted WIB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Informasi Berita",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold, // Mengatur teks menjadi tebal (bold)
          ),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      backgroundColor: Colors.white, // Set background color to white
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                news.title,
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10.0),
              Text(
                formatDate(news.createdAt),
                style: TextStyle(
                  fontSize: 14.0,
                  color: Colors.grey,
                ),
              ),
              SizedBox(height: 20.0),
              CachedNetworkImage(
                imageUrl: '${constants.urlStorage}/storage/${news.imageUrl}',
                placeholder: (context, url) => Center(
                  child: CircularProgressIndicator(),
                ),
                errorWidget: (context, url, error) => Icon(Icons.error),
              ),
              SizedBox(height: 20.0),
              Text(
                news.content,
                style: TextStyle(
                  fontSize: 16.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UpdateProfileForm extends StatefulWidget {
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
  late String _penempatan = '';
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

      // Set nilai awal email dan no telepon ke controller
      _emailController.text = prefs.getString('email') ?? '';
      _phoneController.text = prefs.getString('noTelp') ?? '';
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

  Future<void> updateFullProfile(BuildContext context, String id, String email,
      String noTelp, String password, String imagePath) async {
    if (imagePath == '') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Harap unggah foto terlebih dahulu')),
      );
      return;
    }

    constants.showLoadingDialog(context); // Show loading dialog
    try {
      final Map<String, String> headers = {
        'Authorization': 'Bearer ' + await _token
      };

      var imageFile = File(imagePath);
      Uint8List imageBytesCompressed = await compressImage(imageFile);

      var request = myHttp.MultipartRequest(
          'POST', Uri.parse('${constants.url}/api/update-profile'));
      request.headers.addAll(headers);
      request.fields['id'] = id;
      request.fields['email'] = email;
      request.fields['no_telp'] = noTelp;
      request.fields['password'] = password;
      request.files.add(myHttp.MultipartFile.fromBytes(
          'foto_profil', imageBytesCompressed,
          filename: 'photo.jpg'));

      var response = await myHttp.Response.fromStream(await request.send());

      Navigator.pop(context); // Hide loading dialog

      if (response.statusCode == 200) {
        var updateProfileResponseModel = json.decode(response.body);

        if (updateProfileResponseModel['success']) {
          var email = updateProfileResponseModel['data']['email'];
          var phone = updateProfileResponseModel['data']['no_telp'];
          var photoUrl = updateProfileResponseModel['data']['foto_profil'];

          await _saveUserInfo(email, phone, photoUrl);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Sukses update profil')),
          );

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => HomePage()),
                (Route<dynamic> route) => false,
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(updateProfileResponseModel['message'] ??
                    'Gagal update profil')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Gagal update profil, kode status: ${response.statusCode}')),
        );
      }
    } catch (e) {
      print('Error: $e');
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal update profil')),
      );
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
                              ? Image.file(
                            _image!,
                            width: 100,
                            height: 100,
                            fit: BoxFit
                                .cover, // Memastikan gambar memenuhi lingkaran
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
              SizedBox(height: 8),
              Text(
                'Foto yang diunggah akan digunakan sebagai referensi presensi.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.red,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              // Form isian email dan password
              _buildTextFormField(
                  _emailController, 'Email', 'Masukkan email Anda', Icons.email,
                  keyboardType: TextInputType.emailAddress),
              SizedBox(height: 16),
              _buildTextFormField(_phoneController, 'No Telepon',
                  'Masukkan nomor telepon Anda', Icons.phone,
                  keyboardType: TextInputType.phone),
              SizedBox(height: 16),
              _buildTextFormField(
                _passwordController,
                'Password',
                'Masukkan password Anda',
                Icons.lock,
                isPassword: true,
                isObscureText: isObscureTextPassword,
                onTapShowHide: () {
                  setState(() {
                    isObscureTextPassword = !isObscureTextPassword;
                  });
                },
                keyboardType: TextInputType.visiblePassword,
              ),
              SizedBox(height: 16),
              _buildTextFormField(
                _passwordConfirmationController,
                'Konfirmasi Password',
                'Masukkan ulang password Anda',
                Icons.lock,
                isPassword: true,
                isConfirmPassword: true,
                // Tambahkan ini
                isObscureText: isObscureTextConfirmation,
                onTapShowHide: () {
                  setState(() {
                    isObscureTextConfirmation = !isObscureTextConfirmation;
                  });
                },
                keyboardType: TextInputType.visiblePassword,
              ),
              SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    if (_isPhotoUploaded) {
                      String imagePath = _image?.path ?? '';
                      updateFullProfile(
                        context,
                        _id,
                        _emailController.text,
                        _phoneController.text,
                        _passwordController.text,
                        imagePath,
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Harap unggah foto terlebih dahulu')),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[400],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Update Profil',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.normal,
              ),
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
        if (keyboardType == TextInputType.emailAddress) {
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
        'photoUrl', "${constants.urlStorage}/storage/foto_profil/$photoUrl");
  }
}

class HistoryScreen extends StatefulWidget {
  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  late Future<String> _token;
  GetHistoryResponseModel? getHistoryResponseModel;
  List<Data> riwayat = [];
  List<Data> filteredRiwayat = [];
  bool isLoading = true;
  String? errorMessage;
  DateTime? selectedDate;
  FilterOption _selectedOption =
      FilterOption.lastSevenDays; // Default filter option

  @override
  void initState() {
    super.initState();
    _token = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("token") ?? "";
    });
    getData();
  }

  // Fungsi format waktu jadi HH:mm
  String formatTime(String timeString) {
    try {
      final time = DateFormat('HH:mm:ss').parse(timeString);
      return DateFormat('HH:mm').format(time);
    } catch (e) {
      return timeString; // Jika gagal parsing, tampilkan aslinya
    }
  }

  Future<void> getData() async {
    await initializeDateFormatting('id', null);
    final Map<String, String> headers = {
      'Authorization': 'Bearer ' + await _token
    };
    var response = await myHttp
        .get(Uri.parse('${constants.url}/api/get-history'), headers: headers);
    if (response.statusCode == 200) {
      setState(() {
        getHistoryResponseModel =
            GetHistoryResponseModel.fromJson(json.decode(response.body));
        if (getHistoryResponseModel!.success) {
          riwayat = getHistoryResponseModel!.data;
          filterData(_selectedOption); // Apply default filter option
        } else {
          errorMessage = getHistoryResponseModel!.message;
        }
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = 'Failed to load data.';
        isLoading = false;
      });
    }
  }

  void filterData(FilterOption option) {
    setState(() {
      _selectedOption = option;
      DateTime now = DateTime.now();
      filteredRiwayat = riwayat.where((item) {
        DateTime tgl = _parseDate(item.tanggal);
        if (option == FilterOption.all) return true;
        if (option == FilterOption.thisMonth)
          return tgl.month == now.month && tgl.year == now.year;
        if (option == FilterOption.selectDate)
          return selectedDate != null && isSameDay(tgl, selectedDate!);
        if (option == FilterOption.lastSevenDays)
          return isWithinLastSevenDays(tgl, now);
        if (option == FilterOption.today) return isSameDay(tgl, now);
        return false;
      }).toList();
      print('Filter applied: $_selectedOption');
      print('Filtered data count: ${filteredRiwayat.length}');
    });
  }

  DateTime _parseDate(String dateString) {
    try {
      List<String> formats = [
        'EEEE, d MMMM yyyy', // Example: Senin, 10 Juni 2024
        'd MMMM yyyy', // Example: 10 Juni 2024
        'yyyy-MM-dd', // Example: 2024-06-10
      ];

      DateTime date = DateTime.now();
      for (var format in formats) {
        try {
          date = DateFormat(format, 'id_ID').parse(dateString);
          break; // If parsing is successful, exit the loop
        } catch (e) {
          print("Error parsing date with format '$format': $e");
        }
      }
      return date;
    } catch (e) {
      print("Error parsing date: $dateString");
      return DateTime.now(); // Default to now if parsing fails
    }
  }

  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  bool isWithinLastSevenDays(DateTime date, DateTime now) {
    DateTime sevenDaysAgo = now.subtract(Duration(days: 7));
    return date.isAfter(sevenDaysAgo.subtract(Duration(days: 1))) &&
        date.isBefore(now.add(Duration(days: 1)));
  }

  void _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        filterData(FilterOption.selectDate);
      });
    }
  }

  Color getStatusColor(String status) {
    if (status == 'Disetujui') {
      return Colors.green;
    } else if (status == 'Ditunda') {
      return Colors.orange;
    } else if (status == 'Ditolak' || status == 'Dibatalkan') {
      return Colors.redAccent;
    } else {
      return Colors.grey[500]!;
    }
  }

  ButtonStyle _getButtonStyle(
      FilterOption option, Color color, Color colorSelected) {
    return ElevatedButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: _selectedOption == option ? colorSelected : color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      textStyle: TextStyle(fontSize: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "History",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: getData,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    SizedBox(width: 8.0),
                    ElevatedButton.icon(
                      onPressed: () {
                        _selectDate(context);
                      },
                      icon: Icon(Icons.edit_calendar_rounded,
                          size: 16, color: Colors.white),
                      label: Text('Tanggal'),
                      style: _getButtonStyle(FilterOption.selectDate,
                          Colors.blue[200]!, Colors.blue),
                    ),
                    SizedBox(width: 8.0),
                    ElevatedButton.icon(
                      onPressed: () => filterData(FilterOption.today),
                      icon: Icon(Icons.today, size: 16, color: Colors.white),
                      label: Text('Hari ini'),
                      style: _getButtonStyle(FilterOption.today,
                          Colors.orange[200]!, Colors.orange),
                    ),
                    SizedBox(width: 8.0),
                    ElevatedButton.icon(
                      onPressed: () => filterData(FilterOption.lastSevenDays),
                      icon: Icon(Icons.date_range_rounded,
                          size: 16, color: Colors.white),
                      label: Text('7 Hari Terakhir'),
                      style: _getButtonStyle(FilterOption.lastSevenDays,
                          Colors.green[200]!, Colors.green),
                    ),
                    SizedBox(width: 8.0),
                    ElevatedButton.icon(
                      onPressed: () => filterData(FilterOption.thisMonth),
                      icon: Icon(Icons.calendar_month_outlined,
                          size: 16, color: Colors.white),
                      label: Text('Bulan ini'),
                      style: _getButtonStyle(
                          FilterOption.thisMonth, Colors.red[200]!, Colors.red),
                    ),
                    SizedBox(width: 8.0),
                    ElevatedButton.icon(
                      onPressed: () => filterData(FilterOption.all),
                      icon: Icon(Icons.calendar_month_sharp,
                          size: 16, color: Colors.white),
                      label: Text('Semua'),
                      style: _getButtonStyle(
                          FilterOption.all, Colors.brown[200]!, Colors.brown),
                    ),
                    SizedBox(width: 8.0),
                  ],
                ),
              ),
            ),
            if (isLoading)
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (errorMessage != null)
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.cloud_off,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Tidak ada data riwayat",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "Coba pilih filter lain atau tambahkan data baru",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else if (filteredRiwayat.isEmpty)
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_off,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Tidak ada data riwayat",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          "Coba pilih filter lain atau tambahkan data baru",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...filteredRiwayat.map((data) {
                  int index = filteredRiwayat.indexOf(data);
                  return Card(
                    elevation: 3.0,
                    color: Colors.yellow[50],
                    margin: EdgeInsets.only(
                      left: 10.0,
                      right: 10.0,
                      top: 10.0,
                      bottom: index == filteredRiwayat.length - 1 ? 10.0 : 0.0,
                    ),
                    child: InkWell(
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DetailHistoryPage(history: data),
                          ),
                        );
                        if (result == true) {
                          await getData();
                          setState(() {
                            _selectedOption = FilterOption.all;
                          });
                          filterData(_selectedOption);
                        }
                      },
                      child: Stack(
                        children: [
                          ListTile(
                            title: Text(
                              formatName(data.userName),
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(data.tanggal,
                                    style: TextStyle(fontSize: 13.0)),
                                Text(data.jenis,
                                    style: TextStyle(
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.bold)),
                                if (data.jenis
                                    .toLowerCase()
                                    .contains("izin keluar")) ...[
                                  Text(
                                      'Jam Keluar: ${formatTime(data.jamKeluar)}',
                                      style: TextStyle(fontSize: 13.0)),
                                  Text(
                                      'Jam Kembali: ${formatTime(data.jamKembali)}',
                                      style: TextStyle(fontSize: 13.0)),
                                ] else ...[
                                  Text('Tgl Mulai: ${data.tglAwal}',
                                      style: TextStyle(fontSize: 13.0)),
                                  Text('Tgl Selesai: ${data.tglAkhir}',
                                      style: TextStyle(fontSize: 13.0)),
                                ],
                              ],
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (data.statusExtend.isNotEmpty)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Extend ${data.jenis}',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.white),
                                    ),
                                  ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: getStatusColor(
                                        data.statusExtend.isNotEmpty
                                            ? data.statusExtend
                                            : data.status),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    data.statusExtend.isNotEmpty
                                        ? data.statusExtend
                                        : data.status,
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
          ],
        ),
      ),
    );
  }

  String formatName(String fullName) {
    if (fullName.length <= 20) return fullName;

    List<String> parts = fullName.split(" ");
    if (parts.length == 1) {
      return fullName.substring(0, 20); // Nama satu kata dan panjang
    }

    String result = parts[0];
    int totalLength = result.length;

    // Tambahkan kata kedua jika masih muat
    if (parts.length > 1 && (totalLength + 1 + parts[1].length) <= 20) {
      result += ' ' + parts[1];
      totalLength = result.length;

      // Tambahkan inisial kata ke-3 dst
      for (int i = 2; i < parts.length; i++) {
        if (totalLength + 2 <= 20) {
          result += ' ' + parts[i][0];
          totalLength += 2;
        } else {
          break;
        }
      }
    } else {
      // Jika kata kedua tidak muat, langsung pakai inisial
      for (int i = 1; i < parts.length; i++) {
        if (totalLength + 2 <= 20) {
          result += ' ' + parts[i][0];
          totalLength += 2;
        } else {
          break;
        }
      }
    }

    return result;
  }
}

class NotificationScreen extends StatefulWidget {
  final Function(int) onNotificationCountChange; // Tambahkan parameter

  NotificationScreen({required this.onNotificationCountChange});

  @override
  _NotificationScreenState createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  late Future<String> _token;
  GetHistoryResponseModel? getHistoryResponseModel;
  List<Data> riwayat = []; // Semua data notifikasi
  List<Data> filteredRiwayat = []; // Data yang telah difilter
  bool isLoading = true;
  String? errorMessage;
  DateTime? selectedDate;
  FilterOption _selectedOption =
      FilterOption.lastSevenDays; // Default filter option

  @override
  void initState() {
    super.initState();
    _token = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("token") ?? "";
    });
    getData(); // Panggil getData ketika widget diinisialisasi
  }

  // Fungsi format waktu jadi HH:mm
  String formatTime(String timeString) {
    try {
      final time = DateFormat('HH:mm:ss').parse(timeString);
      return DateFormat('HH:mm').format(time);
    } catch (e) {
      return timeString; // Jika gagal parsing, tampilkan aslinya
    }
  }

  Future<void> getData() async {
    await initializeDateFormatting('id', null);
    final Map<String, String> headers = {
      'Authorization': 'Bearer ' + await _token
    };
    var response = await myHttp.get(
        Uri.parse('${constants.url}/api/get-notification'),
        headers: headers);
    if (response.statusCode == 200) {
      setState(() {
        getHistoryResponseModel =
            GetHistoryResponseModel.fromJson(json.decode(response.body));
        if (getHistoryResponseModel!.success) {
          // Mendapatkan semua data riwayat notifikasi
          riwayat = getHistoryResponseModel!.data;
          //     .where((item) =>
          // item.status == "Menunggu approval" ||
          //     item.statusExtend == "Menunggu approval")
          //     .toList();
          //
          // // Kirim jumlah total notifikasi tanpa filter ke HomePage
          // widget.onNotificationCountChange(riwayat.length);

          // Terapkan filter default (misalnya "7 Hari Terakhir")
          print("Total data fetched: ${riwayat.length}"); // Tambahkan di sini
          filterData(_selectedOption);
        } else {
          errorMessage = getHistoryResponseModel!.message;
        }
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = 'Failed to load data.';
        isLoading = false;
      });
    }
  }

  void filterData(FilterOption option) {
    setState(() {
      _selectedOption = option;
      DateTime now = DateTime.now();

      // Terapkan filter sesuai pilihan pengguna
      filteredRiwayat = riwayat.where((item) {
        DateTime tgl = _parseDate(item.tanggal);
        if (option == FilterOption.all) return true;
        if (option == FilterOption.thisMonth)
          return tgl.month == now.month && tgl.year == now.year;
        if (option == FilterOption.selectDate)
          return selectedDate != null && isSameDay(tgl, selectedDate!);
        if (option == FilterOption.lastSevenDays)
          return isWithinLastSevenDays(tgl, now);
        if (option == FilterOption.today) return isSameDay(tgl, now);
        return false;
      }).toList();

      print('Filter applied: $_selectedOption');
      print('Filtered data count: ${filteredRiwayat.length}');
    });
  }

  DateTime _parseDate(String dateString) {
    try {
      List<String> formats = [
        'EEEE, d MMMM yyyy', // Example: Senin, 10 Juni 2024
        'd MMMM yyyy', // Example: 10 Juni 2024
        'yyyy-MM-dd', // Example: 2024-06-10
      ];

      DateTime date = DateTime.now();
      for (var format in formats) {
        try {
          date = DateFormat(format, 'id_ID').parse(dateString);
          break; // Jika parsing berhasil, keluar dari loop
        } catch (e) {
          print("Error parsing date with format '$format': $e");
        }
      }
      return date;
    } catch (e) {
      print("Error parsing date: $dateString");
      return DateTime.now(); // Default ke now jika parsing gagal
    }
  }

  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  bool isWithinLastSevenDays(DateTime date, DateTime now) {
    DateTime sevenDaysAgo = now.subtract(Duration(days: 7));
    return date.isAfter(sevenDaysAgo.subtract(Duration(days: 1))) &&
        date.isBefore(now.add(Duration(days: 1)));
  }

  void _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        filterData(FilterOption.selectDate);
      });
    }
  }

  Color getStatusColor(String status) {
    if (status == 'Disetujui') {
      return Colors.green;
    } else if (status == 'Ditunda') {
      return Colors.orange;
    } else if (status == 'Ditolak' || status == 'Dibatalkan') {
      return Colors.redAccent;
    } else {
      return Colors.grey[500]!;
    }
  }

  ButtonStyle _getButtonStyle(
      FilterOption option, Color color, Color colorSelected) {
    return ElevatedButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: _selectedOption == option ? colorSelected : color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      textStyle: TextStyle(fontSize: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Notification",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: getData,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    SizedBox(width: 8.0),
                    ElevatedButton.icon(
                      onPressed: () {
                        _selectDate(context);
                      },
                      icon: Icon(Icons.edit_calendar_rounded, size: 16),
                      label: Text('Tanggal'),
                      style: _getButtonStyle(FilterOption.selectDate,
                          Colors.blue[200]!, Colors.blue),
                    ),
                    SizedBox(width: 8.0),
                    ElevatedButton.icon(
                      onPressed: () => filterData(FilterOption.today),
                      icon: Icon(Icons.today, size: 16),
                      label: Text('Hari ini'),
                      style: _getButtonStyle(FilterOption.today,
                          Colors.orange[200]!, Colors.orange),
                    ),
                    SizedBox(width: 8.0),
                    ElevatedButton.icon(
                      onPressed: () => filterData(FilterOption.lastSevenDays),
                      icon: Icon(Icons.date_range_rounded, size: 16),
                      label: Text('7 Hari Terakhir'),
                      style: _getButtonStyle(FilterOption.lastSevenDays,
                          Colors.green[200]!, Colors.green),
                    ),
                    SizedBox(width: 8.0),
                    ElevatedButton.icon(
                      onPressed: () => filterData(FilterOption.thisMonth),
                      icon: Icon(Icons.calendar_month_outlined, size: 16),
                      label: Text('Bulan ini'),
                      style: _getButtonStyle(
                          FilterOption.thisMonth, Colors.red[200]!, Colors.red),
                    ),
                    SizedBox(width: 8.0),
                    ElevatedButton.icon(
                      onPressed: () => filterData(FilterOption.all),
                      icon: Icon(Icons.calendar_month_sharp, size: 16),
                      label: Text('Semua'),
                      style: _getButtonStyle(
                          FilterOption.all, Colors.brown[200]!, Colors.brown),
                    ),
                    SizedBox(width: 8.0),
                  ],
                ),
              ),
            ),
            if (isLoading)
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (errorMessage != null)
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.cloud_off,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Tidak ada data notifikasi",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "Tidak ada pegawai yang mengajukan permohonan",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else if (filteredRiwayat.isEmpty)
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_off,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Tidak ada data riwayat",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          "Coba pilih filter lain atau tambahkan data baru",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...filteredRiwayat.map((data) {
                  int index = filteredRiwayat.indexOf(data);
                  return Card(
                    elevation: 3.0,
                    color: Colors.yellow[50],
                    margin: EdgeInsets.only(
                      left: 10.0,
                      right: 10.0,
                      top: 10.0,
                      bottom: index == filteredRiwayat.length - 1 ? 10.0 : 0.0,
                    ),
                    child: InkWell(
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DetailNotifikasiPage(history: data),
                          ),
                        );
                        if (result == true) {
                          getData();
                        }
                      },
                      child: Stack(
                        children: [
                          ListTile(
                            title: Text(
                              formatName(data.userName),
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(data.tanggal,
                                    style: TextStyle(fontSize: 13.0)),
                                Text(data.jenis,
                                    style: TextStyle(
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.bold)),
                                if (data.jenis
                                    .toLowerCase()
                                    .contains("izin keluar")) ...[
                                  Text(
                                      'Jam Keluar: ${formatTime(data.jamKeluar)}',
                                      style: TextStyle(fontSize: 13.0)),
                                  Text(
                                      'Jam Kembali: ${formatTime(data.jamKembali)}',
                                      style: TextStyle(fontSize: 13.0)),
                                ] else ...[
                                  Text('Tgl Mulai: ${data.tglAwal}',
                                      style: TextStyle(fontSize: 13.0)),
                                  Text('Tgl Selesai: ${data.tglAkhir}',
                                      style: TextStyle(fontSize: 13.0)),
                                ],
                              ],
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (data.statusExtend.isNotEmpty)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Extend ${data.jenis}',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.white),
                                    ),
                                  ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: getStatusColor(
                                        data.statusExtend.isNotEmpty
                                            ? data.statusExtend
                                            : data.status),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    data.statusExtend.isNotEmpty
                                        ? data.statusExtend
                                        : data.status,
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
          ],
        ),
      ),
    );
  }

  String formatName(String fullName) {
    if (fullName.length <= 20) return fullName;

    List<String> parts = fullName.split(" ");
    if (parts.length == 1) {
      return fullName.substring(0, 20); // Nama satu kata dan panjang
    }

    String result = parts[0]; // Kata pertama

    if ((result + ' ' + parts[1]).length <= 20) {
      result += ' ' + parts[1]; // Tambahkan kata kedua
      for (int i = 2; i < parts.length; i++) {
        if ((result + ' ' + parts[i][0]).length <= 20) {
          result += ' ' + parts[i][0]; // Tambahkan inisial jika masih muat
        } else {
          break;
        }
      }
    } else {
      for (int i = 1; i < parts.length; i++) {
        if ((result + ' ' + parts[i][0]).length <= 20) {
          result += ' ' + parts[i][0];
        } else {
          break;
        }
      }
    }

    return result;
  }
}

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  late Future<String> _token;
  late String _id = '';
  late String _name = '';
  late String _nip = '';
  late String _divisi = '';
  late String _departemen = '';
  late String _bagian = '';
  late String _jabatan = '';
  late String _penempatan = '';
  late String _email = '';
  late String _phone = '';
  late String _photoUrl = '';
  File? _image; // Untuk menyimpan gambar yang dipilih

  late bool _isPhotoUploaded;

  @override
  void initState() {
    super.initState();
    _token = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("token") ?? "";
    });
    _loadUserInfo();
  }

  void _loadUserInfo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id = prefs.getString('id') ?? '';
      _name = prefs.getString('name') ?? '';
      _nip = prefs.getString('nip') ?? '';
      _divisi = prefs.getString('divisi') ?? '';
      _departemen = prefs.getString('departemen') ?? '';
      _bagian = prefs.getString('bagian') ?? '';
      _jabatan = prefs.getString('jabatan') ?? '';
      _penempatan = prefs.getString('penempatan') ?? '';
      _email = prefs.getString('email') ?? '';
      _phone = prefs.getString('noTelp') ?? '';
      _photoUrl = prefs.getString('photoUrl') ?? '';
    });
  }

  void _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Ambil token jika perlu dikirim ke API
    String? token = prefs.getString('token');

    try {
      final response = await myHttp.post(
        Uri.parse('${constants.urlLogin}/api/logout'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        // Logout sukses di server, lanjutkan hapus data lokal
        await prefs.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        // Jika gagal logout dari server, bisa ditangani sesuai kebutuhan
        print('Gagal logout dari server: ${response.body}');
        // Tetap hapus data lokal dan navigasi jika perlu
        await prefs.clear();
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (e) {
      print('Error saat logout: $e');
      // Tetap logout lokal meskipun API gagal
      await prefs.clear();
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Konfirmasi Logout'),
          content: Text('Apakah Anda yakin ingin logout?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Menutup dialog
              },
              child: Text('Tidak'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Menutup dialog
                _logout(); // Melakukan logout
              },
              child: Text('Ya'),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.red[400], // Text color
              ),
            ),
          ],
        );
      },
    );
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

    await updateProfile(context, _id, result);
  }

  void _showEditPhotoOptions() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.photo_camera),
                title: Text('Ambil Foto Baru'),
                onTap: () {
                  Navigator.pop(context); // Menutup bottom sheet
                  _pickImage(); // Panggil _pickImage
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> updateProfile(
      BuildContext context, String id, String imagePath) async {
    _showLoadingDialog(context); // Show loading dialog

    try {
      var imageFile = File(imagePath);
      Uint8List imageBytesCompressed = await compressImage(imageFile);

      final Map<String, String> headers = {
        'Authorization': 'Bearer ' + await _token
      };

      var request = myHttp.MultipartRequest(
          'POST', Uri.parse('${constants.url}/api/update-foto-profil'));
      request.headers.addAll(headers); // Add headers to the request
      request.fields['id'] = id;
      request.files.add(myHttp.MultipartFile.fromBytes(
          'foto_profil', imageBytesCompressed,
          filename: 'photo.jpg'));

      var response = await myHttp.Response.fromStream(await request.send());
      var updateProfileResponseModel = json.decode(response.body);

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200 && updateProfileResponseModel['success']) {
        var photoUrl = updateProfileResponseModel['data']['foto_profil'];
        await _saveUserInfo(photoUrl);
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal update profil')));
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

  Future<void> _saveUserInfo(String photoUrl) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.setString(
        "photoUrl", "${constants.urlStorage}/storage/foto_profil/$photoUrl");
  }

  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16.0),
                Text("Loading..."),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Profile",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: Card(
            color: Colors.white,
            elevation: 5.0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: _showEditPhotoOptions,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.rotationY(math.pi),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.grey.shade200,
                              backgroundImage: _image != null
                                  ? FileImage(_image!)
                                  : (_photoUrl.isNotEmpty
                                  ? CachedNetworkImageProvider(_photoUrl)
                                  : null),
                              child: _photoUrl.isEmpty && _image == null
                                  ? Icon(
                                Icons.person,
                                size: 50,
                                color: Colors.grey.shade800,
                              )
                                  : null,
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
                  _buildProfileInfo('Nama', _name),
                  Divider(),
                  _buildProfileInfo('NIP', _nip),
                  Divider(),
                  _buildProfileInfo('Divisi', _divisi),
                  Divider(),
                  _buildProfileInfo('Departemen', _departemen),
                  Divider(),
                  _buildProfileInfo('Bagian', _bagian),
                  Divider(),
                  _buildProfileInfo('Jabatan', _jabatan),
                  Divider(),
                  _buildProfileInfo('Penempatan', _penempatan),
                  Divider(),
                  _buildProfileInfo('Email', _email),
                  Divider(),
                  _buildProfileInfo('No Telp', _phone),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: _confirmLogout,
                      child: Text("Logout"),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.red[400], // Text color
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileInfo(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$title: ',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RoundedMenuButton extends StatelessWidget {
  final String pngAsset;
  final String label;
  final bool locked;
  final VoidCallback? onTap;

  const RoundedMenuButton({
    Key? key,
    required this.pngAsset,
    required this.label,
    required this.locked,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: locked ? null : onTap,
      child: SizedBox(
        width: 100, // Tambahkan lebar jika perlu
        child: Column(
          mainAxisSize: MainAxisSize.min, // Penting agar tidak overflow
          children: [
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: Stack(
                children: [
                  Opacity(
                    opacity: locked ? 0.4 : 1.0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.grey,
                          width: 1.2,
                        ),
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15.0),
                        child: Image.asset(
                          pngAsset,
                          width: 80,
                          height: 80,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  if (locked)
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: Icon(
                          Icons.lock_outline_rounded,
                          color: Colors.grey,
                          size: 24,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
