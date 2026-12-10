import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

const _block = DoNothingAndStopPropagationTextIntent();

/// Shortcuts that answers must not use, so that they are typed and not pasted.
const noClipboardShortcuts = <ShortcutActivator, Intent>{
  SingleActivator(LogicalKeyboardKey.keyC, control: true): _block,
  SingleActivator(LogicalKeyboardKey.keyC, meta: true): _block,
  SingleActivator(LogicalKeyboardKey.keyX, control: true): _block,
  SingleActivator(LogicalKeyboardKey.keyX, meta: true): _block,
  SingleActivator(LogicalKeyboardKey.keyV, control: true): _block,
  SingleActivator(LogicalKeyboardKey.keyV, meta: true): _block,
  SingleActivator(LogicalKeyboardKey.keyA, control: true): _block,
  SingleActivator(LogicalKeyboardKey.keyA, meta: true): _block,
  SingleActivator(LogicalKeyboardKey.insert, shift: true): _block,
  SingleActivator(LogicalKeyboardKey.insert, control: true): _block,
};
