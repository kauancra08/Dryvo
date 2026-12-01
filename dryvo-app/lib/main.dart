// ignore_for_file: constant_identifier_names

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const String apiUrl = 'https://dryvo-api.onrender.com';

// ============================================================
// SISTEMA DE DESIGN DRYVO (PALETA, CORES E TIPOGRAFIA)
// ============================================================

class DryvoColors {
  static const Color primaryDark = Color(0xFF0F172A);   // Slate 900
  static const Color primaryNavy = Color(0xFF1E3A5F);   // Dryvo Navy
  static const Color accentBlue  = Color(0xFF2563EB);   // Blue 600
  static const Color accentTeal  = Color(0xFF0D9488);   // Teal 600
  static const Color background  = Color(0xFFF8FAFC);   // Slate 50
  static const Color surface     = Color(0xFFFFFFFF);   // White
  static const Color surfaceSub  = Color(0xFFF1F5F9);   // Slate 100
  static const Color border      = Color(0xFFE2E8F0);   // Slate 200
  static const Color borderSub   = Color(0xFFCBD5E1);   // Slate 300
  static const Color textDark    = Color(0xFF0F172A);   // Slate 900
  static const Color textMuted   = Color(0xFF64748B);   // Slate 500
  static const Color textLight   = Color(0xFF94A3B8);   // Slate 400

  static const Color success = Color(0xFF10B981); // Emerald 500
  static const Color warning = Color(0xFFF59E0B); // Amber 500
  static const Color danger  = Color(0xFFEF4444); // Red 500
  static const Color info    = Color(0xFF3B82F6); // Blue 500
}

void main() {
  runApp(const DrywallApp());
}

class DrywallApp extends StatelessWidget {
  const DrywallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dryvo',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: DryvoColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: DryvoColors.primaryNavy,
          primary: DryvoColors.primaryNavy,
          secondary: DryvoColors.accentBlue,
          surface: DryvoColors.surface,
          error: DryvoColors.danger,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: DryvoColors.primaryNavy,
          foregroundColor: Colors.white,
          centerTitle: false,
          elevation: 0,
          titleTextStyle: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
            color: Colors.white,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: DryvoColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: DryvoColors.border, width: 1),
          ),
          margin: EdgeInsets.zero,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: DryvoColors.surface,
          labelStyle: const TextStyle(color: DryvoColors.textMuted, fontSize: 14),
          prefixIconColor: DryvoColors.primaryNavy,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: DryvoColors.border, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: DryvoColors.border, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: DryvoColors.accentBlue, width: 1.8),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: DryvoColors.danger, width: 1),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: DryvoColors.primaryNavy,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool checking = true;
  String? savedToken;

  @override
  void initState() {
    super.initState();
    _checkSavedSession();
  }

  Future<void> _checkSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null && token.isNotEmpty) {
        setState(() {
          savedToken = token;
          checking = false;
        });
        return;
      }
    } catch (_) {}
    setState(() => checking = false);
  }

  @override
  Widget build(BuildContext context) {
    if (checking) {
      return const Scaffold(
        backgroundColor: DryvoColors.primaryNavy,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
              ),
              SizedBox(height: 16),
              Text(
                'DRYVO',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (savedToken != null) {
      return HomePage(token: savedToken!);
    }
    return const LoginPage();
  }
}

// ============================================================
// LOGIN & REGISTRO DE USUÁRIOS
// ============================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController(
    text: 'kauan.cliente.teste@example.com',
  );
  final passwordController = TextEditingController(
    text: '12345678',
  );

  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage('Preencha o e-mail e a senha.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('$apiUrl/auth/login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        final token = data['token'];

        if (token == null || token.toString().isEmpty) {
          showMessage('Login realizado, mas o token não foi recebido.');
          return;
        }

        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', token.toString());
        } catch (_) {}

        if (!mounted) return;

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => HomePage(
              token: token.toString(),
            ),
          ),
        );
      } else {
        showMessage(
          _extractErrorMessage(
            response,
            fallback: 'E-mail ou senha inválidos.',
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Não foi possível conectar ao servidor. '
        'Verifique se o backend Spring Boot está ativo.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DryvoColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 420,
              ),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: DryvoColors.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Logotipo / Badge DRYVO
                      Center(
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [DryvoColors.primaryNavy, DryvoColors.accentBlue],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: DryvoColors.primaryNavy.withValues(alpha: 0.18),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.home_work_rounded,
                            size: 36,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Dryvo',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: DryvoColors.primaryDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Orçamentos e gestão para sua obra',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: DryvoColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 32),
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _inputDecoration(
                          label: 'E-mail',
                          icon: Icons.email_outlined,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        onSubmitted: (_) => login(),
                        decoration: _inputDecoration(
                          label: 'Senha',
                          icon: Icons.lock_outline,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: DryvoColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: isLoading ? null : login,
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Entrar'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () async {
                          final registeredEmail = await showDialog<String>(
                            context: context,
                            builder: (_) => const RegisterDialog(),
                          );
                          if (registeredEmail != null && registeredEmail.isNotEmpty) {
                            setState(() {
                              emailController.text = registeredEmail;
                            });
                            showMessage('Conta criada com sucesso! Digite sua senha para entrar.');
                          }
                        },
                        child: const Text('Criar uma conta'),
                      ),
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
}

class RegisterDialog extends StatefulWidget {
  const RegisterDialog({super.key});

  @override
  State<RegisterDialog> createState() => _RegisterDialogState();
}

class _RegisterDialogState extends State<RegisterDialog> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscure = true;
  bool obscureConfirm = true;
  bool loading = false;
  String? errorMessage;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    final normalizedEmail = emailController.text.trim().toLowerCase();

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final response = await http.post(
        Uri.parse('$apiUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': nameController.text.trim(),
          'email': normalizedEmail,
          'phone': _nullable(phoneController.text),
          'password': passwordController.text,
          'passwordConfirmation': confirmPasswordController.text,
        }),
      );

      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        Navigator.pop(context, normalizedEmail);
      } else if (response.statusCode == 409) {
        setState(() {
          errorMessage = 'O e-mail "$normalizedEmail" já está cadastrado. Escolha outro endereço ou faça login.';
        });
      } else {
        setState(() {
          errorMessage = _extractErrorMessage(
            response,
            fallback: 'Não foi possível cadastrar a conta.',
          );
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          errorMessage = 'Erro de conexão com o servidor. Verifique o backend.';
        });
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Row(
        children: [
          Icon(Icons.person_add_rounded, color: DryvoColors.primaryNavy),
          SizedBox(width: 10),
          Text(
            'Criar conta no Dryvo',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: DryvoColors.danger.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: DryvoColors.danger.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.error_outline, color: DryvoColors.danger, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(color: DryvoColors.danger, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: nameController,
                  decoration: _inputDecoration(label: 'Nome completo *', icon: Icons.badge_outlined),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Informe seu nome completo.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDecoration(
                    label: 'E-mail *',
                    icon: Icons.email_outlined,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Informe seu e-mail.';
                    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                    if (!emailRegex.hasMatch(v.trim())) return 'Informe um e-mail válido.';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration(label: 'Telefone / WhatsApp', icon: Icons.phone_outlined),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passwordController,
                  obscureText: obscure,
                  decoration: _inputDecoration(
                    label: 'Senha * (mínimo 8 caracteres)',
                    icon: Icons.lock_outline,
                    suffixIcon: IconButton(
                      icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => obscure = !obscure),
                    ),
                  ),
                  validator: (v) => v == null || v.length < 8 ? 'A senha deve ter no mínimo 8 caracteres.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmPasswordController,
                  obscureText: obscureConfirm,
                  decoration: _inputDecoration(
                    label: 'Confirmação de senha *',
                    icon: Icons.lock_reset_outlined,
                    suffixIcon: IconButton(
                      icon: Icon(obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => obscureConfirm = !obscureConfirm),
                    ),
                  ),
                  validator: (v) {
                    if (v != passwordController.text) return 'As senhas não coincidem.';
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: loading ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: loading ? null : submit,
          child: loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : const Text('Cadastrar'),
        ),
      ],
    );
  }
}

// ============================================================
// HOME & NAVEGAÇÃO PRINCIPAL
// ============================================================

class HomePage extends StatefulWidget {
  final String token;

  const HomePage({
    super.key,
    required this.token,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  int refreshKey = 0;

  final titles = const [
    'Dashboard',
    'Clientes',
    'Materiais',
    'Orçamentos',
  ];

  void goTo(int index) {
    setState(() {
      selectedIndex = index;
      if (index == 0) {
        refreshKey++;
      }
    });
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (_) => false,
    );
  }

  Future<void> switchProfile(String newToken) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', newToken);
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => HomePage(token: newToken),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'DRYVO',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(titles[selectedIndex]),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Meu Perfil & Gestão',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProfilePage(
                    token: widget.token,
                    onLogout: logout,
                    onSwitchProfile: switchProfile,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.manage_accounts_rounded),
          ),
          IconButton(
            tooltip: 'Sair da conta',
            onPressed: logout,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: [
          DashboardPage(
            key: ValueKey(refreshKey),
            token: widget.token,
            onNavigate: goTo,
          ),
          ClientsPage(
            token: widget.token,
          ),
          MaterialsPage(
            token: widget.token,
          ),
          QuotesPage(
            token: widget.token,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: goTo,
        backgroundColor: DryvoColors.surface,
        indicatorColor: DryvoColors.primaryNavy.withValues(alpha: 0.12),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded, color: DryvoColors.primaryNavy),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_alt_outlined),
            selectedIcon: Icon(Icons.people_alt_rounded, color: DryvoColors.primaryNavy),
            label: 'Clientes',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2_rounded, color: DryvoColors.primaryNavy),
            label: 'Materiais',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description_rounded, color: DryvoColors.primaryNavy),
            label: 'Orçamentos',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// DASHBOARD
// ============================================================

class DashboardPage extends StatefulWidget {
  final String token;
  final void Function(int index) onNavigate;

