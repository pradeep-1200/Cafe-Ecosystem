import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/responsive/responsive_helper.dart';

enum ButtonType { primary, secondary, outline, text, gradient }
enum ButtonSize { small, medium, large }

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonType type;
  final ButtonSize size;
  final bool isLoading;
  final bool isDisabled;
  final Widget? icon;
  final Widget? suffixIcon;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? textColor;
  final double? borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = ButtonType.primary,
    this.size = ButtonSize.medium,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.suffixIcon,
    this.width,
    this.height,
    this.backgroundColor,
    this.textColor,
    this.borderRadius,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveHelper.init(context);
    
    return GestureDetector(
      onTapDown: _isEnabled ? (_) => _animationController.forward() : null,
      onTapUp: _isEnabled ? (_) => _animationController.reverse() : null,
      onTapCancel: () => _animationController.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: _buildButton(),
          );
        },
      ),
    );
  }

  Widget _buildButton() {
    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? _getResponsiveButtonHeight(),
      decoration: _getButtonDecoration(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isEnabled ? widget.onPressed : null,
          borderRadius: BorderRadius.circular(_getResponsiveBorderRadius()),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveHelper.spacing(16), 
              vertical: ResponsiveHelper.spacing(12)
            ),
            child: Center(
              child: widget.isLoading
                  ? SizedBox(
                      width: ResponsiveHelper.spacing(20),
                      height: ResponsiveHelper.spacing(20),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(_getTextColor()),
                      ),
                    )
                  : _buildButtonContent(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButtonContent() {
    if (widget.icon != null || widget.suffixIcon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.icon != null) ...[
            widget.icon!,
            SizedBox(width: ResponsiveHelper.spacing(8)),
          ],
          Flexible(
            child: Text(
              widget.text,
              style: _getResponsiveTextStyle(),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (widget.suffixIcon != null) ...[
            SizedBox(width: ResponsiveHelper.spacing(8)),
            widget.suffixIcon!,
          ],
        ],
      );
    }
    
    return Text(
      widget.text,
      style: _getResponsiveTextStyle(),
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
    );
  }

  BoxDecoration _getButtonDecoration() {
    switch (widget.type) {
      case ButtonType.primary:
        return BoxDecoration(
          gradient: widget.isDisabled ? null : AppColors.primaryGradient,
          color: widget.isDisabled 
              ? AppColors.borderLight 
              : widget.backgroundColor,
          borderRadius: BorderRadius.circular(_getResponsiveBorderRadius()),
          boxShadow: widget.isDisabled
              ? null
              : [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: ResponsiveHelper.spacing(12),
                    offset: Offset(0, ResponsiveHelper.spacing(6)),
                  ),
                ],
        );
      case ButtonType.secondary:
        return BoxDecoration(
          color: widget.backgroundColor ?? AppColors.background,
          borderRadius: BorderRadius.circular(_getResponsiveBorderRadius()),
          border: Border.all(
            color: AppColors.borderLight,
            width: 1.5,
          ),
        );
      case ButtonType.outline:
        return BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(_getResponsiveBorderRadius()),
          border: Border.all(
            color: widget.isDisabled 
                ? AppColors.borderLight 
                : AppColors.primary,
            width: ResponsiveHelper.isMobile ? 2.0 : ResponsiveHelper.isTablet ? 2.2 : 2.5,
          ),
        );
      case ButtonType.text:
        return BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(_getResponsiveBorderRadius()),
        );
      case ButtonType.gradient:
        return BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(_getResponsiveBorderRadius()),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.4),
              blurRadius: ResponsiveHelper.spacing(20),
              spreadRadius: ResponsiveHelper.spacing(2),
              offset: Offset(0, ResponsiveHelper.spacing(8)),
            ),
          ],
        );
    }
  }

  TextStyle _getResponsiveTextStyle() {
    return GoogleFonts.poppins(
      fontSize: ResponsiveHelper.fontSize(_getResponsiveFontSize()),
      fontWeight: FontWeight.w600,
      color: _getTextColor(),
      letterSpacing: 0.8,
      height: 1.2,
    );
  }

  Color _getTextColor() {
    if (widget.textColor != null) return widget.textColor!;
    
    switch (widget.type) {
      case ButtonType.primary:
      case ButtonType.gradient:
        return widget.isDisabled ? AppColors.textHint : Colors.white;
      case ButtonType.secondary:
        return AppColors.textPrimary;
      case ButtonType.outline:
        return widget.isDisabled ? AppColors.textHint : AppColors.primary;
      case ButtonType.text:
        return AppColors.primary;
    }
  }

  double _getResponsiveButtonHeight() {
    double baseHeight;
    switch (widget.size) {
      case ButtonSize.small:
        baseHeight = 40;
        break;
      case ButtonSize.medium:
        baseHeight = 48;
        break;
      case ButtonSize.large:
        baseHeight = 56;
        break;
    }
    
    if (ResponsiveHelper.isMobile) {
      return baseHeight;
    } else if (ResponsiveHelper.isTablet) {
      return baseHeight * 1.1;
    } else {
      return baseHeight * 1.2;
    }
  }

  double _getResponsiveFontSize() {
    double baseSize;
    switch (widget.size) {
      case ButtonSize.small:
        baseSize = 13;
        break;
      case ButtonSize.medium:
        baseSize = 15;
        break;
      case ButtonSize.large:
        baseSize = 17;
        break;
    }
    return baseSize;
  }

  double _getResponsiveBorderRadius() {
    return ResponsiveHelper.borderRadius(widget.borderRadius ?? 12);
  }

  bool get _isEnabled => !widget.isDisabled && !widget.isLoading;

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}
