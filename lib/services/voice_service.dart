import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;

  VoiceService() {
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);

    _tts.setCompletionHandler(() {
      _isSpeaking = false;
    });

    _tts.setErrorHandler((msg) {
      _isSpeaking = false;
      print("TTS Error: $msg");
    });
  }
  // Add these methods to VoiceService class

  Future<void> speakFirstReminder(
    int itemCount,
    int totalPrice,
    List<String> items,
  ) async {
    if (_isSpeaking) await stopSpeaking();

    String itemsList = items.take(3).join(", ");
    if (items.length > 3) itemsList += " and ${items.length - 3} more items";

    String message =
        "🔔 Quick reminder! You have $itemCount items - $itemsList - worth ₹$totalPrice in your cart. "
        "Complete your purchase in the next 10 minutes to get free shipping!";

    _isSpeaking = true;
    await _tts.speak(message);
  }

  Future<void> speakSecondReminder(
    int itemCount,
    int totalPrice,
    List<String> items,
  ) async {
    if (_isSpeaking) await stopSpeaking();

    String mainItem = items.first;
    String message =
        "⚠️ Urgent reminder! Your cart with $itemCount items worth ₹$totalPrice is waiting. "
        "We've reserved $mainItem just for you. Don't miss out on this deal! "
        "Tap the cart icon now to complete your purchase.";

    _isSpeaking = true;
    await _tts.speak(message);
  }

  Future<void> speakFinalReminder(
    int itemCount,
    int totalPrice,
    List<String> items,
  ) async {
    if (_isSpeaking) await stopSpeaking();

    String message =
        "🚨 Final call! Your cart with $itemCount items worth ₹$totalPrice will expire soon. "
        "This is your last chance to get these items at this price. "
        "Please complete your checkout now to avoid losing your selection!";

    _isSpeaking = true;
    await _tts.speak(message);
  }

  Future<void> speakCartStatus(int itemCount, int totalPrice) async {
    if (_isSpeaking) await stopSpeaking();

    if (itemCount == 0) {
      await _tts.speak("Your cart is empty. Add some items to get started!");
    } else {
      await _tts.speak(
        "You have $itemCount items in your cart totaling ₹$totalPrice. "
        "Ready to checkout?",
      );
    }
  }

  Future<void> speakReminder(int itemCount, int totalPrice) async {
    if (_isSpeaking) {
      await stopSpeaking();
    }

    String message;

    if (itemCount == 1) {
      message =
          "Hello! You have $itemCount item worth ₹$totalPrice waiting in your cart. Complete your purchase now!";
    } else {
      message =
          "Hello! You have $itemCount items worth ₹$totalPrice waiting in your cart. Complete your purchase now!";
    }

    _isSpeaking = true;
    await _tts.speak(message);
  }

  Future<void> speakOrderConfirmation() async {
    if (_isSpeaking) await stopSpeaking();

    _isSpeaking = true;
    await _tts.speak(
      "Thank you for your purchase! Your order has been placed successfully.",
    );
  }

  Future<void> speakWelcome() async {
    await _tts.speak(
      "Welcome to Style Store! Add items to your cart and checkout easily.",
    );
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
    _isSpeaking = false;
  }
}
