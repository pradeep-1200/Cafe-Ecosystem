import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/responsive/responsive_helper.dart';
import '../../../core/responsive/responsive_widget.dart';
import '../../../widgets/common/responsive_text.dart';
import '../../../widgets/common/custom_button.dart';
import '../../../widgets/common/custom_text_field.dart';
import '../controllers/auth_controller.dart';
import '../../../screens/main_screen.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _scrollController = ScrollController();
  
  bool _obscurePassword = true;
  bool _isLoading = false;
  int _failedAttempts = 0;
  DateTime? _lastFailedAttempt;
  
  late AnimationController _backgroundController;
  late AnimationController _contentController;
  late Animation<double> _backgroundAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _setupKeyboardListener();
    _loadSavedCredentials();
  }

  void _initializeAnimations() {
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _contentController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _backgroundAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _backgroundController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOutBack),
    );
    
    _backgroundController.repeat(reverse: true);
    _contentController.forward();
  }

  void _setupKeyboardListener() {
    _emailFocusNode.addListener(() {
      if (_emailFocusNode.hasFocus) {
        _scrollToTextField();
      }
    });
    _passwordFocusNode.addListener(() {
      if (_passwordFocusNode.hasFocus) {
        _scrollToTextField();
      }
    });
  }

  void _scrollToTextField() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent * 0.3,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  Future<void> _loadSavedCredentials() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString('saved_email');
      if (savedEmail != null && savedEmail.isNotEmpty) {
        _emailController.text = savedEmail;
      }
    } catch (e) {
      debugPrint('Error loading saved credentials: $e');
    }
  }

  bool _isAccountLocked() {
    if (_failedAttempts >= 5 && _lastFailedAttempt != null) {
      final lockoutDuration = DateTime.now().difference(_lastFailedAttempt!);
      return lockoutDuration.inMinutes < 15;
    }
    return false;
  }

  String _getRemainingLockoutTime() {
    if (_lastFailedAttempt != null) {
      final remainingTime = 15 - DateTime.now().difference(_lastFailedAttempt!).inMinutes;
      return remainingTime > 0 ? '$remainingTime minutes' : '0 minutes';
    }
    return '0 minutes';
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
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        toolbarHeight: ResponsiveHelper.height(8),
      ),
      body: Stack(
        children: [
          _buildAnimatedBackground(),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.spacing(20)),
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: ResponsiveHelper.spacing(40)),
                      _buildCompactBrand(),
                      SizedBox(height: ResponsiveHelper.spacing(40)),
                      _buildWelcomeText(),
                      SizedBox(height: ResponsiveHelper.spacing(30)),
                      _buildLoginForm(),
                      SizedBox(height: ResponsiveHelper.spacing(30)),
                      _buildSignUpOption(),
                      SizedBox(height: ResponsiveHelper.spacing(40)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabletLayout() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        toolbarHeight: ResponsiveHelper.height(9),
        flexibleSpace: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              right: ResponsiveHelper.spacing(40),
              top: ResponsiveHelper.spacing(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildSkipButton(),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          _buildAnimatedBackground(),
          Center(
            child: Container(
              width: ResponsiveHelper.getMaxContentWidth(),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.all(ResponsiveHelper.spacing(40)),
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: ResponsiveHelper.spacing(60)),
                          _buildCompactBrand(),
                          SizedBox(height: ResponsiveHelper.spacing(48)),
                          _buildWelcomeText(),
                          SizedBox(height: ResponsiveHelper.spacing(40)),
                          _buildLoginForm(),
                          SizedBox(height: ResponsiveHelper.spacing(40)),
                          _buildSignUpOption(),
                          SizedBox(height: ResponsiveHelper.spacing(40)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        toolbarHeight: ResponsiveHelper.height(10),
        flexibleSpace: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              right: ResponsiveHelper.spacing(60),
              top: ResponsiveHelper.spacing(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildSkipButton(),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          _buildAnimatedBackground(),
          Center(
            child: Container(
              width: ResponsiveHelper.getMaxContentWidth(),
              child: Row(
                children: [
                  // Left side - Login form
                  Expanded(
                    flex: 1,
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsets.all(ResponsiveHelper.spacing(60)),
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(height: ResponsiveHelper.spacing(80)),
                                _buildCompactBrand(),
                                SizedBox(height: ResponsiveHelper.spacing(60)),
                                _buildWelcomeText(),
                                SizedBox(height: ResponsiveHelper.spacing(40)),
                                _buildLoginForm(),
                                SizedBox(height: ResponsiveHelper.spacing(40)),
                                _buildSignUpOption(),
                                SizedBox(height: ResponsiveHelper.spacing(40)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Right side - Welcome panel
                  Expanded(
                    flex: 1,
                    child: Container(
                      margin: EdgeInsets.all(ResponsiveHelper.spacing(40)),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(24)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(ResponsiveHelper.spacing(40)),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.local_cafe_rounded,
                              size: ResponsiveHelper.iconSize(80),
                              color: Colors.white,
                            ),
                            SizedBox(height: ResponsiveHelper.spacing(24)),
                            ResponsiveText(
                              'Welcome to\nCafePro Experience',
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: ResponsiveHelper.spacing(16)),
                            ResponsiveText(
                              'Order your favorite coffee with ease and enjoy premium quality every time.',
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.9),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkipButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _navigateToHome,
        borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(24)),
        child: Container(
          constraints: BoxConstraints(
            minWidth: ResponsiveHelper.width(ResponsiveHelper.isDesktop ? 16 : 18),
            minHeight: ResponsiveHelper.height(ResponsiveHelper.isDesktop ? 6 : 5.5),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveHelper.spacing(ResponsiveHelper.isDesktop ? 20 : 18),
            vertical: ResponsiveHelper.spacing(ResponsiveHelper.isDesktop ? 12 : 10),
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withOpacity(0.2),
                AppColors.secondary.withOpacity(0.15),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(24)),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.5),
              width: ResponsiveHelper.isDesktop ? 2.5 : 2.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: ResponsiveHelper.spacing(12),
                offset: Offset(0, ResponsiveHelper.spacing(4)),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.skip,
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.fontSize(ResponsiveHelper.isDesktop ? 18 : 16),
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(width: ResponsiveHelper.spacing(8)),
              Icon(
                Icons.arrow_forward_rounded,
                size: ResponsiveHelper.iconSize(ResponsiveHelper.isDesktop ? 20 : 18),
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _backgroundAnimation,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: ResponsiveHelper.height(ResponsiveHelper.isMobile ? 10 : 12) + 
                   _backgroundAnimation.value * ResponsiveHelper.spacing(40),
              right: ResponsiveHelper.width(ResponsiveHelper.isMobile ? 6 : 8),
              child: Container(
                width: ResponsiveHelper.width(ResponsiveHelper.isMobile ? 16 : 12),
                height: ResponsiveHelper.width(ResponsiveHelper.isMobile ? 16 : 12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.08),
                      AppColors.primary.withOpacity(0.04),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: ResponsiveHelper.height(ResponsiveHelper.isMobile ? 31 : 35) - 
                   _backgroundAnimation.value * ResponsiveHelper.spacing(25),
              left: ResponsiveHelper.width(ResponsiveHelper.isMobile ? -4 : -2),
              child: Container(
                width: ResponsiveHelper.width(ResponsiveHelper.isMobile ? 24 : 18),
                height: ResponsiveHelper.width(ResponsiveHelper.isMobile ? 24 : 18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.secondary.withOpacity(0.06),
                      AppColors.secondary.withOpacity(0.02),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCompactBrand() {
    return FadeInDown(
      duration: const Duration(milliseconds: 800),
      child: Column(
        children: [
          Container(
            width: ResponsiveHelper.width(ResponsiveHelper.isMobile ? 15 : 
                   ResponsiveHelper.isTablet ? 12 : 10),
            height: ResponsiveHelper.width(ResponsiveHelper.isMobile ? 15 : 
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
              size: ResponsiveHelper.iconSize(ResponsiveHelper.isMobile ? 30 : 
                     ResponsiveHelper.isTablet ? 34 : 38),
              color: AppColors.white,
            ),
          ),
          SizedBox(height: ResponsiveHelper.spacing(16)),
          ResponsiveText(
            AppStrings.appName,
            fontSize: ResponsiveHelper.isMobile ? 24 : ResponsiveHelper.isTablet ? 28 : 32,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
          ResponsiveText(
            AppStrings.appTagline,
            fontSize: ResponsiveHelper.isMobile ? 12 : ResponsiveHelper.isTablet ? 14 : 16,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeText() {
    return FadeInLeft(
      delay: const Duration(milliseconds: 200),
      child: Column(
        children: [
          ResponsiveText(
            AppStrings.welcome,
            fontSize: ResponsiveHelper.isMobile ? 22 : ResponsiveHelper.isTablet ? 26 : 30,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: ResponsiveHelper.spacing(8)),
          ResponsiveText(
            'Sign in to your account to continue',
            fontSize: ResponsiveHelper.isMobile ? 14 : ResponsiveHelper.isTablet ? 16 : 18,
            color: AppColors.textSecondary,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account Locked Warning
              if (_isAccountLocked())
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(ResponsiveHelper.spacing(16)),
                  margin: EdgeInsets.only(bottom: ResponsiveHelper.spacing(20)),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    border: Border.all(color: Colors.orange.shade200),
                    borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(12)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orange.shade600,
                        size: ResponsiveHelper.iconSize(20),
                      ),
                      SizedBox(width: ResponsiveHelper.spacing(12)),
                      Expanded(
                        child: ResponsiveText(
                          'Account locked. Try again in ${_getRemainingLockoutTime()}.',
                          fontSize: ResponsiveHelper.isMobile ? 13 : 15,
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ],
                  ),
                ),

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
                enabled: !_isAccountLocked(),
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
                hintText: 'Enter your password',
                prefixIcon: Icons.lock_outline,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                enabled: !_isAccountLocked(),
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
              SizedBox(height: ResponsiveHelper.spacing(12)),

              // Forgot Password
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isAccountLocked() ? null : () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) => const ForgotPasswordScreen(),
                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(1.0, 0.0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          );
                        },
                        transitionDuration: const Duration(milliseconds: 300),
                      ),
                    );
                  },
                  child: ResponsiveText(
                    'Forgot Password?',
                    fontSize: ResponsiveHelper.isMobile ? 14 : 16,
                    color: _isAccountLocked() ? AppColors.textSecondary : AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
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

              // Login Button
              Consumer<AuthController>(
                builder: (context, authController, child) {
                  return SizedBox(
                    width: double.infinity,
                    height: ResponsiveHelper.height(7),
                    child: ElevatedButton(
                      onPressed: (_isAccountLocked() || authController.isLoading || _isLoading) 
                          ? null : _handleLogin,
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
                                  Icons.login_rounded,
                                  size: ResponsiveHelper.iconSize(20),
                                ),
                                SizedBox(width: ResponsiveHelper.spacing(8)),
                                ResponsiveText(
                                  'Sign In',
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
    bool enabled = true,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      obscureText: obscureText,
      textInputAction: textInputAction,
      enabled: enabled,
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

  Widget _buildSignUpOption() {
    return FadeInUp(
      delay: const Duration(milliseconds: 1600),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ResponsiveText(
            AppStrings.dontHaveAccount,
            fontSize: ResponsiveHelper.isMobile ? 14 : 16,
            color: AppColors.textSecondary,
          ),
          TextButton(
            onPressed: _navigateToSignUp,
            child: ResponsiveText(
              AppStrings.signUp,
              fontSize: ResponsiveHelper.isMobile ? 14 : 16,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    
    final email = value.trim().toLowerCase();
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    
    return null;
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_isAccountLocked()) {
      _showErrorMessage('Account is temporarily locked. Please try again later.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      SharedPreferences pref = await SharedPreferences.getInstance();
      FocusScope.of(context).unfocus();
      
      final authController = context.read<AuthController>();
      final success = await authController.login(
        _emailController.text.trim().toLowerCase(),
        _passwordController.text,
      );

      if (success && mounted) {
        _failedAttempts = 0;
        _lastFailedAttempt = null;
        
        await pref.setString('saved_email', _emailController.text.trim().toLowerCase());
        
        String userId = await getStoredUserIdByEmail(_emailController.text.trim().toLowerCase());
        await pref.setString("user_Id", userId);
        
        _showSuccessMessage();
        await Future.delayed(const Duration(milliseconds: 1000));
        _navigateToHome();
      } else {
        _failedAttempts++;
        _lastFailedAttempt = DateTime.now();
        
        if (_failedAttempts >= 5) {
          _showErrorMessage('Too many failed attempts. Account locked for 15 minutes.');
        }
      }
    } catch (e) {
      _showErrorMessage('Login failed. Please check your credentials and try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<String> getStoredUserIdByEmail(String email) async {
    final CollectionReference userCollection = FirebaseFirestore.instance.collection('users');
    try {
      DocumentSnapshot doc = await userCollection.doc(email).get();
      if (!doc.exists) {
        throw Exception('User document not found');
      }
      return doc['user_id'] ?? '';
    } catch (e) {
      debugPrint('Error getting user ID: $e');
      return '';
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
                AppStrings.loginSuccess,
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

  void _navigateToSignUp() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const SignUpScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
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
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _scrollController.dispose();
    _backgroundController.dispose();
    _contentController.dispose();
    super.dispose();
  }
}
