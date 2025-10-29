import 'dart:math';
import 'package:flutter/material.dart';
import 'success_screen.dart';
import 'progress_tracker.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _dobController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;

  double _passwordStrength = 0.0;
  Color _strengthColor = Colors.red;
  String _strengthLabel = "Weak";

  double _completionProgress = 0.0;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  // 🗓 Date picker
  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = "${picked.day}/${picked.month}/${picked.year}";
        _updateProgress();
      });
    }
  }

  // 🧮 Calculate progress
  void _updateProgress() {
    int completed = 0;
    if (_nameController.text.isNotEmpty) completed++;
    if (_emailController.text.isNotEmpty) completed++;
    if (_dobController.text.isNotEmpty) completed++;
    if (_passwordController.text.isNotEmpty) completed++;
    setState(() {
      _completionProgress = completed / 4;
    });
  }

  // 🧠 Password strength
  void _checkPasswordStrength(String password) {
    double strength = 0;
    if (password.isEmpty) {
      strength = 0;
    } else if (password.length < 6) {
      strength = 0.25;
    } else if (password.length < 10) {
      strength = 0.5;
    } else {
      strength = 1.0;
    }

    Color color;
    String label;

    if (strength < 0.25) {
      color = Colors.red;
      label = "Weak";
    } else if (strength < 0.75) {
      color = Colors.orange;
      label = "Medium";
    } else {
      color = Colors.green;
      label = "Strong";
    }

    setState(() {
      _passwordStrength = strength;
      _strengthColor = color;
      _strengthLabel = label;
    });

    _updateProgress();
  }

  // 🚀 Submit
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return; // prevents callback after back navigation
        setState(() => _isLoading = false);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                SuccessScreen(userName: _nameController.text),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Your Account 🎉'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.tips_and_updates,
                          color: Colors.deepPurple[800]),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Complete your adventure profile!',
                          style: TextStyle(
                            color: Colors.deepPurple[800],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 🧭 Progress bar
                ProgressTracker(progress: _completionProgress),
                const SizedBox(height: 30),

                // 🎯 Animated fields
                AnimatedInputField(
                  controller: _nameController,
                  label: 'Adventure Name',
                  icon: Icons.person,
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Enter your name!' : null,
                  onChanged: (_) => _updateProgress(),
                ),
                const SizedBox(height: 20),

                AnimatedInputField(
                  controller: _emailController,
                  label: 'Email Address',
                  icon: Icons.email,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email!';
                    }
                    if (!value.contains('@') || !value.contains('.')) {
                      return 'Enter a valid email!';
                    }
                    return null;
                  },
                  onChanged: (_) => _updateProgress(),
                ),
                const SizedBox(height: 20),

                AnimatedInputField(
                  controller: _dobController,
                  label: 'Date of Birth',
                  icon: Icons.calendar_today,
                  readOnly: true,
                  onTap: _selectDate,
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Select a date!' : null,
                  onChanged: (_) => _updateProgress(),
                ),
                const SizedBox(height: 20),

                AnimatedInputField(
                  controller: _passwordController,
                  label: 'Secret Password',
                  icon: Icons.lock,
                  obscureText: !_isPasswordVisible,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter a password!';
                    }
                    if (value.length < 6) {
                      return 'At least 6 characters required';
                    }
                    return null;
                  },
                  onChanged: (value) => _checkPasswordStrength(value),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: Colors.deepPurple,
                    ),
                    onPressed: () => setState(
                        () => _isPasswordVisible = !_isPasswordVisible),
                  ),
                ),
                const SizedBox(height: 10),

                LinearProgressIndicator(
                  value: _passwordStrength,
                  backgroundColor: Colors.grey[300],
                  color: _strengthColor,
                  minHeight: 6,
                ),
                const SizedBox(height: 6),
                Text(
                  _strengthLabel,
                  style: TextStyle(color: _strengthColor),
                ),
                const SizedBox(height: 30),

                // Submit button
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: _isLoading ? 60 : double.infinity,
                  height: 60,
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.deepPurple),
                          ),
                        )
                      : ElevatedButton(
                          onPressed: _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Start My Adventure',
                                style: TextStyle(
                                    fontSize: 18, color: Colors.white),
                              ),
                              SizedBox(width: 10),
                              Icon(Icons.rocket_launch, color: Colors.white),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------
// ✨ AnimatedInputField with bounce + shake only
// ---------------------------------------------
class AnimatedInputField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?) validator;
  final Function(String)? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;
  final bool obscureText;
  final Widget? suffixIcon;

  const AnimatedInputField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.onChanged,
    this.readOnly = false,
    this.onTap,
    this.obscureText = false,
    this.suffixIcon,
  });

  @override
  State<AnimatedInputField> createState() => _AnimatedInputFieldState();
}

class _AnimatedInputFieldState extends State<AnimatedInputField>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bounceAnimation;
  bool _isValid = false;
  bool _isShaking = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.05)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
  }

  void _runBounce() {
    setState(() => _isValid = true);
    if (mounted) _controller.forward(from: 0);
  }

  void _runShake() {
    setState(() {
      _isValid = false;
      _isShaking = true;
    });
    if (mounted) {
      _controller.forward(from: 0).then((_) {
        if (mounted) setState(() => _isShaking = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final offset = _isShaking ? sin(_controller.value * 6 * pi) * 10 : 0.0;

        return Transform.translate(
          offset: Offset(offset, 0),
          child: Transform.scale(
            scale: _isValid ? _bounceAnimation.value : 1.0,
            child: TextFormField(
              controller: widget.controller,
              obscureText: widget.obscureText,
              readOnly: widget.readOnly,
              onTap: widget.onTap,
              onChanged: (value) {
                if (widget.onChanged != null) widget.onChanged!(value);
                final result = widget.validator(value);
                if (result == null || result.isEmpty) {
                  _runBounce(); // ✅ valid bounce
                } else {
                  _runShake(); // ❌ invalid shake
                }
              },
              decoration: InputDecoration(
                labelText: widget.label,
                prefixIcon: Icon(
                  widget.icon,
                  color: _isValid ? Colors.green : Colors.deepPurple,
                ),
                suffixIcon: _isValid
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : widget.suffixIcon,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              validator: widget.validator,
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
