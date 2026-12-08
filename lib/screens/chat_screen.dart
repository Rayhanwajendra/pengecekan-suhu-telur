import 'package:flutter/material.dart';

import '../models/chat_entry.dart';
import '../services/chatbot_service.dart';
import '../widgets/brand_icons.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_message_list.dart';
import '../widgets/chat_top_bar.dart';

class ChatScreen extends StatefulWidget {
  final ChatbotService? service;

  const ChatScreen({super.key, this.service});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  late final ChatbotService _chatbotService;
  final List<ChatMessage> _regularMessages = [];
  final List<ChatMessage> _incognitoMessages = [];

  BotMatchMode _selectedMode = BotMatchMode.smart;
  bool _isIncognito = false;
  bool _isTyping = false;
  bool _hasText = false;
  String _userName = 'User';
  String? _loadError;

  List<ChatMessage> get _activeMessages =>
      _isIncognito ? _incognitoMessages : _regularMessages;

  @override
  void initState() {
    super.initState();
    _chatbotService = widget.service ?? ChatbotService();
    _inputController.addListener(_handleTextChanged);
    _initKnowledgeBase();
  }

  Future<void> _initKnowledgeBase() async {
    if (_chatbotService.isLoaded) return;
    try {
      await _chatbotService.loadFromAsset();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadError = 'Gagal memuat assets/data.json: $e';
        });
      }
    }
  }

  void _handleTextChanged() {
    final nonEmpty = _inputController.text.trim().isNotEmpty;
    if (nonEmpty != _hasText) {
      setState(() => _hasText = nonEmpty);
    }
  }

  @override
  void dispose() {
    _inputController.removeListener(_handleTextChanged);
    _inputController.dispose();
    _inputFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? presetText]) async {
    final text = (presetText ?? _inputController.text).trim();
    if (text.isEmpty || _isTyping) return;

    if (presetText == null) {
      _inputController.clear();
    }

    final userMsg = ChatMessage(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    setState(() {
      _activeMessages.add(userMsg);
      _isTyping = true;
    });
    _scrollToBottom();

    if (_selectedMode != BotMatchMode.phpApi) {
      // Brief natural delay for local JSON matching.
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }

    final reply = await _chatbotService.sendQuery(text, mode: _selectedMode);
    if (!mounted) return;

    final botMsg = ChatMessage(
      id: 'b_${DateTime.now().microsecondsSinceEpoch}',
      text: reply.text,
      isUser: false,
      timestamp: DateTime.now(),
      sourceLabel: reply.sourceLabel,
    );

    setState(() {
      _isTyping = false;
      _activeMessages.add(botMsg);
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  void _startNewChat() {
    setState(() {
      _activeMessages.clear();
      _isTyping = false;
    });
  }

  void _toggleIncognito() {
    setState(() {
      _isIncognito = !_isIncognito;
      if (!_isIncognito) {
        _incognitoMessages.clear();
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isIncognito
              ? 'Mode chat sementara aktif'
              : 'Kembali ke chat utama',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showQuickPromptsSheet() {
    final prompts = _chatbotService.knowledge.take(12).toList();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFF7F7F6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5D5D2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Contoh Cek Suhu Telur (data.json)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mode aktif: ${_selectedMode.label} • ${_chatbotService.knowledge.length} topik.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF70706D),
                  ),
                ),
                const SizedBox(height: 14),
                if (prompts.isEmpty)
                  const Text('Belum ada data di data.json.')
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: prompts
                        .map(
                          (entry) => ActionChip(
                            label: Text(entry.input),
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xFFE4E4E1)),
                            labelStyle: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF1F1F1F),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              _sendMessage(entry.input);
                            },
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPlanDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Status Pemantauan Telur',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        content: Text(
          '• Inkubator: 37,6°C | Kelembapan 58% (Normal)\n'
          '• Penyimpanan: 14°C (Jangka pendek)\n'
          '• Alarm siaga: >38,2°C inkubator / >6°C rak\n\n'
          'Mode aktif: ${_selectedMode.label}\n'
          'Server PHP: ${_chatbotService.phpBaseUrl}\n'
          'Topik data.json: ${_chatbotService.knowledge.length} entri',
          style: const TextStyle(fontSize: 14, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showPhpServerDialog();
            },
            child: const Text(
              'Atur Server PHP',
              style: TextStyle(color: Color(0xFF1F1F1F)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Tutup',
              style: TextStyle(color: Color(0xFF6B6B68)),
            ),
          ),
        ],
      ),
    );
  }

  void _showPhpServerDialog() {
    final urlController = TextEditingController(text: _chatbotService.phpBaseUrl);
    final keyController = TextEditingController(text: _chatbotService.phpApiKey);

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Konfigurasi Server PHP',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Masukkan alamat server PHP (index.php) agar HP bisa terhubung:',
                style: TextStyle(fontSize: 13, color: Color(0xFF5A5A57)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: urlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'URL Server PHP',
                  hintText: 'https://xxx.ngrok-free.app atau http://192.168.1.x:8000',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: keyController,
                decoration: const InputDecoration(
                  labelText: 'API Key',
                  hintText: 'qna-st407',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Contoh cepat:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ActionChip(
                    label: const Text('Emulator (10.0.2.2)'),
                    onPressed: () {
                      urlController.text = 'http://10.0.2.2:8000';
                    },
                  ),
                  ActionChip(
                    label: const Text('Wi-Fi XAMPP (/abot)'),
                    onPressed: () {
                      urlController.text = 'http://192.168.1.10/abot';
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF6B6B68)),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1F1F1F),
            ),
            onPressed: () {
              final nextUrl = urlController.text.trim();
              final nextKey = keyController.text.trim();
              if (nextUrl.isNotEmpty) {
                setState(() {
                  _chatbotService.phpBaseUrl = nextUrl;
                  if (nextKey.isNotEmpty) {
                    _chatbotService.phpApiKey = nextKey;
                  }
                  _selectedMode = BotMatchMode.phpApi;
                });
              }
              Navigator.pop(context);
            },
            child: const Text('Simpan & Aktifkan'),
          ),
        ],
      ),
    );
  }

  void _showEditNameDialog() {
    final nameController = TextEditingController(text: _userName);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Ubah Nama Sapaan'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Masukkan namamu',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1F1F1F),
            ),
            onPressed: () {
              final nextName = nameController.text.trim();
              if (nextName.isNotEmpty) {
                setState(() => _userName = nextName);
              }
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF7F7F6),
      drawer: _buildDrawer(),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                ChatTopBar(
                  onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                  onPlanTap: _showPlanDialog,
                  onIncognitoTap: _toggleIncognito,
                  isIncognito: _isIncognito,
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _inputFocusNode.unfocus(),
                    behavior: HitTestBehavior.translucent,
                    child: ChatMessageList(
                      messages: _activeMessages,
                      scrollController: _scrollController,
                      isTyping: _isTyping,
                      isIncognito: _isIncognito,
                      userName: _userName,
                      loadError: _loadError,
                      onQuickPrompt: _sendMessage,
                    ),
                  ),
                ),
                ChatComposer(
                  controller: _inputController,
                  focusNode: _inputFocusNode,
                  hasText: _hasText,
                  isSending: _isTyping,
                  selectedMode: _selectedMode,
                  onSend: () => _sendMessage(),
                  onAddTap: _showQuickPromptsSheet,
                  onMicTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Ketuk ikon + untuk memilih pertanyaan cepat dari data.json.',
                        ),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  onModeChanged: (mode) {
                    setState(() => _selectedMode = mode);
                    if (mode == BotMatchMode.phpApi) {
                      _showPhpServerDialog();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    final topics = _chatbotService.knowledge;

    return Drawer(
      backgroundColor: const Color(0xFFF7F7F6),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  const BrandRibbonLogo(size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Abot Suhu Telur',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ubah nama',
                    onPressed: () {
                      Navigator.pop(context);
                      _showEditNameDialog();
                    },
                    icon: const Icon(Icons.edit_outlined, size: 19),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFEFED),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Inkubator',
                          style: TextStyle(fontSize: 11, color: Color(0xFF70706D)),
                        ),
                        Text(
                          '37,6°C • 58%',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F1F1F),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Penyimpanan',
                          style: TextStyle(fontSize: 11, color: Color(0xFF70706D)),
                        ),
                        Text(
                          '14°C • Siaga',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F1F1F),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1F1F1F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _startNewChat();
                },
                icon: const Icon(Icons.add_rounded, size: 19),
                label: const Text('Chat Baru'),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1F1F1F),
                  side: const BorderSide(color: Color(0xFFDADAD7)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _showPhpServerDialog();
                },
                icon: const Icon(Icons.dns_outlined, size: 18),
                label: const Text('Atur Server PHP'),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'TOPIK DATA.JSON (${topics.length})',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                  color: Color(0xFF7B7B78),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: topics.length,
                itemBuilder: (context, index) {
                  final entry = topics[index];
                  return ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    leading: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 16,
                      color: Color(0xFF5A5A57),
                    ),
                    title: Text(
                      entry.input,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _sendMessage(entry.input);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
