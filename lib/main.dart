import 'package:flutter/material.dart';

void main() => runApp(const RegisterFlowApp());

class RegisterFlowApp extends StatelessWidget {
  const RegisterFlowApp({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF5B5CE2));
    return MaterialApp(
      title: 'Join Orbit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F8FC),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE3E3EE)),
          ),
        ),
      ),
      initialRoute: HomeScreen.route,
      routes: {
        HomeScreen.route: (_) => const HomeScreen(),
        RegistrationScreen.route: (_) => const RegistrationScreen(),
      },
      onGenerateRoute: (settings) => settings.name == DetailScreen.route
          ? MaterialPageRoute(
              settings: settings,
              builder: (_) =>
                  DetailScreen(profile: settings.arguments! as Profile),
            )
          : null,
    );
  }
}

class Profile {
  const Profile({required this.name, required this.email, required this.role});
  final String name, email, role;
}

class PageShell extends StatelessWidget {
  const PageShell({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: child,
      ),
    ),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  static const route = '/';
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).width < 420 ? 24.0 : 36.0;
    return Scaffold(
      body: PageShell(
        child: Padding(
          padding: EdgeInsets.fromLTRB(h, 32, h, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'ORBIT',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E9FF),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(
                  Icons.rocket_launch_rounded,
                  size: 54,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'A little space\nfor big ideas.',
                style: Theme.of(context).textTheme.displaySmall
                    ?.copyWith(fontWeight: FontWeight.w800, height: 1.08),
              ),
              const SizedBox(height: 16),
              Text(
                'Create your account and start collecting the ideas, people, and projects that move you forward.',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: const Color(0xFF5D5D6D), height: 1.45),
              ),
              const SizedBox(height: 34),
              const _Benefit('A clear home for every project'),
              const SizedBox(height: 12),
              const _Benefit('Built for focused collaboration'),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, RegistrationScreen.route),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Create your account'),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  'Already have an account? Sign in',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: const Color(0xFF5D5D6D)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        Icons.check_circle_rounded,
        size: 20,
        color: Theme.of(context).colorScheme.primary,
      ),
      const SizedBox(width: 10),
      Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
    ],
  );
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});
  static const route = '/register';
  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _role = 'Creator';
  bool _hidden = true, _accepted = false;
  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final valid = _form.currentState!.validate();
    if (!_accepted) {
      setState(() {});
    }
    if (valid && _accepted) {
      Navigator.pushNamed(
        context,
        DetailScreen.route,
        arguments: Profile(
          name: _name.text.trim(),
          email: _email.text.trim(),
          role: _role,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => Navigator.pop(context),
      ),
    ),
    body: PageShell(
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(28, 16, 28, 32),
          children: [
            Text(
              'Create your account',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text('A few details and you’re ready to explore.'),
            const SizedBox(height: 28),
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Please enter your name'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Email address',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: (v) =>
                  v == null ||
                      !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())
                  ? 'Enter a valid email address'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              obscureText: _hidden,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Password',
                helperText: 'Use at least 8 characters',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    _hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _hidden = !_hidden),
                ),
              ),
              validator: (v) => v == null || v.isEmpty
                  ? 'Please create a password'
                  : v.length < 8
                  ? 'Password must be at least 8 characters'
                  : null,
            ),
            const SizedBox(height: 24),
            Text(
              'What best describes you?',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Creator', 'Founder', 'Student']
                  .map(
                    (role) => ChoiceChip(
                      label: Text(role),
                      selected: _role == role,
                      onSelected: (_) => setState(() => _role = role),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _accepted,
              onChanged: (v) => setState(() => _accepted = v ?? false),
              title: const Text(
                'I agree to the Terms and Privacy Policy',
                style: TextStyle(fontSize: 14),
              ),
              subtitle: !_accepted
                  ? const Text(
                      'Required to continue',
                      style: TextStyle(color: Color(0xFFC62828), fontSize: 12),
                    )
                  : null,
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.profile});
  static const route = '/detail';
  final Profile profile;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageShell(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            CircleAvatar(
              radius: 38,
              backgroundColor: const Color(0xFFE9E9FF),
              child: Text(
                profile.name.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 26),
            Text(
              'Welcome aboard,\n${profile.name.split(' ').first}!',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800, height: 1.15),
            ),
            const SizedBox(height: 14),
            const Text(
              'Your Orbit account is ready. Here’s your profile at a glance.',
            ),
            const SizedBox(height: 28),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _DetailRow(
                      Icons.mail_outline_rounded,
                      'Email',
                      profile.email,
                    ),
                    const Divider(height: 28),
                    _DetailRow(
                      Icons.workspace_premium_outlined,
                      'Profile',
                      profile.role,
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.icon(
                onPressed: () => Navigator.popUntil(
                  context,
                  ModalRoute.withName(HomeScreen.route),
                ),
                icon: const Icon(Icons.home_outlined),
                label: const Text('Back to home'),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.icon, this.label, this.value);
  final IconData icon;
  final String label, value;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 3),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    ],
  );
}
