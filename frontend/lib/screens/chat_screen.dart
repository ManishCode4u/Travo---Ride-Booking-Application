import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// Backend ready message structure
class ChatMessage {
  final String rideId;
  final String senderId;
  final String receiverId;
  final String message;
  final DateTime timestamp;
  final bool isLocation;
  final bool isAudio;

  ChatMessage({
    required this.rideId,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.timestamp,
    this.isLocation = false,
    this.isAudio = false,
  });
}

class ChatScreen extends StatefulWidget {
  final String rideId;
  final String driverId;
  final String driverName;
  final String? driverPhoto;
  final String? vehicleNumber;
  final String? driverPhone;

  const ChatScreen({
    super.key,
    required this.rideId,
    required this.driverId,
    required this.driverName,
    this.driverPhoto,
    this.vehicleNumber,
    this.driverPhone,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final String _currentPassengerId = "passenger_123"; // Mock passenger ID
  final List<ChatMessage> _messages = [];

  final List<String> _quickMessages = [
    "I am at pickup point 📍",
    "Are you coming?",
    "Please wait 2 minutes",
    "My location is as per map 🗺️",
    "Call me when you arrive",
  ];

  @override
  void initState() {
    super.initState();
    // Load mock initial messages
    _messages.add(
      ChatMessage(
        rideId: widget.rideId,
        senderId: widget.driverId,
        receiverId: _currentPassengerId,
        message: "I am reaching in 3 minutes.",
        timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
    );
    _messages.add(
      ChatMessage(
        rideId: widget.rideId,
        senderId: _currentPassengerId,
        receiverId: widget.driverId,
        message: "Okay, I will wait near the gate.",
        timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
    );
  }

  void _sendMessage({String? text, bool isLocation = false, bool isAudio = false}) {
    final messageText = text ?? _messageController.text.trim();
    if (messageText.isEmpty) return;

    final newMessage = ChatMessage(
      rideId: widget.rideId,
      senderId: _currentPassengerId,
      receiverId: widget.driverId,
      message: messageText,
      timestamp: DateTime.now(),
      isLocation: isLocation,
      isAudio: isAudio,
    );

    setState(() {
      _messages.insert(0, newMessage); // insert at start for reverse ListView
    });

    if (text == null) {
      _messageController.clear();
    }

    // Auto response mockup from driver
    if (!isLocation && !isAudio) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _messages.insert(
              0,
              ChatMessage(
                rideId: widget.rideId,
                senderId: widget.driverId,
                receiverId: _currentPassengerId,
                message: "Got it! Thanks.",
                timestamp: DateTime.now(),
              ),
            );
          });
        }
      });
    }
  }

  void _shareLiveLocation() {
    _sendMessage(
      text: "Shared Location 📍 (Live location shared)",
      isLocation: true,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Live location shared with Captain!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _sendVoiceMessage() {
    _sendMessage(
      text: "Voice message 🎤 (0:04)",
      isAudio: true,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Voice note sent!"),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _callDriver() async {
    final phone = widget.driverPhone ?? "+919876543210";
    final Uri url = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not call driver at $phone")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final driverPhotoUrl = widget.driverPhoto ?? 'https://i.pravatar.cc/150?img=11';
    final vehicleNum = widget.vehicleNumber ?? 'UP24U8905';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFF3F4F6),
              child: ClipOval(
                child: Image.network(
                  driverPhotoUrl,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.person, color: Colors.grey);
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.driverName,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    vehicleNum,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call, color: Color(0xFF2563EB)),
            onPressed: _callDriver,
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          // Chat Messages (reversed list view for messaging standard)
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              reverse: true,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isMe = message.senderId == _currentPassengerId;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment:
                        isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (!isMe) ...[
                        CircleAvatar(
                          radius: 12,
                          backgroundImage: NetworkImage(driverPhotoUrl),
                          backgroundColor: const Color(0xFFF3F4F6),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.7,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isMe 
                              ? const Color(0xFF2563EB) 
                              : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(isMe ? 16 : 0),
                            bottomRight: Radius.circular(isMe ? 0 : 16),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: isMe 
                              ? CrossAxisAlignment.end 
                              : CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (message.isLocation) ...[
                                  const Icon(Icons.location_on, size: 16, color: Colors.white),
                                  const SizedBox(width: 6),
                                ] else if (message.isAudio) ...[
                                  Icon(Icons.mic, size: 16, color: isMe ? Colors.white : Colors.black87),
                                  const SizedBox(width: 6),
                                ],
                                Flexible(
                                  child: Text(
                                    message.message,
                                    style: TextStyle(
                                      color: isMe ? Colors.white : Colors.black87,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}",
                              style: TextStyle(
                                color: isMe ? Colors.white60 : Colors.grey,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Quick Messages Strip
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _quickMessages.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return ActionChip(
                    backgroundColor: const Color(0xFFEFF6FF),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    label: Text(
                      _quickMessages[index],
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    onPressed: () => _sendMessage(text: _quickMessages[index]),
                  );
                },
              ),
            ),
          ),

          // Input Area
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // Location Share button
                  IconButton(
                    icon: const Icon(Icons.location_on_outlined, color: Color(0xFF4B5563)),
                    onPressed: _shareLiveLocation,
                    tooltip: "Share location",
                  ),
                  // Text input container
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              style: const TextStyle(fontSize: 15),
                              decoration: const InputDecoration(
                                hintText: "Type a message...",
                                hintStyle: TextStyle(color: Colors.grey),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          // Voice note button
                          IconButton(
                            icon: const Icon(Icons.mic_none_outlined, color: Color(0xFF4B5563)),
                            onPressed: _sendVoiceMessage,
                            tooltip: "Send voice note",
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Send button
                  GestureDetector(
                    onTap: () => _sendMessage(),
                    child: const CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(0xFF2563EB),
                      child: Icon(Icons.send, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
