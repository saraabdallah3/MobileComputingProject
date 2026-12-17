import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'common.dart';

/// Microphone button that turns speech into search text.
class VoiceSearchButton extends StatefulWidget {
  const VoiceSearchButton({super.key, required this.onText});

  final ValueChanged<String> onText;

  @override
  State<VoiceSearchButton> createState() => _VoiceSearchButtonState();
}

class _VoiceSearchButtonState extends State<VoiceSearchButton> {
  final SpeechToText _speech = SpeechToText();
  bool _ready = false;
  bool _listening = false;

  @override
  void dispose() {
    _speech.cancel();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    try {
      if (!_ready) {
        _ready = await _speech.initialize(
          onStatus: (status) {
            if (mounted) setState(() => _listening = status == 'listening');
          },
          onError: (error) {
            if (!mounted) return;
            setState(() => _listening = false);
            showMessage(
              context,
              'Did not catch that (${error.errorMsg}). Try again.',
              isError: true,
            );
          },
        );
      }
      if (!mounted) return;
      if (!_ready) {
        showMessage(
          context,
          'Voice search is unavailable. Allow the microphone permission and '
          'make sure the device has speech recognition.',
          isError: true,
        );
        return;
      }
      setState(() => _listening = true);
      await _speech.listen(
        onResult: (result) {
          if (mounted) widget.onText(result.recognizedWords);
        },
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _listening = false);
      showMessage(context, 'Voice search failed: $error', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Search by voice',
      icon: Icon(_listening ? Icons.mic : Icons.mic_none),
      color: _listening ? Theme.of(context).colorScheme.error : null,
      onPressed: _toggle,
    );
  }
}
