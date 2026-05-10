// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/api/services.dart';
import 'package:qirha/api/shared_preferences.dart';
import 'package:qirha/res/alert_dialog.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/images.dart';
import 'package:qirha/res/utils.dart';

class AuthentificationScreen extends StatefulWidget {
  const AuthentificationScreen({super.key});

  @override
  State<AuthentificationScreen> createState() => _AuthentificationScreenState();
}

class _AuthentificationScreenState extends State<AuthentificationScreen>
    with SingleTickerProviderStateMixin {
  bool _isConnexion = true; // true = connexion, false = inscription

  final _mobileLoginCtrl = TextEditingController();
  final _passwordLoginCtrl = TextEditingController();

  final _mobileInscriptionCtrl = TextEditingController();
  final _passwordInscriptionCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _obscureLogin = true;
  bool _obscureInscription = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _mobileLoginCtrl.dispose();
    _passwordLoginCtrl.dispose();
    _mobileInscriptionCtrl.dispose();
    _passwordInscriptionCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _switchMode(bool isConnexion) {
    setState(() => _isConnexion = isConnexion);
  }

  Future<void> _login() async {
    final mobile = _mobileLoginCtrl.text.trim();
    final password = _passwordLoginCtrl.text;
    if (mobile.isEmpty || password.isEmpty) {
      _showError('Veuillez remplir tous les champs');
      return;
    }
    setState(() => _isLoading = true);
    await ApiServices().loginUser(context, prefs, login: mobile, password: password);
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _register() async {
    final mobile = _mobileInscriptionCtrl.text.trim();
    final password = _passwordInscriptionCtrl.text;
    final confirm = _confirmPasswordCtrl.text;

    if (mobile.isEmpty || password.isEmpty || confirm.isEmpty) {
      _showError('Veuillez remplir tous les champs');
      return;
    }
    if (mobile.length < 8) {
      _showError('Numéro invalide (min 8 chiffres)');
      return;
    }
    if (password != confirm) {
      _showError('Les mots de passe ne correspondent pas');
      return;
    }
    if (password.length < 8) {
      _showError('Mot de passe trop court (min 8 caractères)');
      return;
    }

    setState(() => _isLoading = true);
    final result = await ApiServices().registerUser(
      context,
      mobile: mobile,
      mot_de_passe: password,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['code'] == 'success') {
      final data = result['data'];
      prefs.setString('utilisateur_id', data['utilisateur_id'].toString());
      prefs.setString('access_token', result['access_token'] ?? '');
      prefs.setString('nom_utilisateur', data['nom_utilisateur'] ?? '');
      prefs.setString('mobile', data['mobile'] ?? mobile);
      Navigator.of(context).pushReplacementNamed('/');
    } else {
      _showError(result['message'] ?? 'Erreur lors de la création du compte');
    }
  }

  void _showError(String msg) {
    CustomAlertDialog.showCustomAlert(context: context, title: 'Erreur', message: msg);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: PRIMARY,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header branding ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: 12,
                    top: 0,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const HeroIcon(HeroIcons.chevronLeft, size: 26, color: Colors.white),
                    ),
                  ),
                  Column(
                    children: [
                  Image.asset(app_icon, width: 52, height: 52),
                  const SizedBox(height: 10),
                  customText(
                    'Qirha',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  customText(
                    'Votre marketplace de confiance',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12,
                    ),
                  ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Form card ────────────────────────────────────────────────
            Expanded(
              child: Container(
                width: size.width,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Toggle connexion / inscription ────────────────
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: GREY,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            _tabButton('Connexion', _isConnexion, () => _switchMode(true)),
                            _tabButton('Inscription', !_isConnexion, () => _switchMode(false)),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ── Formulaire ────────────────────────────────────
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, anim) =>
                            FadeTransition(opacity: anim, child: child),
                        child: _isConnexion
                            ? _loginForm()
                            : _inscriptionForm(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Tab toggle button ──────────────────────────────────────────────────────
  Widget _tabButton(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: selected ? PRIMARY : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: customText(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
              color: selected ? Colors.white : LIGHT,
            ),
          ),
        ),
      ),
    );
  }

  // ─── Input field ────────────────────────────────────────────────────────────
  Widget _input({
    required TextEditingController controller,
    required String hint,
    required HeroIcons icon,
    bool obscure = false,
    VoidCallback? onToggleObscure,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: GREY,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: HeroIcon(icon, size: 18, color: LIGHT),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscure,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(fontSize: 13, color: LIGHT),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          if (onToggleObscure != null)
            GestureDetector(
              onTap: onToggleObscure,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: HeroIcon(
                  obscure ? HeroIcons.eyeSlash : HeroIcons.eye,
                  size: 18,
                  color: LIGHT,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─── Bouton principal ───────────────────────────────────────────────────────
  Widget _submitButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: _isLoading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          color: _isLoading ? PRIMARY.withValues(alpha: 0.6) : PRIMARY,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : customText(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }

  // ─── Formulaire connexion ───────────────────────────────────────────────────
  Widget _loginForm() {
    return Column(
      key: const ValueKey('login'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Numéro de téléphone'),
        const SizedBox(height: 8),
        _input(
          controller: _mobileLoginCtrl,
          hint: 'Ex: 06 123 456 789',
          icon: HeroIcons.phone,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: 16),
        _sectionLabel('Mot de passe'),
        const SizedBox(height: 8),
        _input(
          controller: _passwordLoginCtrl,
          hint: '••••••••',
          icon: HeroIcons.lockClosed,
          obscure: _obscureLogin,
          onToggleObscure: () => setState(() => _obscureLogin = !_obscureLogin),
          keyboardType: TextInputType.visiblePassword,
        ),
        const SizedBox(height: 28),
        _submitButton('SE CONNECTER', _login),
        const SizedBox(height: 20),
        _dividerOu(),
        const SizedBox(height: 16),
        _socialButtons(),
      ],
    );
  }

  // ─── Formulaire inscription ─────────────────────────────────────────────────
  Widget _inscriptionForm() {
    return Column(
      key: const ValueKey('inscription'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Numéro de téléphone'),
        const SizedBox(height: 8),
        _input(
          controller: _mobileInscriptionCtrl,
          hint: 'Ex: 06 123 456 789',
          icon: HeroIcons.phone,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: 16),
        _sectionLabel('Mot de passe'),
        const SizedBox(height: 8),
        _input(
          controller: _passwordInscriptionCtrl,
          hint: '8 car. minimum, 1 lettre, 1 chiffre',
          icon: HeroIcons.lockClosed,
          obscure: _obscureInscription,
          onToggleObscure: () => setState(() => _obscureInscription = !_obscureInscription),
          keyboardType: TextInputType.visiblePassword,
        ),
        const SizedBox(height: 16),
        _sectionLabel('Confirmer le mot de passe'),
        const SizedBox(height: 8),
        _input(
          controller: _confirmPasswordCtrl,
          hint: 'Répétez le mot de passe',
          icon: HeroIcons.lockClosed,
          obscure: _obscureConfirm,
          onToggleObscure: () => setState(() => _obscureConfirm = !_obscureConfirm),
          keyboardType: TextInputType.visiblePassword,
        ),
        const SizedBox(height: 28),
        _submitButton('CRÉER MON COMPTE', _register),
        const SizedBox(height: 16),
        customCenterText(
          "En créant un compte vous acceptez la politique de confidentialité et les conditions d'utilisation de Qirha",
          maxLines: 4,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10, color: LIGHT),
        ),
        const SizedBox(height: 20),
        _dividerOu(),
        const SizedBox(height: 16),
        _socialButtons(),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return customText(
      text,
      style: TextStyle(fontSize: 12, color: DARK, fontWeight: FontWeight.w600),
    );
  }

  Widget _dividerOu() {
    return Row(
      children: [
        Expanded(child: Divider(color: GREY, thickness: 1.5)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: customText('Ou', style: TextStyle(fontSize: 12, color: LIGHT)),
        ),
        Expanded(child: Divider(color: GREY, thickness: 1.5)),
      ],
    );
  }

  Widget _socialButtons() {
    return Row(
      children: [
        Expanded(child: _socialBtn('Facebook', facebook)),
        const SizedBox(width: 10),
        Expanded(child: _socialBtn('Google', google)),
      ],
    );
  }

  Widget _socialBtn(String label, String assetPath) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        border: Border.all(color: GREY, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(assetPath, width: 20, height: 20),
          const SizedBox(width: 8),
          customText(label, style: TextStyle(fontSize: 13, color: DARK)),
        ],
      ),
    );
  }
}
