import 'package:flutter/material.dart';
import '../widgets/textFieldInput.dart';
import '../utils/username_generator.dart';
import 'dart:core';

class Registration extends StatefulWidget {
  const Registration({super.key});

  @override
  State<Registration> createState() => _RegistrationState();
}

class _RegistrationState extends State<Registration> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final _registrationFormKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 500,
        height: 400,
        child: Card(
          color: Colors.purple.shade100,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Form(
            key: _registrationFormKey,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  MyTextField(hint: 'Name:', controller: _nameController),
                  MyTextField(hint: 'Email:', controller: _emailController),
                  MyTextField(hint: 'Phone:', controller: _phoneController),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 2.0,
                      horizontal: 16.0,
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        // Validator returns true if form is valid, false if not
                        if (_registrationFormKey.currentState!.validate()) {
                          String username = await generateUsername();
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(
                                'Welcome ${_nameController.text}!',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              content: Text(
                                "You're new username is\n\n${username}",
                                textAlign: TextAlign.center,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      child: Text(
                        'Submit',
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium, // use theme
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
