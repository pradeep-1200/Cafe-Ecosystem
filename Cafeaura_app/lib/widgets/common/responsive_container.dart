import 'package:flutter/material.dart';
import '../../core/responsive/responsive_helper.dart';

class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final Color? color;
  final Decoration? decoration;
  final BoxConstraints? constraints;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.color,
    this.decoration,
    this.constraints,
  });

  @override
  Widget build(BuildContext context) {
    ResponsiveHelper.init(context);
    
    return Container(
      width: width,
      height: height,
      color: color,
      decoration: decoration,
      constraints: constraints,
      padding: padding != null 
          ? _getResponsivePadding(padding!)
          : null,
      margin: margin != null 
          ? _getResponsivePadding(margin!)
          : null,
      child: child,
    );
  }

  EdgeInsetsGeometry _getResponsivePadding(EdgeInsetsGeometry padding) {
    if (padding is EdgeInsets) {
      return EdgeInsets.only(
        left: ResponsiveHelper.spacing(padding.left),
        top: ResponsiveHelper.spacing(padding.top),
        right: ResponsiveHelper.spacing(padding.right),
        bottom: ResponsiveHelper.spacing(padding.bottom),
      );
    }
    return padding;
  }
}
