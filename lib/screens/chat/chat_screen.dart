import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../theme/app_theme.dart';

const _systemPrompt = '''
You are NyayMitra, an expert AI legal assistant specializing in Indian law. You help users with:
- Understanding their legal rights and obligations
- Explaining complex legal concepts in simple language
- Analyzing potential legal outcomes
- Providing information about Indian courts, procedures, and laws
- Guidance on IPC, CPC, CrPC, Constitution of India, and other statutes

Always be empathetic, professional, and accurate. Cite relevant sections when applicable.
Remind users to consult a qualified lawyer for specific legal advice.
''';

const _suggestedPrompts = [
  'What are my rights if I am arrested?',
  'How do I file an RTI application?',
  'Explain section 420 of IPC',
  'How can I challenge a wrongful termination?',
];

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isTyping = false;
  late GenerativeModel _model;
  late ChatSession _chat;

  final List<String> _modelHierarchy = [
    'gemini-2.5-flash',
    'gemini-3.1-flash-lite',
    'gemini-2.5-flash-lite',
  ];
  int _currentModelIndex = 0;

  @override
  void initState() {
    super.initState();
    _initChat();
    _messages.add({
      'isUser': false,
      'text':
          'Namaste! I am **NyayMitra**, your AI legal assistant for Indian law.\n\nHow may I assist you today?',
    });
  }

  void _initChat() {
    final apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    _model = GenerativeModel(
      model: _modelHierarchy[_currentModelIndex],
      apiKey: apiKey,
      systemInstruction: Content.system(_systemPrompt),
    );
    _chat = _model.startChat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    text = text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({'isUser': true, 'text': text});
      _isTyping = true;
    });
    _ctrl.clear();
    _scrollToBottom();

    final apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    if (apiKey.isEmpty) {
      setState(() {
        _messages.add({
          'isUser': false,
          'text': '⚠️ **Configuration Error**: GEMINI_API_KEY is missing. Please check your `.env` file.',
        });
        _isTyping = false;
      });
      return;
    }

    bool success = false;
    int attempts = 0;

    while (!success && attempts < _modelHierarchy.length) {
      try {
        final response = await _chat.sendMessage(Content.text(text));
        setState(() {
          _messages.add({
            'isUser': false,
            'text': response.text ?? 'I apologize, I could not process that request.',
          });
          _isTyping = false;
        });
        success = true;
      } catch (e) {
        attempts++;
        if (attempts < _modelHierarchy.length) {
          // Switch to next model in hierarchy
          _currentModelIndex = (_currentModelIndex + 1) % _modelHierarchy.length;
          _initChat();
          // We don't want to show the error yet, just try the next one
          debugPrint('Model failed, falling back to: ${_modelHierarchy[_currentModelIndex]}');
        } else {
          // All models failed
          setState(() {
            _messages.add({
              'isUser': false,
              'text': 'I encountered an issue connecting to my legal knowledge base. The AI service might be temporarily unavailable or the model configuration needs an update. (Error: $e)',
            });
            _isTyping = false;
          });
        }
      }
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        centerTitle: false,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: AppColors.secondary, size: 18),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('NyayMitra AI',
                    style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                Text('Real-time Legal Consultant',
                    style: GoogleFonts.inter(
                        fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (_, i) {
                if (_isTyping && i == _messages.length) {
                  return _buildTypingIndicator();
                }
                final msg = _messages[i];
                return _buildMessage(
                    msg['text'] as String, msg['isUser'] as bool, i);
              },
            ),
          ),
          
          // Input Area
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, -5)),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_messages.length == 1) _buildSuggestions(),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          maxLines: 4,
                          minLines: 1,
                          style: GoogleFonts.inter(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Type your legal query...',
                            hintStyle: GoogleFonts.inter(color: AppColors.textSecondary.withValues(alpha: 0.5)),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            filled: true,
                            fillColor: AppColors.inputBg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(28),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () => _send(_ctrl.text),
                        child: Container(
                          width: 48, height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(color: AppColors.secondary.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4)),
                            ],
                          ),
                          child: const Icon(Icons.send_rounded, color: AppColors.primary, size: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(String text, bool isUser, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isUser) ...[
                const CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.auto_awesome_rounded, color: AppColors.secondary, size: 12),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: isUser ? AppColors.secondary : AppColors.inputBg,
                    borderRadius: BorderRadius.circular(20).copyWith(
                      bottomRight: isUser ? Radius.zero : const Radius.circular(20),
                      bottomLeft: isUser ? const Radius.circular(20) : Radius.zero,
                    ),
                  ),
                  child: isUser
                      ? Text(text,
                          style: GoogleFonts.inter(
                              fontSize: 14, color: Colors.white, height: 1.5))
                      : MarkdownBody(
                          data: text,
                          styleSheet: MarkdownStyleSheet(
                            p: GoogleFonts.inter(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                                height: 1.6),
                            strong: GoogleFonts.inter(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
    );
  }

  Widget _buildSuggestions() {
    return Container(
      height: 44,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _suggestedPrompts.length,
        itemBuilder: (_, i) {
          final p = _suggestedPrompts[i];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              onPressed: () => _send(p),
              backgroundColor: AppColors.inputBg,
              side: BorderSide(color: AppColors.border.withValues(alpha: 0.5)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              label: Text(p,
                  style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600)),
            ),
          ).animate(delay: (200 * i).ms).fadeIn().moveX(begin: 20, end: 0);
        },
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(left: 36, bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.inputBg,
          borderRadius: BorderRadius.circular(16).copyWith(bottomLeft: Radius.zero),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Dot(delay: 0),
            SizedBox(width: 4),
            _Dot(delay: 200),
            SizedBox(width: 4),
            _Dot(delay: 400),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  final int delay;
  const _Dot({required this.delay});

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _anim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

