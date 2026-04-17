import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/location_service.dart';
import '../../services/translation_service.dart';
import '../../models/location.dart';

/// Register Screen - Kayıt ekranı
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _locationService = LocationService();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;

  String? _selectedGender;
  List<Country> _countries = [];
  List<City> _cities = [];
  List<District> _districts = [];
  Country? _selectedCountry;
  City? _selectedCity;
  District? _selectedDistrict;

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _loadCountries() async {
    final countries = await _locationService.getCountries();
    setState(() {
      _countries = countries;
      if (countries.isNotEmpty) {
        _selectedCountry = countries.firstWhere(
          (c) => c.code == 'TR',
          orElse: () => countries.first,
        );
        _loadCities(_selectedCountry!.id);
      }
    });
  }

  Future<void> _loadCities(int countryId) async {
    final cities = await _locationService.getCities(countryId);
    setState(() {
      _cities = cities;
      _selectedCity = null;
      _districts = [];
      _selectedDistrict = null;
    });
  }

  Future<void> _loadDistricts(int cityId) async {
    final districts = await _locationService.getDistricts(cityId);
    setState(() {
      _districts = districts;
      _selectedDistrict = null;
    });
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCountry == null || _selectedCity == null) {
      setState(() => _errorMessage = tr('validation.location_required'));
      return;
    }

    if (_selectedGender == null) {
      setState(() => _errorMessage = tr('validation.gender_required'));
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await ref.read(authProvider.notifier).register(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          passwordConfirmation: _confirmPasswordController.text,
          nickname: _nicknameController.text.trim(),
          gender: _selectedGender!,
          countryId: _selectedCountry!.id,
          cityId: _selectedCity!.id,
          districtId: _selectedDistrict?.id,
        );

    if (mounted) {
      setState(() => _isLoading = false);

      if (!result.isSuccess) {
        setState(() => _errorMessage = result.firstError);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Web için özel tasarım
    if (kIsWeb) {
      return _buildWebLayout();
    }
    // Mobil için mevcut tasarım
    return _buildMobileLayout();
  }

  /// WEB LAYOUT - Sol %45 form (gradient), Sağ %55 resim
  Widget _buildWebLayout() {
    return Scaffold(
      body: Row(
        children: [
          // SOL TARAF - %45 - Beyaz→Pembe Gradient + Form
          Expanded(
            flex: 45,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xFFFFFFFF), // Beyaz
                    Color(0xFFFCE4EC), // Açık pembe
                    Color(0xFFF8BBD9), // Pembe
                  ],
                ),
              ),
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 450),
                    child: _buildWebRegisterForm(),
                  ),
                ),
              ),
            ),
          ),
          // SAĞ TARAF - %55 - Sadece büyük resim
          Expanded(
            flex: 55,
            child: Image.asset(
              'images/assets/login-bg-web.jpg',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
        ],
      ),
    );
  }


  /// MOBİL LAYOUT - Mevcut tasarım (değişmedi)
  Widget _buildMobileLayout() {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Geri butonu
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.pop(),
                  ),
                ),
                const SizedBox(height: 8),
                
                // Logo (en üste)
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'images/assets/applogo.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Title
                Text(
                  tr('auth.create_account'),
                  style: Theme.of(context).textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  tr('auth.register_subtitle'),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Error message
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacingMd),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppTheme.errorColor),
                        const SizedBox(width: AppTheme.spacingSm),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: AppTheme.errorColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Email
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: tr('auth.email'),
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return tr('validation.email_required');
                    }
                    if (!value.contains('@')) {
                      return tr('validation.email_invalid');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Nickname
                TextFormField(
                  controller: _nicknameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: tr('auth.nickname'),
                    prefixIcon: const Icon(Icons.person_outlined),
                    helperText: tr('auth.nickname_helper'),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return tr('validation.nickname_required');
                    }
                    if (value.length < 3) {
                      return tr('validation.min_chars', params: {'count': '3'});
                    }
                    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) {
                      return tr('validation.nickname_format');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Gender
                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  decoration: InputDecoration(
                    labelText: tr('auth.gender'),
                    prefixIcon: const Icon(Icons.wc_outlined),
                  ),
                  items: [
                    DropdownMenuItem(value: 'male', child: Text(tr('common.male'))),
                    DropdownMenuItem(value: 'female', child: Text(tr('common.female'))),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedGender = value);
                  },
                  validator: (value) {
                    if (value == null) return tr('validation.gender_required');
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Country
                DropdownButtonFormField<Country>(
                  value: _selectedCountry,
                  decoration: InputDecoration(
                    labelText: tr('auth.country'),
                    prefixIcon: const Icon(Icons.public_outlined),
                  ),
                  items: _countries.map((country) {
                    return DropdownMenuItem(
                      value: country,
                      child: Text(country.name),
                    );
                  }).toList(),
                  onChanged: (country) {
                    setState(() {
                      _selectedCountry = country;
                      _selectedCity = null;
                      _selectedDistrict = null;
                      _cities = [];
                      _districts = [];
                    });
                    if (country != null) {
                      _loadCities(country.id);
                    }
                  },
                  validator: (value) {
                    if (value == null) return tr('validation.country_required');
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // City
                DropdownButtonFormField<City>(
                  value: _selectedCity,
                  decoration: InputDecoration(
                    labelText: tr('auth.city'),
                    prefixIcon: const Icon(Icons.location_city_outlined),
                  ),
                  items: _cities.map((city) {
                    return DropdownMenuItem(
                      value: city,
                      child: Text(city.name),
                    );
                  }).toList(),
                  onChanged: (city) {
                    setState(() {
                      _selectedCity = city;
                      _selectedDistrict = null;
                      _districts = [];
                    });
                    if (city != null) {
                      _loadDistricts(city.id);
                    }
                  },
                  validator: (value) {
                    if (value == null) return tr('validation.city_required');
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // District (optional)
                if (_districts.isNotEmpty) ...[
                  DropdownButtonFormField<District>(
                    value: _selectedDistrict,
                    decoration: InputDecoration(
                      labelText: tr('auth.district_optional'),
                      prefixIcon: const Icon(Icons.location_on_outlined),
                    ),
                    items: _districts.map((district) {
                      return DropdownMenuItem(
                        value: district,
                        child: Text(district.name),
                      );
                    }).toList(),
                    onChanged: (district) {
                      setState(() => _selectedDistrict = district);
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                // Password
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: tr('auth.password'),
                    prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return tr('validation.password_required');
                    }
                    if (value.length < 6) {
                      return tr('validation.password_min_length');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Confirm password
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _handleRegister(),
                  decoration: InputDecoration(
                    labelText: tr('auth.password_confirm'),
                    prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return tr('validation.password_confirm_required');
                    }
                    if (value != _passwordController.text) {
                      return tr('validation.passwords_not_match');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Register button
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(tr('auth.register')),
                  ),
                ),
                const SizedBox(height: 24),

                // Login link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tr('auth.have_account'),
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: Text(tr('auth.login')),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// WEB Register Form - Koyu renkli yazılar (gradient arka plan için)
  Widget _buildWebRegisterForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Geri butonu
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              onPressed: () => context.pop(),
            ),
          ),
          const SizedBox(height: 8),

          // Logo
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'images/assets/applogo.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Title
          Text(
            tr('auth.create_account'),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            tr('auth.register_subtitle'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.black54,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Error message
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.errorColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppTheme.errorColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: AppTheme.errorColor, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Email
          _buildWebTextField(
            controller: _emailController,
            label: tr('auth.email'),
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) return tr('validation.email_required');
              if (!value.contains('@')) return tr('validation.email_invalid');
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Nickname
          _buildWebTextField(
            controller: _nicknameController,
            label: tr('auth.nickname'),
            icon: Icons.person_outlined,
            helperText: tr('auth.nickname_helper'),
            validator: (value) {
              if (value == null || value.isEmpty) return tr('validation.nickname_required');
              if (value.length < 3) return tr('validation.min_chars', params: {'count': '3'});
              if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) return tr('validation.nickname_format');
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Gender
          _buildWebDropdown<String>(
            value: _selectedGender,
            label: tr('auth.gender'),
            icon: Icons.wc_outlined,
            items: [
              DropdownMenuItem(value: 'male', child: Text(tr('common.male'))),
              DropdownMenuItem(value: 'female', child: Text(tr('common.female'))),
            ],
            onChanged: (value) => setState(() => _selectedGender = value),
            validator: (value) => value == null ? tr('validation.gender_required') : null,
          ),
          const SizedBox(height: 16),

          // Country
          _buildWebDropdown<Country>(
            value: _selectedCountry,
            label: tr('auth.country'),
            icon: Icons.public_outlined,
            items: _countries.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
            onChanged: (country) {
              setState(() {
                _selectedCountry = country;
                _selectedCity = null;
                _selectedDistrict = null;
                _cities = [];
                _districts = [];
              });
              if (country != null) _loadCities(country.id);
            },
            validator: (value) => value == null ? tr('validation.country_required') : null,
          ),
          const SizedBox(height: 16),

          // City
          _buildWebDropdown<City>(
            value: _selectedCity,
            label: tr('auth.city'),
            icon: Icons.location_city_outlined,
            items: _cities.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
            onChanged: (city) {
              setState(() {
                _selectedCity = city;
                _selectedDistrict = null;
                _districts = [];
              });
              if (city != null) _loadDistricts(city.id);
            },
            validator: (value) => value == null ? tr('validation.city_required') : null,
          ),
          const SizedBox(height: 16),

          // District (optional)
          if (_districts.isNotEmpty) ...[
            _buildWebDropdown<District>(
              value: _selectedDistrict,
              label: tr('auth.district_optional'),
              icon: Icons.location_on_outlined,
              items: _districts.map((d) => DropdownMenuItem(value: d, child: Text(d.name))).toList(),
              onChanged: (district) => setState(() => _selectedDistrict = district),
            ),
            const SizedBox(height: 16),
          ],

          // Password
          _buildWebTextField(
            controller: _passwordController,
            label: tr('auth.password'),
            icon: Icons.lock_outlined,
            obscureText: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.black54),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return tr('validation.password_required');
              if (value.length < 6) return tr('validation.password_min_length');
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Confirm Password
          _buildWebTextField(
            controller: _confirmPasswordController,
            label: tr('auth.password_confirm'),
            icon: Icons.lock_outlined,
            obscureText: _obscureConfirmPassword,
            suffixIcon: IconButton(
              icon: Icon(_obscureConfirmPassword ? Icons.visibility_off : Icons.visibility, color: Colors.black54),
              onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
            ),
            onFieldSubmitted: (_) => _handleRegister(),
            validator: (value) {
              if (value == null || value.isEmpty) return tr('validation.password_confirm_required');
              if (value != _passwordController.text) return tr('validation.passwords_not_match');
              return null;
            },
          ),
          const SizedBox(height: 24),

          // Register button
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(tr('auth.register'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 24),

          // Login link
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(tr('auth.have_account'), style: const TextStyle(color: Colors.black54)),
              TextButton(
                onPressed: () => context.pop(),
                child: Text(tr('auth.login'), style: const TextStyle(color: Color(0xFFE91E63), fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Web TextField helper
  Widget _buildWebTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? helperText,
    String? Function(String?)? validator,
    void Function(String)? onFieldSubmitted,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      onFieldSubmitted: onFieldSubmitted,
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black54),
        helperText: helperText,
        helperStyle: const TextStyle(color: Colors.black38),
        prefixIcon: Icon(icon, color: Colors.black54),
        suffixIcon: suffixIcon,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black26),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE91E63), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.errorColor, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator,
    );
  }

  /// Web Dropdown helper
  Widget _buildWebDropdown<T>({
    required T? value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
    String? Function(T?)? validator,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black54),
        prefixIcon: Icon(icon, color: Colors.black54),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black26),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE91E63), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.errorColor),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      dropdownColor: Colors.white,
      style: const TextStyle(color: Colors.black87),
      items: items,
      onChanged: onChanged,
      validator: validator,
    );
  }
}
