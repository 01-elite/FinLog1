import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../providers/expense_provider.dart';
import '../providers/goal_provider.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  final List<Map<String, String>> _messages = [];

  bool _isLoading = false;

  // YOUR GEMINI API KEY
  final String _apiKey =
      "AIzaSyD1qF1VCcYTFKKoelvNbs4sP59xVFYcAX8";

  Future<void> _sendMessage() async {
    final query = _messageController.text.trim();

    if (query.isEmpty) return;

    setState(() {
      _messages.add({
        "role": "user",
        "content": query,
      });

      _isLoading = true;
    });

    _messageController.clear();

    final expenses = ref.read(expenseProvider);
    final goal = ref.read(goalProvider);

    // LAST 30 EXPENSES
    final expenseContext = expenses
        .take(30)
        .map(
          (e) =>
      "₹${e.amount} for ${e.note} on ${e.date.day}/${e.date.month}",
    )
        .join(", ");

    String goalContext = "No saving goal set.";

    if (goal != null) {
      goalContext =
      "User is saving for ${goal.title} with target ₹${goal.targetAmount}.";
    }

    final totalSpentThisMonth = expenses
        .where((e) => e.date.month == DateTime.now().month)
        .fold(0.0, (sum, e) => sum + e.amount);

    try {
      final response = await http.post(
        Uri.parse(
          "https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent",
        ),

        headers: {
          "Content-Type": "application/json",
          "X-goog-api-key": _apiKey,
        },

        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text":
                  """
You are Fin.

Fin is the user's funny and honest finance best friend.

Your personality:
- witty
- friendly
- slightly sarcastic
- supportive
- motivating

You help users save money and improve spending habits.

User spending history:
$expenseContext

Goal:
$goalContext

Total spent this month:
₹$totalSpentThisMonth

Instructions:
- Keep replies short (2-4 lines)
- Talk casually like a real friend
- Mention unnecessary spending if needed
- Suggest how to save more
- Use Indian slang lightly like karcha, paisa, etc.

User message:
$query
"""
                }
              ]
            }
          ]
        }),
      );

      print(response.body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final aiResponse =
        data['candidates'][0]['content']['parts'][0]['text'];

        setState(() {
          _messages.add({
            "role": "assistant",
            "content": aiResponse,
          });
        });
      } else {
        setState(() {
          _messages.add({
            "role": "assistant",
            "content":
            "Fin is having money issues rn 😭\nError: ${response.statusCode}"
          });
        });

        print(response.body);
      }
    } catch (e) {
      print(e);

      setState(() {
        _messages.add({
          "role": "assistant",
          "content":
          "Connection issue 😭\nCheck internet or API setup.",
        });
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        title: Row(
          children: [
            const Text(
              "Fin",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),

            const SizedBox(width: 6),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),

              decoration: BoxDecoration(
                color: const Color(0xFFFFD60A),
                borderRadius: BorderRadius.circular(6),
              ),

              child: const Text(
                "AI",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 70,
                    color: Color(0xFFFFD60A),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    "Ask Fin about your karcha 💸",
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),

              itemCount: _messages.length,

              itemBuilder: (context, index) {
                final m = _messages[index];

                final isMe = m['role'] == 'user';

                return Align(
                  alignment: isMe
                      ? Alignment.centerRight
                      : Alignment.centerLeft,

                  child: Container(
                    margin:
                    const EdgeInsets.symmetric(vertical: 6),

                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),

                    constraints: BoxConstraints(
                      maxWidth:
                      MediaQuery.of(context).size.width *
                          0.78,
                    ),

                    decoration: BoxDecoration(
                      color: isMe
                          ? const Color(0xFFFFD60A)
                          : Colors.grey[100],

                      borderRadius:
                      BorderRadius.circular(20).copyWith(
                        bottomLeft: !isMe
                            ? const Radius.circular(0)
                            : const Radius.circular(20),

                        bottomRight: isMe
                            ? const Radius.circular(0)
                            : const Radius.circular(20),
                      ),
                    ),

                    child: Text(
                      m['content']!,

                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(14),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(
                  Color(0xFFFFD60A),
                ),
              ),
            ),

          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 10,
              bottom:
              MediaQuery.of(context).padding.bottom + 16,
            ),

            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(
                  color: Colors.grey.shade200,
                ),
              ),
            ),

            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,

                    decoration: InputDecoration(
                      hintText:
                      "Talk to your finance friend...",

                      filled: true,

                      fillColor: Colors.grey[100],

                      border: OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(30),

                        borderSide: BorderSide.none,
                      ),

                      contentPadding:
                      const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),

                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),

                const SizedBox(width: 10),

                GestureDetector(
                  onTap: _sendMessage,

                  child: Container(
                    padding: const EdgeInsets.all(12),

                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD60A),
                      shape: BoxShape.circle,
                    ),

                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}