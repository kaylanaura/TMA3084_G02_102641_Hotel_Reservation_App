import 'package:firebase_ai/firebase_ai.dart';
import 'package:material_ui/material_ui.dart';

Future<String> askGemini(String question) async {
  final model = FirebaseAI.googleAI()
      .generativeModel(model: 'gemini-3.8-flash');
  final response = await model.generateContent([Content.text(question)]).timeout(
      const Duration(seconds: 20));
  return response.text ?? 'No answer was returned.';
}

class AiPage extends StatefulWidget {
  const AiPage({super.key, this.ask = askGemini});

  final Future<String> Function(String) ask;

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  final _question = TextEditingController();
  String _answer = 'Ask me about your stay.';
  bool _loading = false;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final question = _question.text.trim();
    if (question.isEmpty) return;
    setState(() => _loading = true);
    String answer;
    try {
      answer = await widget.ask(question);
    } catch (_) {
      answer = 'The assistant is unavailable. Please try again.';
    }
    if (!mounted) return;
    setState(() {
      _answer = answer;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hotel Assistant')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _question,
            decoration: const InputDecoration(labelText: 'Your question'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _loading ? null : _send,
            child: const Text('Ask'),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else
            Text(_answer),
        ],
      ),
    );
  }
}


