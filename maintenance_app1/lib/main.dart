import "package:firebase_core/firebase_core.dart";
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'dart:math' as math;

import 'firebase_options.dart';

// ══════════════════════════════════════════════════
//  DESIGN SYSTEM — couleurs & styles centralisés
// ══════════════════════════════════════════════════
class AppColors {
  static const bg = Color(0xFF0A0E1A);
  static const surface = Color(0xFF111827);
  static const card = Color(0xFF1A2235);
  static const cardBorder = Color(0xFF2A3550);
  static const accent = Color(0xFF3B82F6);
  static const accentGlow = Color(0x443B82F6);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
  static const purple = Color(0xFF8B5CF6);
  static const textPrimary = Color(0xFFF1F5F9);
  static const textSecondary = Color(0xFF94A3B8);
  static const textMuted = Color(0xFF475569);
}

class AppTextStyles {
  static const displayLarge = TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -1,
  );
  static const headline = TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );
  static const body = TextStyle(
    fontSize: 15,
    color: AppColors.textSecondary,
    height: 1.5,
  );
  static const label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textMuted,
    letterSpacing: 1.2,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var _ = await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maintenance Rhennouch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: ColorScheme.dark(
          primary: AppColors.accent,
          surface: AppColors.surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.bg,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          iconTheme: IconThemeData(color: AppColors.textSecondary),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.card,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.cardBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.cardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.accent, width: 2),
          ),
          labelStyle: const TextStyle(color: AppColors.textSecondary),
          hintStyle: const TextStyle(color: AppColors.textMuted),
          prefixIconColor: AppColors.accent,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              letterSpacing: 0.5,
            ),
          ),
        ),
        cardTheme: widget(
          child: CardTheme(
            color: AppColors.card,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.cardBorder),
            ),
          ),
        ),
      ),
      home: const LoginScreen(),
    );
  }

  CardThemeData? widget({required CardTheme child}) {
    return null;
  }
}

// ══════════════════════════════════════════════════
//  ANIMATED BACKGROUND WIDGET
// ══════════════════════════════════════════════════
class AnimatedBackground extends StatefulWidget {
  final Widget child;
  const AnimatedBackground({super.key, required this.child});
  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(
              math.cos(_ctrl.value * 2 * math.pi) * 0.5,
              math.sin(_ctrl.value * 2 * math.pi) * 0.5,
            ),
            end: Alignment(
              -math.cos(_ctrl.value * 2 * math.pi) * 0.5,
              -math.sin(_ctrl.value * 2 * math.pi) * 0.5,
            ),
            colors: const [
              Color(0xFF0A0E1A),
              Color(0xFF0D1829),
              Color(0xFF0A0E1A),
            ],
          ),
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}

// ══════════════════════════════════════════════════
//  FADE SLIDE WIDGET (animation d'entrée)
// ══════════════════════════════════════════════════
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
  });
  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _opacity = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _opacity,
    child: SlideTransition(position: _slide, child: widget.child),
  );
}

// ══════════════════════════════════════════════════
//  GLOWING KPI CARD
// ══════════════════════════════════════════════════
class GlowKpiCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const GlowKpiCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
  @override
  State<GlowKpiCard> createState() => _GlowKpiCardState();
}

class _GlowKpiCardState extends State<GlowKpiCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.color.withValues(alpha: 0.3 + _pulse.value * 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.05 + _pulse.value * 0.08),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(widget.icon, color: widget.color, size: 22),
            ),
            const SizedBox(height: 16),
            Text(
              widget.value,
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: widget.color,
                height: 1,
              ),
            ),
            const SizedBox(height: 6),
            Text(widget.title, style: AppTextStyles.label),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════
