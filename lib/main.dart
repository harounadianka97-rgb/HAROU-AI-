import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const HarouAI());
}

class HarouAI extends StatelessWidget {
  const HarouAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HAROU AI',
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C4DFF),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF10101A),
      ),
      home: const ChatPage(),
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.content,
    required this.isUser,
  });

  final String content;
  final bool isUser;
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [
    const ChatMessage(
      content: 'Bonjour ! Je suis HAROU AI, ton assistant personnel. '
          'Pose-moi une question.',
      isUser: false,
    ),
  ];
  bool _isSending = false;

  static String get _baseUrl {
    const configuredUrl = String.fromEnvironment('OLLAMA_BASE_URL');
    if (configuredUrl.isNotEmpty) {
      return configuredUrl;
    }
    return kIsWeb ? 'http://localhost:11434' : 'http://10.0.2.2:11434';
  }

  static const _model = String.fromEnvironment(
    'OLLAMA_MODEL',
    defaultValue: 'llama3.2:1b',
  );

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final message = _controller.text.trim();
    if (message.isEmpty || _isSending) {
      return;
    }

    setState(() {
      _messages.add(ChatMessage(content: message, isUser: true));
      _messages.add(const ChatMessage(content: '', isUser: false));
      _isSending = true;
      _controller.clear();
    });
    _scrollToEnd();

    final history = _messages
        .where((chatMessage) => chatMessage.content.isNotEmpty)
        .map(
          (chatMessage) => {
            'role': chatMessage.isUser ? 'user' : 'assistant',
            'content': chatMessage.content,
          },
        )
        .toList();

    try {
      final request = http.Request(
        'POST',
        Uri.parse('$_baseUrl/api/chat'),
      );
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode({
        'model': _model,
        'stream': true,
        'messages': [
          {
            'role': 'system',
            'content': 'Tu es HAROU AI, un assistant amical et naturel. '
                'Tu réponds clairement en français sauf si '
                'ton interlocuteur utilise une autre langue.',
          },
          ...history,
        ],
      });

      final response = await request.send();
      if (response.statusCode != 200) {
        throw Exception('Erreur Ollama (${response.statusCode})');
      }

      var assistantMessage = '';
      var buffer = '';
      await for (final bytes in response.stream) {
        buffer += utf8.decode(bytes, allowMalformed: true);
        final lines = buffer.split('\n');
        buffer = lines.removeLast();

        for (final line in lines) {
          if (line.trim().isEmpty) {
            continue;
          }
          final decoded = jsonDecode(line) as Map<String, dynamic>;
          final piece = (decoded['message']
              as Map<String, dynamic>?)?['content'] as String?;
          if (piece != null && piece.isNotEmpty) {
            assistantMessage += piece;
            setState(() {
              _messages[_messages.length - 1] = ChatMessage(
                content: assistantMessage,
                isUser: false,
              );
            });
            _scrollToEnd();
          }
        }
      }

      if (assistantMessage.isEmpty) {
        throw Exception('Le modèle n’a produit aucune réponse');
      }
    } catch (error) {
      setState(() {
        _messages[_messages.length - 1] = ChatMessage(
          content: 'Je ne peux pas rejoindre mon cerveau local Ollama.\n'
              'Vérifie qu’Ollama fonctionne, puis lance '
              '« ollama run $_model ».',
          isUser: false,
        );
      });
    } finally {
      setState(() => _isSending = false);
      _scrollToEnd();
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.smart_toy),
            SizedBox(width: 10),
            Text('HAROU AI'),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return Align(
                  alignment: message.isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 720),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: message.isUser
                          ? const Color(0xFF7C4DFF)
                          : const Color(0xFF252538),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      message.content.isEmpty
                          ? (_isSending ? 'Je réfléchis…' : '')
                          : message.content,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.35,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      enabled: !_isSending,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: const InputDecoration(
                        hintText: 'Écris ton message…',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(18)),
                        ),
                        filled: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _isSending ? null : _sendMessage,
                    icon: const Icon(Icons.send),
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
