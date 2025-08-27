import 'dart:convert';

import 'package:cat_image_app/constants/language_code.dart';
import 'package:cat_image_app/services/content_provider.dart';
import 'package:flutter/material.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/api_service.dart';
import 'results_screen.dart';

class ChatScreen extends StatefulWidget {
  final int userId;
  const ChatScreen({super.key, required this.userId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController _scroll = ScrollController();

  List<Map<String, dynamic>> availableCities = [];
  List<String> selectedCities = [];
  List<Map<String, dynamic>> chatMessages = [];

  bool isLoading = false;
  bool isCitiesLoading = true;
  bool isContentLoading = true;
  String? contentError;

  @override
  void initState() {
    super.initState();
    loadCities();
    fetchTexts();
  }

  Future<void> fetchTexts() async {
    try {
      final langCode = await getResolvedLanguageCode();
      await Provider.of<ContentProvider>(
        context,
        listen: false,
      ).fetchContent(langCode);
      setState(() => isContentLoading = false);
    } catch (e) {
      setState(() {
        contentError = 'Failed to load content.';
        isContentLoading = false;
      });
    }
  }

  Future<void> loadCities() async {
    try {
      final langCode = await getResolvedLanguageCode();
      final cities = await ApiService.fetchCities(langCode);
      setState(() {
        availableCities = cities;
        isCitiesLoading = false;
      });
    } catch (e) {
      setState(() => isCitiesLoading = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> sendMessage() async {
    final message = messageController.text.trim();
    if (message.isEmpty || selectedCities.isEmpty) return;

    setState(() => isLoading = true);

    final token = await AuthService.getToken();
    final citiesPayload = selectedCities
        .map((c) => {"City": c, "Regions": []})
        .toList();
    final body = {"searchTerm": message, "Cities": citiesPayload};

    try {
      final response = await http.post(
        Uri.parse("https://arabul.swhotel.tech/findMatchingServices/"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      setState(() => isLoading = false);

      if (data['message'] != null &&
          data['message'].toString().trim().isNotEmpty) {
        setState(() {
          chatMessages.add({"type": "user", "text": message});
          chatMessages.add({"type": "bot", "text": data["message"]});
          messageController.clear();
        });
        _scrollToBottom();
      } else {
        final content = Provider.of<ContentProvider>(context, listen: false);
        setState(() {
          chatMessages.add({"type": "user", "text": message});
          chatMessages.add({
            "type": "bot",
            "text": content.texts['result_response'],
          });
          messageController.clear();
        });
        _scrollToBottom();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultsScreen(results: data['Result']),
          ),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: const Color(0xFFE53E3E),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final content = Provider.of<ContentProvider>(context);
    
    
    final primaryGradient = isDark
        ? [const Color(0xFF4F46E5), const Color(0xFF7C3AED)]
        : [const Color(0xFF667EEA), const Color(0xFF764BA2)];
    
    final bgColor = isDark ? const Color.fromARGB(255, 37, 37, 38) : const Color(0xFFF8FAFC);
    final cardColor = isDark ? const Color(0xFF2C2C2E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1F2937);
    final hintColor = isDark ? const Color(0xFF8E8E93) : const Color(0xFF9CA3AF);
    
    // Dialog colors for city selector
    final dialogBg = theme.cardColor;
    final dialogText = isDark ? Colors.white : Colors.black;
    final chipSelBg = isDark ? Colors.white : Colors.black;
    final chipSelText = isDark ? Colors.black : Colors.white;
    final chipUnselBg = isDark ? const Color(0xFF2C2C2E) : Colors.white;
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Center(
          child: Text(
            content.texts['chat_title'] ?? 'Chat',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 22,
              color: Colors.white,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [const Color(0xFF1C1C1E), const Color(0xFF2C2C2E)]
                : primaryGradient,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 80),
            
            // Chat Messages Container
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    
                    
                    // Chat messages
                    Expanded(
                      child: ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.all(16),
                        itemCount: chatMessages.length + (isLoading ? 1 : 0),
                        itemBuilder: (context, index) {
                          // Loading indicator
                          if (index == chatMessages.length && isLoading) {
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(20),
                                    topRight: Radius.circular(20),
                                    bottomRight: Radius.circular(20),
                                    bottomLeft: Radius.circular(6),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          primaryGradient[0],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Typing...',
                                      style: TextStyle(
                                        color: hintColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          // Message bubbles
                          final msg = chatMessages[index];
                          final isUser = msg['type'] == 'user';

                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.8,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                              decoration: BoxDecoration(
                                gradient: isUser
                                    ? LinearGradient(colors: primaryGradient)
                                    : null,
                                color: isUser ? null : cardColor,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(20),
                                  topRight: const Radius.circular(20),
                                  bottomLeft: Radius.circular(isUser ? 20 : 6),
                                  bottomRight: Radius.circular(isUser ? 6 : 20),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isUser 
                                        ? primaryGradient[0].withOpacity(0.3)
                                        : Colors.black.withOpacity(isDark ? 0.3 : 0.08),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Text(
                                msg['text'],
                                style: TextStyle(
                                  color: isUser ? Colors.white : textColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Input Section
            Container(
              color: bgColor,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Row(
                children: [
                  // Message input field
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: theme.dividerColor.withOpacity(0.4),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: messageController,
                              minLines: 1,
                              maxLines: 3,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Message...',
                                hintStyle: TextStyle(color: hintColor),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                              onSubmitted: (_) => isLoading ? null : sendMessage(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: isLoading ? null : sendMessage,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: primaryGradient),
                                boxShadow: [
                                  BoxShadow(
                                    color: primaryGradient[0].withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.send_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Cities button
                  isCitiesLoading
                      ? Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: cardColor,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(primaryGradient[0]),
                              ),
                            ),
                          ),
                        )
                      : OutlinedButton.icon(
                          icon: Icon(
                            Icons.location_city_rounded,
                            size: 18,
                            color: selectedCities.isEmpty 
                                ? hintColor 
                                : primaryGradient[0],
                          ),
                          label: Text(
                            selectedCities.isEmpty
                                ? (content.texts['citiesdropdown_title'] ?? 'Cities')
                                : 'Cities (${selectedCities.length})',
                            style: TextStyle(
                              color: selectedCities.isEmpty 
                                  ? hintColor 
                                  : primaryGradient[0],
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: cardColor,
                            side: BorderSide(
                              color: selectedCities.isEmpty 
                                  ? theme.dividerColor.withOpacity(0.4)
                                  : primaryGradient[0],
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          onPressed: () async {
                            final picked = await showDialog<List<String>>(
                              context: context,
                              barrierDismissible: true,
                              barrierColor: Colors.black54,
                              builder: (ctx) {
                                return Center(
                                  child: Material(
                                    color: Colors.transparent,
                                    child: SizedBox(
                                      width: 350,
                                      height: 450,
                                      child: Theme(
                                        data: theme.copyWith(
                                          dialogTheme: theme.dialogTheme.copyWith(
                                            backgroundColor: dialogBg,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(28),
                                            ),
                                          ),
                                        ),
                                        child: MultiSelectDialog<String>(
                                          listType: MultiSelectListType.CHIP,
                                          items: availableCities
                                              .map((c) => MultiSelectItem<String>(c['key']!, c['name']!))
                                              .toList(),
                                          initialValue: selectedCities,
                                          title: Text(
                                            content.texts['citiesdropdown_title'] ?? 'Select Cities',
                                            style: TextStyle(
                                              color: dialogText,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          searchable: false,
                                          itemsTextStyle: TextStyle(color: dialogText),
                                          selectedColor: chipSelBg,
                                          selectedItemsTextStyle: TextStyle(color: chipSelText),
                                          unselectedColor: chipUnselBg,
                                          checkColor: chipSelText,
                                          confirmText: Text(
                                            'OK',
                                            style: TextStyle(
                                              color: dialogText,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          cancelText: Text(
                                            'CANCEL',
                                            style: TextStyle(
                                              color: dialogText,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                            if (picked != null) setState(() => selectedCities = picked);
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}