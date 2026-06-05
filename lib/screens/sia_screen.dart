import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../services/sia_parser.dart';
import '../services/categorizer.dart';
import '../services/budget_alert_service.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';

class _Msg {
  final String text;
  final bool isUser;
  _Msg(this.text, this.isUser);
}

class SiaScreen extends StatefulWidget {
  const SiaScreen({super.key});
  @override
  State<SiaScreen> createState() => _SiaScreenState();
}

class _SiaScreenState extends State<SiaScreen> with SingleTickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();

  bool _speaking = false;
  bool _listening = false;
  bool _voiceAvailable = false;

  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  final List<_Msg> _msgs = [];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _setupTts();
    _checkVoice();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sia(
      "Hi! I am Sia, your expense assistant.\n"
      "Tap the mic to speak, or type below.\n"
      "Try: Add Swiggy 250",
      speak: true,
    ));
  }

  Future<void> _setupTts() async {
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.38);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.15);
    _tts.setStartHandler(() => setState(() => _speaking = true));
    _tts.setCompletionHandler(() => setState(() => _speaking = false));
  }

  Future<void> _checkVoice() async {
    final available = await VoiceService.isAvailable();
    setState(() => _voiceAvailable = available);
  }

  String _ttsClean(String t) => t
    .replaceAll("Rs.", "rupees").replaceAll("Rs", "rupees")
    .replaceAll("₹", " rupees ")
    .replaceAll(RegExp(r'[^\x00-\x7F]'), '')
    .replaceAll("\n", ". ")
    .replaceAll(RegExp(r'\s+'), ' ').trim();

  Future<void> _speak(String t) async {
    await _tts.stop();
    await _tts.speak(_ttsClean(t));
  }

  void _sia(String text, {bool speak = false}) {
    setState(() => _msgs.add(_Msg(text, false)));
    _toBottom();
    if (speak) _speak(text);
  }

  void _user(String text) {
    setState(() => _msgs.add(_Msg(text, true)));
    _toBottom();
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _tapMic() async {
    if (!_voiceAvailable) {
      _sia("Voice input not available on this device. Please type instead.", speak: true);
      return;
    }
    setState(() => _listening = true);

    // Opens Android's built-in speech dialog
    final text = await VoiceService.listen();
    setState(() => _listening = false);

    if (text != null && text.isNotEmpty) {
      _handle(text);
    } else {
      _sia("I did not catch that. Please try again.", speak: true);
    }
  }

  Future<void> _handle(String input) async {
    if (input.trim().isEmpty) return;
    _user(input);
    final r = SiaParser.parse(input);

    if (r.responseType == "greeting") {
      _sia("Hey there! Great to see you.\n"
           "Tell me what you spent, like:\n"
           "  Add Swiggy 250\n"
           "  Add Uber 180", speak: true);
      return;
    }
    if (r.responseType == "help") {
      _sia("Here is how to use me!\n"
           "Say or type your expense:\n"
           "  Add Swiggy 250\n"
           "  Add Uber 180\n"
           "  Add Netflix 499\n"
           "  Add electricity bill 950", speak: true);
      return;
    }
    if (r.responseType == "error") {
      _sia(r.errorMessage, speak: true);
      return;
    }
    if (r.responseType == "expense" && r.isValid) {
      final cat = Categorizer.categorize(r.description!);
      final amt = r.amount!.toStringAsFixed(0);
      _sia("Adding rupees $amt for ${r.description} under $cat. Done!", speak: true);

      await context.read<ExpenseProvider>().addExpense(Expense(
        amount: r.amount!,
        description: r.description!,
        date: r.date!,
        category: cat,
      ));

      final alerts = await BudgetAlertService.checkBudget(
        expenses: context.read<ExpenseProvider>().expenses,
        addedCategory: cat,
      );
      if (alerts.isNotEmpty && mounted) {
        await Future.delayed(const Duration(seconds: 3));
        for (final a in alerts) {
          _sia("Warning! " + BudgetAlertService.getAlertMessage(a), speak: true);
          _showAlert(a);
        }
      }
      return;
    }
    _sia("Sorry, I did not understand. Try: Add Swiggy 250", speak: true);
  }

  void _showAlert(Map<String, dynamic> a) {
    if (!mounted) return;
    final spent = (a['spent'] as double).toStringAsFixed(0);
    final budget = (a['budget'] as double).toStringAsFixed(0);
    final over = (a['overage'] as double).toStringAsFixed(0);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red),
          SizedBox(width: 8),
          Text("Budget Exceeded!", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          _row("Category", a['category'] as String, AppTheme.textDark),
          _row("Spent", "Rs. $spent", Colors.red),
          _row("Budget", "Rs. $budget", Colors.green),
          _row("Over by", "Rs. $over", Colors.orange),
        ]),
        actions: [ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text("Got it!"))],
      ),
    );
  }

  Widget _row(String l, String v, Color c) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: const TextStyle(fontSize: 13, color: AppTheme.textGrey)),
      Text(v, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c)),
    ]),
  );

  void _send() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    _ctrl.clear();
    _handle(t);
  }

  @override
  void dispose() {
    _tts.stop();
    _pulseCtrl.dispose();
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(children: [
        // Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
          ),
          child: Row(children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.15),
                border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
              ),
              child: const Center(child: Text("🤖", style: TextStyle(fontSize: 26))),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("Sia", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
              Text(
                _listening ? "Listening..." : _speaking ? "Speaking..." : "AI Expense Assistant",
                style: const TextStyle(fontSize: 12, color: Colors.white70)),
            ])),
            if (_speaking)
              IconButton(
                icon: const Icon(Icons.volume_off_rounded, color: Colors.white),
                onPressed: () { _tts.stop(); setState(() => _speaking = false); },
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.circle,
                    color: _listening ? Colors.red : const Color(0xFF4CAF50), size: 8),
                  const SizedBox(width: 5),
                  Text(_listening ? "Listening" : "Online",
                    style: const TextStyle(color: Colors.white, fontSize: 11)),
                ]),
              ),
          ]),
        ),

        // Hint
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: const Color(0xFFF0EEFF),
          child: const Text(
            "Tap mic to speak  •  Or type below  •  Try: \"Add Swiggy 250\"",
            style: TextStyle(fontSize: 12, color: Color(0xFF667eea)),
            textAlign: TextAlign.center,
          ),
        ),

        // Messages
        Expanded(
          child: _msgs.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                itemCount: _msgs.length,
                itemBuilder: (_, i) => _bubble(_msgs[i]),
              ),
        ),

        // Input area
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 18),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, -3))],
          ),
          child: Row(children: [
            // Mic button
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, child) => Transform.scale(
                scale: _listening ? _pulse.value : 1.0, child: child),
              child: GestureDetector(
                onTap: _tapMic,
                child: Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: _listening
                        ? [Colors.red.shade400, Colors.red.shade700]
                        : [const Color(0xFF667eea), const Color(0xFF764ba2)],
                    ),
                    boxShadow: [BoxShadow(
                      color: (_listening ? Colors.red : const Color(0xFF667eea)).withOpacity(0.4),
                      blurRadius: 8, offset: const Offset(0, 3),
                    )],
                  ),
                  child: Icon(_listening ? Icons.mic : Icons.mic_none,
                    color: Colors.white, size: 22),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _ctrl,
                style: const TextStyle(fontSize: 14, color: AppTheme.textDark),
                decoration: InputDecoration(
                  hintText: "Type: Add Swiggy 250...",
                  hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textGrey),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                  filled: true, fillColor: const Color(0xFFF5F7FA),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  isDense: true,
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _send,
              child: Container(
                width: 48, height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Color(0xFF667eea), Color(0xFF764ba2)]),
                  boxShadow: [BoxShadow(color: Color(0x44667eea), blurRadius: 8, offset: Offset(0, 3))],
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _bubble(_Msg m) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: m.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!m.isUser) ...[
            Container(width: 34, height: 34,
              decoration: const BoxDecoration(shape: BoxShape.circle,
                gradient: LinearGradient(colors: [Color(0xFF667eea), Color(0xFF764ba2)])),
              child: const Center(child: Text("🤖", style: TextStyle(fontSize: 17)))),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                gradient: m.isUser ? const LinearGradient(colors: [Color(0xFF4776E6), Color(0xFF8E54E9)]) : null,
                color: m.isUser ? null : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18), topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(m.isUser ? 18 : 4),
                  bottomRight: Radius.circular(m.isUser ? 4 : 18),
                ),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Text(m.text, style: TextStyle(fontSize: 14, height: 1.5,
                color: m.isUser ? Colors.white : AppTheme.textDark)),
            ),
          ),
          if (m.isUser) ...[
            const SizedBox(width: 8),
            Container(width: 34, height: 34,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey.shade200),
              child: const Center(child: Text("👤", style: TextStyle(fontSize: 17)))),
          ],
        ],
      ),
    );
  }
}
