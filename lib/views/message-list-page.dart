import 'package:flutter/material.dart';
import 'package:imssmobile/models/get-message-response.dart';

class MessageListPage extends StatelessWidget {
  final List<MessageData> messages;

  MessageListPage({required this.messages});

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
      body: ListView.builder(
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final message = messages[index];
          return Column(
            children: [
              ListTile(
                title: Text(
                  message.title,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${message.content}\n${message.timestamp}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                isThreeLine: true,
                onTap: () {
                  // Aksi saat pesan diklik
                },
              ),
              if (index < messages.length - 1)
                Divider(
                  color: Colors.grey, // Warna pembatas
                  thickness: 1, // Ketebalan pembatas
                  indent: 16, // Jarak indent dari kiri
                  endIndent: 16, // Jarak indent dari kanan
                ),
            ],
          );
        },
      ),
    );
  }
}
