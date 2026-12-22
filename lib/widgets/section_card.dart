import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color = Colors.white,
    this.radius = 28,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.fromBorderSide(popBorder),
        boxShadow: popShadow,
      ),
      child: child,
    );
  }
}

class Label extends StatelessWidget {
  const Label(this.text, {super.key, this.color = AppColors.ink});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.2,
        color: color,
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    List<Widget> parts = [
      Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: AppColors.blue,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.ink, width: 2.5),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(child: Label(text)),
    ];
    if (trailing != null) {
      parts.add(trailing!);
    }
    return Row(children: parts);
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.color = Colors.white,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    Color labelColor = AppColors.ink;
    if (color == Colors.white) {
      labelColor = AppColors.muted;
    }

    List<Widget> parts = [];
    if (icon != null) {
      parts.add(Icon(icon, size: 24, color: AppColors.ink));
      parts.add(const SizedBox(height: 8));
    }
    parts.addAll([
      FittedBox(
        child: Text(
          value,
          style: const TextStyle(
            fontFamily: monoFont,
            fontSize: 30,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          letterSpacing: 1,
          fontWeight: FontWeight.w700,
          color: labelColor,
        ),
      ),
    ]);

    return SectionCard(
      color: color,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      child: Column(children: parts),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(
    this.text, {
    super.key,
    this.color = Colors.white,
    this.textColor = AppColors.ink,
    this.icon,
  });

  final String text;
  final Color color;
  final Color textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    List<Widget> parts = [];
    if (icon != null) {
      parts.add(Icon(icon, size: 16, color: textColor));
      parts.add(const SizedBox(width: 4));
    }
    parts.add(
      Text(
        text,
        style: TextStyle(
          fontFamily: monoFont,
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          color: textColor,
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: parts),
    );
  }
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 52,
    this.shadow = true,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final double size;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    String message = '';
    if (tooltip != null) {
      message = tooltip!;
    }
    List<BoxShadow>? shadows;
    if (shadow) {
      shadows = popShadow;
    }

    return Tooltip(
      message: message,
      child: Container(
        decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: shadows),
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(side: popBorder),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, color: AppColors.ink, size: size * 0.45),
            ),
          ),
        ),
      ),
    );
  }
}

class PopButton extends StatelessWidget {
  const PopButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = AppColors.ink,
    this.textColor = Colors.white,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    // grey look when it's off
    Color background = Colors.white;
    Color foreground = AppColors.muted;
    List<BoxShadow>? shadows;
    if (onPressed != null) {
      background = color;
      foreground = textColor;
      shadows = popShadow;
    }

    List<Widget> parts = [];
    if (icon != null) {
      parts.add(Icon(icon, color: foreground));
      parts.add(const SizedBox(width: 8));
    }
    parts.add(
      Flexible(
        child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: foreground,
          ),
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: shadows,
      ),
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: popBorder,
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            height: 56,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: parts,
            ),
          ),
        ),
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.actions = const [],
  });

  final String title;
  final String? eyebrow;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    // small text on top (if any), then the title
    List<Widget> texts = [];
    if (eyebrow != null) {
      texts.add(
        Text(
          eyebrow!.toUpperCase(),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: AppColors.muted,
          ),
        ),
      );
    }
    texts.add(
      Text(
        title,
        style: const TextStyle(
          fontSize: 38,
          height: 1.15,
          fontWeight: FontWeight.w900,
          color: AppColors.ink,
        ),
      ),
    );

    List<Widget> parts = [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: texts,
        ),
      ),
    ];
    for (Widget action in actions) {
      parts.add(const SizedBox(width: 12));
      parts.add(action);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 20),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: parts),
    );
  }
}

// 95.0 -> ₱95, 1.5 -> ₱1.50
String peso(double amount) {
  if (amount % 1 == 0) {
    return '₱${amount.toStringAsFixed(0)}';
  }
  return '₱${amount.toStringAsFixed(2)}';
}

String grams(double value) {
  if (value % 1 == 0) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(1);
}

// red text for form mistakes
class ErrorText extends StatelessWidget {
  const ErrorText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFB80000),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
