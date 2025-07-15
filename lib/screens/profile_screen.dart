import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/user_profile.dart';
import '../providers/settings_provider.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  final bool isEditing;

  const ProfileScreen({Key? key, this.isEditing = false}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();

  String _name = '';
  int _age = 30;
  String _gender = 'Male';
  String _fitnessLevel = 'Beginner';
  String _fitnessGoal = 'Lose weight';
  String _equipment = 'No equipment (bodyweight only)';
  int _workoutDaysPerWeek = 3;

  final List<String> _genderOptions = ['Male', 'Female', 'Other'];
  final List<String> _fitnessLevels = ['Beginner', 'Intermediate', 'Advanced'];
  final List<String> _fitnessGoals = [
    'Lose weight',
    'Build muscle',
    'Improve cardio',
    'Increase flexibility',
    'Maintain fitness',
  ];
  final List<String> _equipmentOptions = [
    'No equipment (bodyweight only)',
    'Basic home equipment (dumbbells, resistance bands)',
    'Full gym access',
  ];
  final List<int> _workoutDaysOptions = [1, 2, 3, 4, 5, 6, 7];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    setState(() {
      _isLoading = true;
    });

    // If editing, load existing profile data
    if (widget.isEditing) {
      final profile =
          Provider.of<SettingsProvider>(context, listen: false).userProfile;
      if (profile != null) {
        setState(() {
          _name = profile.name;
          _nameController.text = profile.name;
          _age = profile.age;
          _ageController.text = profile.age.toString();
          _gender = profile.gender;
          _fitnessLevel = profile.fitnessLevel;
          _fitnessGoal = profile.fitnessGoal;
          _equipment = profile.equipment;
          _workoutDaysPerWeek = profile.workoutDaysPerWeek;
        });
      }
    } else {
      _nameController.text = _name;
      _ageController.text = _age.toString();
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Profile' : 'Your Profile'),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors:
                  isDarkMode ? AppTheme.gradientDark : AppTheme.gradientLight,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors:
                        isDarkMode
                            ? [colorScheme.background, colorScheme.background]
                            : [Colors.white, Colors.grey.shade50],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(20.0),
                    children: [
                      _buildHeaderText(context)
                          .animate()
                          .fadeIn(duration: 600.ms, curve: Curves.easeOutQuad)
                          .slideY(
                            begin: 0.2,
                            end: 0,
                            duration: 600.ms,
                            curve: Curves.easeOutQuad,
                          ),
                      const SizedBox(height: 24),

                      _buildFormSection(
                            title: 'Basic Information',
                            children: [
                              _buildNameField(),
                              const SizedBox(height: 16),
                              _buildAgeField(),
                              const SizedBox(height: 16),
                              _buildGenderField(),
                            ],
                          )
                          .animate()
                          .fadeIn(
                            duration: 600.ms,
                            curve: Curves.easeOutQuad,
                            delay: 200.ms,
                          )
                          .slideY(
                            begin: 0.2,
                            end: 0,
                            duration: 600.ms,
                            curve: Curves.easeOutQuad,
                            delay: 200.ms,
                          ),
                      const SizedBox(height: 24),

                      _buildFormSection(
                            title: 'Fitness Profile',
                            children: [
                              _buildFitnessLevelField(),
                              const SizedBox(height: 16),
                              _buildFitnessGoalField(),
                              const SizedBox(height: 16),
                              _buildEquipmentField(),
                            ],
                          )
                          .animate()
                          .fadeIn(
                            duration: 600.ms,
                            curve: Curves.easeOutQuad,
                            delay: 300.ms,
                          )
                          .slideY(
                            begin: 0.2,
                            end: 0,
                            duration: 600.ms,
                            curve: Curves.easeOutQuad,
                            delay: 300.ms,
                          ),
                      const SizedBox(height: 24),

                      _buildFormSection(
                            title: 'Workout Schedule',
                            children: [_buildWorkoutDaysField()],
                          )
                          .animate()
                          .fadeIn(
                            duration: 600.ms,
                            curve: Curves.easeOutQuad,
                            delay: 400.ms,
                          )
                          .slideY(
                            begin: 0.2,
                            end: 0,
                            duration: 600.ms,
                            curve: Curves.easeOutQuad,
                            delay: 400.ms,
                          ),
                      const SizedBox(height: 40),

                      _buildSaveButton()
                          .animate()
                          .fadeIn(
                            duration: 600.ms,
                            curve: Curves.easeOutQuad,
                            delay: 500.ms,
                          )
                          .slideY(
                            begin: 0.2,
                            end: 0,
                            duration: 600.ms,
                            curve: Curves.easeOutQuad,
                            delay: 500.ms,
                          ),

                      if (widget.isEditing)
                        Padding(
                          padding: const EdgeInsets.only(top: 20.0),
                          child: _buildRefreshWorkoutPlanButton()
                              .animate()
                              .fadeIn(
                                duration: 600.ms,
                                curve: Curves.easeOutQuad,
                                delay: 600.ms,
                              )
                              .slideY(
                                begin: 0.2,
                                end: 0,
                                duration: 600.ms,
                                curve: Curves.easeOutQuad,
                                delay: 600.ms,
                              ),
                        ),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildHeaderText(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isEditing ? 'Update your profile' : 'Tell us about yourself',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: colorScheme.onBackground,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.isEditing
              ? 'Make changes to customize your workout experience'
              : 'We\'ll create a personalized workout plan just for you',
          style: TextStyle(
            fontSize: 16,
            color:
                theme.brightness == Brightness.dark
                    ? Colors.grey.shade300
                    : Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget _buildFormSection({
    required String title,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 2,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Name',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _nameController,
          decoration: InputDecoration(
            hintText: 'Enter your name',
            prefixIcon: const Icon(Icons.person),
          ),
          textCapitalization: TextCapitalization.words,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your name';
            }
            return null;
          },
          onSaved: (value) {
            _name = value!;
          },
        ),
      ],
    );
  }

  Widget _buildAgeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Age',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _ageController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Enter your age',
            prefixIcon: const Icon(Icons.calendar_today),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your age';
            }
            final age = int.tryParse(value);
            if (age == null || age < 1 || age > 120) {
              return 'Please enter a valid age';
            }
            return null;
          },
          onSaved: (value) {
            _age = int.parse(value!);
          },
        ),
      ],
    );
  }

  Widget _buildGenderField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gender',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          decoration: InputDecoration(prefixIcon: const Icon(Icons.people)),
          value: _gender,
          isExpanded: true,
          items:
              _genderOptions.map((gender) {
                return DropdownMenuItem(value: gender, child: Text(gender));
              }).toList(),
          onChanged: (value) {
            setState(() {
              _gender = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildFitnessLevelField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fitness Level',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.fitness_center),
          ),
          value: _fitnessLevel,
          isExpanded: true,
          items:
              _fitnessLevels.map((level) {
                return DropdownMenuItem(value: level, child: Text(level));
              }).toList(),
          onChanged: (value) {
            setState(() {
              _fitnessLevel = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildFitnessGoalField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fitness Goal',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          decoration: InputDecoration(prefixIcon: const Icon(Icons.flag)),
          value: _fitnessGoal,
          isExpanded: true,
          items:
              _fitnessGoals.map((goal) {
                return DropdownMenuItem(value: goal, child: Text(goal));
              }).toList(),
          onChanged: (value) {
            setState(() {
              _fitnessGoal = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildEquipmentField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Available Equipment',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.sports_gymnastics),
          ),
          value: _equipment,
          isExpanded: true,
          items:
              _equipmentOptions.map((equipment) {
                return DropdownMenuItem(
                  value: equipment,
                  child: Text(equipment),
                );
              }).toList(),
          onChanged: (value) {
            setState(() {
              _equipment = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildWorkoutDaysField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Workout Days per Week',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.calendar_month),
          ),
          value: _workoutDaysPerWeek,
          isExpanded: true,
          items:
              _workoutDaysOptions.map((days) {
                return DropdownMenuItem(
                  value: days,
                  child: Text('$days ${days == 1 ? 'day' : 'days'}'),
                );
              }).toList(),
          onChanged: (value) {
            setState(() {
              _workoutDaysPerWeek = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ElevatedButton(
      onPressed: _saveProfile,
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 2,
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline, size: 24),
          SizedBox(width: 12),
          Text(
            'Save Profile',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildRefreshWorkoutPlanButton() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return OutlinedButton(
      onPressed: _refreshWorkoutPlan,
      style: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.primary,
        side: BorderSide(color: colorScheme.primary),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.refresh, size: 24),
          SizedBox(width: 12),
          Text(
            'Refresh Workout Plan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Save form data
    _formKey.currentState!.save();

    // Create user profile with the correct parameters
    final userProfile = UserProfile(
      name: _nameController.text.trim(),
      age: _age,
      gender: _gender,
      fitnessLevel: _fitnessLevel,
      fitnessGoal: _fitnessGoal,
      equipment: _equipment,
      workoutDaysPerWeek: _workoutDaysPerWeek,
    );

    if (!mounted) return;

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Save to provider
      final settingsProvider = Provider.of<SettingsProvider>(
        context,
        listen: false,
      );
      await settingsProvider.saveUserProfile(userProfile);

      // Handle generation of workout plan if it's the first profile setup
      if (!widget.isEditing) {
        final workoutProvider = Provider.of<WorkoutProvider>(
          context,
          listen: false,
        );

        // Generate a workout plan for the new user
        await workoutProvider.generateWorkoutPlan(userProfile);

        // Mark onboarding as complete
        await settingsProvider.completeOnboarding();
      }

      // Close the loading dialog
      if (!mounted) return;
      Navigator.pop(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Profile updated successfully!'
                : 'Profile created successfully!',
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Navigate
      if (!mounted) return;
      widget.isEditing ? context.pop() : context.go('/');
    } catch (e) {
      // Close the loading dialog
      if (!mounted) return;
      Navigator.pop(context);

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _refreshWorkoutPlan() async {
    final userProfile =
        Provider.of<SettingsProvider>(context, listen: false).userProfile;

    if (userProfile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No user profile found'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final workoutProvider = Provider.of<WorkoutProvider>(
        context,
        listen: false,
      );
      await workoutProvider.generateWorkoutPlan(userProfile);

      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Workout plan refreshed successfully!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );

        // Navigate back to home screen
        if (context.mounted) {
          context.go('/');
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog

        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error refreshing workout plan: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
