import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/user.dart';

class RegisterScreen extends StatefulWidget {
	const RegisterScreen({super.key});

	@override
	State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
	final _usernameController = TextEditingController();
	final _passwordController = TextEditingController();
	final _emailController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
	final _dateController = TextEditingController();
	final _formKey = GlobalKey<FormState>();
	DateTime? _selectedDate;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Requis';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) return 'Email invalide';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Requis';
    if (value.length < 6) return 'Le mot de passe doit contenir au moins 6 caractères';
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value != _passwordController.text) {
      return 'Les mots de passe ne correspondent pas';
    }
    return null;
  }

	Future<void> _register() async {
		if (!_formKey.currentState!.validate()) return;
		try {
			final db = DatabaseHelper.instance;
			final newUser = User(
          username: _usernameController.text.trim(),
          password: _passwordController.text.trim(), 
          email: _emailController.text.trim(), 
          dateNaissance: _dateController.text.trim()
        );
			await db.insertUser(newUser);
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Compte créé avec succès'))
          );
				Navigator.pop(context);
			}
		} catch (e) {
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString().replaceFirst('Exception: ', '')))
          );
			}
		}
	}

	Future<void> _selectDate() async {
		final date = await showDatePicker(
			context: context,
			initialDate: _selectedDate ?? DateTime.now().subtract(const Duration(days: 365 * 18)),
			firstDate: DateTime(1900),
			lastDate: DateTime.now(),
		);
		if (date != null) {
			setState(() {
				_selectedDate = date;
				_dateController.text = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
			});
		}
	}

	@override
	Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('Créer un compte')),
            body: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Card(
                        margin: const EdgeInsets.all(16),
                        child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Form(
                                key: _formKey,
                                child: Column(mainAxisSize: MainAxisSize.min, children: [
                                    TextFormField(
                                      controller: _usernameController,
                                      decoration: const InputDecoration(
                                        labelText: 'Nom d\'utilisateur',
                                        prefixIcon: Icon(Icons.person_outline),
                                        hintText: 'Entrez votre nom d\'utilisateur',
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Veuillez entrer un nom d\'utilisateur';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      controller: _emailController,
                                      decoration: const InputDecoration(
                                        labelText: 'Email', 
                                        prefixIcon: Icon(Icons.email_outlined),
                                        hintText: 'exemple@domaine.com',
                                      ),
                                      keyboardType: TextInputType.emailAddress,
                                      validator: _validateEmail,
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      controller: _passwordController,
                                      decoration: InputDecoration(
                                        labelText: 'Mot de passe',
                                        prefixIcon: const Icon(Icons.lock_outline),
                                        suffixIcon: IconButton(
                                          icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                                          onPressed: () {
                                            setState(() {
                                              _obscurePassword = !_obscurePassword;
                                            });
                                          },
                                        ),
                                      ),
                                      obscureText: _obscurePassword,
                                      validator: _validatePassword,
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      controller: _confirmPasswordController,
                                      decoration: InputDecoration(
                                        labelText: 'Confirmer le mot de passe',
                                        prefixIcon: const Icon(Icons.lock_outline),
                                        suffixIcon: IconButton(
                                          icon: Icon(_obscureConfirmPassword ? Icons.visibility : Icons.visibility_off),
                                          onPressed: () {
                                            setState(() {
                                              _obscureConfirmPassword = !_obscureConfirmPassword;
                                            });
                                          },
                                        ),
                                      ),
                                      obscureText: _obscureConfirmPassword,
                                      validator: _validateConfirmPassword,
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                        controller: _dateController,
                                        decoration: const InputDecoration(labelText: 'Date de naissance', prefixIcon: Icon(Icons.cake_outlined)),
                                        readOnly: true,
                                        onTap: _selectDate,
                                        validator: (v) => (v == null || v.isEmpty) ? 'Requis' : null,
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton(onPressed: _register, child: const Text('Créer')),
                                ]),
                            ),
                        ),
                    ),
                ),
              ),
            ),
          );
  }
}
