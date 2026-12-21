
import 'package:flutter/material.dart';

import '../../../core/storage/colours.dart';
import '../../../data/controllers/customer_profile_controller.dart';
import '../../../data/controllers/login_controller.dart';
import '../login/login_page.dart';

import '../../../data/models/customer_profile_model.dart';

class CustomerProfilePage extends StatefulWidget {
  const CustomerProfilePage({super.key});

  @override
  State<CustomerProfilePage> createState() =>
      _CustomerProfilePageState();
}

class _CustomerProfilePageState extends State<CustomerProfilePage> {
  final CustomerProfileController controller = CustomerProfileController.instance;

  final TextEditingController firstNameController = TextEditingController();

  final TextEditingController lastNameController = TextEditingController();

  final TextEditingController mobileController = TextEditingController();

  final TextEditingController dobController = TextEditingController();

  String? selectedGender;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    // Do not request or display profile data for a signed-out visitor.
    if (!LoginController.instance.isLoggedIn) return;

    final success = await controller.fetchProfile();

    if (!mounted) return;

    if (success && controller.profile != null) {
      _setProfileData(controller.profile!);
    }
  }

  void _setProfileData(CustomerProfileModel profile) {
    firstNameController.text = profile.firstName;
    lastNameController.text = profile.lastName;
    mobileController.text = profile.mobile;
    dobController.text = profile.dateOfBirth ?? '';
    selectedGender = profile.gender;

    setState(() {});
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    mobileController.dispose();
    dobController.dispose();
    super.dispose();
  }
  Future<void> _selectDate() async {
    DateTime initialDate = DateTime(2000, 1, 1);

    if (dobController.text.isNotEmpty) {
      try {
        initialDate = DateTime.parse(dobController.text);
      } catch (_) {}
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: colours.burgundy,
              onPrimary: Colors.white,
              surface: colours.cream,
              onSurface: colours.deepBurgundy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        dobController.text =
            '${picked.year.toString().padLeft(4, '0')}-'
            '${picked.month.toString().padLeft(2, '0')}-'
            '${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _saveProfile() async {
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final mobile = mobileController.text.trim();
    if (firstName.isEmpty ||
    !RegExp(r'^[a-zA-Z ]+$').hasMatch(firstName) ||
    firstName.trim().length < 2) {
  _showMessage('Enter a valid first name (letters only).');
  return;
}

if (lastName.isEmpty ||
    !RegExp(r'^[a-zA-Z ]+$').hasMatch(lastName) ||
    lastName.trim().length < 2) {
  _showMessage('Enter a valid last name (letters only).');
  return;
}

    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(mobile)) {
  _showMessage('Enter a valid 10-digit mobile number.');
  return;
}

    final success = await controller.updateProfile(
      firstName: firstName,
      lastName: lastName,
      mobile: mobile,
      gender: selectedGender,
      dateOfBirth: dobController.text.isEmpty
          ? null
          : dobController.text,
    );

    if (!mounted) return;

if (success) {
  _showMessage(
    'Your profile has been updated successfully.',
    isSuccess: true,
  );
} else {
  _showMessage(
    controller.errorMessage ?? 'Unable to update profile.',
  );
}  }

  void _showMessage(String message, {bool isSuccess = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: isSuccess
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFF9D3030),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
          padding: EdgeInsets.zero,
        ),
      );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 24),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 22,
            decoration: BoxDecoration(
              color: colours.gold,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: colours.deepBurgundy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController textController,
    required IconData icon,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: colours.deepBurgundy,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: textController,
          readOnly: readOnly,
          onTap: onTap,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              color: colours.gold,
              size: 20,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE8DED5)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE8DED5)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: colours.gold,
                width: 1.5,
              ),
            ),
            suffixIcon: readOnly
                ? const Icon(
                    Icons.lock_outline,
                    size: 17,
                    color: Colors.grey,
                  )
                : null,
          ),
        ),
      ],
    );
  }
  Widget _buildGenderDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gender',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: colours.deepBurgundy,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selectedGender,
          decoration: InputDecoration(
            prefixIcon: const Icon(
              Icons.person_outline,
              color: colours.gold,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE8DED5)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE8DED5)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: colours.gold,
                width: 1.5,
              ),
            ),
          ),
          hint: const Text('Select gender'),
          items: const [
            DropdownMenuItem(value: 'Male', child: Text('Male')),
            DropdownMenuItem(value: 'Female', child: Text('Female')),
            DropdownMenuItem(value: 'Other', child: Text('Other')),
          ],
          onChanged: (value) {
            setState(() {
              selectedGender = value;
            });
          },
        ),
      ],
    );
  }

  Widget _verificationRow(String title, bool verified) {
    return Row(
      children: [
        Icon(
          verified ? Icons.verified : Icons.info_outline,
          size: 18,
          color: verified ? Colors.green : Colors.orange,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: colours.deepBurgundy,
              fontSize: 13,
            ),
          ),
        ),
        Text(
          verified ? 'Verified' : 'Not verified',
          style: TextStyle(
            color: verified ? Colors.green : Colors.orange.shade800,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
  Widget _buildProfileContent(CustomerProfileModel profile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PROFILE HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      colours.deepBurgundy,
                      colours.burgundy,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colours.gold,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 43,
                        backgroundColor: colours.cream,
                        backgroundImage:
                            profile.profilePicture != null &&
                                    profile.profilePicture!.isNotEmpty
                                ? NetworkImage(profile.profilePicture!)
                                : null,
                        child: profile.profilePicture == null ||
                                profile.profilePicture!.isEmpty
                            ? const Icon(
                                Icons.person,
                                size: 45,
                                color: colours.burgundy,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      profile.fullName.isEmpty
                          ? profile.username
                          : profile.fullName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '@${profile.username}',
                      style: const TextStyle(
                        color: Color(0xFFE8D5C2),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: colours.gold,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        'CHRIST ZONE CUSTOMER',
                        style: TextStyle(
                          color: colours.deepBurgundy,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _sectionTitle('Personal Information'),
              _buildTextField(
                label: 'First Name',
                textController: firstNameController,
                icon: Icons.person_outline,
              ),

              const SizedBox(height: 16),

              _buildTextField(
                label: 'Last Name',
                textController: lastNameController,
                icon: Icons.person_outline,
              ),

              const SizedBox(height: 16),

              _buildTextField(
                label: 'Username',
                textController: TextEditingController(
                  text: profile.username,
                ),
                icon: Icons.account_circle_outlined,
                readOnly: true,
              ),

              const SizedBox(height: 16),

              _buildTextField(
                label: 'Email Address',
                textController: TextEditingController(
                  text: profile.email,
                ),
                icon: Icons.email_outlined,
                readOnly: true,
              ),

              const SizedBox(height: 16),

              _buildTextField(
                label: 'Mobile Number',
                textController: mobileController,
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 16),

              _buildGenderDropdown(),

              const SizedBox(height: 16),

              _buildTextField(
                label: 'Date of Birth',
                textController: dobController,
                icon: Icons.calendar_month_outlined,
                readOnly: true,
                onTap: _selectDate,
              ),

              _sectionTitle('Account Verification'),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE8DED5)),
                ),
                child: _verificationRow(
                  'Email Verification',
                  profile.isEmailVerified,
                ),
              ),

              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: AnimatedBuilder(
                  animation: controller,
                  builder: (context, child) {
                    return ElevatedButton(
                      onPressed: controller.isUpdating
                          ? null
                          : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colours.burgundy,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            colours.burgundy.withOpacity(0.6),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: controller.isUpdating
                          ? const SizedBox(
                              width: 23,
                              height: 23,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.save_outlined),
                                SizedBox(width: 10),
                                Text(
                                  'SAVE CHANGES',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
Widget _buildGuestContent() {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.person_outline,
          size: 65,
          color: colours.burgundy,
        ),
        const SizedBox(height: 20),
        const Text(
          'Welcome to CHRIST ZONE',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: colours.deepBurgundy,
          ),
        ),
        const SizedBox(height: 10),
        const Text('Your faith. Your style. Your account.'),
        const SizedBox(height: 25),
        ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ChristZoneLoginPage(),
              ),
            );
          },
          child: const Text('LOGIN / SIGNUP'),
        ),
      ],
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colours.cream,
      appBar: AppBar(
        backgroundColor: colours.deepBurgundy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: colours.gold),
      ),
      body: AnimatedBuilder(
        animation: Listenable.merge([
          controller,
          LoginController.instance,
        ]),
        builder: (context, child) {
          if (!LoginController.instance.isLoggedIn) {
            return _buildGuestContent();
          }

          if (controller.isLoading && controller.profile == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: colours.burgundy,
              ),
            );
          }

          if (controller.errorMessage != null &&
              controller.profile == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 50,
                      color: colours.burgundy,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      controller.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadProfile,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (controller.profile == null) {
            return const Center(
              child: Text('No profile information available.'),
            );
          }

          return _buildProfileContent(controller.profile!);
        },
      ),
    );
  }
}
