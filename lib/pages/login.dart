import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool loading = false;
  String? errorMessage;
  String? successMessage;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Future<void> signInWithGoogle() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      errorMessage = null;
      successMessage = null;
    });

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        if (mounted) {
          setState(() => loading = false);
        }
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = "Google sign-in failed. Please try again";
        });
      }
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> _signIn() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      errorMessage = null;
      successMessage = null;
    });

    final String emailAddress = _emailController.text.trim();
    final String password = _passwordController.text.trim();

    if (emailAddress.isEmpty || password.isEmpty) {
      if (mounted) {
        setState(() {
          errorMessage = "Please enter both email and password";
          loading = false;
        });
      }
      return;
    }

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailAddress,
        password: password,
      );
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          switch (e.code) {
            case 'user-not-found':
              errorMessage = 'No user found with this email';
              break;
            case 'wrong-password':
              errorMessage = 'Incorrect password';
              break;
            case 'invalid-email':
              errorMessage = 'The email address is invalid';
              break;
            default:
              errorMessage = 'Authentication failed';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'An unexpected error occurred';
        });
      }
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> _signUp() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      errorMessage = null;
      successMessage = null;
    });

    final String emailAddress = _emailController.text.trim();
    final String password = _passwordController.text.trim();

    if (emailAddress.isEmpty || password.isEmpty) {
      if (mounted) {
        setState(() {
          errorMessage = "Please enter both email and password";
          loading = false;
        });
      }
      return;
    }

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailAddress,
        password: password,
      );
      if (mounted) {
        setState(() {
          successMessage = "Account created successfully!";
        });
        Navigator.pushReplacementNamed(context, '/home');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          switch (e.code) {
            case 'weak-password':
              errorMessage = 'The password is too weak';
              break;
            case 'email-already-in-use':
              errorMessage = 'An account already exists for this email';
              break;
            case 'invalid-email':
              errorMessage = 'The email address is invalid';
              break;
            default:
              errorMessage = 'Authentication failed';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'An unexpected error occurred';
        });
      }
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final String emailAddress = _emailController.text.trim();

    if (emailAddress.isEmpty) {
      if (mounted) {
        setState(() {
          errorMessage = 'Please enter your email first';
        });
      }
      return;
    }

    if (!mounted) return;
    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: emailAddress);
      if (mounted) {
        setState(() {
          successMessage = 'Password reset email sent! Check your "spam"';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Error! Try to contact staff or Try again later';
        });
      }
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0B132B), Color(0xFF6C63FF)],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(left: 30, right: 30, top: 30),
                child: Column(
                  children: [
                    const Text(
                      "🌙 Luma",
                      style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 80),

                    ElevatedButton.icon(
                      onPressed: loading ? null : signInWithGoogle,
                      icon: Image.asset('assets/google_logo.png', height: 28),
                      label: const Text(
                        "Sign in with Google",
                        style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 70),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                        elevation: 8,
                      ),
                    ),

                    const SizedBox(height: 60),

                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Email",
                        hintStyle: const TextStyle(color: Colors.white70),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.1),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(35),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      ),
                    ),
                    const SizedBox(height: 20),

                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Password",
                        hintStyle: const TextStyle(color: Colors.white70),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.1),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(35),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      ),
                    ),
                    const SizedBox(height: 40),

                    ElevatedButton(
                      onPressed: loading ? null : _signIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 70),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                        elevation: 8,
                      ),
                      child: const Text(
                        "Sign In",
                        style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                    ),

                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: loading ? null : _signUp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 70),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                        elevation: 8,
                      ),
                      child: const Text(
                        "Create Account",
                        style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                    ),

                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: loading ? null : _resetPassword,
                      child: const Text(
                        "Forgot password?",
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    ),

                    const SizedBox(height: 40),

                    if (successMessage != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green),
                        ),
                        child: Text(
                          successMessage!,
                          style: const TextStyle(color: Colors.green, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ),

                    if (errorMessage != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(top: 12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red),
                        ),
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ),

                    const SizedBox(height: 40),

                    const Text(
                      "Your private dream journal\nSecure • Simple • Yours",
                      style: TextStyle(color: Colors.white70, fontSize: 18),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),

          // Full screen loading overlay
          if (loading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
                      strokeWidth: 5,
                    ),
                    SizedBox(height: 24),
                    Text(
                      "Processing...",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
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
}