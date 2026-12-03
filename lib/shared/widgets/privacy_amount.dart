import 'package:flutter/material.dart';

import '../../core/utilities/currency_formatter.dart';

/// Displays a financial amount that is HIDDEN by default for privacy.
/// Tapping the eye icon toggles reveal/hide locally for that widget.
class PrivacyAmount extends StatefulWidget {
  const PrivacyAmount({
    super.key,
    required this.amount,
    this.style,
    this.iconColor,
    this.iconSize = 20,
    this.initiallyVisible = false,
    this.compact = false,
  });

  final double amount;
  final TextStyle? style;
  final Color? iconColor;
  final double iconSize;
  final bool initiallyVisible;
  final bool compact;

  @override
  State<PrivacyAmount> createState() => _PrivacyAmountState();
}

class _PrivacyAmountState extends State<PrivacyAmount> {
  late bool _isVisible;

  @override
  void initState() {
    super.initState();
    _isVisible = widget.initiallyVisible;
  }

  void _toggle() {
    setState(() {
      _isVisible = !_isVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = widget.style ??
        Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            );

    final displayed = _isVisible
        ? CurrencyFormatter.formatPkr(widget.amount)
        : CurrencyFormatter.maskedPkr();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            displayed,
            style: textStyle,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(width: widget.compact ? 4 : 8),
        IconButton(
          onPressed: _toggle,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          tooltip: _isVisible ? 'Hide amount' : 'Show amount',
          icon: Icon(
            _isVisible ? Icons.visibility : Icons.visibility_off,
            size: widget.iconSize,
            color: widget.iconColor ?? Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
