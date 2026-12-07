import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

/// Reports explicit picker confirmation to the generated form.
class PickerSubmission extends InheritedWidget {
  const PickerSubmission({
    super.key,
    required this.onConfirmed,
    required super.child,
  });

  final VoidCallback? onConfirmed;

  static VoidCallback? callbackOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PickerSubmission>()?.onConfirmed;

  @override
  bool updateShouldNotify(PickerSubmission oldWidget) =>
      onConfirmed != oldWidget.onConfirmed;
}

/// Opens a field's existing picker in response to submitting another field.
class _OpenFormFieldIntent extends Intent {
  const _OpenFormFieldIntent();
}

Widget fieldActivation({
  required VoidCallback? open,
  required Widget child,
  FocusNode? focusNode,
}) {
  if (focusNode != null) {
    child = Focus(focusNode: focusNode, skipTraversal: true, child: child);
  }
  return Actions(
    actions: {
      _OpenFormFieldIntent: CallbackAction<_OpenFormFieldIntent>(
        onInvoke: (_) => open?.call(),
      ),
    },
    child: child,
  );
}

void openFormField(FormBuilderFieldState field) {
  final node = field.effectiveFocusNode;
  final context = node.context;
  if (context == null || !context.mounted) return;
  final control = field.widget;
  if (control is FormBuilderDateTimePicker ||
      control is FormBuilderDateRangePicker) {
    // FormBuilder exposes picker activation through its Space key handler.
    node.onKeyEvent?.call(
      node,
      const KeyDownEvent(
        physicalKey: PhysicalKeyboardKey.space,
        logicalKey: LogicalKeyboardKey.space,
        timeStamp: Duration.zero,
      ),
    );
  } else if (control is FormBuilderDropdown) {
    if (control.items.isNotEmpty) {
      Actions.maybeInvoke(context, const ActivateIntent());
    }
  } else {
    Actions.maybeInvoke(context, const _OpenFormFieldIntent());
  }
}
