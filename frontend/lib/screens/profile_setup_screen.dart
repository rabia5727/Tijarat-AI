import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'data_sources_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  final String phone;

  const ProfileSetupScreen({super.key, required this.phone});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _budgetController = TextEditingController();
  String? _selectedCity;

  final List<String> _cities = ['Lahore', 'Karachi', 'Islamabad', 'Rawalpindi', 'Faisalabad', 'Multan'];
  
  final List<String> _categories = ['Electronics', 'Raw Materials', 'Machinery', 'Textiles'];
  final Set<String> _selectedCategories = {'Electronics', 'Raw Materials'};

  final List<String> _origins = ['China', 'UAE', 'USA', 'Japan'];
  final Set<String> _selectedOrigins = {'China', 'UAE'};

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _saveProfileAndContinue() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isSaving = true;
    });

    try {
      // Get values as STRINGS directly (no map)
      final String name = _nameController.text.trim();
      final String phone = widget.phone;
      final String city = _selectedCity ?? '';
      final String budget = _budgetController.text.trim();
      final String email = '${name.toLowerCase().replaceAll(' ', '.')}@tijarat.ai';
      final List<String> categories = _selectedCategories.toList();
      final List<String> origins = _selectedOrigins.toList();
      
      // SAVE TO SHAREDPREFERENCES (directly with String values)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', name);
      await prefs.setString('user_phone', phone);
      await prefs.setString('user_city', city);
      await prefs.setString('user_budget', budget);
      await prefs.setString('user_email', email);
      await prefs.setStringList('user_categories', categories);
      await prefs.setStringList('user_origins', origins);
      
      // SAVE TO BACKEND
      final profileData = {
        'phone': phone,
        'name': name,
        'city': city,
        'budget': budget,
        'categories': categories,
        'origins': origins,
        'email': email,
      };
      
      try {
        await ApiService.saveUserProfile(profileData);
        print('✅ Profile saved to backend');
      } catch (e) {
        print('Backend save error (non-fatal): $e');
      }
      
      print('✅ Profile saved locally: $name');
      
      if (!mounted) return;
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DataSourcesScreen()),
      );
    } catch (e) {
      print('❌ Error: $e');
      setState(() {
        _isSaving = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error saving profile'),
          backgroundColor: Colors.red,
        ),
      );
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
          icon: const Icon(Icons.arrow_back, color: Color(0xFF212121)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Profile Setup",
          style: GoogleFonts.urbanist(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF212121),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Setup profile",
                style: GoogleFonts.urbanist(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF212121),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    "STEP 1 / 2",
                    style: GoogleFonts.urbanist(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF212121).withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: 0.5,
                      minHeight: 4,
                      backgroundColor: const Color(0xFFE6EFEF),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF212121)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildLabel("YOUR NAME"),
              const SizedBox(height: 8),
              _buildTextField(
                _nameController, 
                "Ahmed Khan",
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 24),
              _buildLabel("BUSINESS CITY"),
              const SizedBox(height: 8),
              _buildDropdown(_cities, _selectedCity, (val) => setState(() => _selectedCity = val)),
              
              const SizedBox(height: 24),
              _buildLabel("EMERGENCY BUDGET (PKR)"),
              const SizedBox(height: 8),
              _buildTextField(
                _budgetController, 
                "8,000,000", 
                keyboardType: TextInputType.number,
                prefix: "Rs. ",
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your budget';
                  }
                  final budget = int.tryParse(value);
                  if (budget != null && budget < 100000) {
                    return 'Minimum budget is PKR 100,000';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),
              _buildLabel("PRODUCT CATEGORIES"),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((c) => _buildChip(c, _selectedCategories)).toList(),
              ),

              const SizedBox(height: 24),
              _buildLabel("IMPORT ORIGINS"),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _origins.map((o) => _buildChip(o, _selectedOrigins)).toList(),
              ),

              const SizedBox(height: 48),
              SizedBox(
                height: 56,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfileAndContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF212121),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFFEFFDA3),
                          ),
                        )
                      : Text(
                          "Continue →",
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFEFFDA3),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.urbanist(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF212121).withOpacity(0.5),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller, 
    String hint, {
    TextInputType? keyboardType, 
    String? prefix,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF212121)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.urbanist(color: const Color(0xFF212121).withOpacity(0.4)),
        prefixText: prefix,
        prefixStyle: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF212121)),
        filled: true,
        fillColor: const Color(0xFFE6EFEF),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildDropdown(List<String> items, String? value, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((city) {
        return DropdownMenuItem(
          value: city,
          child: Text(city, style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF212121))),
        );
      }).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFE6EFEF),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF212121)),
    );
  }

  Widget _buildChip(String label, Set<String> selectedSet) {
    final isSelected = selectedSet.contains(label);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedSet.remove(label);
          } else {
            selectedSet.add(label);
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF212121) : const Color(0xFFE6EFEF),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.urbanist(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? const Color(0xFFEFFDA3) : const Color(0xFF212121),
          ),
        ),
      ),
    );
  }
}