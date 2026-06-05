// lib/services/sia_parser.dart

class SiaParseResult {
  final double? amount;
  final String? description;
  final String? date;
  final bool isValid;
  final String responseType; // "greeting", "help", "expense", "error"
  final String errorMessage;

  const SiaParseResult({
    this.amount,
    this.description,
    this.date,
    this.isValid = false,
    this.responseType = "error",
    this.errorMessage = "",
  });
}

class SiaParser {
  static SiaParseResult parse(String input) {
    if (input.trim().isEmpty) {
      return const SiaParseResult(
        responseType: "error",
        errorMessage: "I did not catch that. Try: Add Swiggy 250",
      );
    }

    final lower = input.toLowerCase().trim();

    // --- Greeting ---
    final greetings = ["hi", "hello", "hey", "hii", "helo",
      "hi sia", "hey sia", "hello sia", "good morning",
      "good afternoon", "good evening", "howdy"];
    for (final g in greetings) {
      if (lower == g || lower.startsWith(g + " ") || lower.endsWith(" " + g)) {
        return const SiaParseResult(responseType: "greeting", isValid: true);
      }
    }

    // --- Help ---
    if (lower.contains("help") || lower.contains("how to") || lower.contains("what can")) {
      return const SiaParseResult(responseType: "help", isValid: true);
    }

    // --- Extract amount (any number) ---
    final numberMatch = RegExp(r'\d+(?:\.\d+)?').firstMatch(lower);
    if (numberMatch == null) {
      return const SiaParseResult(
        responseType: "error",
        errorMessage: "I need an amount. Try: Add Swiggy 250 or Add Uber 180",
      );
    }

    final amount = double.parse(numberMatch.group(0)!);

    // --- Clean description ---
    String desc = lower
      .replaceAll(RegExp(r'\d+(?:\.\d+)?'), '')
      .replaceAll("hey sia", "").replaceAll("hi sia", "")
      .replaceAll("sia", "").replaceAll("please", "")
      .replaceAll("add expense", "").replaceAll("add an expense", "")
      .replaceAll("can you add", "").replaceAll("add", "")
      .replaceAll("rupees", "").replaceAll("rupee", "")
      .replaceAll("rs.", "").replaceAll("rs", "")
      .replaceAll("inr", "").replaceAll("this amount in", "")
      .replaceAll("this amount to", "").replaceAll("amount in", "")
      .replaceAll("amount to", "").replaceAll("  ", " ").trim();

    // Date
    String date = _today();
    if (desc.contains("yesterday")) {
      date = _yesterday();
      desc = desc.replaceAll("yesterday", "").trim();
    }
    desc = desc.replaceAll("today", "").trim();

    if (desc.isEmpty) {
      return const SiaParseResult(
        responseType: "error",
        errorMessage: "What was this for? Try: Add Swiggy 250 or Add Uber 180",
      );
    }

    // Capitalize
    desc = desc[0].toUpperCase() + desc.substring(1);

    return SiaParseResult(
      amount: amount,
      description: desc,
      date: date,
      isValid: true,
      responseType: "expense",
    );
  }

  static String _today() {
    final n = DateTime.now();
    return "${n.year}-${n.month.toString().padLeft(2,'0')}-${n.day.toString().padLeft(2,'0')}";
  }

  static String _yesterday() {
    final y = DateTime.now().subtract(const Duration(days: 1));
    return "${y.year}-${y.month.toString().padLeft(2,'0')}-${y.day.toString().padLeft(2,'0')}";
  }
}