  const DashboardPage({
    super.key,
    required this.token,
    required this.onNavigate,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _refreshKey = 0;

  Future<void> _refresh() async {
    setState(() {
      _refreshKey++;
    });
    await Future.delayed(const Duration(milliseconds: 600));
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(22),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1200,
            ),
            child: Column(
              key: ValueKey(_refreshKey),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DashboardHeader(token: widget.token),
                const SizedBox(height: 24),
                _LiveDashboardFinance(token: widget.token),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 850) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: _RevenueCard(token: widget.token),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: _QuickActionsCard(
                              onNewQuote: () => widget.onNavigate(3),
                              onNewClient: () => widget.onNavigate(1),
                              onNewMaterial: () => widget.onNavigate(2),
                              onFinance: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => FinancePage(token: widget.token),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        _RevenueCard(token: widget.token),
                        const SizedBox(height: 20),
                        _QuickActionsCard(
                          onNewQuote: () => widget.onNavigate(3),
                          onNewClient: () => widget.onNavigate(1),
                          onNewMaterial: () => widget.onNavigate(2),
                          onFinance: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => FinancePage(token: widget.token),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Orçamentos recentes',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: DryvoColors.textDark,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => widget.onNavigate(3),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: const Text('Ver todos'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _LiveRecentQuotes(token: widget.token),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatefulWidget {
  final String token;
  const _DashboardHeader({required this.token});

  @override
  State<_DashboardHeader> createState() => _DashboardHeaderState();
}

class _DashboardHeaderState extends State<_DashboardHeader> {
  String userName = '';

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$apiUrl/users/me'),
        headers: _authHeaders(widget.token),
      );
      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final fullName = data['name']?.toString() ?? '';
        final firstName = fullName.trim().split(' ').first;
        if (firstName.isNotEmpty) {
          setState(() => userName = firstName);
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final greeting = userName.isNotEmpty ? 'Olá, $userName 👋' : 'Olá 👋';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: DryvoColors.textDark,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Painel de controle e faturamento da sua operação',
                style: TextStyle(
                  fontSize: 13,
                  color: DryvoColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: DryvoColors.primaryNavy.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.shield_outlined, size: 14, color: DryvoColors.primaryNavy),
              const SizedBox(width: 4),
              Text(
                'Sessão Segura',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: DryvoColors.primaryNavy.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LiveDashboardFinance extends StatefulWidget {
  final String token;
  const _LiveDashboardFinance({required this.token});

  @override
  State<_LiveDashboardFinance> createState() => _LiveDashboardFinanceState();
}

class _LiveDashboardFinanceState extends State<_LiveDashboardFinance> {
  Map<String, dynamic>? summary;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final now = DateTime.now();
      final response = await http.get(
        Uri.parse('$apiUrl/finance/summary?year=${now.year}&month=${now.month}'),
        headers: _authHeaders(widget.token),
      );
      if (!mounted) return;
      if (response.statusCode == 200) {
        setState(() => summary = Map<String, dynamic>.from(jsonDecode(response.body) as Map));
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  double v(String key) => parseNumber('${summary?[key] ?? 0}');

  @override
  Widget build(BuildContext context) {
    final cards = [
      _FinanceCard(
        title: 'Faturamento',
        value: money(v('grossRevenue')),
        icon: Icons.trending_up_rounded,
        iconColor: DryvoColors.success,
        subtitle: 'Orçamentos realizados',
      ),
      _FinanceCard(
        title: 'Custos',
        value: money(v('totalCosts')),
        icon: Icons.shopping_bag_outlined,
        iconColor: DryvoColors.warning,
        subtitle: 'Materiais e despesas',
      ),
      _FinanceCard(
        title: 'Lucro líquido',
        value: money(v('netProfit')),
        icon: Icons.account_balance_wallet_rounded,
        iconColor: DryvoColors.accentBlue,
        subtitle: 'Mão de obra líquida',
      ),
      _FinanceCard(
        title: 'Orçamentos',
        value: '${summary?['quoteCount'] ?? 0}',
        icon: Icons.assignment_turned_in_outlined,
        iconColor: DryvoColors.accentTeal,
        subtitle: 'Aprovados este mês',
      ),
    ];

    if (loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= 800) {
        return Row(
          children: [
            for (int i = 0; i < cards.length; i++) ...[
              Expanded(child: cards[i]),
              if (i < cards.length - 1) const SizedBox(width: 14),
            ],
          ],
        );
      }
      return Column(
        children: [
          Row(children: [Expanded(child: cards[0]), const SizedBox(width: 12), Expanded(child: cards[1])]),
          const SizedBox(height: 12),
          Row(children: [Expanded(child: cards[2]), const SizedBox(width: 12), Expanded(child: cards[3])]),
        ],
      );
    });
  }
}

class _FinanceCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final String subtitle;

  const _FinanceCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: DryvoColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: DryvoColors.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: DryvoColors.textDark,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: DryvoColors.textLight,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RevenueCard extends StatefulWidget {
  final String token;

  const _RevenueCard({required this.token});

  @override
  State<_RevenueCard> createState() => _RevenueCardState();
}

class _RevenueCardState extends State<_RevenueCard> {
  List<Map<String, dynamic>> history = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      final response = await http.get(
        Uri.parse('$apiUrl/finance/history?months=6'),
        headers: _authHeaders(widget.token),
      );
      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        setState(() {
          history = data
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList();
        });
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Card(
        child: SizedBox(
          height: 280,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (history.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Lucro líquido',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: DryvoColors.textDark),
              ),
              SizedBox(height: 4),
              Text('Histórico dos últimos meses', style: TextStyle(color: DryvoColors.textMuted, fontSize: 13)),
              SizedBox(height: 20),
              _EmptyState(
                icon: Icons.bar_chart_rounded,
                title: 'Sem movimentações ainda',
                description: 'Aprove orçamentos para compor o histórico de lucro.',
              ),
            ],
          ),
        ),
      );
    }

    final values = history.map((item) => parseNumber('${item['netProfit'] ?? 0}')).toList();
    final maxAbs = values.map((value) => value.abs()).fold<double>(0, (a, b) => b > a ? b : a);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'Evolução do Lucro Líquido',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: DryvoColors.textDark,
                  ),
                ),
                Icon(Icons.show_chart_rounded, color: DryvoColors.accentBlue, size: 20),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Desempenho financeiro dos últimos 6 meses',
              style: TextStyle(color: DryvoColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 190,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: history.map((item) {
                  final value = parseNumber('${item['netProfit'] ?? 0}');
                  final factor = maxAbs <= 0 ? 0.0 : (value.abs() / maxAbs).clamp(0.08, 1.0);
                  final month = '${item['month'] ?? ''}/${item['year'] ?? ''}';

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            money(value),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: DryvoColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: factor,
                                child: Container(
                                  width: 32,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: value >= 0
                                          ? [DryvoColors.accentBlue, DryvoColors.primaryNavy]
                                          : [DryvoColors.danger, Colors.red.shade900],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            month,
                            style: const TextStyle(
                              fontSize: 11,
                              color: DryvoColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsCard extends StatelessWidget {
  final VoidCallback onNewQuote;
  final VoidCallback onNewClient;
  final VoidCallback onNewMaterial;
  final VoidCallback onFinance;

  const _QuickActionsCard({
    required this.onNewQuote,
    required this.onNewClient,
    required this.onNewMaterial,
    required this.onFinance,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ações rápidas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: DryvoColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            _QuickActionTile(
              icon: Icons.add_circle_outline_rounded,
              color: DryvoColors.primaryNavy,
              title: 'Novo orçamento',
              subtitle: 'Crie e envie orçamentos',
              onTap: onNewQuote,
            ),
            _QuickActionTile(
              icon: Icons.person_add_alt_1_outlined,
              color: DryvoColors.accentBlue,
              title: 'Novo cliente',
              subtitle: 'Cadastre contatos de obras',
              onTap: onNewClient,
            ),
            _QuickActionTile(
              icon: Icons.inventory_2_outlined,
              color: DryvoColors.accentTeal,
              title: 'Novo material',
              subtitle: 'Atualize tabela de preços',
              onTap: onNewMaterial,
            ),
            _QuickActionTile(
              icon: Icons.account_balance_outlined,
              color: Colors.purple.shade700,
              title: 'Painel financeiro',
              subtitle: 'Despesas e faturamento',
              onTap: onFinance,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: DryvoColors.surfaceSub,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: DryvoColors.border, width: 0.8),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: DryvoColors.textDark,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: DryvoColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: DryvoColors.textLight,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveRecentQuotes extends StatefulWidget {
  final String token;

  const _LiveRecentQuotes({required this.token});

  @override
  State<_LiveRecentQuotes> createState() => _LiveRecentQuotesState();
}

class _LiveRecentQuotesState extends State<_LiveRecentQuotes> {
  List<QuoteModel> quotes = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final response = await http.get(
        Uri.parse('$apiUrl/quotes'),
        headers: _authHeaders(widget.token),
      );
      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        setState(() {
          quotes = data
              .map((item) => QuoteModel.fromJson(item as Map<String, dynamic>))
              .toList();
        });
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> openQuote(QuoteModel quote) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuoteDetailsPage(
          token: widget.token,
          quote: quote,
          displayName: quoteDisplayName(quote, quotes),
        ),
      ),
    );
    if (mounted) await load();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (quotes.isEmpty) {
      return const _EmptyState(
        icon: Icons.description_outlined,
        title: 'Nenhum orçamento cadastrado',
        description: 'Os orçamentos gerados aparecerão listados aqui.',
      );
    }

    final recent = quotes.take(5).toList();
    return Column(
      children: recent
          .map((quote) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _QuoteCard(
                  quote: quote,
                  allQuotes: quotes,
                  onTap: () => openQuote(quote),
                ),
              ))
          .toList(),
    );
  }
}

// ============================================================
// GESTÃO DE USUÁRIOS E PERFIL (TROCA DE CONTA & EDIÇÃO)
// ============================================================

class ProfilePage extends StatefulWidget {
  final String token;
  final VoidCallback onLogout;
  final ValueChanged<String> onSwitchProfile;

  const ProfilePage({
    super.key,
    required this.token,
    required this.onLogout,
    required this.onSwitchProfile,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserProfile? user;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final response = await http.get(
        Uri.parse('$apiUrl/users/me'),
        headers: _authHeaders(widget.token),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          user = UserProfile.fromJson(data as Map<String, dynamic>);
        });
      } else {
        setState(() {
          error = _extractErrorMessage(
            response,
            fallback: 'Não foi possível carregar os dados do seu perfil.',
          );
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        error = 'Erro de conexão com o servidor.';
      });
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> editProfile() async {
    if (user == null) return;

    final updated = await showDialog<UserProfile>(
      context: context,
      builder: (_) => _EditProfileDialog(
        token: widget.token,
        currentUser: user!,
      ),
    );

    if (updated != null && mounted) {
      setState(() {
        user = updated;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perfil atualizado com sucesso!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> showSwitchAccountModal() async {
    final newToken = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _SwitchAccountSheet(
        currentEmail: user?.email ?? '',
      ),
    );

    if (newToken != null && newToken.isNotEmpty && mounted) {
      widget.onSwitchProfile(newToken);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestão de Usuário'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? _ErrorState(message: error!, onRetry: loadUser)
              : ListView(
                  padding: const EdgeInsets.all(22),
                  children: [
                    // Card Principal de Conta Ativa
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 46,
                              backgroundColor: DryvoColors.primaryNavy,
                              child: Text(
                                user?.name.isNotEmpty == true
                                    ? user!.name[0].toUpperCase()
                                    : 'D',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              user?.name ?? 'Usuário Dryvo',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: DryvoColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: DryvoColors.success.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                user?.email ?? '',
                                style: const TextStyle(
                                  color: DryvoColors.success,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Divider(height: 1),
                            const SizedBox(height: 16),
                            _ProfileInfoRow(
                              icon: Icons.phone_outlined,
                              label: 'Telefone',
                              value: user?.phone != null && user!.phone!.isNotEmpty
                                  ? user!.phone!
                                  : 'Não informado',
                            ),
                            const SizedBox(height: 10),
                            _ProfileInfoRow(
                              icon: Icons.perm_identity_rounded,
                              label: 'Identificador (ID)',
                              value: '#${user?.id ?? 0}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Ações de Gestão
                    const Text(
                      'Ações da Conta',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: DryvoColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: DryvoColors.primaryNavy.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.edit_outlined, color: DryvoColors.primaryNavy),
                            ),
                            title: const Text('Editar meus dados', style: TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: const Text('Atualize nome, e-mail e telefone'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: editProfile,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: DryvoColors.accentBlue.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.switch_account_rounded, color: DryvoColors.accentBlue),
                            ),
                            title: const Text('Trocar de perfil / conta', style: TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: const Text('Acesse outra conta autenticada'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: showSwitchAccountModal,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: DryvoColors.danger.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.logout_rounded, color: DryvoColors.danger),
                            ),
                            title: const Text('Sair desta conta', style: TextStyle(fontWeight: FontWeight.bold, color: DryvoColors.danger)),
                            subtitle: const Text('Encerra a sessão com segurança'),
                            onTap: widget.onLogout,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: DryvoColors.textMuted),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: const TextStyle(color: DryvoColors.textMuted, fontSize: 13),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final String token;
  final UserProfile currentUser;

  const _EditProfileDialog({
    required this.token,
    required this.currentUser,
  });

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController phoneController;

  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.currentUser.name);
    emailController = TextEditingController(text: widget.currentUser.email);
    phoneController = TextEditingController(text: widget.currentUser.phone ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;

    final normalizedEmail = emailController.text.trim().toLowerCase();

    setState(() {
      saving = true;
      error = null;
    });

    try {
      final response = await http.put(
        Uri.parse('$apiUrl/users/me'),
        headers: {
          ..._authHeaders(widget.token),
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': nameController.text.trim(),
          'email': normalizedEmail,
          'phone': _nullable(phoneController.text),
        }),
      );

      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        final updatedUser = UserProfile.fromJson(data as Map<String, dynamic>);
        Navigator.pop(context, updatedUser);
      } else if (response.statusCode == 409) {
        setState(() {
          error = 'O e-mail "$normalizedEmail" já está sendo utilizado por outro usuário no sistema.';
        });
      } else {
        setState(() {
          error = _extractErrorMessage(
            response,
            fallback: 'Não foi possível atualizar o perfil.',
          );
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error = 'Erro de conexão com o servidor.';
        });
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text('Editar dados do perfil'),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (error != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: DryvoColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    error!,
                    style: const TextStyle(color: DryvoColors.danger, fontSize: 12),
                  ),
                ),
              ],
              TextFormField(
                controller: nameController,
                decoration: _inputDecoration(label: 'Nome completo *', icon: Icons.person_outline),
                validator: (v) => v == null || v.trim().isEmpty ? 'Informe o nome.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration(label: 'E-mail *', icon: Icons.email_outlined),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Informe o e-mail.';
                  final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                  if (!emailRegex.hasMatch(v.trim())) return 'Informe um e-mail válido.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: _inputDecoration(label: 'Telefone', icon: Icons.phone_outlined),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: saving ? null : save,
          child: saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Salvar alterações'),
        ),
      ],
    );
  }
}

class _SwitchAccountSheet extends StatefulWidget {
  final String currentEmail;

  const _SwitchAccountSheet({required this.currentEmail});

  @override
  State<_SwitchAccountSheet> createState() => _SwitchAccountSheetState();
}

class _SwitchAccountSheetState extends State<_SwitchAccountSheet> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool obscure = true;
  bool loading = false;
  String? error;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> authenticateAndSwitch() async {
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => error = 'Preencha o e-mail e a senha da nova conta.');
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final response = await http.post(
        Uri.parse('$apiUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        final token = data['token']?.toString();

        if (token == null || token.isEmpty) {
          setState(() => error = 'Falha ao autenticar o novo usuário.');
          return;
        }

        Navigator.pop(context, token);
      } else {
        setState(() {
          error = 'E-mail ou senha inválidos para o perfil selecionado.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Erro ao conectar ao servidor de autenticação.');
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: const [
              Icon(Icons.switch_account_rounded, color: DryvoColors.primaryNavy),
              SizedBox(width: 10),
              Text(
                'Trocar de Perfil',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Sua sessão atual em "${widget.currentEmail}" será encerrada de forma segura e a nova conta será autenticada.',
            style: const TextStyle(color: DryvoColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 18),
          if (error != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: DryvoColors.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(error!, style: const TextStyle(color: DryvoColors.danger, fontSize: 12)),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _inputDecoration(
              label: 'E-mail da outra conta',
              icon: Icons.email_outlined,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: passwordController,
            obscureText: obscure,
            decoration: _inputDecoration(
              label: 'Senha da conta',
              icon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => obscure = !obscure),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: loading ? null : authenticateAndSwitch,
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Autenticar e Trocar de Perfil'),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// FINANCEIRO
// ============================================================

class FinancePage extends StatefulWidget {
  final String token;

  const FinancePage({super.key, required this.token});

  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  Map<String, dynamic>? summary;
  List<Map<String, dynamic>> history = [];
  List<Map<String, dynamic>> expenses = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadFinance();
  }

  Future<void> loadFinance() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final y = selectedMonth.year;
      final m = selectedMonth.month;
      final responses = await Future.wait([
        http.get(Uri.parse('$apiUrl/finance/summary?year=$y&month=$m'), headers: _authHeaders(widget.token)),
        http.get(Uri.parse('$apiUrl/finance/history?months=6'), headers: _authHeaders(widget.token)),
        http.get(Uri.parse('$apiUrl/finance/expenses?year=$y&month=$m'), headers: _authHeaders(widget.token)),
      ]);

      if (!mounted) return;
      for (final response in responses) {
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw Exception(_extractErrorMessage(response, fallback: 'Não foi possível carregar o financeiro.'));
        }
      }

      final summaryData = jsonDecode(responses[0].body);
      final historyData = jsonDecode(responses[1].body);
      final expensesData = jsonDecode(responses[2].body);

      setState(() {
        summary = Map<String, dynamic>.from(summaryData as Map);
        history = (historyData as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
        expenses = (expensesData as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  double value(String key) => parseNumber('${summary?[key] ?? 0}');

  String get monthLabel {
    const months = [
      'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
      'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
    ];
    return '${months[selectedMonth.month - 1]} ${selectedMonth.year}';
  }

  Future<void> addExpense() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _ExpenseDialog(
        token: widget.token,
        initialDate: selectedMonth,
      ),
    );
    if (result == true && mounted) await loadFinance();
  }

  Future<void> deleteExpense(Map<String, dynamic> expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir despesa?'),
        content: Text('A despesa "${expense['description']}" será removida do financeiro.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: DryvoColors.danger),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final response = await http.delete(
      Uri.parse('$apiUrl/finance/expenses/${expense['id']}'),
      headers: _authHeaders(widget.token),
    );
    if (!mounted) return;
    if (response.statusCode == 204) {
      await loadFinance();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_extractErrorMessage(response, fallback: 'Não foi possível excluir a despesa.'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel Financeiro'),
        actions: [
          IconButton(onPressed: isLoading ? null : loadFinance, tooltip: 'Atualizar', icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_finance',
        onPressed: isLoading ? null : addExpense,
        backgroundColor: DryvoColors.primaryNavy,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nova despesa'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? _ErrorState(message: error!, onRetry: loadFinance)
              : RefreshIndicator(
                  onRefresh: loadFinance,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    children: [
                      // Seletor de Mês
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  setState(() => selectedMonth = DateTime(selectedMonth.year, selectedMonth.month - 1));
                                  loadFinance();
                                },
                                icon: const Icon(Icons.chevron_left_rounded),
                              ),
                              Expanded(
                                child: Text(
                                  monthLabel,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() => selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + 1));
                                  loadFinance();
                                },
                                icon: const Icon(Icons.chevron_right_rounded),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _FinanceMetricGrid(
                        grossRevenue: value('grossRevenue'),
                        totalCosts: value('totalCosts'),
                        grossProfit: value('grossProfit'),
                        expenses: value('expenses'),
                        netProfit: value('netProfit'),
                        quoteCount: int.tryParse('${summary?['quoteCount'] ?? 0}') ?? 0,
                      ),
                      const SizedBox(height: 24),
                      const Text('Composição dos Custos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      _FinanceBreakdownRow('Materiais aplicados', value('materialCosts'), Colors.deepOrange),
                      _FinanceBreakdownRow('Mão de obra contratada', value('laborCosts'), Colors.teal),
                      _FinanceBreakdownRow('Outros custos (frete, etc.)', value('quoteOtherCosts'), Colors.purple),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          const Expanded(
                            child: Text('Despesas Operacionais', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                          Text('${expenses.length} lançada(s)', style: const TextStyle(color: DryvoColors.textMuted, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (expenses.isEmpty)
                        const _EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'Nenhuma despesa lançada',
                          description: 'Cadastre despesas para descontar do faturamento no cálculo do lucro.',
                        )
                      else
                        ...expenses.map((expense) => Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: DryvoColors.danger.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.receipt_long_outlined, color: DryvoColors.danger),
                                ),
                                title: Text(
                                  expense['description']?.toString() ?? '',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text('${expense['category'] ?? 'Geral'} • ${expense['date'] ?? ''}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      money(parseNumber('${expense['amount'] ?? 0}')),
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                    IconButton(
                                      onPressed: () => deleteExpense(expense),
                                      icon: const Icon(Icons.delete_outline, size: 20),
                                      tooltip: 'Excluir',
                                    ),
                                  ],
                                ),
                              ),
                            )),
                    ],
                  ),
                ),
    );
  }
}

class _FinanceMetricGrid extends StatelessWidget {
  final double grossRevenue, totalCosts, grossProfit, expenses, netProfit;
  final int quoteCount;

  const _FinanceMetricGrid({
    required this.grossRevenue,
    required this.totalCosts,
    required this.grossProfit,
    required this.expenses,
    required this.netProfit,
    required this.quoteCount,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Faturamento Bruto', grossRevenue, Icons.trending_up_rounded, DryvoColors.success),
      ('Custos Totais', totalCosts, Icons.shopping_bag_outlined, DryvoColors.warning),
      ('Lucro Bruto', grossProfit, Icons.account_balance_wallet_outlined, DryvoColors.accentBlue),
      ('Despesas Extras', expenses, Icons.receipt_long_outlined, DryvoColors.danger),
      ('Lucro Líquido Real', netProfit, Icons.savings_outlined, DryvoColors.accentTeal),
    ];

    return Column(
      children: [
        Row(children: [Expanded(child: _FinanceValueCard(items[0])), const SizedBox(width: 12), Expanded(child: _FinanceValueCard(items[1]))]),
        const SizedBox(height: 12),
        Row(children: [Expanded(child: _FinanceValueCard(items[2])), const SizedBox(width: 12), Expanded(child: _FinanceValueCard(items[3]))]),
        const SizedBox(height: 12),
        _FinanceValueCard(items[4], fullWidth: true),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Text('$quoteCount orçamento(s) realizado(s) no mês selecionado', style: const TextStyle(color: DryvoColors.textMuted, fontSize: 12)),
        ),
      ],
    );
  }
}

class _FinanceValueCard extends StatelessWidget {
  final (String, double, IconData, Color) data;
  final bool fullWidth;
  const _FinanceValueCard(this.data, {this.fullWidth = false});

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: data.$4.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(data.$3, color: data.$4, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data.$1, style: const TextStyle(color: DryvoColors.textMuted, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(money(data.$2), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: DryvoColors.textDark)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _FinanceBreakdownRow extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _FinanceBreakdownRow(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          title: Text(label, style: const TextStyle(fontSize: 14)),
          trailing: Text(money(value), style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      );
}

class _ExpenseDialog extends StatefulWidget {
  final String token;
  final DateTime initialDate;

  const _ExpenseDialog({required this.token, required this.initialDate});

  @override
  State<_ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends State<_ExpenseDialog> {
  final formKey = GlobalKey<FormState>();
  final description = TextEditingController();
  final category = TextEditingController();
  final amount = TextEditingController();
  final notes = TextEditingController();
  late DateTime date;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    date = DateTime(widget.initialDate.year, widget.initialDate.month, DateTime.now().day.clamp(1, 28));
  }

  @override
  void dispose() {
    description.dispose();
    category.dispose();
    amount.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);
    final dateText = '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    try {
      final response = await http.post(
        Uri.parse('$apiUrl/finance/expenses'),
        headers: {..._authHeaders(widget.token), 'Content-Type': 'application/json'},
        body: jsonEncode({
          'description': description.text.trim(),
          'category': category.text.trim(),
          'amount': parseNumber(amount.text),
          'date': dateText,
          'notes': notes.text.trim(),
        }),
      );
      if (!mounted) return;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_extractErrorMessage(response, fallback: 'Não foi possível cadastrar a despesa.'))),
        );
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro de conexão com o servidor.')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Nova despesa'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: description,
                  decoration: _inputDecoration(label: 'Descrição *', icon: Icons.description_outlined),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Informe a descrição.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: category,
                  decoration: _inputDecoration(label: 'Categoria', icon: Icons.category_outlined),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: _inputDecoration(label: 'Valor (R\$) *', icon: Icons.attach_money),
                  validator: (v) => parseNumber(v ?? '0') <= 0 ? 'Informe um valor válido maior que zero.' : null,
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_outlined, color: DryvoColors.primaryNavy),
                  title: Text('Data: ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}'),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => date = picked);
                  },
                ),
                TextFormField(
                  controller: notes,
                  maxLines: 2,
                  decoration: _inputDecoration(label: 'Observações adicionais', icon: Icons.notes_outlined),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: saving ? null : () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: saving ? null : save,
            child: saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Salvar Despesa'),
          ),
        ],
      );
}

// ============================================================
// CLIENTES
// ============================================================

class ClientsPage extends StatefulWidget {
  final String token;

  const ClientsPage({super.key, required this.token});

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  List<ClientModel> clients = [];
  bool isLoading = true;
  String? error;
  String search = '';

  @override
  void initState() {
    super.initState();
    loadClients();
  }

  Future<void> loadClients() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final response = await http.get(
        Uri.parse('$apiUrl/clients'),
        headers: _authHeaders(widget.token),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          clients = (data as List)
              .map((item) => ClientModel.fromJson(item as Map<String, dynamic>))
              .toList();
        });
      } else {
        setState(() {
          error = _extractErrorMessage(response, fallback: 'Não foi possível carregar os clientes.');
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => error = 'Erro de conexão com o servidor.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> createClient() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ClientFormPage(token: widget.token),
      ),
    );

    if (created == true) {
      await loadClients();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = clients.where((client) {
      final value = search.toLowerCase();
      return client.name.toLowerCase().contains(value) ||
          (client.phone ?? '').toLowerCase().contains(value) ||
          (client.email ?? '').toLowerCase().contains(value);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_clients',
        onPressed: createClient,
        backgroundColor: DryvoColors.primaryNavy,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Novo cliente'),
      ),
      body: RefreshIndicator(
        onRefresh: loadClients,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? ListView(children: [_ErrorState(message: error!, onRetry: loadClients)])
                : ListView(
                    padding: const EdgeInsets.all(22),
                    children: [
                      TextField(
                        onChanged: (value) => setState(() => search = value),
                        decoration: _inputDecoration(
                          label: 'Buscar cliente por nome, telefone ou e-mail',
                          icon: Icons.search,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (filtered.isEmpty)
                        const _EmptyState(
                          icon: Icons.people_alt_outlined,
                          title: 'Nenhum cliente encontrado',
                          description: 'Cadastre seus clientes para associá-los aos orçamentos.',
                        )
                      else
                        ...filtered.map(
                          (client) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _ClientCard(
                              client: client,
                              onTap: () async {
                                final changed = await Navigator.of(context).push<bool>(
                                  MaterialPageRoute(
                                    builder: (_) => ClientDetailsPage(
                                      token: widget.token,
                                      client: client,
                                    ),
                                  ),
                                );
                                if (changed == true && mounted) await loadClients();
                              },
                            ),
                          ),
                        ),
                      const SizedBox(height: 100),
                    ],
                  ),
      ),
    );
  }
}

class _ClientCard extends StatelessWidget {
  final ClientModel client;
  final VoidCallback onTap;

  const _ClientCard({required this.client, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: DryvoColors.primaryNavy.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.person_outline, color: DryvoColors.primaryNavy),
        ),
        title: Text(client.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(
          client.phone ?? client.email ?? client.city ?? 'Sem contato registrado',
          style: const TextStyle(color: DryvoColors.textMuted, fontSize: 13),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: DryvoColors.textLight),
      ),
    );
  }
}

class ClientFormPage extends StatefulWidget {
  final String token;
  final bool returnClient;
  final ClientModel? editingClient;

  const ClientFormPage({
    super.key,
    required this.token,
    this.returnClient = false,
    this.editingClient,
  });

  @override
  State<ClientFormPage> createState() => _ClientFormPageState();
}

class _ClientFormPageState extends State<ClientFormPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final documentController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final zipCodeController = TextEditingController();
  final notesController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    final client = widget.editingClient;
    if (client != null) {
      nameController.text = client.name;
      phoneController.text = client.phone ?? '';
      emailController.text = client.email ?? '';
      documentController.text = client.document ?? '';
      addressController.text = client.address ?? '';
      cityController.text = client.city ?? '';
      stateController.text = client.state ?? '';
      zipCodeController.text = client.zipCode ?? '';
      notesController.text = client.notes ?? '';
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    documentController.dispose();
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    zipCodeController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    try {
      final isEditing = widget.editingClient != null;
      final payload = jsonEncode({
        'name': nameController.text.trim(),
        'phone': _nullable(phoneController.text),
        'email': _nullable(emailController.text),
        'document': _nullable(documentController.text),
        'address': _nullable(addressController.text),
        'city': _nullable(cityController.text),
        'state': _nullable(stateController.text.toUpperCase()),
        'zipCode': _nullable(zipCodeController.text),
        'notes': _nullable(notesController.text),
      });

      final response = await (isEditing
          ? http.put(
              Uri.parse('$apiUrl/clients/${widget.editingClient!.id}'),
              headers: {..._authHeaders(widget.token), 'Content-Type': 'application/json'},
              body: payload,
            )
          : http.post(
              Uri.parse('$apiUrl/clients'),
              headers: {..._authHeaders(widget.token), 'Content-Type': 'application/json'},
              body: payload,
            ));

      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        final createdClient = ClientModel.fromJson(data as Map<String, dynamic>);
        Navigator.of(context).pop(widget.editingClient != null ? createdClient : (widget.returnClient ? createdClient : true));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_extractErrorMessage(response, fallback: 'Não foi possível salvar o cliente.'))),
        );
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro de conexão com o servidor.')));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editingClient != null ? 'Editar Cliente' : 'Novo Cliente'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            _sectionTitle('Dados Principais'),
            const SizedBox(height: 12),
            TextFormField(
              controller: nameController,
              decoration: _inputDecoration(label: 'Nome do cliente ou empresa *', icon: Icons.person_outline),
              validator: (v) => v == null || v.trim().isEmpty ? 'Informe o nome.' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _inputDecoration(label: 'Telefone / WhatsApp', icon: Icons.phone_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: documentController,
                    decoration: _inputDecoration(label: 'CPF / CNPJ', icon: Icons.badge_outlined),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: _inputDecoration(label: 'E-mail para envio de orçamentos', icon: Icons.email_outlined),
            ),
            const SizedBox(height: 24),
            _sectionTitle('Endereço da Obra'),
            const SizedBox(height: 12),
            TextFormField(
              controller: addressController,
              decoration: _inputDecoration(label: 'Logradouro / Bairro / Complemento', icon: Icons.location_on_outlined),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: cityController,
                    decoration: _inputDecoration(label: 'Cidade', icon: Icons.location_city_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: stateController,
                    maxLength: 2,
                    decoration: _inputDecoration(label: 'UF', icon: Icons.map_outlined).copyWith(counterText: ''),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: zipCodeController,
              keyboardType: TextInputType.number,
              decoration: _inputDecoration(label: 'CEP', icon: Icons.markunread_mailbox_outlined),
            ),
            const SizedBox(height: 24),
            _sectionTitle('Observações'),
            const SizedBox(height: 12),
            TextFormField(
              controller: notesController,
              maxLines: 3,
              decoration: _inputDecoration(label: 'Notas e preferências do cliente', icon: Icons.notes_outlined),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: isLoading ? null : save,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(widget.editingClient != null ? 'Salvar Alterações' : 'Cadastrar Cliente'),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class ClientDetailsPage extends StatefulWidget {
  final String token;
  final ClientModel client;

  const ClientDetailsPage({super.key, required this.token, required this.client});

  @override
  State<ClientDetailsPage> createState() => _ClientDetailsPageState();
}

class _ClientDetailsPageState extends State<ClientDetailsPage> {
  bool isDeleting = false;
  bool isLoadingHistory = true;
  String? historyError;
  List<QuoteModel> quotes = [];
  double totalQuoted = 0;
  double totalRealized = 0;
  double totalPending = 0;
  double totalRejected = 0;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    setState(() {
      isLoadingHistory = true;
      historyError = null;
    });

    try {
      final response = await http.get(
        Uri.parse('$apiUrl/clients/${widget.client.id}/history'),
        headers: _authHeaders(widget.token),
      );

      if (!mounted) return;
      if (response.statusCode != 200) {
        throw Exception(_extractErrorMessage(response, fallback: 'Não foi possível carregar o histórico.'));
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final rawQuotes = data['quotes'];

      setState(() {
        quotes = rawQuotes is List
            ? rawQuotes.map((item) => QuoteModel.fromJson(item as Map<String, dynamic>)).toList()
            : [];
        totalQuoted = parseNumber('${data['totalQuoted'] ?? 0}');
        totalRealized = parseNumber('${data['totalRealized'] ?? 0}');
        totalPending = parseNumber('${data['totalPending'] ?? 0}');
        totalRejected = parseNumber('${data['totalRejected'] ?? 0}');
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => historyError = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => isLoadingHistory = false);
    }
  }

  Future<void> editClient() async {
    final edited = await Navigator.of(context).push<ClientModel>(
      MaterialPageRoute(
        builder: (_) => ClientFormPage(token: widget.token, editingClient: widget.client),
      ),
    );
    if (!mounted) return;
    if (edited != null) Navigator.of(context).pop(true);
  }

  Future<void> deleteClient() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir cliente?'),
        content: Text('O cliente "${widget.client.name}" e seus orçamentos vinculados serão removidos.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: DryvoColors.danger),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => isDeleting = true);

    try {
      final response = await http.delete(
        Uri.parse('$apiUrl/clients/${widget.client.id}'),
        headers: _authHeaders(widget.token),
      );

      if (!mounted) return;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_extractErrorMessage(response, fallback: 'Não foi possível excluir o cliente.'))),
        );
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro de conexão.')));
    } finally {
      if (mounted) setState(() => isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Cliente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar',
            onPressed: editClient,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadHistory,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: DryvoColors.primaryNavy.withValues(alpha: 0.12),
                          child: const Icon(Icons.person, color: DryvoColors.primaryNavy, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            widget.client.name,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 14),
                    _ClientField('Telefone', widget.client.phone),
                    _ClientField('E-mail', widget.client.email),
                    _ClientField('Documento', widget.client.document),
                    _ClientField('Endereço', widget.client.address),
                    _ClientField('Cidade / UF', '${widget.client.city ?? ''} ${widget.client.state ?? ''}'.trim()),
                    _ClientField('Notas', widget.client.notes),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Resumo Financeiro do Cliente', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _ClientStatCard('Total orçado', money(totalQuoted), DryvoColors.primaryNavy)),
                const SizedBox(width: 10),
                Expanded(child: _ClientStatCard('Realizado', money(totalRealized), DryvoColors.success)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _ClientStatCard('Pendente', money(totalPending), DryvoColors.warning)),
                const SizedBox(width: 10),
                Expanded(child: _ClientStatCard('Recusado', money(totalRejected), DryvoColors.danger)),
              ],
            ),
            const SizedBox(height: 24),
            Text('Histórico de Orçamentos (${quotes.length})', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (quotes.isEmpty)
              const _EmptyState(
                icon: Icons.history,
                title: 'Nenhum orçamento',
                description: 'Os orçamentos criados para este cliente aparecerão aqui.',
              )
            else
              ...quotes.map((quote) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => QuoteDetailsPage(
                              token: widget.token,
                              quote: quote,
                              displayName: 'Orçamento #${quote.id}',
                            ),
                          ),
                        );
                        if (mounted) await loadHistory();
                      },
                      leading: Icon(Icons.description_outlined, color: quoteStatusColor(quote.status)),
                      title: Text('Orçamento #${quote.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${formatDate(quote.createdAt)} • ${quoteStatusLabel(quote.status)}'),
                      trailing: Text(money(quote.total), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  )),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: isDeleting ? null : deleteClient,
              icon: isDeleting ? const CircularProgressIndicator() : const Icon(Icons.delete_outline),
              label: const Text('Excluir cliente'),
              style: OutlinedButton.styleFrom(foregroundColor: DryvoColors.danger),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientField extends StatelessWidget {
  final String label;
  final String? value;

  const _ClientField(this.label, this.value);

  Future<void> _handleTap(BuildContext context) async {
    if (value == null || value!.trim().isEmpty) return;
    final text = value!.trim();
    if (label.toLowerCase().contains('telefone')) {
      final clean = text.replaceAll(RegExp(r'[^0-9]'), '');
      final uri = Uri.parse('tel:$clean');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } else if (label.toLowerCase().contains('e-mail')) {
      final uri = Uri.parse('mailto:$text');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.trim().isEmpty) return const SizedBox.shrink();
    final isActionable = label.toLowerCase().contains('telefone') || label.toLowerCase().contains('e-mail');

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: isActionable ? () => _handleTap(context) : null,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 110,
                child: Text(label, style: const TextStyle(color: DryvoColors.textMuted, fontSize: 13)),
              ),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        value!,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: isActionable ? DryvoColors.accentBlue : DryvoColors.textDark,
                          decoration: isActionable ? TextDecoration.underline : TextDecoration.none,
                        ),
                      ),
                    ),
                    if (isActionable) ...[
                      const SizedBox(width: 4),
                      Icon(
                        label.toLowerCase().contains('telefone') ? Icons.phone_forwarded : Icons.mail_outline,
                        size: 14,
                        color: DryvoColors.accentBlue,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClientStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ClientStatCard(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: DryvoColors.textMuted, fontSize: 12)),
              const SizedBox(height: 4),
              Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
            ],
          ),
        ),
      );
}

