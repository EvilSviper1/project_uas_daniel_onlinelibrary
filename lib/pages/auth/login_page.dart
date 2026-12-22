import 'package:flutter/material.dart';

import '../library/library_home_page.dart';
import './registration_page.dart';
import './reset_password_page.dart';
import '../../services/api_service.dart';
import './auth_error_page.dart';
import '../shared/wireframe_shell.dart';
import '../../services/session_service.dart';
import '../info/about_page.dart';

class LoginPage extends StatefulWidget {
  final bool returnUserId;

  const LoginPage({super.key, this.returnUserId = false});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _loading = true);
    try {
      final result = await ApiService.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      if (!mounted) return;
      final data = result['data'];
      final userId = data is Map
          ? int.tryParse(data['id']?.toString() ?? '')
          : null;
      if (userId == null) {
        throw const ApiException('The login response did not include a user.');
      }
      final fullName = data is Map ? data['full_name']?.toString() ?? '' : '';
      final email = data is Map
          ? data['email']?.toString() ?? _emailController.text.trim()
          : _emailController.text.trim();
      final accessToken = data is Map
          ? data['access_token']?.toString() ?? ''
          : '';
      final role = data is Map ? data['role']?.toString() ?? '' : '';
      if (accessToken.isEmpty ||
          !['member', 'librarian', 'admin'].contains(role)) {
        throw const ApiException(
          'The login response did not include valid account access.',
        );
      }
      await SessionService.saveUser(
        userId: userId,
        fullName: fullName,
        email: email,
        accessToken: accessToken,
        role: role,
      );
      if (!mounted) return;
      if (widget.returnUserId) {
        Navigator.pop(context, userId);
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => LibraryHomePage(
            userId: userId,
            isLibrarian: role == 'librarian',
            isAdmin: role == 'admin',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AuthErrorPage(
            title: 'Sign-in error',
            message: error.toString(),
            onRetry: () => Navigator.pop(context),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 760;
    final form = WireframeCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Welcome back',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Sign in to Genesis Archives.',
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email address',
              hintText: 'you@example.com',
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your password',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text('Remember me', style: TextStyle(fontSize: 10)),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ResetPasswordPage()),
                ),
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(fontSize: 10),
                ),
              ),
            ],
          ),
          FilledButton(
            onPressed: _loading ? null : _login,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: Text(_loading ? 'Signing in...' : 'Sign in'),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              const Text(
                'New to Genesis Archives?',
                style: TextStyle(fontSize: 10),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegistrationPage()),
                ),
                child: const Text(
                  'Create an account',
                  style: TextStyle(fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: widget.returnUserId
                ? () => Navigator.pop(context)
                : () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LibraryHomePage(userId: null),
                    ),
                    (route) => false,
                  ),
            child: const Text(
              'Continue as guest',
              style: TextStyle(fontSize: 11),
            ),
          ),
        ],
      ),
    );
    return WireframePage(
      onAbout: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AboutPage()),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                constraints: const BoxConstraints(minHeight: 560),
                margin: EdgeInsets.fromLTRB(
                  isDesktop ? 32 : 16,
                  isDesktop ? 32 : 16,
                  isDesktop ? 32 : 16,
                  24,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: isDesktop
                    ? Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(48),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Your library,\nright where you left it.',
                                    style: TextStyle(
                                      fontSize: 30,
                                      height: 1.15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'Sign in to return to saved titles and continue your next story.',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  SizedBox(height: 28),
                                  Text(
                                    'One place for every story',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Books, manga, movies, games, visual novels and audiobooks.',
                                    style: TextStyle(fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: SizedBox(width: 440, child: form),
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: SizedBox(width: 420, child: form),
                        ),
                      ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
