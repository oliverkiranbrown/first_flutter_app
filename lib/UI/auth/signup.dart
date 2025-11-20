import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../utils/username_generator.dart';

class Signup extends StatelessWidget {
  Signup({super.key});

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              SizedBox(height: 40),
              Text(
                'Create Account',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                  fontSize: 36,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Sign up to get started!',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 60),

              // Email Field
              _inputField(
                label: 'Email Address',
                hint: 'example@gmail.com',
                controller: _emailController,
                theme: theme,
                icon: Icons.email_outlined,
              ),
              const SizedBox(height: 20),

              // Password Field
              _inputField(
                label: 'Password',
                hint: 'Enter your password',
                controller: _passwordController,
                theme: theme,
                obscureText: true,
                icon: Icons.lock_outline,
              ),
              const SizedBox(height: 40),

              // Signup Button
              _signupButton(context, theme),
              const SizedBox(height: 24),

              // Already have account
              _signinText(context, theme),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------
  // Input Field
  // -------------------
  Widget _inputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required ThemeData theme,
    bool obscureText = false,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          decoration: InputDecoration(
            prefixIcon: icon != null
                ? Icon(icon, color: theme.colorScheme.primary)
                : null,
            hintText: hint,
            hintStyle: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: .5),
            ),
            filled: true,
            fillColor: theme.colorScheme.surface,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 20,
              horizontal: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  // -------------------
  // Signup Button
  // -------------------
  Widget _signupButton(BuildContext context, ThemeData theme) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: theme.colorScheme.primary,
        elevation: 6,
        shadowColor: theme.colorScheme.primary.withValues(alpha: 0.3),
      ),
      onPressed: () async {
        try {
          // create a new user
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

          // generate a user ID
          String username = await generateUsername();
          User? user = FirebaseAuth.instance.currentUser;
          await user?.updateDisplayName(username);
          await user?.reload(); // refresh local user data
          user = FirebaseAuth.instance.currentUser;

          // Sign-in and out to propogate changes
          await FirebaseAuth.instance.signOut();
          await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );
          /* This isn't working because of permissions

          // Store the user
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user!.uid)
              .set({
                'uid': user.uid,
                'email': user.email,
                'username': username,
                'createdAt': FieldValue.serverTimestamp(),
              });

          */
        } on FirebaseAuthException catch (e) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.message ?? 'Signup failed')));
        }
      },
      child: Text(
        'Sign Up',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }

  // -------------------
  // Sign In Link
  // -------------------
  Widget _signinText(BuildContext context, ThemeData theme) {
    return Center(
      child: RichText(
        text: TextSpan(
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
          children: [
            const TextSpan(text: "Already have an account? "),
            TextSpan(
              text: "Log In",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  Navigator.pushNamed(context, '/login');
                },
            ),
          ],
        ),
      ),
    );
  }
}