// ============================================================
// MATERIAIS
// ============================================================

class MaterialsPage extends StatefulWidget {
  final String token;

  const MaterialsPage({super.key, required this.token});

  @override
  State<MaterialsPage> createState() => _MaterialsPageState();
}

class _MaterialsPageState extends State<MaterialsPage> {
  List<AppMaterial> materials = [];
  bool isLoading = true;
  String? error;
  String search = '';

  @override
  void initState() {
    super.initState();
    loadMaterials();
  }

  Future<void> loadMaterials() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final response = await http.get(
        Uri.parse('$apiUrl/materials'),
        headers: _authHeaders(widget.token),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          materials = (data as List)
              .map((item) => AppMaterial.fromJson(item as Map<String, dynamic>))
              .toList();
        });
      } else {
        setState(() {
          error = _extractErrorMessage(response, fallback: 'Não foi possível carregar os materiais.');
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => error = 'Erro de conexão com o servidor.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> openForm([AppMaterial? material]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MaterialFormPage(token: widget.token, material: material),
      ),
    );
    if (changed == true) await loadMaterials();
  }

  Future<void> deleteMaterial(AppMaterial material) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir material?'),
        content: Text('O material "${material.name}" será removido.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: DryvoColors.danger),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final response = await http.delete(
        Uri.parse('$apiUrl/materials/${material.id}'),
        headers: _authHeaders(widget.token),
      );
      if (!mounted) return;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        await loadMaterials();
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final filtered = materials.where((material) {
      final value = search.toLowerCase();
      return material.name.toLowerCase().contains(value) ||
          (material.category ?? '').toLowerCase().contains(value) ||
          (material.supplier ?? '').toLowerCase().contains(value);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_materials',
        onPressed: () => openForm(),
        backgroundColor: DryvoColors.primaryNavy,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Novo material'),
      ),
      body: RefreshIndicator(
        onRefresh: loadMaterials,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? ListView(children: [_ErrorState(message: error!, onRetry: loadMaterials)])
                : ListView(
                    padding: const EdgeInsets.all(22),
                    children: [
                      TextField(
                        onChanged: (value) => setState(() => search = value),
                        decoration: _inputDecoration(
                          label: 'Buscar material por nome, categoria ou fornecedor',
                          icon: Icons.search,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (filtered.isEmpty)
                        const _EmptyState(
                          icon: Icons.inventory_2_outlined,
                          title: 'Nenhum material encontrado',
                          description: 'Cadastre seus insumos de drywall com os preços de venda.',
                        )
                      else
                        ...filtered.map(
                          (material) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: ListTile(
                                onTap: () => openForm(material),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                leading: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: DryvoColors.accentBlue.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.inventory_2_outlined, color: DryvoColors.accentBlue),
                                ),
                                title: Text(material.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                subtitle: Text(
                                  '${materialUnitLabel(material.unit)}'
                                  '${material.category != null ? ' • ${material.category}' : ''}',
                                  style: const TextStyle(color: DryvoColors.textMuted, fontSize: 13),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      money(material.unitPrice),
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (val) {
                                        if (val == 'edit') openForm(material);
                                        if (val == 'delete') deleteMaterial(material);
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(value: 'edit', child: Text('Editar')),
                                        PopupMenuItem(value: 'delete', child: Text('Excluir')),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 100),
                    ],
                  ),
      ),
    );
  }
}

class MaterialFormPage extends StatefulWidget {
  final String token;
  final AppMaterial? material;

  const MaterialFormPage({super.key, required this.token, this.material});

  @override
  State<MaterialFormPage> createState() => _MaterialFormPageState();
}

class _MaterialFormPageState extends State<MaterialFormPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final priceController = TextEditingController();
  final supplierController = TextEditingController();
  final notesController = TextEditingController();

  MaterialUnit selectedUnit = MaterialUnit.SQUARE_METER;
  bool isLoading = false;

  bool get isEditing => widget.material != null;

  @override
  void initState() {
    super.initState();
    final m = widget.material;
    if (m != null) {
      nameController.text = m.name;
      categoryController.text = m.category ?? '';
      priceController.text = m.unitPrice.toStringAsFixed(2);
      supplierController.text = m.supplier ?? '';
      notesController.text = m.notes ?? '';
      selectedUnit = MaterialUnit.values.firstWhere(
        (unit) => unit.name == m.unit,
        orElse: () => MaterialUnit.SQUARE_METER,
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    priceController.dispose();
    supplierController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final price = parseNumber(priceController.text);
    setState(() => isLoading = true);

    try {
      final payload = jsonEncode({
        'name': nameController.text.trim(),
        'category': _nullable(categoryController.text),
        'unit': selectedUnit.name,
        'unitPrice': price,
        'supplier': _nullable(supplierController.text),
        'notes': _nullable(notesController.text),
      });

      final response = isEditing
          ? await http.put(
              Uri.parse('$apiUrl/materials/${widget.material!.id}'),
              headers: {..._authHeaders(widget.token), 'Content-Type': 'application/json'},
              body: payload,
            )
          : await http.post(
              Uri.parse('$apiUrl/materials'),
              headers: {..._authHeaders(widget.token), 'Content-Type': 'application/json'},
              body: payload,
            );

      if (!mounted) return;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_extractErrorMessage(response, fallback: 'Não foi possível salvar o material.'))),
        );
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro de conexão.')));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Material' : 'Novo Material'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            TextFormField(
              controller: nameController,
              decoration: _inputDecoration(label: 'Nome do material *', icon: Icons.inventory_2_outlined),
              validator: (v) => v == null || v.trim().isEmpty ? 'Informe o nome.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: categoryController,
              decoration: _inputDecoration(label: 'Categoria (ex: Placas, Perfis, Acessórios)', icon: Icons.category_outlined),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<MaterialUnit>(
              initialValue: selectedUnit,
              decoration: _inputDecoration(label: 'Unidade de Medida', icon: Icons.straighten_outlined),
              items: MaterialUnit.values
                  .map((unit) => DropdownMenuItem(value: unit, child: Text(materialUnitLabel(unit.name))))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => selectedUnit = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: _inputDecoration(label: 'Preço Unitário (R\$) *', icon: Icons.attach_money),
              validator: (v) => v == null || parseNumber(v) < 0 ? 'Informe um preço válido.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: supplierController,
              decoration: _inputDecoration(label: 'Fornecedor', icon: Icons.local_shipping_outlined),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: notesController,
              maxLines: 3,
              decoration: _inputDecoration(label: 'Observações do material', icon: Icons.notes_outlined),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: isLoading ? null : save,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(isEditing ? 'Salvar Alterações' : 'Cadastrar Material'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ORÇAMENTOS
// ============================================================

class QuotesPage extends StatefulWidget {
  final String token;

  const QuotesPage({super.key, required this.token});

  @override
  State<QuotesPage> createState() => _QuotesPageState();
}

class _QuotesPageState extends State<QuotesPage> {
  List<QuoteModel> quotes = [];
  bool isLoading = true;
  String? error;
  String filterStatus = 'ALL';

  @override
  void initState() {
    super.initState();
    loadQuotes();
  }

  Future<void> loadQuotes() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final response = await http.get(
        Uri.parse('$apiUrl/quotes'),
        headers: _authHeaders(widget.token),
      );

      if (!mounted) return;
      if (response.statusCode != 200) {
        throw Exception(_extractErrorMessage(response, fallback: 'Não foi possível carregar os orçamentos.'));
      }

      final data = jsonDecode(response.body);
      setState(() {
        quotes = (data as List).map((i) => QuoteModel.fromJson(i as Map<String, dynamic>)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> openQuote(QuoteModel quote) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuoteDetailsPage(
          token: widget.token,
          quote: quote,
          displayName: quoteDisplayName(quote, quotes),
        ),
      ),
    );
    if (mounted) await loadQuotes();
  }

  Future<void> newQuote() async {
    final result = await Navigator.of(context).push<QuoteCreatedResult>(
      MaterialPageRoute(
        builder: (_) => QuoteFormPage(token: widget.token),
      ),
    );
    if (result != null && mounted) await loadQuotes();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = quotes.where((q) {
      if (filterStatus == 'ALL') return true;
      return q.status.toUpperCase() == filterStatus;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_quotes',
        onPressed: newQuote,
        backgroundColor: DryvoColors.primaryNavy,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Novo orçamento'),
      ),
      body: RefreshIndicator(
        onRefresh: loadQuotes,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            // Filtros de Status
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(label: 'Todos (${quotes.length})', isSelected: filterStatus == 'ALL', onSelected: () => setState(() => filterStatus = 'ALL')),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Rascunhos', isSelected: filterStatus == 'DRAFT', onSelected: () => setState(() => filterStatus = 'DRAFT')),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Aprovados', isSelected: filterStatus == 'APPROVED', onSelected: () => setState(() => filterStatus = 'APPROVED')),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Enviados', isSelected: filterStatus == 'SENT', onSelected: () => setState(() => filterStatus = 'SENT')),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Concluídos', isSelected: filterStatus == 'COMPLETED', onSelected: () => setState(() => filterStatus = 'COMPLETED')),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (isLoading)
              const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
            else if (error != null)
              _ErrorState(message: error!, onRetry: loadQuotes)
            else if (filtered.isEmpty)
              const _EmptyState(
                icon: Icons.description_outlined,
                title: 'Nenhum orçamento encontrado',
                description: 'Crie seu primeiro orçamento para gerar propostas profissionais em PDF.',
              )
            else
              ...filtered.map((quote) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _QuoteCard(
                      quote: quote,
                      allQuotes: quotes,
                      onTap: () => openQuote(quote),
                    ),
                  )),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  const _FilterChip({required this.label, required this.isSelected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: DryvoColors.primaryNavy,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : DryvoColors.textDark,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      backgroundColor: DryvoColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isSelected ? DryvoColors.primaryNavy : DryvoColors.border),
      ),
      showCheckmark: false,
    );
  }
}

class _QuoteCard extends StatelessWidget {
  final QuoteModel quote;
  final List<QuoteModel> allQuotes;
  final VoidCallback onTap;

  const _QuoteCard({
    required this.quote,
    required this.allQuotes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = quoteStatusLabel(quote.status);
    final statusColor = quoteStatusColor(quote.status);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: DryvoColors.primaryNavy.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: DryvoColors.primaryNavy,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quoteDisplayName(quote, allQuotes),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: DryvoColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '#${quote.id} • ${quote.clientName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: DryvoColors.textMuted,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatDate(quote.createdAt),
                      style: const TextStyle(
                        color: DryvoColors.textLight,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    money(quote.total),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: DryvoColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuoteDetailsPage extends StatefulWidget {
  final String token;
  final QuoteModel quote;
  final String? displayName;

  const QuoteDetailsPage({
    super.key,
    required this.token,
    required this.quote,
    this.displayName,
  });

  @override
  State<QuoteDetailsPage> createState() => _QuoteDetailsPageState();
}

class _QuoteDetailsPageState extends State<QuoteDetailsPage> {
  late QuoteModel quote;
  bool updating = false;
  bool deleting = false;

  @override
  void initState() {
    super.initState();
    quote = widget.quote;
  }

  Future<void> updateStatus(String newStatus) async {
    setState(() => updating = true);
    try {
      final response = await http.put(
        Uri.parse('$apiUrl/quotes/${quote.id}/status'),
        headers: {
          ..._authHeaders(widget.token),
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'status': newStatus}),
      );

      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        setState(() {
          quote = QuoteModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Status alterado para ${quoteStatusLabel(newStatus)}.')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_extractErrorMessage(response, fallback: 'Não foi possível alterar o status.'))),
        );
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro de conexão.')));
    } finally {
      if (mounted) setState(() => updating = false);
    }
  }

  Future<void> shareQuotePdf() async {
    if (updating || deleting) return;
    setState(() => updating = true);
    try {
      final response = await http.get(
        Uri.parse('$apiUrl/quotes/${quote.id}/pdf'),
        headers: _authHeaders(widget.token),
      );

      if (!mounted) return;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_extractErrorMessage(response, fallback: 'Não foi possível preparar o PDF.'))),
        );
        return;
      }

      final fileName = 'orcamento-${quote.id}.pdf';
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              response.bodyBytes,
              name: fileName,
              mimeType: 'application/pdf',
            ),
          ],
          fileNameOverrides: [fileName],
          subject: 'Orçamento #${quote.id} - ${quote.clientName}',
          text: 'Olá! Segue em anexo o orçamento detalhado #${quote.id} elaborado pelo sistema Dryvo para ${quote.clientName}.',
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível compartilhar o PDF.')),
        );
      }
    } finally {
      if (mounted) setState(() => updating = false);
    }
  }

  Future<void> chooseStatus() async {
    const options = ['DRAFT', 'SENT', 'APPROVED', 'REJECTED', 'CANCELLED', 'COMPLETED'];
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: options
              .map((s) => ListTile(
                    leading: Icon(Icons.circle, color: quoteStatusColor(s), size: 14),
                    title: Text(quoteStatusLabel(s)),
                    trailing: s == quote.status ? const Icon(Icons.check) : null,
                    onTap: () => Navigator.pop(context, s),
                  ))
              .toList(),
        ),
      ),
    );

    if (selected != null && selected != quote.status) {
      await updateStatus(selected);
    }
  }

  Future<void> deleteQuote() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir orçamento?'),
        content: Text('O orçamento #${quote.id} (${money(quote.total)}) será removido permanentemente.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: DryvoColors.danger),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => deleting = true);

    try {
      final response = await http.delete(
        Uri.parse('$apiUrl/quotes/${quote.id}'),
        headers: _authHeaders(widget.token),
      );
      if (!mounted) return;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        Navigator.pop(context, true);
      }
    } catch (_) {}
    finally {
      if (mounted) setState(() => deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = quoteStatusLabel(quote.status);
    final statusColor = quoteStatusColor(quote.status);

    return Scaffold(
      appBar: AppBar(
        title: Text('Orçamento #${quote.id}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Resumo da Proposta', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _QuoteDetailRow(label: 'Cliente', value: quote.clientName),
                  _QuoteDetailRow(label: 'Data de Emissão', value: formatDate(quote.createdAt)),
                  _QuoteDetailRow(
                    label: 'Descrição',
                    value: quote.description?.isNotEmpty == true ? quote.description! : 'Instalação de drywall',
                  ),
                  const Divider(height: 24),
                  _QuoteDetailRow(label: 'Materiais', value: money(quote.subtotal)),
                  _QuoteDetailRow(label: 'Mão de obra', value: money(quote.laborCost)),
                  _QuoteDetailRow(label: 'Outros custos', value: money(quote.otherCost)),
                  if (quote.discount > 0)
                    _QuoteDetailRow(label: 'Desconto aplicado', value: '- ${money(quote.discount)}'),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Geral', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(
                        money(quote.total),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: DryvoColors.primaryNavy),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => QuotePdfPage(token: widget.token, quoteId: quote.id)),
              );
            },
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Visualizar PDF Profissional'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: updating || deleting ? null : shareQuotePdf,
            icon: const Icon(Icons.share_outlined),
            label: Text(updating ? 'Preparando PDF...' : 'Compartilhar PDF (WhatsApp)'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: updating || deleting ? null : chooseStatus,
            icon: const Icon(Icons.sync_alt_rounded),
            label: const Text('Alterar Status do Orçamento'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: updating || deleting ? null : deleteQuote,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Excluir Orçamento'),
            style: OutlinedButton.styleFrom(foregroundColor: DryvoColors.danger),
          ),
        ],
      ),
    );
  }
}

