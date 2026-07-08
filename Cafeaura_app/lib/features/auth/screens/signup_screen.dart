import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/responsive/responsive_helper.dart';
import '../../../core/responsive/responsive_widget.dart';
import '../../../widgets/common/responsive_text.dart';
import '../../../widgets/common/custom_button.dart';
import '../../../widgets/common/custom_text_field.dart';
import '../controllers/auth_controller.dart';
import '../../../screens/main_screen.dart';
import '../service/firebaseAuth_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  final _scrollController = ScrollController();
  
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;

  // Password strength indicators
  bool _hasMinLength = false;
  bool _hasUppercase = false;
  bool _hasLowercase = false;
  bool _hasNumber = false;
  bool _hasSpecialChar = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_checkPasswordStrength);
  }

  void _checkPasswordStrength() {
    final password = _passwordController.text;
    setState(() {
      _hasMinLength = password.length >= 8;
      _hasUppercase = password.contains(RegExp(r'[A-Z]'));
      _hasLowercase = password.contains(RegExp(r'[a-z]'));
      _hasNumber = password.contains(RegExp(r'[0-9]'));
      _hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    });
  }

  int get _passwordStrengthScore {
    int score = 0;
    if (_hasMinLength) score++;
    if (_hasUppercase) score++;
    if (_hasLowercase) score++;
    if (_hasNumber) score++;
    if (_hasSpecialChar) score++;
    return score;
  }

  String get _passwordStrengthText {
    switch (_passwordStrengthScore) {
      case 0:
      case 1:
        return 'Very Weak';
      case 2:
        return 'Weak';
      case 3:
        return 'Fair';
      case 4:
        return 'Good';
      case 5:
        return 'Strong';
      default:
        return 'Very Weak';
    }
  }

  Color get _passwordStrengthColor {
    switch (_passwordStrengthScore) {
      case 0:
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.yellow.shade700;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveHelper.init(context);
    return ResponsiveWidget(
      mobile: _buildMobileLayout(),
      tablet: _buildTabletLayout(),
      desktop: _buildDesktopLayout(),
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            color: AppColors.textPrimary,
            size: ResponsiveHelper.iconSize(20),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.spacing(20)),
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: ResponsiveHelper.spacing(20)),
                  _buildHeader(),
                  SizedBox(height: ResponsiveHelper.spacing(30)),
                  _buildSignUpForm(),
                  SizedBox(height: ResponsiveHelper.spacing(30)),
                  _buildLoginOption(),
                  SizedBox(height: ResponsiveHelper.spacing(20)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabletLayout() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            color: AppColors.textPrimary,
            size: ResponsiveHelper.iconSize(22),
          ),
        ),
      ),
      body: Center(
        child: Container(
          width: ResponsiveHelper.getMaxContentWidth(),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(ResponsiveHelper.spacing(40)),
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: ResponsiveHelper.spacing(20)),
                      _buildHeader(),
                      SizedBox(height: ResponsiveHelper.spacing(40)),
                      _buildSignUpForm(),
                      SizedBox(height: ResponsiveHelper.spacing(30)),
                      _buildLoginOption(),
                      SizedBox(height: ResponsiveHelper.spacing(20)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            color: AppColors.textPrimary,
            size: ResponsiveHelper.iconSize(24),
          ),
        ),
      ),
      body: Center(
        child: Container(
          width: ResponsiveHelper.getMaxContentWidth(),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(ResponsiveHelper.spacing(60)),
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: ResponsiveHelper.spacing(30)),
                      _buildHeader(),
                      SizedBox(height: ResponsiveHelper.spacing(50)),
                      _buildSignUpForm(),
                      SizedBox(height: ResponsiveHelper.spacing(40)),
                      _buildLoginOption(),
                      SizedBox(height: ResponsiveHelper.spacing(30)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return FadeInDown(
      duration: const Duration(milliseconds: 800),
      child: Column(
        children: [
          Container(
            width: ResponsiveHelper.width(ResponsiveHelper.isMobile ? 14 : 
                   ResponsiveHelper.isTablet ? 12 : 10),
            height: ResponsiveHelper.width(ResponsiveHelper.isMobile ? 14 : 
                    ResponsiveHelper.isTablet ? 12 : 10),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.25),
                  blurRadius: ResponsiveHelper.spacing(15),
                  spreadRadius: ResponsiveHelper.spacing(1),
                ),
              ],
            ),
            child: Icon(
              Icons.local_cafe_rounded,
              size: ResponsiveHelper.iconSize(ResponsiveHelper.isMobile ? 28 : 
                     ResponsiveHelper.isTablet ? 32 : 36),
              color: AppColors.white,
            ),
          ),
          SizedBox(height: ResponsiveHelper.spacing(20)),
          
          ResponsiveText(
            'Create Account',
            fontSize: ResponsiveHelper.isMobile ? 26 : ResponsiveHelper.isTablet ? 30 : 34,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: ResponsiveHelper.spacing(8)),
          
          ResponsiveText(
            'Sign up to get started with CafeAura',
            fontSize: ResponsiveHelper.isMobile ? 14 : ResponsiveHelper.isTablet ? 16 : 18,
            color: AppColors.textSecondary,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpForm() {
    return FadeInUp(
      delay: const Duration(milliseconds: 400),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(ResponsiveHelper.spacing(28)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: ResponsiveHelper.spacing(25),
              offset: Offset(0, ResponsiveHelper.spacing(10)),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name Field
            ResponsiveText(
              'Full Name',
              fontSize: ResponsiveHelper.isMobile ? 16 : 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            SizedBox(height: ResponsiveHelper.spacing(10)),
            _buildCustomTextField(
              controller: _nameController,
              focusNode: _nameFocusNode,
              hintText: 'Enter your full name',
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: _validateName,
            ),
            SizedBox(height: ResponsiveHelper.spacing(20)),

            // Email Field
            ResponsiveText(
              'Email Address',
              fontSize: ResponsiveHelper.isMobile ? 16 : 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            SizedBox(height: ResponsiveHelper.spacing(10)),
            _buildCustomTextField(
              controller: _emailController,
              focusNode: _emailFocusNode,
              hintText: 'Enter your email address',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: _validateEmail,
            ),
            SizedBox(height: ResponsiveHelper.spacing(20)),

            // Password Field
            ResponsiveText(
              'Password',
              fontSize: ResponsiveHelper.isMobile ? 16 : 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            SizedBox(height: ResponsiveHelper.spacing(10)),
            _buildCustomTextField(
              controller: _passwordController,
              focusNode: _passwordFocusNode,
              hintText: 'Create a strong password',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: AppColors.textSecondary,
                  size: ResponsiveHelper.iconSize(20),
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
              validator: _validatePassword,
            ),

            // Password Strength Indicator
            if (_passwordController.text.isNotEmpty) ...[
              SizedBox(height: ResponsiveHelper.spacing(12)),
              _buildPasswordStrengthIndicator(),
            ],

            SizedBox(height: ResponsiveHelper.spacing(20)),

            // Confirm Password Field
            ResponsiveText(
              'Confirm Password',
              fontSize: ResponsiveHelper.isMobile ? 16 : 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            SizedBox(height: ResponsiveHelper.spacing(10)),
            _buildCustomTextField(
              controller: _confirmPasswordController,
              focusNode: _confirmPasswordFocusNode,
              hintText: 'Confirm your password',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: _obscureConfirmPassword,
              textInputAction: TextInputAction.done,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: AppColors.textSecondary,
                  size: ResponsiveHelper.iconSize(20),
                ),
                onPressed: () {
                  setState(() {
                    _obscureConfirmPassword = !_obscureConfirmPassword;
                  });
                },
              ),
              validator: _validateConfirmPassword,
            ),
            SizedBox(height: ResponsiveHelper.spacing(24)),

            // Terms and Conditions Checkbox
            Container(
              padding: EdgeInsets.all(ResponsiveHelper.spacing(16)),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(12)),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _agreeToTerms,
                    onChanged: (value) {
                      setState(() {
                        _agreeToTerms = value ?? false;
                      });
                    },
                    activeColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _agreeToTerms = !_agreeToTerms;
                        });
                      },
                      child: Padding(
                        padding: EdgeInsets.only(top: ResponsiveHelper.spacing(12)),
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: ResponsiveHelper.fontSize(ResponsiveHelper.isMobile ? 13 : 15),
                              color: AppColors.textSecondary,
                            ),
                            children: [
                              const TextSpan(text: 'I agree to the '),
                              TextSpan(
                                text: 'Terms of Service',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const TextSpan(text: ' and '),
                              TextSpan(
                                text: 'Privacy Policy',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: ResponsiveHelper.spacing(20)),

            // Error Message
            Consumer<AuthController>(
              builder: (context, authController, child) {
                if (authController.errorMessage != null) {
                  return Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(ResponsiveHelper.spacing(16)),
                    margin: EdgeInsets.only(bottom: ResponsiveHelper.spacing(20)),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      border: Border.all(color: Colors.red.shade200),
                      borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(12)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: Colors.red.shade600,
                          size: ResponsiveHelper.iconSize(20),
                        ),
                        SizedBox(width: ResponsiveHelper.spacing(12)),
                        Expanded(
                          child: ResponsiveText(
                            authController.errorMessage!,
                            fontSize: ResponsiveHelper.isMobile ? 13 : 15,
                            color: Colors.red.shade700,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            // Sign Up Button
            Consumer<AuthController>(
              builder: (context, authController, child) {
                return SizedBox(
                  width: double.infinity,
                  height: ResponsiveHelper.height(7),
                  child: ElevatedButton(
                    onPressed: (_isLoading || authController.isLoading || !_agreeToTerms) 
                        ? null : _handleSignUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(14)),
                      ),
                      disabledBackgroundColor: AppColors.primary.withOpacity(0.6),
                    ),
                    child: (authController.isLoading || _isLoading)
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.person_add_alt_rounded,
                                size: ResponsiveHelper.iconSize(20),
                              ),
                              SizedBox(width: ResponsiveHelper.spacing(8)),
                              ResponsiveText(
                                'Create Account',
                                fontSize: ResponsiveHelper.isMobile ? 16 : 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ],
                          ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hintText,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    bool obscureText = false,
    TextInputAction? textInputAction,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      obscureText: obscureText,
      textInputAction: textInputAction,
      validator: validator,
      style: GoogleFonts.poppins(
        fontSize: ResponsiveHelper.fontSize(16),
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.poppins(
          color: AppColors.textSecondary.withOpacity(0.7),
          fontSize: ResponsiveHelper.fontSize(14),
        ),
        prefixIcon: Padding(
          padding: EdgeInsets.all(ResponsiveHelper.spacing(14)),
          child: Icon(
            prefixIcon,
            color: AppColors.textSecondary,
            size: ResponsiveHelper.iconSize(20),
          ),
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(12)),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(12)),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(12)),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(12)),
          borderSide: BorderSide(color: Colors.red.shade400, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(12)),
          borderSide: BorderSide(color: Colors.red.shade400, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: ResponsiveHelper.spacing(16),
          vertical: ResponsiveHelper.spacing(16),
        ),
      ),
      onChanged: (value) {
        if (context.read<AuthController>().errorMessage != null) {
          context.read<AuthController>().clearError();
        }
      },
    );
  }

  Widget _buildPasswordStrengthIndicator() {
    return Container(
      padding: EdgeInsets.all(ResponsiveHelper.spacing(16)),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(12)),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ResponsiveText(
                'Password Strength: ',
                fontSize: ResponsiveHelper.fontSize(13),
                color: AppColors.textSecondary,
              ),
              ResponsiveText(
                _passwordStrengthText,
                fontSize: ResponsiveHelper.fontSize(13),
                color: _passwordStrengthColor,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
          SizedBox(height: ResponsiveHelper.spacing(8)),
          LinearProgressIndicator(
            value: _passwordStrengthScore / 5,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(_passwordStrengthColor),
            minHeight: 4,
          ),
          SizedBox(height: ResponsiveHelper.spacing(12)),
          Wrap(
            spacing: ResponsiveHelper.spacing(8),
            runSpacing: ResponsiveHelper.spacing(6),
            children: [
              _buildStrengthChip('8+ chars', _hasMinLength),
              _buildStrengthChip('A-Z', _hasUppercase),
              _buildStrengthChip('a-z', _hasLowercase),
              _buildStrengthChip('0-9', _hasNumber),
              _buildStrengthChip('!@#', _hasSpecialChar),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStrengthChip(String label, bool isValid) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveHelper.spacing(8),
        vertical: ResponsiveHelper.spacing(4),
      ),
      decoration: BoxDecoration(
        color: isValid ? Colors.green.shade50 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(6)),
        border: Border.all(
          color: isValid ? Colors.green.shade300 : Colors.grey.shade300,
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: ResponsiveHelper.fontSize(11),
          color: isValid ? Colors.green.shade700 : Colors.grey.shade600,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildLoginOption() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ResponsiveText(
          AppStrings.alreadyHaveAccount,
          fontSize: ResponsiveHelper.isMobile ? 14 : 16,
          color: AppColors.textSecondary,
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: ResponsiveText(
            AppStrings.signIn,
            fontSize: ResponsiveHelper.isMobile ? 14 : 16,
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    
    final name = value.trim();
    
    if (name.length < 2) {
      return 'Name must be at least 2 characters';
    }
    
    if (name.length > 50) {
      return 'Name is too long';
    }
    
    if (!RegExp(r"^[a-zA-Z\s\-'\.]+$").hasMatch(name)) {
      return 'Please enter a valid name';
    }
    
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    
    final email = value.trim().toLowerCase();
    
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email)) {
      return 'Please enter a valid email address';
    }
    
    if (email.length > 254) {
      return 'Email address is too long';
    }
    
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    
    if (value.length > 128) {
      return 'Password is too long';
    }
    
    if (_passwordStrengthScore < 3) {
      return 'Please choose a stronger password';
    }
    
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    
    return null;
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (!_agreeToTerms) {
      _showErrorMessage('Please agree to the Terms of Service and Privacy Policy');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      FocusScope.of(context).unfocus();
      UserService userService = UserService();
      
      bool userExists = await userService.checkDocIdExistence(_emailController.text.trim().toLowerCase());
      if (userExists) {
        _showErrorMessage('Email already exists. Please use a different email or try logging in.');
        return;
      }

      final authController = context.read<AuthController>();
      final success = await authController.signup(
        _nameController.text.trim(),
        _emailController.text.trim().toLowerCase(),
        _passwordController.text,
      );

      if (success && mounted) {
        await userService.saveUserData(
          _emailController.text.trim().toLowerCase(),
          _nameController.text.trim(),
        );
        
        _showSuccessMessage();
        await Future.delayed(const Duration(milliseconds: 1500));
        _navigateToHome();
      }
    } catch (e) {
      _showErrorMessage('Account creation failed. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: ResponsiveHelper.iconSize(16),
            ),
            SizedBox(width: ResponsiveHelper.spacing(8)),
            Expanded(
              child: Text(
                'Welcome to CafeAura!',
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.fontSize(14),
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(10)),
        ),
        margin: EdgeInsets.all(ResponsiveHelper.spacing(16)),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Colors.white,
              size: ResponsiveHelper.iconSize(16),
            ),
            SizedBox(width: ResponsiveHelper.spacing(8)),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.fontSize(14),
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(10)),
        ),
        margin: EdgeInsets.all(ResponsiveHelper.spacing(16)),
      ),
    );
  }

  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const MainScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
