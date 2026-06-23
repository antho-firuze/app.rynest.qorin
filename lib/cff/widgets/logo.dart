import 'package:flutter/material.dart';
import 'package:qorin/cff/widgets/custom_image.dart';

class Logo extends StatelessWidget {
  const Logo({super.key, this.width, this.height, this.color, this.onTap, this.src});

  final double? width;
  final double? height;
  final Color? color;
  final dynamic src;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomImage(src: src ?? 'assets/icons/app-icon.png', color: color),
      ),
    );
  }
}

class LogoV extends StatelessWidget {
  const LogoV({super.key, this.width, this.height, this.color, this.onTap, this.src});

  final double? width;
  final double? height;
  final Color? color;
  final dynamic src;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomImage(src: src ?? 'assets/icons/ic-logo-v.png', color: color),
      ),
    );
  }
}

class LogoH extends StatelessWidget {
  const LogoH({super.key, this.width, this.height, this.color, this.onTap, this.src});

  final double? width;
  final double? height;
  final Color? color;
  final dynamic src;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomImage(src: src ?? 'assets/icons/ic-logo-h.png', color: color),
      ),
    );
  }
}


