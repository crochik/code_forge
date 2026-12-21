/// A tap on a focused editor whose input connection another client took
/// must reattach, not write to the detached connection (an assertion).
library;

import 'package:code_forge/code_forge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _OtherClient with TextInputClient {
  @override
  TextEditingValue? get currentTextEditingValue => TextEditingValue.empty;
  @override
  AutofillScope? get currentAutofillScope => null;
  @override
  void updateEditingValue(TextEditingValue value) {}
  @override
  void performAction(TextInputAction action) {}
  @override
  void performPrivateCommand(String action, Map<String, dynamic> data) {}
  @override
  void updateFloatingCursor(RawFloatingCursorPoint point) {}
  @override
  void showAutocorrectionPromptRect(int start, int end) {}
  @override
  void connectionClosed() {}
  @override
  void insertTextPlaceholder(Size size) {}
  @override
  void removeTextPlaceholder() {}
  @override
  void showToolbar() {}
  @override
  void didChangeInputControl(
      TextInputControl? oldControl, TextInputControl? newControl) {}
  @override
  void performSelector(String selectorName) {}
  @override
  void insertContent(KeyboardInsertedContent content) {}
}

void main() {
  testWidgets('tapping a focused editor with a detached connection reattaches',
      (tester) async {
    final controller = CodeForgeController();
    controller.text = 'line one\nline two\n';
    final focus = FocusNode();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CodeForge(controller: controller, focusNode: focus),
      ),
    ));
    await tester.pump();

    focus.requestFocus();
    await tester.pump();
    expect(focus.hasFocus, isTrue);
    expect(controller.connection?.attached, isTrue);

    // Another client takes the input connection while the editor keeps focus.
    final other = TextInput.attach(_OtherClient(), const TextInputConfiguration());
    expect(controller.connection!.attached, isFalse);

    await tester.tap(find.byType(CodeForge));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(controller.connection?.attached, isTrue);
    other.close();

    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump(const Duration(seconds: 1));
  });
}
