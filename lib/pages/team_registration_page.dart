import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class TeamRegistrationPage extends StatefulWidget {
  const TeamRegistrationPage({super.key});

  @override
  State<TeamRegistrationPage> createState() => _TeamRegistrationPageState();
}

class _TeamRegistrationPageState extends State<TeamRegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _firestoreService = FirestoreService();
  
  // Team credentials
  final _teamNameController = TextEditingController();
  final _teamEmailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // Project details
  final _projectNameController = TextEditingController();
  final _projectDescriptionController = TextEditingController();
  
  // Member controllers (max 4 members)
  final List<Map<String, TextEditingController>> _memberControllers = [];
  int _memberCount = 2; // Start with 2 members (minimum)
  
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize with 2 members
    for (int i = 0; i < 2; i++) {
      _addMemberControllers();
    }
  }

  void _addMemberControllers() {
    _memberControllers.add({
      'name': TextEditingController(),
      'email': TextEditingController(),
      'phone': TextEditingController(),
      'institution': TextEditingController(),
      'role': TextEditingController(),
    });
  }

  void _addMember() {
    if (_memberCount < 4) {
      setState(() {
        _memberCount++;
        _addMemberControllers();
      });
    }
  }

  void _removeMember() {
    if (_memberCount > 2) {
      setState(() {
        _memberCount--;
        // Dispose controllers
        final controllers = _memberControllers.removeLast();
        controllers.forEach((key, controller) => controller.dispose());
      });
    }
  }

  @override
  void dispose() {
    _teamNameController.dispose();
    _teamEmailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _projectNameController.dispose();
    _projectDescriptionController.dispose();
    
    for (var memberControllers in _memberControllers) {
      memberControllers.forEach((key, controller) => controller.dispose());
    }
    super.dispose();
  }

  Future<void> _registerTeam() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Prepare member data
      List<Map<String, String>> members = [];
      for (int i = 0; i < _memberCount; i++) {
        members.add({
          'name': _memberControllers[i]['name']!.text.trim(),
          'email': _memberControllers[i]['email']!.text.trim(),
          'phone': _memberControllers[i]['phone']!.text.trim(),
          'institution': _memberControllers[i]['institution']!.text.trim(),
          'role': _memberControllers[i]['role']!.text.trim(),
        });
      }

      // Create team
      final teamId = await _firestoreService.addTeam(
        teamName: _teamNameController.text.trim(),
        email: _teamEmailController.text.trim(),
        members: members,
        projectName: _projectNameController.text.trim(),
        projectDescription: _projectDescriptionController.text.trim(),
      );

      setState(() => _isLoading = false);

      if (teamId != null) {
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Team registered successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          
          // Navigate back to login
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Registration failed. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Team Registration',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                const Text(
                  'Register Your Team',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'All team members will share the same login credentials',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 32),

                // Team Credentials Section
                _buildSectionHeader('Team Credentials'),
                const SizedBox(height: 16),
                
                _buildTextField(
                  controller: _teamNameController,
                  label: 'Team Name',
                  hint: 'e.g., Code Crusaders',
                  icon: Icons.group,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter team name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                _buildTextField(
                  controller: _teamEmailController,
                  label: 'Team Email (Shared Login)',
                  hint: 'team@example.com',
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter team email';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                _buildTextField(
                  controller: _passwordController,
                  label: 'Password (Shared)',
                  hint: 'Enter password',
                  icon: Icons.lock,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                _buildTextField(
                  controller: _confirmPasswordController,
                  label: 'Confirm Password',
                  hint: 'Re-enter password',
                  icon: Icons.lock_outline,
                  obscureText: _obscureConfirmPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                    },
                  ),
                  validator: (value) {
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 32),

                // Project Details Section
                _buildSectionHeader('Project Details (Optional)'),
                const SizedBox(height: 16),
                
                _buildTextField(
                  controller: _projectNameController,
                  label: 'Project Name',
                  hint: 'e.g., AI Health Monitor',
                  icon: Icons.code,
                ),
                const SizedBox(height: 16),
                
                _buildTextField(
                  controller: _projectDescriptionController,
                  label: 'Project Description',
                  hint: 'Brief description of your project',
                  icon: Icons.description,
                  maxLines: 3,
                ),
                
                const SizedBox(height: 32),

                // Team Members Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionHeader('Team Members ($_memberCount/4)'),
                    Row(
                      children: [
                        if (_memberCount > 2)
                          IconButton(
                            onPressed: _removeMember,
                            icon: const Icon(Icons.remove_circle, color: Colors.red),
                            tooltip: 'Remove member',
                          ),
                        if (_memberCount < 4)
                          IconButton(
                            onPressed: _addMember,
                            icon: const Icon(Icons.add_circle, color: Colors.green),
                            tooltip: 'Add member',
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Member Forms
                ...List.generate(_memberCount, (index) {
                  return _buildMemberForm(index);
                }),

                const SizedBox(height: 32),

                // Register Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _registerTeam,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Register Team',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Already have an account? Login',
                      style: TextStyle(color: Colors.black),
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

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey[600]),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Widget _buildMemberForm(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Member ${index + 1}${index == 0 ? ' (Team Lead)' : ''}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          
          _buildTextField(
            controller: _memberControllers[index]['name']!,
            label: 'Full Name',
            hint: 'John Doe',
            icon: Icons.person,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter name';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          
          _buildTextField(
            controller: _memberControllers[index]['email']!,
            label: 'Personal Email',
            hint: 'john@example.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter email';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          
          _buildTextField(
            controller: _memberControllers[index]['phone']!,
            label: 'Phone Number',
            hint: '+1234567890',
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter phone number';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          
          _buildTextField(
            controller: _memberControllers[index]['institution']!,
            label: 'Institution',
            hint: 'MIT',
            icon: Icons.school,
          ),
          const SizedBox(height: 12),
          
          _buildTextField(
            controller: _memberControllers[index]['role']!,
            label: 'Role in Team',
            hint: 'Frontend Developer',
            icon: Icons.work,
          ),
        ],
      ),
    );
  }
}
