import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/responsive/responsive_helper.dart';
import '../../../core/responsive/responsive_widget.dart';
import '../../../widgets/common/responsive_text.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _scrollController = ScrollController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _userFound = false;
  String? _foundUserName;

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
                  _userFound ? _buildResetPasswordForm() : _buildVerifyUserForm(),
                  SizedBox(height: ResponsiveHelper.spacing(30)),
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
                      _userFound ? _buildResetPasswordForm() : _buildVerifyUserForm(),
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
                      _userFound ? _buildResetPasswordForm() : _buildVerifyUserForm(),
                      SizedBox(height: ResponsiveHelper.spacing(40)),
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
              Icons.lock_reset_rounded,
              size: ResponsiveHelper.iconSize(ResponsiveHelper.isMobile ? 28 : 
                     ResponsiveHelper.isTablet ? 32 : 36),
              color: AppColors.white,
            ),
          ),
          SizedBox(height: ResponsiveHelper.spacing(20)),
          
          ResponsiveText(
            _userFound ? 'Reset Password' : 'Forgot Password',
            fontSize: ResponsiveHelper.isMobile ? 26 : ResponsiveHelper.isTablet ? 30 : 34,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: ResponsiveHelper.spacing(8)),
          
          ResponsiveText(
            _userFound 
                ? 'Enter your new password for ${_foundUserName ?? "your account"}'
                : 'Enter your username and email to reset your password',
            fontSize: ResponsiveHelper.isMobile ? 14 : ResponsiveHelper.isTablet ? 16 : 18,
            color: AppColors.textSecondary,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyUserForm() {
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
            // Username Field
            ResponsiveText(
              'Username',
              fontSize: ResponsiveHelper.isMobile ? 16 : 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            SizedBox(height: ResponsiveHelper.spacing(10)),
            _buildCustomTextField(
              controller: _usernameController,
              hintText: 'Enter your username',
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Username is required';
                }
                return null;
              },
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
              hintText: 'Enter your email address',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email is required';
                }
                
                final email = value.trim().toLowerCase();
                if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email)) {
                  return 'Please enter a valid email address';
                }
                
                return null;
              },
            ),
            SizedBox(height: ResponsiveHelper.spacing(30)),

            // Verify Button
            SizedBox(
              width: double.infinity,
              height: ResponsiveHelper.height(7),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleVerifyUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(14)),
                  ),
                  disabledBackgroundColor: AppColors.primary.withOpacity(0.6),
                ),
                child: _isLoading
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
                            Icons.search_rounded,
                            size: ResponsiveHelper.iconSize(20),
                          ),
                          SizedBox(width: ResponsiveHelper.spacing(8)),
                          ResponsiveText(
                            'Verify Account',
                            fontSize: ResponsiveHelper.isMobile ? 16 : 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResetPasswordForm() {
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
            // Account Info
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(ResponsiveHelper.spacing(16)),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                border: Border.all(color: Colors.green.shade200),
                borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(12)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green.shade600,
                    size: ResponsiveHelper.iconSize(20),
                  ),
                  SizedBox(width: ResponsiveHelper.spacing(12)),
                  Expanded(
                    child: ResponsiveText(
                      'Account verified: ${_foundUserName ?? "User"}',
                      fontSize: ResponsiveHelper.isMobile ? 14 : 16,
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: ResponsiveHelper.spacing(20)),

            // New Password Field
            ResponsiveText(
              'New Password',
              fontSize: ResponsiveHelper.isMobile ? 16 : 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            SizedBox(height: ResponsiveHelper.spacing(10)),
            _buildCustomTextField(
              controller: _passwordController,
              hintText: 'Enter your new password',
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
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password is required';
                }
                
                if (value.length < 8) {
                  return 'Password must be at least 8 characters';
                }
                
                if (_passwordStrengthScore < 3) {
                  return 'Please choose a stronger password';
                }
                
                return null;
              },
            ),

            // Password Strength Indicator
            if (_passwordController.text.isNotEmpty) ...[
              SizedBox(height: ResponsiveHelper.spacing(12)),
              _buildPasswordStrengthIndicator(),
            ],

            SizedBox(height: ResponsiveHelper.spacing(20)),

            // Confirm Password Field
            ResponsiveText(
              'Confirm New Password',
              fontSize: ResponsiveHelper.isMobile ? 16 : 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            SizedBox(height: ResponsiveHelper.spacing(10)),
            _buildCustomTextField(
              controller: _confirmPasswordController,
              hintText: 'Confirm your new password',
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
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please confirm your password';
                }
                
                if (value != _passwordController.text) {
                  return 'Passwords do not match';
                }
                
                return null;
              },
            ),
            SizedBox(height: ResponsiveHelper.spacing(30)),

            // Reset Password Button
            SizedBox(
              width: double.infinity,
              height: ResponsiveHelper.height(7),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleResetPassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(ResponsiveHelper.borderRadius(14)),
                  ),
                  disabledBackgroundColor: Colors.green.withOpacity(0.6),
                ),
                child: _isLoading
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
                            Icons.lock_reset_rounded,
                            size: ResponsiveHelper.iconSize(20),
                          ),
                          SizedBox(width: ResponsiveHelper.spacing(8)),
                          ResponsiveText(
                            'Update Password',
                            fontSize: ResponsiveHelper.isMobile ? 16 : 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ],
                      ),
              ),
            ),
            SizedBox(height: ResponsiveHelper.spacing(16)),

            // Back to Verify Button
            SizedBox(
              width: double.infinity,
              height: ResponsiveHelper.height(6),
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _userFound = false;
                    _foundUserName = null;
                    _passwordController.clear();
                    _confirmPasswordController.clear();
                  });
                },
                child: ResponsiveText(
                  'Back to Verification',
                  fontSize: ResponsiveHelper.isMobile ? 14 : 16,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomTextField({
    required TextEditingController controller,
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

  Future<void> _handleVerifyUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final CollectionReference userCollection = FirebaseFirestore.instance.collection('users');
      
      // Check if user exists with the provided username and email
      DocumentSnapshot doc = await userCollection.doc(_emailController.text.trim().toLowerCase()).get();
      
      if (doc.exists) {
        final userData = doc.data() as Map<String, dynamic>;
        final storedName = userData['name']?.toString().toLowerCase();
        final inputName = _usernameController.text.trim().toLowerCase();
        
        // Check if the username matches (case-insensitive)
        if (storedName != null && storedName.contains(inputName)) {
          setState(() {
            _userFound = true;
            _foundUserName = userData['name'];
          });
          _showSuccessMessage('Account verified successfully!');
        } else {
          _showErrorMessage('Username and email do not match our records.');
        }
      } else {
        _showErrorMessage('No account found with this email address.');
      }
    } catch (e) {
      _showErrorMessage('Error verifying account. Please try again.');
      debugPrint('Error verifying user: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final CollectionReference userCollection = FirebaseFirestore.instance.collection('users');
      
      // Update password in Firestore (In a real app, you should hash the password)
      await userCollection.doc(_emailController.text.trim().toLowerCase()).update({
        'password': _passwordController.text, // Note: In production, hash this password
        'password_updated_at': FieldValue.serverTimestamp(),
      });

      _showSuccessMessage('Password updated successfully!');
      
      // Navigate back to login after a delay
      await Future.delayed(const Duration(milliseconds: 2000));
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      _showErrorMessage('Error updating password. Please try again.');
      debugPrint('Error updating password: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSuccessMessage(String message) {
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
                message,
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

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
