import 'package:material_ui/material_ui.dart';

/// Controls where and how a [Field]'s label is displayed.
enum LabelPosition {
  /// Floats to the top border when focused or populated (Material default).
  auto,

  /// Always floats at the top border of the input.
  always,

  /// Stays inside the input when empty and disappears on focus or input.
  never,

  /// Renders a [Text] widget above the field instead of inside [InputDecoration].
  outside,
}

/// Configuration for a [Field]'s label text, position, and presentation.
@immutable
class LabelProps {
  const LabelProps({
    required this.name,
    this.position = LabelPosition.auto,
    this.style,
    this.spacing = 8,
    this.isRequired = false,
  }) : assert(spacing >= 0);

  /// Display text for the label.
  final String name;

  /// Placement behavior for the label. Defaults to [LabelPosition.auto].
  final LabelPosition position;

  /// Optional text style applied to the outside [Text] widget or `InputDecoration.labelStyle`.
  final TextStyle? style;

  /// Vertical gap between the top [Text] widget and the field when [position] is [LabelPosition.outside].
  final double spacing;

  /// Shows a red asterisk beside the label. Defaults to false.
  final bool isRequired;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LabelProps &&
          name == other.name &&
          position == other.position &&
          style == other.style &&
          spacing == other.spacing &&
          isRequired == other.isRequired;

  @override
  int get hashCode => Object.hash(name, position, style, spacing, isRequired);
}
