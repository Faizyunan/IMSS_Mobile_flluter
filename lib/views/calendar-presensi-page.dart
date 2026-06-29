import 'dart:convert';
import 'dart:io';
import 'package:imssmobile/models/get-calendar-presensi-response.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as myHttp;
import 'package:imssmobile/util/constantS.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarPresensiPage extends StatefulWidget {
  const CalendarPresensiPage({Key? key}) : super(key: key);

  @override
  State<CalendarPresensiPage> createState() => _CalendarPresensiPageState();
}

class _CalendarPresensiPageState extends State<CalendarPresensiPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  Map<DateTime, List<dynamic>> _calendarEvents = {};

  @override
  void initState() {
    super.initState();
    getCalendarPresensiData();
  }

  Future<void> getCalendarPresensiData() async {
    try {
      final token = await getToken();
      final response = await myHttp.get(
        Uri.parse('${constants.url}/api/get-calendar-presensi'),
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final calendarData = getCalendarPresensiResponseModelFromJson(response.body);

        if (calendarData.success) {
          Map<DateTime, List<dynamic>> eventMap = {};

          for (var item in calendarData.data) {
            DateTime date;

            try {
              date = DateTime.parse(item.tanggal);
            } catch (e) {
              print('Tanggal tidak valid: ${item.tanggal}');
              continue;
            }

            // Normalisasi waktu agar tidak terpengaruh jam
            final dateKey = DateTime(date.year, date.month, date.day);

            if (!eventMap.containsKey(dateKey)) {
              eventMap[dateKey] = [];
            }

            eventMap[dateKey]!.add({
              'name': item.userName,
              'tipe': item.tipe,
              'keterangan': item.keterangan,
              'is_self': item.isSelf, // Tambahan
            });
          }

          setState(() {
            _calendarEvents = eventMap;
          });
        } else {
          print('Gagal memuat data: ${calendarData.message}');
        }
      } else {
        print('Failed to load data: ${response.body}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? '';
  }

  List<dynamic> _getEventsForDay(DateTime day) {
    return _calendarEvents[DateTime(day.year, day.month, day.day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final selectedDay = _selectedDay ?? DateTime.now();
    final formattedDate = DateFormat('dd MMMM yyyy', 'id_ID').format(selectedDay);
    final selectedEvents = _getEventsForDay(selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Kalender Presensi",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2100, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              eventLoader: _getEventsForDay,
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: Colors.red[300],
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: Colors.red[700],
                  shape: BoxShape.circle,
                ),
                markerSize: 6,
                markersAutoAligned: true,
                outsideDaysVisible: false,
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              calendarBuilders: CalendarBuilders(
                markerBuilder: (context, date, events) {
                  if (events == null || events.isEmpty) return const SizedBox();

                  Set<String> jenisKegiatan = {};
                  List<Widget> markers = [];

                  for (var e in events) {
                    var event = e as Map<String, dynamic>;
                    jenisKegiatan.add(event['tipe']);
                  }

                  if (jenisKegiatan.contains('cuti')) {
                    markers.add(_buildDot(Colors.orange)); // satu titik untuk cuti
                  }

                  if (jenisKegiatan.contains('dinas')) {
                    markers.add(_buildDot(Colors.blue)); // satu titik untuk dinas
                  }

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: markers,
                  );
                },
              ),

            ),

            const SizedBox(height: 16),
            Text(
              'Tanggal dipilih: $formattedDate',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                if (selectedEvents.isEmpty)
                  const Text(
                    'Tidak ada karyawan yang cuti atau dinas.',
                    style: TextStyle(color: Colors.grey),
                  )
                else
                  ...selectedEvents.map((e) {
                    IconData icon;
                    Color color;
                    final bool isSelf = e['is_self'] ?? false;

                    switch (e['tipe']) {
                      case 'cuti':
                        icon = Icons.beach_access;
                        color = isSelf ? Colors.deepOrange : Colors.orange;
                        break;
                      case 'dinas':
                        icon = Icons.train_outlined;
                        color = isSelf ? Colors.indigo : Colors.blue;
                        break;
                      default:
                        icon = Icons.check_circle;
                        color = Colors.green;
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        children: [
                          Icon(icon, size: 18, color: color),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.normal, // Normal font weight untuk semua
                                  color: isSelf ? Colors.black87 : Colors.black,
                                  fontStyle: isSelf ? FontStyle.italic : FontStyle.normal, // Italic hanya untuk isSelf
                                ),
                                children: [
                                  TextSpan(
                                    text: "${e['name']} ",
                                  ),
                                  if (isSelf)
                                    TextSpan(
                                      text: "(Saya) ",
                                      style: TextStyle(fontStyle: FontStyle.italic), // Menambahkan italic pada "Saya"
                                    ),
                                  TextSpan(
                                    text: "— ${e['tipe'].substring(0, 1).toUpperCase()}${e['tipe'].substring(1).toLowerCase()}",
                                  ),
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
                    );
                  }),

              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDot(Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0.5),
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}