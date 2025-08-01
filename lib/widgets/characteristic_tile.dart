import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../utils/data_entry.dart';
import "../utils/snackbar.dart";

import "descriptor_tile.dart";

class CharacteristicTile extends StatefulWidget {
  final BluetoothCharacteristic characteristic;
  final List<DescriptorTile> descriptorTiles;

  const CharacteristicTile({
    super.key,
    required this.characteristic,
    required this.descriptorTiles,
  });

  @override
  State<CharacteristicTile> createState() => _CharacteristicTileState();
}

class _CharacteristicTileState extends State<CharacteristicTile> {
  List<Message> _messages = [];
  late StreamSubscription<List<int>> _lastValueSubscription;

  @override
  void initState() {
    super.initState();
    _lastValueSubscription = widget.characteristic.lastValueStream.listen((
      value,
    ) {
      if (value.isNotEmpty) {
        final message = _parseMessage(value);
        setState(() => _messages.add(message));
      }
    });
  }

  Message _parseMessage(List<int> value) {
    final timestamp = DateTime.now();
    String text;

    try {
      text = utf8.decode(value).trim();
      text = text.replaceAll(RegExp(r'[^\x20-\x7E]'), '');
      if (text.isEmpty) text = '[Binary Data]';
    } catch (e) {
      text = '[Non-UTF8 Data]';
    }

    return Message(
      text: text,
      timestamp: timestamp,
      isReceived: true, // Assuming all incoming data is "received"
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: ListTile(
        title: Text('Characteristic Chat'),
        subtitle: Text('${_messages.length} messages'),
      ),
      children: [
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: _messages.isEmpty
              ? Center(child: Text('No messages yet'))
              : ListView.builder(
                  reverse: true,
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[_messages.length - 1 - index];
                    return _buildMessageBubble(message);
                  },
                ),
        ),
        _buildInputField(),
      ],
    );
  }

  Widget _buildMessageBubble(Message message) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.isReceived)
            Icon(Icons.arrow_back, size: 16, color: Colors.grey),
          Expanded(
            child: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: message.isReceived ? Colors.blue[50] : Colors.green[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message.text),
                  SizedBox(height: 4),
                  Text(
                    '${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          if (!message.isReceived)
            Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildInputField() {
    TextEditingController _controller = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.send),
            onPressed: () async {
              if (_controller.text.isNotEmpty) {
                final message = Message(
                  text: _controller.text,
                  timestamp: DateTime.now(),
                  isReceived: false,
                );
                setState(() => _messages.add(message));

                try {
                  await widget.characteristic.write(
                    utf8.encode(_controller.text),
                    withoutResponse:
                        widget.characteristic.properties.writeWithoutResponse,
                  );
                  _controller.clear();
                } catch (e) {
                  setState(() => _messages.removeLast());
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Failed to send: $e')));
                }
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _lastValueSubscription.cancel();
    super.dispose();
  }
}

class Message {
  final String text;
  final DateTime timestamp;
  final bool isReceived;

  Message({
    required this.text,
    required this.timestamp,
    required this.isReceived,
  });
}
