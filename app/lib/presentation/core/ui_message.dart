import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One-shot UI messages for snackbars (set by notifiers, consumed by shell).
@immutable
class UiMessage {
  const UiMessage({
    required this.text,
    this.isError = false,
  });

  final String text;
  final bool isError;
}

final uiMessageProvider =
    NotifierProvider<UiMessageController, UiMessage?>(UiMessageController.new);

class UiMessageController extends Notifier<UiMessage?> {
  @override
  UiMessage? build() => null;

  void show(String text, {bool isError = false}) {
    state = UiMessage(text: text, isError: isError);
  }

  void clear() => state = null;
}
