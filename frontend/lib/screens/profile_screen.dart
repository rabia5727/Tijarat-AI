import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _budgetController = TextEditingController();
  final _emailController = TextEditingController();
  
  String? _selectedCity;
  List<String> _selectedCategories = [];
  List<String> _selectedOrigins = [];
  
  final List<String> _cities = ['Lahore', 'Karachi', 'Islamabad', 'Rawalpindi', 'Faisalabad', 'Multan'];
  final List<String> _categories = ['Electronics', 'Raw Materials', 'Machinery', 'Textiles'];
  final List<String> _origins = ['China', 'UAE', 'USA', 'Japan'];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _budgetController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final phone = prefs.getString('user_phone');
      
      if (phone != null) {
        try {
          final response = await ApiService.getUserProfile(phone);
          if (response['success'] == true && response['data'] != null) {
            final profile = response['data'];
            _updateControllersFromProfile(profile);
            setState(() {
              _isLoading = false;
            });
            return;
          }
        } catch (e) {
          print('Backend fetch failed, using local data: $e');
        }
        
        _loadFromSharedPreferences(prefs);
      } else {
        _setDefaultValues();
      }
      
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load profile: $e';
        _isLoading = false;
      });
    }
  }
  
  void _loadFromSharedPreferences(SharedPreferences prefs) {
    _nameController.text = prefs.getString('user_name') ?? 'Ahmed Khan';
    _phoneController.text = prefs.getString('user_phone') ?? '+923001234567';
    _cityController.text = prefs.getString('user_city') ?? 'Lahore';
    _budgetController.text = prefs.getString('user_budget') ?? '8,000,000';
    _emailController.text = prefs.getString('user_email') ?? 'ahmed.khan@tijarat.ai';
    _selectedCity = _cityController.text;
    _selectedCategories = prefs.getStringList('user_categories') ?? ['Electronics', 'Raw Materials'];
    _selectedOrigins = prefs.getStringList('user_origins') ?? ['China', 'UAE'];
  }
  
  void _updateControllersFromProfile(Map<String, dynamic> profile) {
    _nameController.text = profile['name'] as String? ?? 'Ahmed Khan';
    _phoneController.text = profile['phone'] as String? ?? '+923001234567';
    _cityController.text = profile['city'] as String? ?? 'Lahore';
    _budgetController.text = profile['budget'] as String? ?? '8,000,000';
    _emailController.text = profile['email'] as String? ?? 'ahmed.khan@tijarat.ai';
    _selectedCity = _cityController.text;
    _selectedCategories = List<String>.from(profile['categories'] ?? ['Electronics', 'Raw Materials']);
    _selectedOrigins = List<String>.from(profile['origins'] ?? ['China', 'UAE']);
  }
  
  void _setDefaultValues() {
    _nameController.text = 'Ahmed Khan';
    _phoneController.text = '+923001234567';
    _cityController.text = 'Lahore';
    _budgetController.text = '8,000,000';
    _emailController.text = 'ahmed.khan@tijarat.ai';
    _selectedCity = 'Lahore';
    _selectedCategories = ['Electronics', 'Raw Materials'];
    _selectedOrigins = ['China', 'UAE'];
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      // 🔥 Create properly typed variables
      final String name = _nameController.text.trim();
      final String phone = _phoneController.text;
      final String city = _selectedCity ?? _cityController.text;
      final String budget = _budgetController.text.trim();
      final String email = _emailController.text.trim();
      final List<String> categories = _selectedCategories;
      final List<String> origins = _selectedOrigins;
      
      final profileData = {
        'phone': phone,
        'name': name,
        'city': city,
        'budget': budget,
        'categories': categories,
        'origins': origins,
        'email': email,
      };
      
      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', name);
      await prefs.setString('user_phone', phone);
      await prefs.setString('user_city', city);
      await prefs.setString('user_budget', budget);
      await prefs.setString('user_email', email);
      await prefs.setStringList('user_categories', categories);
      await prefs.setStringList('user_origins', origins);
      
      // Try to save to backend
      try {
        await ApiService.saveUserProfile(profileData);
      } catch (e) {
        print('Backend save failed: $e');
      }
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile updated successfully!"),
          backgroundColor: Color(0xFF212121),
          behavior: SnackBarBehavior.floating,
        ),
      );
      
      Navigator.pop(context, true);
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to save profile: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... rest of your build method (same as before)
    // Just make sure the save button calls _saveProfile
    
    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F5F9),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF212121)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Profile Details",
          style: GoogleFonts.urbanist(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF212121)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Name
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Full Name'),
                      validator: (v) => v?.isEmpty == true ? 'Enter name' : null,
                    ),
                    const SizedBox(height: 16),
                    // Phone
                    TextFormField(
                      controller: _phoneController,
                      readOnly: true,
                      decoration: const InputDecoration(labelText: 'Phone Number'),
                    ),
                    const SizedBox(height: 16),
                    // City Dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedCity,
                      items: _cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setState(() => _selectedCity = v),
                      decoration: const InputDecoration(labelText: 'City'),
                    ),
                    const SizedBox(height: 16),
                    // Budget
                    TextFormField(
                      controller: _budgetController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Monthly Budget (PKR)'),
                    ),
                    const SizedBox(height: 16),
                    // Email
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 24),
                    // Categories
                    const Text('Product Categories'),
                    Wrap(
                      children: _categories.map((c) => FilterChip(
                        label: Text(c),
                        selected: _selectedCategories.contains(c),
                        onSelected: (s) {
                          setState(() {
                            if (s) {
                              _selectedCategories.add(c);
                            } else {
                              _selectedCategories.remove(c);
                            }
                          });
                        },
                      )).toList(),
                    ),
                    const SizedBox(height: 16),
                    // Origins
                    const Text('Import Origins'),
                    Wrap(
                      children: _origins.map((o) => FilterChip(
                        label: Text(o),
                        selected: _selectedOrigins.contains(o),
                        onSelected: (s) {
                          setState(() {
                            if (s) {
                              _selectedOrigins.add(o);
                            } else {
                              _selectedOrigins.remove(o);
                            }
                          });
                        },
                      )).toList(),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _saveProfile,
                      child: const Text('Save Changes'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}