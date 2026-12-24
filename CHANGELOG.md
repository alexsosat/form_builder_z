## 0.2.8

* Export `TextFieldProps` from `package:form_builder_z/form_builder_z.dart` so callers
  can configure TextField properties through the form builder package import.

## 0.2.7

* Add `FormWidget.initialValue` to initialize typed model values and generated
  fields through the existing `save()` method. Apply values once per form
  binding, preserve omitted model values, and skip debug dummy values when the
  map is nonempty.
* Fix `FormEntity.saveAndValidate()` to combine model and widget validation.
  Clear corrected model validation errors while preserving explicitly
  invalidated field errors.
* Use a localized "Values must match" message in `EqualValidator` to avoid
  exposing comparison values in default validation errors.

## 0.2.6

* Expose `FormWidgetState.submit()` so external actions can trigger form
  validation and `onSubmit` through a `GlobalKey<FormWidgetState>`.
* Add an optional `errorText` parameter to input `Field` factories for
  declarative error messages that do not block submission, and add
  `FormEntity.invalidate()` to set validation errors on mounted fields.
* Add `XFileSizeValidator.range()` and `PlatformFileSizeValidator.range()`
  constructors for single-file byte size validation with optional exclusive
  `minSize` and `maxSize` bounds.

## 0.2.5

* Add an optional `subtitle` widget to `Field.checkbox()`, displayed below the
  checkbox title.

## 0.2.4

* Export `ItemProps` from `package:form_builder_z/form_builder_z.dart` so callers
  can configure SelectorPlus items through the form builder package import.
* Document keyboard navigation and automatic submission after confirming the
  final picker or selector. Correct the documented autovalidation default to
  `AutovalidateMode.disabled`.

## 0.2.3

* Submit the form through its existing validation and `onSubmit` callback when
  the user submits the last eligible keyboard field or confirms its picker or
  selector. Cancellation and programmatic updates leave the form open.

## 0.2.2

* Advance focus in declared field order when the user submits a keyboard field.
  Skip hidden, disabled, and read-only fields, and open the next field's picker,
  selector, dropdown, or calculator when applicable.
* Clear field focus when the user taps outside the generated form.

## 0.2.1

* **Breaking:** Pass the model's `InputEntity` to input field factories in place
  of a field name. Use `LabelProps` for labels, with optional placement, styling,
  and spacing. Field factories also support typed `onChanged` callbacks.
* Add `Field.file()`, `Field.files()`, `Field.image()`, and `Field.images()`
  for single and multiple attachments, with removal and configurable limits.
* Add `Field.selector<T>()` and `Field.selectorMulti<T>()` for searchable single
  and multiple selection with SelectorPlus and synchronous or async item sources.
* Add `Field.cleanSelector()` and `Field.cleanSelectorMulti()` for use cases that
  return a synchronous or asynchronous `multiple_result` result. Update
  `selector_plus` to 1.0.1.
* Add `SelectorFieldController` to open or close a popup, open only when the
  field value is null, pin or unpin items while the popup is open, update the
  form value, and retrieve items. Retrieval can exclude disabled items and
  automatically select a sole result.
* **Breaking:** Use the validators exported by `form_builder_z` in model inputs.
  Remove the `form_builder_validators` dependency and replace
  `FileLengthValidator` with `FileSizeValidator` for byte arrays.
* Add typed inputs and per-file size validators for individual and multiple
  `PlatformFile` and `XFile` attachments.

## 0.2.0

* Accept optional initial `value` arguments in every specialized `.pure()`
  constructor. Preserve pure state, validators, and existing defaults.
* **Breaking:** Upgrade to Flutter Form Builder 11 and Material UI. Require
  Flutter 3.47.0 / Dart 3.13.0 or later; use `material_ui` types for decorations,
  dropdown items, date ranges, and slider ranges.
* Add `Field.checkboxGroup<T>()` and `Field.choiceChips<T>()` with typed values,
  model validation, conditional flags, and debug dummy values.
* Retain errors supplied with `invalidate()` until editing or resetting the
  field. Report registered-field errors through form errors and failure
  callbacks; hidden fields retain errors without blocking submission.
* Keep calculator input working through a scoped Material UI compatibility
  bridge for its legacy Material widgets.

## 0.1.0

* Add opt-in `Field.currency(showCalculator: true)` calculator input through
  `flutter_simple_calculator`. Apply local calculations on Done, support
  clearing and cancellation, and retain locale formatting and typed amounts.
* Restore missing Spanish localization placeholders so `intl_utils:generate`
  can generate every locale. Export the localization API without conflicting
  generated message lookup classes.
* Add opt-in `FormWidget` subclasses with declarative `fields()` and typed
  `Field` factories for text, email, password, multiline text, numbers,
  checkboxes, dates, date ranges, dropdowns, and custom controls.
* Generate rows from nested field lists and embed ordinary content with
  `Field.widget()`. Support spacing, headers, footers, and custom layouts.
* Keep values current through existing `save()` overrides; share model
  validators and report conversion errors through widget validation.
* Add conditional `hidden` and `readOnly` flags. Retain hidden field state and
  values while skipping hidden widget validation; rebuild dependent fields after
  edits and resize rows without leaving gaps.
* Support typed model access through `FormWidget<T extends FormEntity>`.
* Add opt-in `Field.password(viewable: true)` visibility toggling. Preserve field
  state and values without save callbacks; replace the decoration's suffix icon
  while enabled.
* Cover the Nylo field catalog with currency, capitalization variants, URLs,
  phone numbers, masks, pickers, radios, switches, multi-select chips, sliders,
  range sliders, and a custom-control alias.
* Add caller-supplied text input formatters and reusable `FormInputFormatters`
  helpers. Use Nylo's phone and mask formatter dependencies; retain typed
  currency amounts and support raw or displayed mask values.
* Add typed `dummyValue` declarations for debug-only autofill. Populate pure,
  empty inputs once per model using its existing `save()`; preserve existing
  values and user edits. Support `useDummyValues: false` and re-evaluate
  conditional visibility after initialization. Profile and release builds never
  apply dummy values.
* Add change and validation-failure callbacks, asynchronous submission, and a
  package entrypoint. Existing model classes and import paths remain unchanged.

## 0.0.1

* TODO: Describe initial release.