class _QuoteDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _QuoteDetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: DryvoColors.textMuted, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}

class QuotePdfPage extends StatelessWidget {
  final String token;
  final int quoteId;

  const QuotePdfPage({super.key, required this.token, required this.quoteId});

  Future<Uint8List> loadPdf() async {
    final response = await http.get(
      Uri.parse('$apiUrl/quotes/$quoteId/pdf'),
      headers: _authHeaders(token),
    );

    if (response.statusCode != 200) {
      throw Exception(_extractErrorMessage(response, fallback: 'Não foi possível carregar o PDF do orçamento.'));
    }

    return response.bodyBytes;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('PDF Orçamento #$quoteId'),
      ),
      body: PdfPreview(
        build: (_) => loadPdf(),
        pdfFileName: 'dryvo-orcamento-$quoteId.pdf',
        allowPrinting: true,
        allowSharing: true,
        canChangeOrientation: false,
        canChangePageFormat: false,
        loadingWidget: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class QuoteFormPage extends StatefulWidget {
  final String token;

  const QuoteFormPage({super.key, required this.token});

  @override
  State<QuoteFormPage> createState() => _QuoteFormPageState();
}

class _QuoteFormPageState extends State<QuoteFormPage> {
  final formKey = GlobalKey<FormState>();
  final descriptionController = TextEditingController();
  final laborController = TextEditingController(text: '0');
  final otherCostController = TextEditingController(text: '0');
  final discountController = TextEditingController(text: '0');

  List<ClientModel> clients = [];
  List<AppMaterial> materials = [];
  List<QuoteDraftItem> items = [];
  int? selectedClientId;

  bool isLoadingData = true;
  bool isSaving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    descriptionController.dispose();
    laborController.dispose();
    otherCostController.dispose();
    discountController.dispose();
    for (final item in items) {
      item.quantityController.dispose();
    }
    super.dispose();
  }

  Future<void> loadData() async {
    setState(() {
      isLoadingData = true;
      error = null;
    });

    try {
      final responses = await Future.wait([
        http.get(Uri.parse('$apiUrl/clients'), headers: _authHeaders(widget.token)),
        http.get(Uri.parse('$apiUrl/materials'), headers: _authHeaders(widget.token)),
      ]);

      if (!mounted) return;
      if (responses[0].statusCode != 200 || responses[1].statusCode != 200) {
        throw Exception('Não foi possível carregar clientes ou materiais.');
      }

      final clientsData = jsonDecode(responses[0].body) as List;
      final materialsData = jsonDecode(responses[1].body) as List;

      setState(() {
        clients = clientsData.map((i) => ClientModel.fromJson(i as Map<String, dynamic>)).toList();
        materials = materialsData.map((i) => AppMaterial.fromJson(i as Map<String, dynamic>)).toList();
        if (clients.isNotEmpty) selectedClientId = clients.first.id;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => isLoadingData = false);
    }
  }

  void addItem() {
    if (materials.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cadastre pelo menos um material antes de adicioná-lo ao orçamento.')),
      );
      return;
    }
    setState(() {
      items.add(QuoteDraftItem(material: materials.first));
    });
  }

  void removeItem(int index) {
    items[index].quantityController.dispose();
    setState(() => items.removeAt(index));
  }

  double get subtotal {
    double total = 0;
    for (final item in items) {
      total += item.quantity * item.material.unitPrice;
    }
    return total;
  }

  double get total {
    final labor = parseNumber(laborController.text);
    final other = parseNumber(otherCostController.text);
    final discount = parseNumber(discountController.text);
    return (subtotal + labor + other - discount).clamp(0, double.infinity);
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    if (selectedClientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecione um cliente.')));
      return;
    }
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Adicione pelo menos um item.')));
      return;
    }

    setState(() => isSaving = true);

    try {
      final response = await http.post(
        Uri.parse('$apiUrl/quotes'),
        headers: {..._authHeaders(widget.token), 'Content-Type': 'application/json'},
        body: jsonEncode({
          'clientId': selectedClientId,
          'description': _nullable(descriptionController.text),
          'laborCost': parseNumber(laborController.text),
          'otherCost': parseNumber(otherCostController.text),
          'discount': parseNumber(discountController.text),
          'items': items.map((i) => {
                'materialId': i.material.id,
                'description': i.material.name,
                'unit': i.material.unit,
                'quantity': i.quantity,
                'unitPrice': i.material.unitPrice,
              }).toList(),
        }),
      );

      if (!mounted) return;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        Navigator.pop(context, QuoteCreatedResult(id: data['id'] ?? 0, total: total));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_extractErrorMessage(response, fallback: 'Não foi possível salvar o orçamento.'))),
        );
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro de conexão.')));
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Orçamento')),
      body: isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? _ErrorState(message: error!, onRetry: loadData)
              : Form(
                  key: formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(22),
                    children: [
                      _sectionTitle('Cliente do Orçamento'),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int>(
                        initialValue: selectedClientId,
                        decoration: _inputDecoration(label: 'Cliente *', icon: Icons.person_outline),
                        items: clients.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                        onChanged: (v) => setState(() => selectedClientId = v),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: descriptionController,
                        maxLines: 2,
                        decoration: _inputDecoration(label: 'Descrição / Escopo dos Serviços', icon: Icons.description_outlined),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Itens e Materiais', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          FilledButton.icon(
                            onPressed: addItem,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Adicionar'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (items.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(18),
                            child: Text('Nenhum item adicionado ainda. Clique em Adicionar.'),
                          ),
                        )
                      else
                        ...List.generate(
                          items.length,
                          (index) => Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: DropdownButtonFormField<AppMaterial>(
                                          initialValue: items[index].material,
                                          decoration: _inputDecoration(label: 'Material', icon: Icons.inventory_2_outlined),
                                          items: materials
                                              .map((m) => DropdownMenuItem(value: m, child: Text('${m.name} (${money(m.unitPrice)})')))
                                              .toList(),
                                          onChanged: (val) {
                                            if (val != null) setState(() => items[index].material = val);
                                          },
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () => removeItem(index),
                                        icon: const Icon(Icons.delete_outline, color: DryvoColors.danger),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                    controller: items[index].quantityController,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    onChanged: (_) => setState(() {}),
                                    decoration: _inputDecoration(label: 'Quantidade', icon: Icons.numbers_outlined),
                                  ),
                                  const SizedBox(height: 6),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      'Subtotal: ${money(items[index].quantity * items[index].material.unitPrice)}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      _sectionTitle('Custos Adicionais & Descontos'),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: laborController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: _inputDecoration(label: 'Mão de Obra (R\$)', icon: Icons.engineering_outlined),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: otherCostController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: _inputDecoration(label: 'Outros Custos (Frete, Caçamba, etc.)', icon: Icons.more_horiz_rounded),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: discountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: _inputDecoration(label: 'Desconto Concedido (R\$)', icon: Icons.discount_outlined),
                      ),
                      const SizedBox(height: 24),
                      Card(
                        color: DryvoColors.primaryNavy,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              _SummaryLine(label: 'Materiais', value: money(subtotal)),
                              const SizedBox(height: 6),
                              _SummaryLine(label: 'Mão de obra', value: money(parseNumber(laborController.text))),
                              const SizedBox(height: 6),
                              _SummaryLine(label: 'Outros custos', value: money(parseNumber(otherCostController.text))),
                              if (parseNumber(discountController.text) > 0) ...[
                                const SizedBox(height: 6),
                                _SummaryLine(label: 'Desconto', value: '- ${money(parseNumber(discountController.text))}'),
                              ],
                              const Divider(color: Colors.white24, height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('TOTAL DO ORÇAMENTO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                  Text(money(total), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: isSaving ? null : save,
                          child: isSaving
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('Salvar e Gerar Orçamento'),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      );
}

// ============================================================
// MODELOS DE DADOS
// ============================================================

class ClientModel {
  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? document;
  final String? address;
  final String? city;
  final String? state;
  final String? zipCode;
  final String? notes;

  ClientModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.document,
    this.address,
    this.city,
    this.state,
    this.zipCode,
    this.notes,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) => ClientModel(
        id: int.tryParse('${json['id']}') ?? 0,
        name: json['name']?.toString() ?? '',
        phone: json['phone']?.toString(),
        email: json['email']?.toString(),
        document: json['document']?.toString(),
        address: json['address']?.toString(),
        city: json['city']?.toString(),
        state: json['state']?.toString(),
        zipCode: json['zipCode']?.toString(),
        notes: json['notes']?.toString(),
      );
}

class AppMaterial {
  final int id;
  final String name;
  final String? category;
  final String unit;
  final double unitPrice;
  final String? supplier;
  final String? notes;

  AppMaterial({
    required this.id,
    required this.name,
    this.category,
    required this.unit,
    required this.unitPrice,
    this.supplier,
    this.notes,
  });

  factory AppMaterial.fromJson(Map<String, dynamic> json) => AppMaterial(
        id: int.tryParse('${json['id']}') ?? 0,
        name: json['name']?.toString() ?? '',
        category: json['category']?.toString(),
        unit: json['unit']?.toString() ?? 'UNIT',
        unitPrice: double.tryParse('${json['unitPrice']}') ?? 0,
        supplier: json['supplier']?.toString(),
        notes: json['notes']?.toString(),
      );

  @override
  bool operator ==(Object other) => other is AppMaterial && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class QuoteDraftItem {
  AppMaterial material;
  final TextEditingController quantityController;

  QuoteDraftItem({required this.material}) : quantityController = TextEditingController(text: '1');

  double get quantity => parseNumber(quantityController.text);
}

class QuoteCreatedResult {
  final int id;
  final double total;
  QuoteCreatedResult({required this.id, required this.total});
}

class QuoteModel {
  final int id;
  final int clientId;
  final String clientName;
  final String status;
  final String? description;
  final double laborCost;
  final double otherCost;
  final double discount;
  final double subtotal;
  final double total;
  final DateTime createdAt;
  final DateTime updatedAt;

  QuoteModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.status,
    required this.description,
    required this.laborCost,
    required this.otherCost,
    required this.discount,
    required this.subtotal,
    required this.total,
    required this.createdAt,
    required this.updatedAt,
  });

  factory QuoteModel.fromJson(Map<String, dynamic> json) => QuoteModel(
        id: int.tryParse('${json['id']}') ?? 0,
        clientId: int.tryParse('${json['clientId']}') ?? 0,
        clientName: json['clientName']?.toString() ?? 'Cliente',
        status: json['status']?.toString() ?? 'DRAFT',
        description: json['description']?.toString(),
        laborCost: parseNumber('${json['laborCost'] ?? 0}'),
        otherCost: parseNumber('${json['otherCost'] ?? 0}'),
        discount: parseNumber('${json['discount'] ?? 0}'),
        subtotal: parseNumber('${json['subtotal'] ?? 0}'),
        total: parseNumber('${json['total'] ?? 0}'),
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      );
}

