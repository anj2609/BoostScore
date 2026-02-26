import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _phoneController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _otpControllers = List.generate(6, (_) => TextEditingController());
  final _otpFocusNodes = List.generate(6, (_) => FocusNode());
  bool _agreedToTerms = false;
  bool _showTermsError = false;

  // OTP countdown timer
  Timer? _countdownTimer;
  int _remainingSeconds = 60;

  late AnimationController _animController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    _animController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  String get _otpValue => _otpControllers.map((c) => c.text).join();

  void _startCountdown() {
    _remainingSeconds = 60;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  String get _formattedCountdown {
    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _handleSendOtp() {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) return;
    if (!_agreedToTerms) {
      setState(() => _showTermsError = true);
      return;
    }
    setState(() => _showTermsError = false);
    ref.read(authProvider.notifier).sendOtp(phone);
  }

  void _handleVerifyOtp() {
    final otp = _otpValue;
    if (otp.length != 6) return;
    ref.read(authProvider.notifier).verifyOtp(otp);
  }

  void _onOtpChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _otpFocusNodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  // ── Light theme colors for this screen ──
  static const _bgColor = Color(0xFFE8EDFA);
  static const _cardBg = Colors.white;
  static const _greenBtn = Color(0xFF1B7D0E);
  static const _blueText = Color(0xFF2563EB);
  static const _gradientPink = Color(0xFFE0429A);
  static const _gradientPurple = Color(0xFF7C3AED);
  static const _darkText = Color(0xFF1F2937);
  static const _grayText = Color(0xFF6B7280);
  static const _timerPink = Color(0xFFE0429A);
  static const _inputBorder = Color(0xFFD1D5DB);

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    // Trigger animation when OTP is sent
    ref.listen<AuthState>(authProvider, (prev, next) {
      if (prev?.status != AuthStatus.otpSent &&
          next.status == AuthStatus.otpSent) {
        _animController.forward();
        _startCountdown();
      }
    });

    final isOtpStep =
        authState.status == AuthStatus.otpSent ||
        (authState.status == AuthStatus.error &&
            authState.identifier != null &&
            _animController.isCompleted) ||
        (authState.status == AuthStatus.loading &&
            authState.identifier != null &&
            _animController.isCompleted);
    final isLoading = authState.status == AuthStatus.loading;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? screenWidth * 0.15 : AppSpacing.xxl,
              vertical: AppSpacing.xxl,
            ),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.xxxl),

                // ── Hero Title ──
                _buildHeroTitle(),
                const SizedBox(height: AppSpacing.lg),

                // ── Subtitle ──
                Text(
                  'Clear Improvement Steps, Credit Expert Call,\nEffective Resolutions',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: _darkText,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 36),

                // ── Form area ──
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: isOtpStep
                      ? FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: _buildOtpStep(authState, isLoading),
                          ),
                        )
                      : _buildPhoneStep(authState, isLoading),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── "Boost Your Credit Score" title with gradient ──
  Widget _buildHeroTitle() {
    return Column(
      children: [
        Text(
          'Boost Your',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: _blueText,
            height: 1.1,
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [_gradientPurple, _gradientPink],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(bounds),
          child: Text(
            'Credit Score',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 40,
              fontWeight: FontWeight.w900,
              color: Colors.white, // required for ShaderMask
              height: 1.1,
            ),
          ),
        ),
      ],
    );
  }

  // ── Phone number input step ──
  Widget _buildPhoneStep(AuthState authState, bool isLoading) {
    return Column(
      key: const ValueKey('phone_step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Phone input field
        Container(
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: _inputBorder),
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Text(
                  '+91',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Mobile Number',
                    hintStyle: GoogleFonts.inter(
                      fontSize: 16,
                      color: _grayText.withValues(alpha: 0.6),
                    ),
                    counterText: '',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 4,
                    ),
                    filled: false,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // T&C checkbox — entire row is tappable
        GestureDetector(
          onTap: () => setState(() {
            _agreedToTerms = !_agreedToTerms;
            if (_agreedToTerms) _showTermsError = false;
          }),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: Checkbox(
                  value: _agreedToTerms,
                  onChanged: (v) => setState(() {
                    _agreedToTerms = v ?? false;
                    if (_agreedToTerms) _showTermsError = false;
                  }),
                  activeColor: _greenBtn,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  side: BorderSide(
                    color: _showTermsError ? AppColors.error : _inputBorder,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              RichText(
                text: TextSpan(
                  style: GoogleFonts.inter(fontSize: 12, color: _darkText),
                  children: [
                    const TextSpan(text: 'I agree to '),
                    TextSpan(
                      text: 'T&C',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: _blueText,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const TextSpan(text: ' & '),
                    TextSpan(
                      text: 'Privacy',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: _blueText,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Validation error for T&C
        if (_showTermsError) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Please agree to the Terms & Conditions to continue',
            style: GoogleFonts.inter(fontSize: 12, color: AppColors.error),
            textAlign: TextAlign.right,
          ),
        ],

        if (authState.status == AuthStatus.error &&
            authState.identifier == null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            authState.errorMessage ?? '',
            style: GoogleFonts.inter(fontSize: 13, color: AppColors.error),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),

        // "Check Free Score Now" button
        _buildGreenButton(
          label: 'Check Free Score Now',
          isLoading: isLoading,
          onPressed:
              isLoading ||
                  _phoneController.text.trim().isEmpty ||
                  !_agreedToTerms
              ? null
              : _handleSendOtp,
        ),
      ],
    );
  }

  // ── OTP verification step ──
  Widget _buildOtpStep(AuthState authState, bool isLoading) {
    return Column(
      key: const ValueKey('otp_step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Phone number chip + timer
        Row(
          children: [
            // Phone chip with edit
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: _inputBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _phoneController.text,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: isLoading
                        ? null
                        : () {
                            for (final c in _otpControllers) {
                              c.clear();
                            }
                            _countdownTimer?.cancel();
                            _animController.reverse();
                            Future.delayed(
                              const Duration(milliseconds: 400),
                              () => ref.read(authProvider.notifier).logout(),
                            );
                          },
                    child: Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: _grayText,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Timer
            Text(
              _formattedCountdown,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _timerPink,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),

        // First Name & Last Name
        Row(
          children: [
            Expanded(
              child: _buildLightInput(
                controller: _firstNameController,
                hint: 'First Name',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _buildLightInput(
                controller: _lastNameController,
                hint: 'Last Name',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),

        // OTP input boxes
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (i) {
            return SizedBox(
              width: 48,
              height: 52,
              child: TextField(
                controller: _otpControllers[i],
                focusNode: _otpFocusNodes[i],
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 1,
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  counterText: '',
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  filled: true,
                  fillColor: _cardBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: BorderSide(color: _inputBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: BorderSide(color: _inputBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: _greenBtn, width: 2),
                  ),
                ),
                onChanged: (v) => _onOtpChanged(i, v),
              ),
            );
          }),
        ),

        if (authState.status == AuthStatus.error &&
            authState.errorMessage != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            authState.errorMessage!,
            style: GoogleFonts.inter(fontSize: 13, color: AppColors.error),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),

        // "Verify & Continue" button
        _buildGreenButton(
          label: 'Verify & Continue',
          isLoading: isLoading,
          onPressed: _otpValue.length == 6 && !isLoading
              ? _handleVerifyOtp
              : null,
        ),

        const SizedBox(height: AppSpacing.lg),
        Center(
          child: Text(
            'Hint: Use OTP 123456',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: _grayText.withValues(alpha: 0.6),
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  // ── Light-themed rounded input ──
  Widget _buildLightInput({
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: _inputBorder),
      ),
      child: TextField(
        controller: controller,
        style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(
            fontSize: 14,
            color: _timerPink.withValues(alpha: 0.5),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          filled: false,
        ),
      ),
    );
  }

  // ── Green pill button ──
  Widget _buildGreenButton({
    required String label,
    required bool isLoading,
    required VoidCallback? onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: onPressed != null
              ? _greenBtn
              : _greenBtn.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: onPressed != null
              ? [
                  BoxShadow(
                    color: _greenBtn.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