//  LOGIN SCREEN
// ══════════════════════════════════════════════════
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscure = true;

  Future<String> _getRoleFromFirestore(String uid, String email) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    if (doc.exists && doc.data()?['role'] != null) {
      return doc.data()!['role'] as String;
    }
    String role = _guessRole(email);
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'email': email,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return role;
  }

  String _guessRole(String email) {
    email = email.toLowerCase();
    if (email.contains("mecanicien") || email.contains("tech"))
      return "technician";
    if (email.contains("responsable") || email.contains("manager"))
      return "manager";
    return "monitor";
  }

  Future<void> _login() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      final role = await _getRoleFromFirestore(
        cred.user!.uid,
        cred.user!.email ?? '',
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => RoleBasedHome(role: role),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white, size: 18),
                SizedBox(width: 10),
                Text("Email ou mot de passe incorrect"),
              ],
            ),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 100),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.4),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.2),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.construction_rounded,
                        color: AppColors.accent,
                        size: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 200),
                    child: Column(
                      children: [
                        Text("Maintenance", style: AppTextStyles.displayLarge),
                        Text(
                          "Rhennouch",
                          style: AppTextStyles.displayLarge.copyWith(
                            color: AppColors.accent,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Gestion des Interventions",
                          style: AppTextStyles.body,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 300),
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Connexion", style: AppTextStyles.headline),
                          const SizedBox(height: 24),
                          TextField(
                            controller: _emailController,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                            ),
                            decoration: const InputDecoration(
                              labelText: "Email",
                              prefixIcon: Icon(Icons.alternate_email),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscure,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              labelText: "Mot de passe",
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: AppColors.textMuted,
                                  size: 20,
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                            onSubmitted: (_) => _login(),
                          ),
                          const SizedBox(height: 28),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text("Se Connecter"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════
//  ROLE ROUTER
// ══════════════════════════════════════════════════
class RoleBasedHome extends StatelessWidget {
  final String role;
  const RoleBasedHome({super.key, required this.role});
  @override
  Widget build(BuildContext context) {
    if (role == "monitor") return const MonitorHome();
    if (role == "technician") return const TechnicianHome();
    return const ManagerHome();
  }
}

// ══════════════════════════════════════════════════
//  MONITOR HOME
// ══════════════════════════════════════════════════
class MonitorHome extends StatefulWidget {
  const MonitorHome({super.key});
  @override
  State<MonitorHome> createState() => _MonitorHomeState();
}

class _MonitorHomeState extends State<MonitorHome> {
  final _machineController = TextEditingController();
  final _salleController = TextEditingController();
  final _employeController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _urgence = "Moyenne";
  bool _isLoading = false;

  Future<void> _createTicket() async {
    if ([
      _machineController.text,
      _salleController.text,
      _employeController.text,
      _descriptionController.text,
    ].any((t) => t.trim().isEmpty)) {
      _showError("Veuillez remplir tous les champs");
      return;
    }
    setState(() => _isLoading = true);
    await FirebaseFirestore.instance.collection('tickets').add({
      'machineRef': _machineController.text.trim(),
      'salle': _salleController.text.trim(),
      'employe': _employeController.text.trim(),
      'description': _descriptionController.text.trim(),
      'urgence': _urgence,
      'status': 'ouvert',
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': FirebaseAuth.instance.currentUser?.email,
      'assignedMechanic': null,
      'assignedMechanicUid': null,
    });
    if (mounted) {
      _showSuccess("Ticket créé avec succès !");
      for (var c in [
        _machineController,
        _salleController,
        _employeController,
        _descriptionController,
      ]) {
        c.clear();
      }
      setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.danger,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );

  void _showSuccess(String msg) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Text(msg),
        ],
      ),
      backgroundColor: AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
  }

  Color get _urgenceColor {
    switch (_urgence) {
      case 'Urgente':
        return AppColors.danger;
      case 'Basse':
        return AppColors.success;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nouveau Signalement"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeSlideIn(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.accent.withValues(alpha: 0.15),
                      AppColors.purple.withValues(alpha: 0.10),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.add_alert_rounded,
                        color: AppColors.accent,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Créer un ticket",
                          style: AppTextStyles.headline.copyWith(fontSize: 18),
                        ),
                        Text(
                          "Signalez une panne ou anomalie",
                          style: AppTextStyles.body.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            for (var i = 0; i < 4; i++) ...[
              FadeSlideIn(
                delay: Duration(milliseconds: 100 + i * 80),
                child: [
                  _buildField(
                    _machineController,
                    "Référence Machine",
                    Icons.precision_manufacturing_rounded,
                  ),
                  _buildField(
                    _salleController,
                    "Salle / Atelier",
                    Icons.warehouse_rounded,
                  ),
                  _buildField(
                    _employeController,
                    "Nom de l'employé",
                    Icons.badge_rounded,
                  ),
                  _buildUrgenceSelector(),
                ][i],
              ),
              const SizedBox(height: 14),
            ],
            FadeSlideIn(
              delay: const Duration(milliseconds: 450),
              child: TextField(
                controller: _descriptionController,
                maxLines: 4,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: "Description du problème",
                  alignLabelWithHint: true,
                ),
              ),
            ),
            const SizedBox(height: 28),
            FadeSlideIn(
              delay: const Duration(milliseconds: 500),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createTicket,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _urgenceColor,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.send_rounded, size: 18),
                            SizedBox(width: 10),
                            Text("Envoyer le Signalement"),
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

  Widget _buildField(TextEditingController c, String label, IconData icon) {
    return TextField(
      controller: c,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    );
  }

  Widget _buildUrgenceSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: ["Urgente", "Moyenne", "Basse"].map((level) {
          final isSelected = _urgence == level;
          final color = level == 'Urgente'
              ? AppColors.danger
              : level == 'Moyenne'
              ? AppColors.warning
              : AppColors.success;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _urgence = level),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: isSelected
                      ? Border.all(color: color.withValues(alpha: 0.6))
                      : null,
                ),
                child: Center(
                  child: Text(
                    level,
                    style: TextStyle(
                      color: isSelected ? color : AppColors.textMuted,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ══════════════════════════════════════════════════
//  TECHNICIAN HOME
// ══════════════════════════════════════════════════
class TechnicianHome extends StatefulWidget {
  const TechnicianHome({super.key});
  @override
  State<TechnicianHome> createState() => _TechnicianHomeState();
}

class _TechnicianHomeState extends State<TechnicianHome> {
  String _searchQuery = "";
  final _currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';
  final _currentEmail = FirebaseAuth.instance.currentUser?.email ?? '';

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
  }

  Future<void> _accepterTicket(
    String ticketId,
    Map<String, dynamic> ticket,
  ) async {
    await FirebaseFirestore.instance
        .collection('tickets')
        .doc(ticketId)
        .update({
          'status': 'en_cours',
          'assignedMechanic': _currentEmail,
          'assignedMechanicUid': _currentUid,
        });
    if (mounted)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              InterventionScreen(ticketId: ticketId, ticket: ticket),
        ),
      );
  }

  Color _urgenceColor(String u) {
    if (u == 'Urgente') return AppColors.danger;
    if (u == 'Basse') return AppColors.success;
    return AppColors.warning;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Interventions"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText: "Rechercher machine, salle...",
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('tickets')
                  .where('status', whereIn: ['ouvert', 'en_cours'])
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  );

                var tickets = snapshot.data!.docs.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  String status = data['status'] ?? 'ouvert';
                  String? uid = data['assignedMechanicUid'];
                  if (status == 'en_cours' && uid != _currentUid) return false;
                  String txt =
                      "${data['machineRef']} ${data['salle']} ${data['employe']}"
                          .toLowerCase();
                  return txt.contains(_searchQuery);
                }).toList();

                if (tickets.isEmpty)
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle_outline,
                            size: 56,
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Tout est à jour !",
                          style: AppTextStyles.headline,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Aucun ticket disponible.",
                          style: AppTextStyles.body,
                        ),
                      ],
                    ),
                  );

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tickets.length,
                  itemBuilder: (context, index) {
                    var t = tickets[index].data() as Map<String, dynamic>;
                    String status = t['status'] ?? 'ouvert';
                    Color urgColor = _urgenceColor(t['urgence'] ?? 'Moyenne');

                    return FadeSlideIn(
                      delay: Duration(milliseconds: index * 60),
                      child: _TicketCard(
                        ticket: t,
                        status: status,
                        urgenceColor: urgColor,
                        onAccept: status == 'ouvert'
                            ? () => _accepterTicket(tickets[index].id, t)
                            : null,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => InterventionScreen(
                              ticketId: tickets[index].id,
                              ticket: t,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Ticket Card ──
class _TicketCard extends StatelessWidget {
  final Map<String, dynamic> ticket;
  final String status;
  final Color urgenceColor;
  final VoidCallback? onAccept;
  final VoidCallback onTap;

  const _TicketCard({
    required this.ticket,
    required this.status,
    required this.urgenceColor,
    this.onAccept,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = status == 'ouvert'
        ? AppColors.warning
        : AppColors.accent;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: urgenceColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: urgenceColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      ticket['urgence'] ?? '',
                      style: TextStyle(
                        color: urgenceColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                "${ticket['machineRef'] ?? '-'} • ${ticket['salle'] ?? '-'}",
                style: AppTextStyles.headline.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    ticket['employe'] ?? '',
                    style: AppTextStyles.body.copyWith(fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                ticket['description'] ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(fontSize: 13),
              ),
              if (onAccept != null) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: onAccept,
                    icon: const Icon(Icons.handshake_rounded, size: 16),
                    label: const Text("ACCEPTER L'INTERVENTION"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                    ),
                  ),
                ),
              ],
              if (status == 'en_cours') ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: const [
                      Icon(
                        Icons.touch_app_rounded,
                        size: 14,
                        color: AppColors.accent,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "EN COURS — Appuyez pour continuer",
                        style: TextStyle(
                          color: AppColors.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════
//  INTERVENTION SCREEN
// ══════════════════════════════════════════════════
class InterventionScreen extends StatefulWidget {
  final String ticketId;
  final Map<String, dynamic> ticket;
  const InterventionScreen({
    super.key,
    required this.ticketId,
    required this.ticket,
  });
  @override
  State<InterventionScreen> createState() => _InterventionScreenState();
}

class _InterventionScreenState extends State<InterventionScreen> {
  final _tempsController = TextEditingController();
  final _piecesController = TextEditingController();
  final _anomaliesController = TextEditingController();
  final _dateController = TextEditingController(
    text: DateTime.now().toString().substring(0, 10),
  );
  bool _isLoading = false;

  Future<void> _cloturerIntervention() async {
    if (_tempsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez entrer le temps passé"),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Clôturer l'intervention ?",
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          "Cette action est définitive. Confirmez-vous la clôture ?",
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              "Annuler",
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Confirmer"),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isLoading = true);
    final snap = await FirebaseFirestore.instance
        .collection('tickets')
        .doc(widget.ticketId)
        .get();
    final data = snap.data() ?? {};

    await FirebaseFirestore.instance
        .collection('tickets')
        .doc(widget.ticketId)
        .update({
          'status': 'terminé',
          'technician':
              data['assignedMechanic'] ??
              FirebaseAuth.instance.currentUser?.email,
          'tempsPasse': int.tryParse(_tempsController.text) ?? 0,
          'dateIntervention': _dateController.text,
          'piecesRemplacees': _piecesController.text,
          'anomalies': _anomaliesController.text,
          'closedAt': FieldValue.serverTimestamp(),
        });

    if (mounted) {
      setState(() => _isLoading = false);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Saisie Intervention")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.precision_manufacturing_rounded,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.ticket['machineRef'] ?? '-',
                        style: AppTextStyles.headline.copyWith(fontSize: 16),
                      ),
                      Text(
                        "Salle : ${widget.ticket['salle'] ?? '-'}",
                        style: AppTextStyles.body.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ...[
              TextField(
                controller: _dateController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: "Date de l'intervention",
                  prefixIcon: Icon(Icons.calendar_today_rounded),
                ),
              ),
              TextField(
                controller: _tempsController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: "Temps passé (minutes)",
                  prefixIcon: Icon(Icons.timer_rounded),
                ),
              ),
              TextField(
                controller: _piecesController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: "Pièces remplacées",
                  prefixIcon: Icon(Icons.build_rounded),
                ),
              ),
              TextField(
                controller: _anomaliesController,
                maxLines: 4,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: "Anomalies constatées",
                  alignLabelWithHint: true,
                ),
              ),
            ].map(
              (w) =>
                  Padding(padding: const EdgeInsets.only(bottom: 14), child: w),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _cloturerIntervention,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.check_circle_rounded, size: 18),
                          SizedBox(width: 10),
                          Text("Clôturer l'Intervention"),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════
//  MANAGER HOME — TABLEAU DE BORD MODERNE
// ══════════════════════════════════════════════════
class ManagerHome extends StatelessWidget {
  const ManagerHome({super.key});

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Tableau de Bord"),
            Text(
              "Maintenance Rhennouch",
              style: AppTextStyles.label.copyWith(fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_rounded),
            tooltip: "Mécaniciens",
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MechanicsListScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('tickets').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );

          var docs = snapshot.data!.docs;

          // ── KPI calculations ──
          int enAttente = docs.where((d) => _status(d) == 'ouvert').length;
          int enCours = docs.where((d) => _status(d) == 'en_cours').length;
          int termines = docs.where((d) => _status(d) == 'terminé').length;

          var closed = docs.where((d) => _status(d) == 'terminé').toList();
          double mttr = 0;
          if (closed.isNotEmpty) {
            double total = 0;
            for (var d in closed) {
              final data = d.data() as Map<String, dynamic>;
              total += (data['tempsPasse'] as num?)?.toDouble() ?? 0;
            }
            mttr = total / closed.length;
          }

          // ── Top 3 machines en panne ──
          Map<String, int> machineCount = {};
          for (var d in docs) {
            final data = d.data() as Map<String, dynamic>;
            final ref = data['machineRef']?.toString() ?? 'Inconnue';
            machineCount[ref] = (machineCount[ref] ?? 0) + 1;
          }
          var top3 = machineCount.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          top3 = top3.take(3).toList();
          final maxCount = top3.isNotEmpty ? top3.first.value.toDouble() : 1.0;

          return RefreshIndicator(
            color: AppColors.accent,
            backgroundColor: AppColors.card,
            onRefresh: () async {},
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Section KPIs ──
                  FadeSlideIn(
                    child: Text("Vue d'ensemble", style: AppTextStyles.label),
                  ),
                  const SizedBox(height: 12),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 80),
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.3,
                      children: [
                        GlowKpiCard(
                          title: "EN ATTENTE",
                          value: enAttente.toString(),
                          icon: Icons.hourglass_empty_rounded,
                          color: AppColors.warning,
                        ),
                        GlowKpiCard(
                          title: "EN COURS",
                          value: enCours.toString(),
                          icon: Icons.build_circle_rounded,
                          color: AppColors.accent,
                        ),
                        GlowKpiCard(
                          title: "TERMINÉS",
                          value: termines.toString(),
                          icon: Icons.check_circle_rounded,
                          color: AppColors.success,
                        ),
                        GlowKpiCard(
                          title: "MTTR MOYEN",
                          value: "${mttr.toStringAsFixed(0)}min",
                          icon: Icons.timer_rounded,
                          color: AppColors.purple,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Top 3 Machines en Panne ──
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 200),
                    child: Text(
                      "TOP 3 MACHINES EN PANNE",
                      style: AppTextStyles.label,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 260),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: top3.isEmpty
                          ? const Center(
                              child: Text(
                                "Aucune donnée",
                                style: TextStyle(color: AppColors.textMuted),
                              ),
                            )
                          : Column(
                              children: List.generate(top3.length, (i) {
                                final entry = top3[i];
                                final pct = entry.value / maxCount;
                                final colors = [
                                  AppColors.danger,
                                  AppColors.warning,
                                  AppColors.success,
                                ];
                                final medals = ['🥇', '🥈', '🥉'];
                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: i < top3.length - 1 ? 18 : 0,
                                  ),
                                  child: _Top3Row(
                                    rank: medals[i],
                                    machine: entry.key,
                                    count: entry.value,
                                    pct: pct,
                                    color: colors[i],
                                  ),
                                );
                              }),
                            ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Boutons Export & Historique ──
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 340),
                    child: Text("ACTIONS", style: AppTextStyles.label),
                  ),
                  const SizedBox(height: 12),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 400),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ActionButton(
                            icon: Icons.picture_as_pdf_rounded,
                            label: "Export PDF",
                            color: AppColors.danger,
                            onTap: () => _exportPdf(context, docs),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ActionButton(
                            icon: Icons.table_chart_rounded,
                            label: "Export Excel",
                            color: AppColors.success,
                            onTap: () => _exportExcel(context, docs),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 460),
                    child: SizedBox(
                      width: double.infinity,
                      child: _ActionButton(
                        icon: Icons.history_rounded,
                        label: "Voir l'Historique Complet",
                        color: AppColors.accent,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => HistoryScreen(tickets: docs),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _status(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return data['status'] ?? '';
  }

  // ── Export PDF ──
  Future<void> _exportPdf(
    BuildContext context,
    List<QueryDocumentSnapshot> docs,
  ) async {
    final pdf = pw.Document();
    final closed = docs
        .where((d) => _status(d) == 'terminé')
        .map((d) => d.data() as Map<String, dynamic>)
        .toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (ctx) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              "Rapport — Maintenance Rhennouch",
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            "Généré le : ${DateTime.now().toString().substring(0, 16)}",
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 20),
          // ignore: deprecated_member_use
          pw.Table.fromTextArray(
            headers: [
              'Machine',
              'Salle',
              'Mécanicien',
              'Date',
              'Temps (min)',
              'Pièces',
            ],
            data: closed
                .map(
                  (t) => [
                    t['machineRef'] ?? '-',
                    t['salle'] ?? '-',
                    t['technician'] ?? '-',
                    t['dateIntervention'] ?? '-',
                    (t['tempsPasse'] ?? 0).toString(),
                    t['piecesRemplacees'] ?? '-',
                  ],
                )
                .toList(),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.indigo100,
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (_) async => pdf.save());
  }

  // ── Export Excel ──
  Future<void> _exportExcel(
    BuildContext context,
    List<QueryDocumentSnapshot> docs,
  ) async {
    final excel = Excel.createExcel();
    final sheet = excel['Interventions'];

    // En-tête
    final headers = [
      'N° Ticket',
      'Machine',
      'Salle',
      'Mécanicien',
      'Date',
      'Statut',
      'Urgence',
      'Temps (min)',
      'Pièces remplacées',
      'Anomalies',
    ];
    sheet.appendRow(headers.map((h) => TextCellValue(h)).toList());

    for (var doc in docs) {
      final t = doc.data() as Map<String, dynamic>;
      sheet.appendRow([
        TextCellValue('TICK-${doc.id.substring(0, 6).toUpperCase()}'),
        TextCellValue(t['machineRef']?.toString() ?? '-'),
        TextCellValue(t['salle']?.toString() ?? '-'),
        TextCellValue(
          t['technician']?.toString() ??
              t['assignedMechanic']?.toString() ??
              '-',
        ),
        TextCellValue(t['dateIntervention']?.toString() ?? '-'),
        TextCellValue(t['status']?.toString() ?? '-'),
        TextCellValue(t['urgence']?.toString() ?? '-'),
        IntCellValue((t['tempsPasse'] as num?)?.toInt() ?? 0),
        TextCellValue(t['piecesRemplacees']?.toString() ?? '-'),
        TextCellValue(t['anomalies']?.toString() ?? '-'),
      ]);
    }

    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/maintenance_rhennouch_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final file = File(path);
    await file.writeAsBytes(excel.encode()!);

    // ignore: deprecated_member_use
    await Share.shareXFiles([
      XFile(path),
    ], text: 'Rapport Maintenance Rhennouch');
  }
}

// ── Top 3 Row Widget ──
class _Top3Row extends StatefulWidget {
  final String rank;
  final String machine;
  final int count;
  final double pct;
  final Color color;
  const _Top3Row({
    required this.rank,
    required this.machine,
    required this.count,
    required this.pct,
    required this.color,
  });
  @override
  State<_Top3Row> createState() => _Top3RowState();
}

class _Top3RowState extends State<_Top3Row>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(widget.rank, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.machine,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "${widget.count} panne${widget.count > 1 ? 's' : ''}",
                style: TextStyle(
                  color: widget.color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _anim,
          builder: (_, __) => ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: widget.pct * _anim.value,
              minHeight: 6,
              backgroundColor: widget.color.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(widget.color),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Action Button ──
class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scale = Tween<double>(
      begin: 1,
      end: 0.96,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: widget.color.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: widget.color, size: 20),
              const SizedBox(width: 10),
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.color,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════
//  MECHANICS LIST
// ══════════════════════════════════════════════════
class MechanicsListScreen extends StatelessWidget {
  const MechanicsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mécaniciens")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: 'technician')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          var mechs = snapshot.data!.docs;
          if (mechs.isEmpty)
            return Center(
              child: Text(
                "Aucun mécanicien enregistré.",
                style: AppTextStyles.body,
                textAlign: TextAlign.center,
              ),
            );

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: mechs.length,
            itemBuilder: (context, index) {
              var data = mechs[index].data() as Map<String, dynamic>;
              String email = data['email'] ?? '-';
              String uid = mechs[index].id;

              return FadeSlideIn(
                delay: Duration(milliseconds: index * 60),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.accent.withValues(alpha: 0.15),
                      child: Text(
                        email.isNotEmpty ? email[0].toUpperCase() : '?',
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      email,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      "UID : ${uid.substring(0, 8)}...",
                      style: AppTextStyles.label.copyWith(fontSize: 11),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.bar_chart_rounded,
                        color: AppColors.accent,
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MechanicStatsScreen(
                            mechanicEmail: email,
                            mechanicUid: uid,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ══════════════════════════════════════════════════
//  MECHANIC STATS
// ══════════════════════════════════════════════════
class MechanicStatsScreen extends StatelessWidget {
  final String mechanicEmail;
  final String mechanicUid;
  const MechanicStatsScreen({
    super.key,
    required this.mechanicEmail,
    required this.mechanicUid,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(mechanicEmail, overflow: TextOverflow.ellipsis),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('tickets')
            .where('assignedMechanicUid', isEqualTo: mechanicUid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );

          var tickets = snapshot.data!.docs;
          int total = tickets.length;
          int termines = tickets
              .where(
                (d) =>
                    (d.data() as Map<String, dynamic>)['status'] == 'terminé',
              )
              .length;
          int enCours = tickets
              .where(
                (d) =>
                    (d.data() as Map<String, dynamic>)['status'] == 'en_cours',
              )
              .length;
          double mttr = 0;
          var closed = tickets
              .where(
                (d) =>
                    (d.data() as Map<String, dynamic>)['status'] == 'terminé',
              )
              .toList();
          if (closed.isNotEmpty) {
            double t = 0;
            for (var d in closed) {
              final data = d.data() as Map<String, dynamic>;
              t += (data['tempsPasse'] as num?)?.toDouble() ?? 0;
            }
            mttr = t / closed.length;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeSlideIn(
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      GlowKpiCard(
                        title: "TOTAL",
                        value: total.toString(),
                        icon: Icons.receipt_long_rounded,
                        color: AppColors.accent,
                      ),
                      GlowKpiCard(
                        title: "EN COURS",
                        value: enCours.toString(),
                        icon: Icons.build_circle_rounded,
                        color: AppColors.warning,
                      ),
                      GlowKpiCard(
                        title: "TERMINÉS",
                        value: termines.toString(),
                        icon: Icons.check_circle_rounded,
                        color: AppColors.success,
                      ),
                      GlowKpiCard(
                        title: "MTTR",
                        value: "${mttr.toStringAsFixed(0)}min",
                        icon: Icons.timer_rounded,
                        color: AppColors.purple,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text("HISTORIQUE", style: AppTextStyles.label),
                const SizedBox(height: 12),
                ...List.generate(tickets.length, (i) {
                  final d = tickets[i].data() as Map<String, dynamic>;
                  final isDone = d['status'] == 'terminé';
                  return FadeSlideIn(
                    delay: Duration(milliseconds: i * 50),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color:
                                  (isDone
                                          ? AppColors.success
                                          : AppColors.accent)
                                      .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              isDone
                                  ? Icons.check_rounded
                                  : Icons.build_rounded,
                              color: isDone
                                  ? AppColors.success
                                  : AppColors.accent,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${d['machineRef'] ?? '-'} • ${d['salle'] ?? '-'}",
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  d['dateIntervention'] ?? 'Date inconnue',
                                  style: AppTextStyles.label.copyWith(
                                    fontSize: 11,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "${d['tempsPasse'] ?? 0} min",
                            style: TextStyle(
                              color: isDone
                                  ? AppColors.success
                                  : AppColors.accent,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ══════════════════════════════════════════════════
//  HISTORY SCREEN
// ══════════════════════════════════════════════════
class HistoryScreen extends StatefulWidget {
  final List<QueryDocumentSnapshot> tickets;
  const HistoryScreen({super.key, required this.tickets});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _sortColumn = "date";
  bool _isAscending = false;

  List<Map<String, dynamic>> get _sortedTickets {
    var closed = widget.tickets
        .where(
          (doc) => (doc.data() as Map<String, dynamic>)['status'] == 'terminé',
        )
        .toList();

    var list = closed.map((doc) {
      var d = doc.data() as Map<String, dynamic>;
      return {
        "numero": "TICK-${doc.id.substring(0, 6).toUpperCase()}",
        "mecanicien": d['technician']?.toString() ?? 'Non assigné',
        "machine": d['machineRef']?.toString() ?? '-',
        "date": d['dateIntervention']?.toString() ?? '-',
        "salle": d['salle']?.toString() ?? '-',
        "temps": d['tempsPasse'] ?? 0,
        "pieces": d['piecesRemplacees']?.toString() ?? '-',
        "urgence": d['urgence']?.toString() ?? '-',
      };
    }).toList();

    list.sort((a, b) {
      var va = a[_sortColumn];
      var vb = b[_sortColumn];
      if (va is num && vb is num)
        return _isAscending ? va.compareTo(vb) : vb.compareTo(va);
      return _isAscending
          ? va.toString().compareTo(vb.toString())
          : vb.toString().compareTo(va.toString());
    });

    return list;
  }

  void _sort(String col) => setState(() {
    if (_sortColumn == col)
      _isAscending = !_isAscending;
    else {
      _sortColumn = col;
      _isAscending = true;
    }
  });

  Color _urgColor(String u) {
    if (u == 'Urgente') return AppColors.danger;
    if (u == 'Basse') return AppColors.success;
    return AppColors.warning;
  }

  @override
  Widget build(BuildContext context) {
    final tickets = _sortedTickets;
    return Scaffold(
      appBar: AppBar(title: const Text("Historique des Interventions")),
      body: tickets.isEmpty
          ? Center(
              child: Text(
                "Aucune intervention terminée.",
                style: AppTextStyles.body,
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      Text(
                        "${tickets.length} interventions",
                        style: AppTextStyles.label,
                      ),
                      const Spacer(),
                      Text("Trier par :", style: AppTextStyles.label),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          AppColors.surface,
                        ),
                        dataRowColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                              ? AppColors.accent.withValues(alpha: 0.1)
                              : AppColors.card,
                        ),
                        border: TableBorder.all(
                          color: AppColors.cardBorder,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        sortColumnIndex: _getColIdx(),
                        sortAscending: _isAscending,
                        headingTextStyle: AppTextStyles.label.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        columns: [
                          DataColumn(
                            label: const Text("N°"),
                            onSort: (_, __) => _sort("numero"),
                          ),
                          DataColumn(
                            label: const Text("Machine"),
                            onSort: (_, __) => _sort("machine"),
                          ),
                          DataColumn(
                            label: const Text("Salle"),
                            onSort: (_, __) => _sort("salle"),
                          ),
                          DataColumn(
                            label: const Text("Mécanicien"),
                            onSort: (_, __) => _sort("mecanicien"),
                          ),
                          DataColumn(
                            label: const Text("Date"),
                            onSort: (_, __) => _sort("date"),
                          ),
                          DataColumn(
                            label: const Text("Temps"),
                            onSort: (_, __) => _sort("temps"),
                          ),
                          DataColumn(label: const Text("Urgence")),
                          DataColumn(label: const Text("Pièces")),
                        ],
                        rows: tickets
                            .map(
                              (row) => DataRow(
                                cells: [
                                  DataCell(
                                    Text(
                                      row["numero"],
                                      style: const TextStyle(
                                        color: AppColors.accent,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      row["machine"],
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      row["salle"],
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      row["mecanicien"],
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      row["date"],
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      "${row["temps"]} min",
                                      style: const TextStyle(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _urgColor(
                                          row["urgence"],
                                        ).withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        row["urgence"],
                                        style: TextStyle(
                                          color: _urgColor(row["urgence"]),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      row["pieces"],
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  int? _getColIdx() {
    switch (_sortColumn) {
      case "numero":
        return 0;
      case "machine":
        return 1;
      case "salle":
        return 2;
      case "mecanicien":
        return 3;
      case "date":
        return 4;
      case "temps":
        return 5;
      default:
        return null;
    }
  }
}