class UserProfile {
  final int id;
  final String name;
  final String email;
  final String? phone;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: int.tryParse('${json['id']}') ?? 0,
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        phone: json['phone']?.toString(),
      );
}

enum MaterialUnit {
  UNIT,
  METER,
  SQUARE_METER,
  KG,
  BOX,
  PACK,
}

// ============================================================
// COMPONENTES AUXILIARES
// ============================================================

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 50, color: DryvoColors.danger),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: DryvoColors.primaryNavy.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 42, color: DryvoColors.primaryNavy),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: DryvoColors.textDark),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: DryvoColors.textMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// FUNÇÕES UTILITÁRIAS
// ============================================================

InputDecoration _inputDecoration({
  required String label,
  required IconData icon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, size: 20),
    suffixIcon: suffixIcon,
  );
}

Widget _sectionTitle(String text) {
  return Text(
    text,
    style: const TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.bold,
      color: DryvoColors.textDark,
      letterSpacing: 0.1,
    ),
  );
}

Map<String, String> _authHeaders(String token) {
  return {
    'Authorization': 'Bearer $token',
  };
}

String? _nullable(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String _extractErrorMessage(http.Response response, {required String fallback}) {
  try {
    final data = jsonDecode(response.body);
    if (data is Map) {
      if (data['message'] != null) return data['message'].toString();
      if (data['error'] != null) return data['error'].toString();
    }
  } catch (_) {}
  return fallback;
}

double parseNumber(String value) {
  var normalized = value.trim().replaceAll('R\$', '').replaceAll(' ', '');
  if (normalized.contains(',') && normalized.contains('.')) {
    normalized = normalized.replaceAll('.', '').replaceAll(',', '.');
  } else if (normalized.contains(',')) {
    normalized = normalized.replaceAll(',', '.');
  }
  return double.tryParse(normalized) ?? 0;
}

String money(double value) {
  final fixed = value.toStringAsFixed(2);
  final parts = fixed.split('.');
  var integer = parts[0];
  final negative = integer.startsWith('-');
  if (negative) integer = integer.substring(1);

  final buffer = StringBuffer();
  for (var i = 0; i < integer.length; i++) {
    if (i > 0 && (integer.length - i) % 3 == 0) buffer.write('.');
    buffer.write(integer[i]);
  }
  final result = '${buffer.toString()},${parts[1]}';
  return negative ? '-R\$ $result' : 'R\$ $result';
}

String quoteDisplayName(QuoteModel quote, List<QuoteModel> allQuotes) {
  final sameClient = allQuotes.where((q) => q.clientId == quote.clientId).toList()
    ..sort((a, b) {
      final date = a.createdAt.compareTo(b.createdAt);
      return date != 0 ? date : a.id.compareTo(b.id);
    });
  final index = sameClient.indexWhere((q) => q.id == quote.id);
  final number = index + 1;
  return number <= 1 ? 'Orçamento ${quote.clientName}' : 'Orçamento ${quote.clientName} $number';
}

String quoteStatusLabel(String status) {
  switch (status.toUpperCase()) {
    case 'SENT':
      return 'Enviado';
    case 'APPROVED':
      return 'Aprovado';
    case 'REJECTED':
      return 'Recusado';
    case 'CANCELLED':
      return 'Cancelado';
    case 'COMPLETED':
      return 'Concluído';
    case 'DRAFT':
    default:
      return 'Rascunho';
  }
}

Color quoteStatusColor(String status) {
  switch (status.toUpperCase()) {
    case 'SENT':
      return DryvoColors.accentBlue;
    case 'APPROVED':
      return DryvoColors.success;
    case 'REJECTED':
      return DryvoColors.danger;
    case 'CANCELLED':
      return Colors.grey.shade600;
    case 'COMPLETED':
      return DryvoColors.accentTeal;
    case 'DRAFT':
    default:
      return DryvoColors.warning;
  }
}

String formatDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final year = local.year.toString();
  return '$day/$month/$year';
}

String materialUnitLabel(String unit) {
  switch (unit) {
    case 'UNIT':
      return 'Unidade';
    case 'METER':
      return 'Metro';
    case 'SQUARE_METER':
      return 'Metro quadrado (m²)';
    case 'KG':
      return 'Quilograma (kg)';
    case 'BOX':
      return 'Caixa';
    case 'PACK':
      return 'Pacote';
    default:
      return unit;
  }
}
