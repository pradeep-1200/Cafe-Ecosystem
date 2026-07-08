import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/responsive/responsive_helper.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final Function()? onTap;
  final bool readOnly;
  final bool enabled;
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;
  final Color? fillColor;
  final Color? borderColor;
  final double? borderRadius;

  const CustomTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters,
    this.focusNode,
    this.fillColor,
    this.borderColor,
    this.borderRadius,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _borderAnimation;
  late Animation<Color?> _colorAnimation;
  bool _isFocused = false;
  bool _obscureText = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _borderAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _colorAnimation = ColorTween(
      begin: widget.borderColor ?? AppColors.borderLight,
      end: AppColors.primary,
    ).animate(_animationController);

    widget.focusNode?.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    setState(() {
      _isFocused = widget.focusNode?.hasFocus ?? false;
    });
    
    if (_isFocused) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveHelper.init(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.labelText != null) ...[
          Text(
            widget.labelText!,
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.fontSize(12),
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: ResponsiveHelper.spacing(4)),
        ],
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Container(
              height: _getResponsiveTextFieldHeight(),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.borderRadius(widget.borderRadius ?? 12),
                ),
                boxShadow: _isFocused
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.08),
                          blurRadius: ResponsiveHelper.spacing(6),
                          offset: Offset(0, ResponsiveHelper.spacing(1)),
                        ),
                      ]
                    : null,
              ),
              child: TextFormField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                obscureText: _obscureText,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                validator: widget.validator,
                onChanged: widget.onChanged,
                onTap: () {
                  widget.onTap?.call();
                  if (!_isFocused) _handleFocusChange();
                },
                readOnly: widget.readOnly,
                enabled: widget.enabled,
                maxLines: widget.maxLines,
                maxLength: widget.maxLength,
                inputFormatters: widget.inputFormatters,
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.fontSize(14),
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w400,
                ),
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: GoogleFonts.poppins(
                    fontSize: ResponsiveHelper.fontSize(14),
                    color: AppColors.textHint,
                    fontWeight: FontWeight.w400,
                  ),
                  prefixIcon: widget.prefixIcon != null
                      ? Container(
                          width: _getResponsiveIconSize(),
                          height: _getResponsiveIconSize(),
                          margin: EdgeInsets.all(ResponsiveHelper.spacing(2)),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isFocused
                                ? AppColors.primary.withOpacity(0.08)
                                : AppColors.grey100,
                          ),
                          child: Icon(
                            widget.prefixIcon,
                            color: _isFocused
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            size: ResponsiveHelper.iconSize(16),
                          ),
                        )
                      : null,
                  suffixIcon: widget.obscureText
                      ? IconButton(
                          onPressed: () {
                            setState(() {
                              _obscureText = !_obscureText;
                            });
                          },
                          icon: Icon(
                            _obscureText
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AppColors.textSecondary,
                            size: ResponsiveHelper.iconSize(16),
                          ),
                        )
                      : widget.suffixIcon,
                  filled: true,
                  fillColor: widget.fillColor ?? AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.borderRadius(widget.borderRadius ?? 12),
                    ),
                    borderSide: BorderSide(
                      color: _colorAnimation.value ?? AppColors.borderLight,
                      width: _borderAnimation.value,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.borderRadius(widget.borderRadius ?? 12),
                    ),
                    borderSide: BorderSide(
                      color: widget.borderColor ?? AppColors.borderLight,
                      width: 1.0,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.borderRadius(widget.borderRadius ?? 12),
                    ),
                    borderSide: BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.borderRadius(widget.borderRadius ?? 12),
                    ),
                    borderSide: const BorderSide(
                      color: AppColors.error,
                      width: 1.0,
                    ),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.borderRadius(widget.borderRadius ?? 12),
                    ),
                    borderSide: const BorderSide(
                      color: AppColors.error,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: ResponsiveHelper.spacing(16),
                    vertical: ResponsiveHelper.spacing(12),
                  ),
                  counterText: '',
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  double _getResponsiveTextFieldHeight() {
    if (ResponsiveHelper.isMobile) {
      return 44;
    } else if (ResponsiveHelper.isTablet) {
      return 48;
    } else {
      return 52;
    }
  }

  double _getResponsiveIconSize() {
    if (ResponsiveHelper.isMobile) {
      return 40;
    } else if (ResponsiveHelper.isTablet) {
      return 44;
    } else {
      return 48;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    widget.focusNode?.removeListener(_handleFocusChange);
    super.dispose();
  }
}
