import 'package:flutter/material.dart';

import '../controller/signinscreen_controller.dart';
import '../model/signin_model.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => SignInState();
}

class SignInState extends State<SignInScreen> {
  late SignInModel model;
  late SignInScreenController con;

  final formKey = GlobalKey<FormState>();

  bool showPassword = false;

  static const Color ecoGreen = Color(0xFF09510A);

  @override
  void initState() {
    super.initState();

    model = SignInModel();
    con = SignInScreenController(this);
  }

  void callSetState(VoidCallback fn) {
    setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F5),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // EcoPulse branding
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.energy_savings_leaf,
                        size: 38,
                        color: ecoGreen,
                      ),

                      SizedBox(width: 10),

                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'EcoPulse',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: ecoGreen,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Sign In card
                  Container(
                    padding: const EdgeInsets.all(25),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 18,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Welcome icon
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(18),

                            decoration: const BoxDecoration(
                              color: Color(0xFFE8F3E8),
                              shape: BoxShape.circle,
                            ),

                            child: const Icon(
                              Icons.home_outlined,
                              color: ecoGreen,
                              size: 38,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Welcome Back!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Sign in to continue your smart energy journey.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blueGrey,
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Authentication form
                        Form(
                          key: formKey,

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Email Address',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 8),

                              TextFormField(
                                decoration: InputDecoration(
                                  hintText: 'Enter your email',
                                  prefixIcon: const Icon(
                                    Icons.email_outlined,
                                    color: ecoGreen,
                                  ),

                                  filled: true,
                                  fillColor: const Color(0xFFF7FAF7),

                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),

                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),

                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: ecoGreen,
                                      width: 2,
                                    ),
                                  ),
                                ),

                                keyboardType: TextInputType.emailAddress,
                                autocorrect: false,
                                validator: model.validateEmail,
                                onSaved: model.saveEmail,
                              ),

                              const SizedBox(height: 20),

                              const Text(
                                'Password',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 8),

                              TextFormField(
                                obscureText: !showPassword,
                                autocorrect: false,
                                validator: model.validatePassword,
                                onSaved: model.savePassword,

                                decoration: InputDecoration(
                                  hintText: 'Enter your password',

                                  prefixIcon: const Icon(
                                    Icons.lock_outline,
                                    color: ecoGreen,
                                  ),

                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      showPassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: Colors.blueGrey,
                                    ),

                                    onPressed: () {
                                      setState(() {
                                        showPassword = !showPassword;
                                      });
                                    },
                                  ),

                                  filled: true,
                                  fillColor: const Color(0xFFF7FAF7),

                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),

                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),

                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: ecoGreen,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 28),

                              // Sign In button
                              SizedBox(
                                width: double.infinity,
                                height: 52,

                                child: ElevatedButton(
                                  onPressed: model.inProgress
                                      ? null
                                      : con.signIn,

                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: ecoGreen,
                                    foregroundColor: Colors.white,

                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),

                                  child: model.inProgress
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          'Sign In',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Sign Up navigation
                              // Wrap moves the button onto its own line
                              // instead of overflowing on narrow screens.
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Text(
                                    'New to EcoPulse?',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.blueGrey,
                                      fontSize: 13,
                                    ),
                                  ),

                                  TextButton(
                                    onPressed: con.gotoCreateAccount,

                                    child: const Text(
                                      'Create Account',
                                      style: TextStyle(
                                        color: ecoGreen,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Smarter Energy. Better Living.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.blueGrey, fontSize: 13),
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
