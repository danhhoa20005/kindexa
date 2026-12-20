// Lucian UX/UI Prompt #403 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#403
// Lucian UX/UI Prompt #434 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#434

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../localization/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'lucian_auth_motion.dart';

/// Ô nhập liệu chuẩn Sunlit Meadow v4.0 tích hợp Lucian #403 & #434:
/// hào quang focus mềm (`LucianFocusHalo`), lắc nhẹ khi xuất hiện lỗi (`LucianErrorShake`)
/// và nút Hiện/Ẩn mật khẩu dùng biểu tượng mắt chớp mở mượt (`LucianBlinkingEye`).
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.helperText,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.autofillHints,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.counterOnFocus = false,
    this.enabled = true,
    this.prefixIcon,
    this.textCapitalization = TextCapitalization.none,
    this.focusNode,
    this.autofocus = false,
    this.hasErrorOverride = false,
    this.suffixOverride,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final String? helperText;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final Iterable<String>? autofillHints;
  final int? minLines;
  final int maxLines;
  final int? maxLength;
  final bool counterOnFocus;
  final bool enabled;
  final IconData? prefixIcon;
  final TextCapitalization textCapitalization;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Cho phép tô viền lỗi & hào quang đỏ mà không chèn dòng `errorText` bên dưới ô (`L-02`).
  final bool hasErrorOverride;
  final Widget? suffixOverride;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.obscure;
  FocusNode? _internalFocus;
  bool _focused = false;
  int _errorShake = 0;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? (_internalFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_onFocusChanged);
    _focused = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocus)?.removeListener(_onFocusChanged);
      _effectiveFocusNode.addListener(_onFocusChanged);
      _focused = _effectiveFocusNode.hasFocus;
    }
    if ((widget.errorText != null && widget.errorText != oldWidget.errorText) ||
        (widget.hasErrorOverride && !oldWidget.hasErrorOverride)) {
      _errorShake++;
    }
  }

  void _onFocusChanged() {
    final next = _effectiveFocusNode.hasFocus;
    if (next == _focused || !mounted) return;
    setState(() => _focused = next);
  }

  @override
  void dispose() {
    (widget.focusNode ?? _internalFocus)?.removeListener(_onFocusChanged);
    _internalFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasInlineError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final hasError = hasInlineError || widget.hasErrorOverride;
    final iconColor = hasError
        ? theme.colorScheme.error
        : (_focused ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant);
    final borderOnlyError = widget.hasErrorOverride && !hasInlineError;
    final errorOutline = borderOnlyError
        ? OutlineInputBorder(
            borderRadius: AppRadius.buttonRadius,
            borderSide: BorderSide(color: theme.colorScheme.error, width: _focused ? 1.8 : 1.2),
          )
        : null;

    // Nhãn nổi của Material chỉ vẽ một dòng. Tách nhãn ra khi chữ lớn
    // để người dùng đọc đủ nội dung và trình đọc màn hình vẫn nhận diện ô.
    final largeText = MediaQuery.textScalerOf(context).scale(16) >= 22;
    final field = LucianErrorShake(
      shakeTrigger: _errorShake,
      child: LucianFocusHalo(
        focused: _focused,
        hasError: hasError,
        child: TextField(
          controller: widget.controller,
          focusNode: _effectiveFocusNode,
          autofocus: widget.autofocus,
          obscureText: _hidden,
          enableSuggestions: !widget.obscure,
          autocorrect: !widget.obscure,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          textInputAction: widget.textInputAction,
          onSubmitted: widget.onSubmitted,
          onChanged: widget.onChanged,
          autofillHints: widget.autofillHints,
          minLines: widget.obscure ? null : widget.minLines,
          maxLines: widget.obscure ? 1 : widget.maxLines,
          maxLength: widget.maxLength,
          buildCounter: widget.counterOnFocus
              ? (context, {required currentLength, required isFocused, required maxLength}) {
                  if (maxLength == null || (!isFocused && currentLength * 10 < maxLength * 9)) return null;
                  return Text(
                    '$currentLength/$maxLength',
                    semanticsLabel: MaterialLocalizations.of(context)
                        .remainingTextFieldCharacterCount(maxLength - currentLength),
                  );
                }
              : null,
          enabled: widget.enabled,
          textCapitalization: widget.textCapitalization,
          textAlignVertical: (widget.obscure || widget.maxLines == 1 || widget.minLines == 1)
              ? TextAlignVertical.center
              : TextAlignVertical.top,
          decoration: InputDecoration(
            filled: true,
            fillColor: _focused && theme.brightness == Brightness.light
                ? AppPalette.inputFocusedFill
                : theme.inputDecorationTheme.fillColor,
            labelText: largeText ? null : widget.label,
            hintText: widget.hint,
            errorText: widget.errorText,
            helperText: widget.helperText,
            alignLabelWithHint: !widget.obscure && widget.maxLines > 1 && widget.minLines == null,
            helperMaxLines: 3,
            errorMaxLines: 3,
            enabledBorder: errorOutline,
            focusedBorder: errorOutline,
            prefixIcon: widget.prefixIcon == null ? null : Icon(widget.prefixIcon, color: iconColor),
            suffixIcon: widget.obscure
                ? IconButton(
                    tooltip: _hidden ? l10n.authShowPassword : l10n.authHidePassword,
                    icon: LucianBlinkingEye(revealed: !_hidden, color: iconColor),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : widget.suffixOverride,
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (largeText)
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: Text(widget.label, style: theme.textTheme.labelMedium?.copyWith(color: iconColor)),
            ),
          ),
        Semantics(label: largeText ? widget.label : null, child: field),
      ],
    );
  }
}
