import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:wellness_app/config.dart';

class InboxScreen extends StatefulWidget {
  final String title;

  const InboxScreen({super.key, required this.title});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  bool _loading = true;
  List<dynamic> _messages = [];

  @override
  void initState() {
    super.initState();
    _fetchMessages();
  }

  Future<void> _fetchMessages() async {
    final url = Uri.parse("${AppConfig.baseUrl}/messages");
    final res = await http.get(url, headers: {"accept": "application/json"});

    if (res.statusCode == 200) {
      final jsonData = jsonDecode(res.body);
      setState(() {
        _messages = jsonData["data"];
        _loading = false;
      });
    } else {
      setState(() {
        _loading = false;
      });
      // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return ListTile(
                  title: Text(message['subject']),
                  subtitle: Text(message['body']),
                );
              },
            ),
    );
  }
}
