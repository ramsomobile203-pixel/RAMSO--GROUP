import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  runApp(const RatronicsApp());
}

enum UserRole {
  platformOwner,
  businessAdmin,
  employee,
  customer,
}

const String platformOwnerEmail = 'ramsomobile203@gmail.com';

const Color brandRed = Color(0xFFB71C1C);

class RatronicsApp extends StatelessWidget {
  const RatronicsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RAMSO GROUP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: brandRed),
        scaffoldBackgroundColor: const Color(0xFFF7F7F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: brandRed,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const AuthGate(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/ramso_logo.png',
              width: 230,
              height: 230,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 100),
            const Text(
              'RAMSO GROUP',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final user = authSnapshot.data;

        if (user == null) {
           return const LoginScreen();
        }

       if (user.email == platformOwnerEmail) {
         return const PlatformOwnerDashboard();
       }

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('registrationRequests')
              .doc(user.uid)
              .snapshots(),
          builder: (context, requestSnapshot) {
            if (requestSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

           if (!requestSnapshot.hasData ||
               !requestSnapshot.data!.exists) {
             return const LoginScreen();
            }
      
            final data = requestSnapshot.data!.data()
                as Map<String, dynamic>;
            
if (data['status'] == 'approved') {
  return const HomeScreen();
    businessId: user.uid,
  );
}

return const PendingApprovalScreen();
          },
        );
      },
    );
  }
}
            
class PendingApprovalScreen extends StatelessWidget {
  const PendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/ramso_logo.png',
                width: 120,
                height: 120,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 25),
              const Icon(
                Icons.hourglass_top_rounded,
                color: brandRed,
                size: 65,
              ),
              const SizedBox(height: 20),
              const Text(
                'REGISTRATION PENDING',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Your business registration has been received. Please wait for approval from RAMSO GROUP Platform Owner.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'RAMSO GROUP',
                style: TextStyle(
                  color: brandRed,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() =>
      _RegistrationScreenState();
}

class _RegistrationScreenState
    extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final businessNameController = TextEditingController();
  final ownerNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    businessNameController.dispose();
    ownerNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _registerBusiness() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() {
    _isLoading = true;
  });

  try {
    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );

    final user = credential.user!;

    try {
  await FirebaseFirestore.instance
      .collection('registrationRequests')
      .doc(user.uid)
      .set({
    'businessName': businessNameController.text.trim(),
    'ownerName': ownerNameController.text.trim(),
    'phone': phoneController.text.trim(),
    'email': emailController.text.trim(),
    'uid': user.uid,
    'status': 'pending',
    'createdAt': FieldValue.serverTimestamp(),
  });
} catch (e) {
  try {
    await user.delete();
  } catch (_) {}

  rethrow;
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Registration submitted successfully.'),
      ),
    );
  } on FirebaseAuthException catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.message ?? 'Registration failed.')),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e')),
    );
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Registration'),
        backgroundColor: brandRed,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Icon(
                Icons.business,
                size: 65,
                color: brandRed,
              ),
              const SizedBox(height: 15),
              const Text(
                'Register Your Business',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              _buildField(
                businessNameController,
                'Business Name',
                Icons.store,
              ),
              _buildField(
                ownerNameController,
                'Owner Full Name',
                Icons.person,
              ),
              _buildField(
                phoneController,
                'Phone Number',
                Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              _buildField(
                emailController,
                'Email Address',
                Icons.email,
                keyboardType: TextInputType.emailAddress,
              ),
              _buildField(
                passwordController,
                'Password',
                Icons.lock,
                obscureText: _obscurePassword,
                suffix: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
              _buildField(
                confirmPasswordController,
                'Confirm Password',
                Icons.lock_outline,
                obscureText: true,
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandRed,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _isLoading ? null : _registerBusiness, 
                  child: const Text('REGISTER BUSINESS'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: suffix,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }

          if (label == 'Email Address' &&
              !value.contains('@')) {
            return 'Enter a valid email address';
          }

          if (label == 'Password' && value.length < 6) {
            return 'Password must be at least 6 characters';
          }

          if (label == 'Confirm Password' &&
              value != passwordController.text) {
            return 'Passwords do not match';
          }

          return null;
        },
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'Login failed.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RAMSO GROUP LOGIN'),
        backgroundColor: brandRed,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.business,
                  size: 75,
                  color: brandRed,
                ),
                const SizedBox(height: 20),
                const Text(
                  'WELCOME TO RAMSO GROUP',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        !value.contains('@')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword =
                              !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed:
                        _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandRed,
                      foregroundColor: Colors.white,
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text('LOGIN'),
                  ),           
                ),
const SizedBox(height: 14),
TextButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RegistrationScreen(),
      ),
    );
  },
  child: const Text(
    'REGISTER BUSINESS',
    style: TextStyle(
      color: brandRed,
      fontWeight: FontWeight.bold,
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

class Product {
  Product({
    required this.name,
    required this.ram,
    required this.storage,
    required this.sellingPrice,
    required this.quantity,
    required this.purchasePrice,
    this.imagePath,
  });

  final String name;
  final String ram;
  final String storage;
  final double sellingPrice;
  final double purchasePrice;
  final String? imagePath;
  int quantity;

  Map<String, dynamic> toJson() => {
        'name': name,
        'ram': ram,
        'storage': storage,
        'sellingPrice': sellingPrice,
        'purchasePrice': purchasePrice,
        'quantity': quantity,
        'imagePath': imagePath,
      };

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      name: json['name'] as String,
      ram: json['ram'] as String,
      storage: json['storage'] as String,
      sellingPrice: (json['sellingPrice'] as num).toDouble(),
      purchasePrice: (json['purchasePrice'] as num).toDouble(),
      quantity: (json['quantity'] as num).toInt(),
      imagePath: json['imagePath'] as String?,
    );
  }
}

class Customer {
  Customer({required this.name, required this.phone});

  final String name;
  final String phone;

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
      };

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      name: json['name'] as String,
      phone: json['phone'] as String,
    );
  }
}

class PaymentRecord {
  PaymentRecord({required this.amount, required this.date});

  final double amount;
  final DateTime date;

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'date': date.toIso8601String(),
      };

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    return PaymentRecord(
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
    );
  }
}

class InstalmentRecord {
  InstalmentRecord({
    required this.customer,
    required this.phoneModel,
    required this.totalPrice,
    required this.deposit,
    required this.months,
  }) : balance = totalPrice - deposit;

  final Customer customer;
  final String phoneModel;
  final double totalPrice;
  final double deposit;
  final int months;
  double balance;
  bool handedOver = false;
  final List<PaymentRecord> payments = [];

  Map<String, dynamic> toJson() => {
        'customer': customer.toJson(),
        'phoneModel': phoneModel,
        'totalPrice': totalPrice,
        'deposit': deposit,
        'months': months,
        'balance': balance,
        'handedOver': handedOver,
        'payments': payments.map((p) => p.toJson()).toList(),
      };

  factory InstalmentRecord.fromJson(Map<String, dynamic> json) {
    final record = InstalmentRecord(
      customer: Customer.fromJson(
        Map<String, dynamic>.from(json['customer'] as Map),
      ),
      phoneModel: json['phoneModel'] as String,
      totalPrice: (json['totalPrice'] as num).toDouble(),
      deposit: (json['deposit'] as num).toDouble(),
      months: (json['months'] as num).toInt(),
    );

    record.balance = (json['balance'] as num).toDouble();
    record.handedOver = json['handedOver'] as bool? ?? false;

    record.payments.addAll(
      (json['payments'] as List? ?? []).map(
        (item) => PaymentRecord.fromJson(
          Map<String, dynamic>.from(item as Map),
        ),
      ),
    );

    return record;
  }
}

class SalesRecord {
  SalesRecord({
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.customerName,
  });

  final String productName;
  final int quantity;
  final double unitPrice;
  final String customerName;

  double get total => quantity * unitPrice;

  Map<String, dynamic> toJson() => {
        'productName': productName,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'customerName': customerName,
      };

  factory SalesRecord.fromJson(Map<String, dynamic> json) {
    return SalesRecord(
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      customerName: json['customerName'] as String,
    );
  }
}

class BusinessStore extends ChangeNotifier {
  BusinessStore({required this.businessId});

  final String businessId;
  
  final List<Product> products = [];
  final List<Customer> customers = [];
  final List<InstalmentRecord> instalments = [];
  final List<SalesRecord> sales = [];

  static const String _productsKey = 'ratronics_products';
  static const String _customersKey = 'ramso_customers';
  static const String _instalmentsKey = 'ramso_instalments';
  static const String _salesKey = 'ramso_sales';

  List<dynamic> _decodeList(String? saved) {
    if (saved == null) return [];
    final decoded = jsonDecode(saved);
    return decoded is List ? decoded : [];
  }

  Future<void> loadProducts() async {
    final prefs = await SharedPreferences.getInstance();

    products
      ..clear()
      ..addAll(
        _decodeList(prefs.getString(_productsKey)).map(
          (item) => Product.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        ),
      );

    customers
      ..clear()
      ..addAll(
        _decodeList(prefs.getString(_customersKey)).map(
          (item) => Customer.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        ),
      );

    instalments
      ..clear()
      ..addAll(
        _decodeList(prefs.getString(_instalmentsKey)).map(
          (item) => InstalmentRecord.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        ),
      );

    sales
      ..clear()
      ..addAll(
        _decodeList(prefs.getString(_salesKey)).map(
          (item) => SalesRecord.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        ),
      );

    notifyListeners();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _productsKey,
      jsonEncode(products.map((p) => p.toJson()).toList()),
    );

    await prefs.setString(
      _customersKey,
      jsonEncode(customers.map((c) => c.toJson()).toList()),
    );

    await prefs.setString(
      _instalmentsKey,
      jsonEncode(instalments.map((i) => i.toJson()).toList()),
    );

    await prefs.setString(
      _salesKey,
      jsonEncode(sales.map((s) => s.toJson()).toList()),
    );
  }

  Future<void> addProduct(Product product) async {
    products.add(product);
    notifyListeners();
    await saveData();
  }

  Future<void> addCustomer(Customer customer) async {
  await FirebaseFirestore.instance
      .collection('businesses')
      .doc(businessId)
      .collection('customers')
      .add(customer.toJson());

  customers.add(customer);
  notifyListeners();
  await saveData();
  }

  Future<void> addInstalment(InstalmentRecord instalment) async {
    instalments.add(instalment);
    notifyListeners();
    await saveData();
  }

  Future<void> addSale(SalesRecord sale) async {
    final product = products.firstWhere(
      (p) => p.name == sale.productName,
    );

    product.quantity -= sale.quantity;
    sales.add(sale);

    notifyListeners();
    await saveData();
  }

  Future<void> addInstalmentPayment(
    InstalmentRecord item,
    double amount,
  ) async {
    item.balance =
        (item.balance - amount).clamp(0, double.infinity).toDouble();

    item.payments.add(
      PaymentRecord(amount: amount, date: DateTime.now()),
    );

    notifyListeners();
    await saveData();
  }

  double get totalSales =>
      sales.fold(0, (sum, item) => sum + item.total);
}

class HomeScreen extends StatefulWidget {
  final String businessId;

  const HomeScreen({
    super.key,
    required this.businessId,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final BusinessStore store;
  
  bool _isLoading = true;

@override
void initState() {
  super.initState();
  store = BusinessStore(businessId: widget.businessId);
  _loadData();
}
  
  Future<void> _loadData() async {
  await store.loadProducts();

  if (mounted) {
    setState(() {
      _isLoading = false;
    });
  }
  }
  
  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
  return const Scaffold(
    body: Center(
      child: CircularProgressIndicator(),
    ),
  );
    }
    
    final departments = [
      _Department('RAMSO MOBILE SHOP', 'Simu, stock, mauzo na malipo', Icons.phone_android),
      _Department('RAMSO DIGITAL', 'Huduma za kidijitali', Icons.devices),
      _Department('RAMSO ELECTRONICS', 'Vifaa vya kielektroniki', Icons.electrical_services),
      _Department('RAMSO SERVICE CENTER', 'Huduma na matengenezo', Icons.build),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('RAMSO GROUP')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          const Icon(Icons.business, size: 66, color: brandRed),
          const SizedBox(height: 8),
          const Text(
            'KARIBU RAMSO GROUP',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text('RAMSO Business Services',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 28),
          const Text('CHAGUA KITENGO',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          ...departments.map(
            (department) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: Icon(department.icon, size: 32, color: brandRed),
                title: Text(department.title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(department.subtitle),
                trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                onTap: () {
                  if (department.title == 'RAMSO MOBILE SHOP') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MobileShopScreen(store: store),
                      ),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DepartmentPlaceholder(
                          title: department.title,
                          subtitle: department.subtitle,
                          icon: department.icon,
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
           'Taarifa huhifadhiwa kwenye kifaa hiki.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class PlatformOwnerDashboard extends StatelessWidget {
  const PlatformOwnerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final metrics = [
      'Biashara zilizoidhinishwa',
      'Wateja wote',
      'Mauzo ya jumla',
      'Oda zote',
      'Biashara zinazosubiri idhini',
      'Biashara zilizosimamishwa',
      'Idadi ya wafanyakazi',
      'Mapato ya RAMSO GROUP',
   ];

    return Scaffold(
      appBar: AppBar(
  title: const Text('RAMSO GROUP'),
  backgroundColor: brandRed,
  leading: Builder(
    builder: (context) => IconButton(
      icon: const Icon(Icons.menu),
      onPressed: () {
        Scaffold.of(context).openDrawer();
      },
    ),
  ),
),
drawer: Drawer(
  child: ListView(
    padding: EdgeInsets.zero,
    children: [
      DrawerHeader(
        decoration: const BoxDecoration(
          color: brandRed,
        ),
        child: const Text(
          'RAMSO GROUP\nPLATFORM OWNER',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      ListTile(
        leading: const Icon(Icons.dashboard),
        title: const Text('Dashboard'),
        onTap: () {
          Navigator.pop(context);
       },
     ),
      ListTile(
        leading: const Icon(Icons.business_center),
        title: const Text('All Businesses'),
       onTap: () {
         Navigator.pop(context);
         Navigator.push(
           context,
           MaterialPageRoute(
             builder: (_) => const AllBusinessesScreen(),
          ),
        );
      },
    ),
      ListTile(
        leading: const Icon(Icons.approval),
        title: const Text('Registration Approvals'),
        onTap: () {
          Navigator.pop(context);
          // Ukurasa wa idhini tutajenga hatua inayofuata.
        },
      ),
       ListTile(
         leading: const Icon(Icons.people),
         title: const Text('User Management'),
         onTap: () {
           Navigator.pop(context);
          // Ukurasa wa User Management tutajenga baadaye.
         },
      ), 
     ListTile(
       leading: const Icon(Icons.account_tree),
       title: const Text('Department Management'),
       onTap: () {
         Navigator.pop(context);
        // Ukurasa wa Department Management tutajenga baadaye.
      },
    ), 
      ListTile(
        leading: const Icon(Icons.analytics),
        title: const Text('Platform Analytics'),
        onTap: () {
          Navigator.pop(context);
          // Ukurasa wa Platform Analytics tutajenga baadaye.
       },
     ),
      ListTile(
        leading: const Icon(Icons.account_balance),
        title: const Text('Financial Summary'),
        onTap: () {
          Navigator.pop(context);
         // Ukurasa wa Financial Summary tutajenga baadaye.
       },
     ), 
      ListTile(
        leading: const Icon(Icons.settings),
        title: const Text('Settings'),
        onTap: () {
          Navigator.pop(context);
          // Ukurasa wa Settings tutajenga baadaye.
       },
     ),
      ListTile(
        leading: const Icon(Icons.info),
        title: const Text('About Us'),
        onTap: () {
          Navigator.pop(context);
          // Ukurasa wa About Us tutajenga baadaye.
       },
     ),
      ListTile(
        leading: const Icon(Icons.support_agent),
        title: const Text('Support Center'),
        onTap: () {
          Navigator.pop(context);
         // Ukurasa wa Support Center tutajenga baadaye.
       },
     ),
      ListTile(
        leading: const Icon(Icons.logout),
        title: const Text('Logout'),
        onTap: () async {
          Navigator.pop(context);
          await FirebaseAuth.instance.signOut();
        },
      ),
    ],
  ),
),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'KARIBU RAMSO GROUP',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Platform Owner Dashboard',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: metrics.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.25,
            ),
            itemBuilder: (context, index) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        metrics[index],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
           const SizedBox(height: 12),
                      
       StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
               .collection('registrationRequests')
               .where(
                 'status',
                isEqualTo: index == 0 ? 'approved' : 'pending',
             )
         .snapshots(),
      builder: (context, snapshot) {
        if (index != 0 && index != 4) {
          return const Text(
            '—',
          style: TextStyle(
            fontSize: 25,
             color: brandRed,
             fontWeight: FontWeight.bold,
          ),
        );
      }

    if (snapshot.hasError) {
      return Text('${snapshot.error}');
    }

    if (snapshot.connectionState == ConnectionState.waiting) {
      return const CircularProgressIndicator();
    }

    return Text(
      '${snapshot.data!.docs.length}',
      style: const TextStyle(
        fontSize: 25,
        color: brandRed,
        fontWeight: FontWeight.bold,
      ),
    );
  },
),

                     ],
                  ),
                ),
              );
            },
          ),
          
          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AllBusinessesScreen(),
                ),
              );
            },
            icon: const Icon(Icons.business_center),
            label: const Text('ALL BUSINESSES'),
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HomeScreen(),
                ),
              );
            },
            icon: const Icon(Icons.business),
            label: const Text('FUNGUA VITENGO VYA RAMSO'),
          ),
        ],
      ),
    );
  }
}

class AllBusinessesScreen extends StatelessWidget {
  const AllBusinessesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ALL BUSINESSES'),
        backgroundColor: brandRed,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('registrationRequests')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Imeshindwa kupata biashara.'),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Hakuna biashara zilizosajiliwa bado.'),
            );
          }

          final businesses = snapshot.data!.docs;

          return ListView.builder(
            itemCount: businesses.length,
            itemBuilder: (context, index) {
              final data =
                  businesses[index].data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: const Icon(
                    Icons.business,
                    color: brandRed,
                  ),
                  title: Text(
                    data['businessName'] ?? 'Biashara bila jina',
                  ),
                  subtitle: Text(
                    'Mmiliki: ${data['ownerName'] ?? 'Haijatajwa'}\n'
                    'Hali: ${data['status'] ?? 'Haijulikani'}',
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Department {
  const _Department(this.title, this.subtitle, this.icon);
  final String title;
  final String subtitle;
  final IconData icon;
}

class DepartmentPlaceholder extends StatelessWidget {
  const DepartmentPlaceholder({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 76, color: brandRed),
              const SizedBox(height: 18),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(subtitle, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              const Text('Kitengo hiki kitaongezwa katika hatua inayofuata.',
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class MobileShopScreen extends StatelessWidget {
  const MobileShopScreen({super.key, required this.store});
  final BusinessStore store;

  @override
  Widget build(BuildContext context) {
    final items = [
      _MenuItem('Products & Stock', 'Ongeza bidhaa na angalia stock', Icons.inventory_2,
          () => _open(context, ProductsScreen(store: store))),
      _MenuItem('Sales Management', 'Rekodi mauzo ya simu', Icons.point_of_sale,
          () => _open(context, SalesScreen(store: store))),
      _MenuItem('Customer Management', 'Hifadhi wateja', Icons.people,
          () => _open(context, CustomersScreen(store: store))), 
      _MenuItem('Phone Instalment', 'Lipa kidogo kidogo; simu hutolewa baada ya malipo yote', Icons.payments,
          () => _open(context, InstalmentsScreen(store: store))),
      _MenuItem('Reports & Analytics', 'Muhtasari wa biashara', Icons.bar_chart,
          () => _open(context, ReportsScreen(store: store))),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('RAMSO MOBILE SHOP')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: brandRed,
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(Icons.storefront, color: Colors.white, size: 40),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('BUSINESS MANAGEMENT',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('Simu • Stock • Mauzo • Malipo',
                            style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          ...items.map((item) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(item.icon, color: brandRed, size: 30),
                  title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(item.subtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: item.onTap,
                ),
              )),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}

class _MenuItem {
  const _MenuItem(this.title, this.subtitle, this.icon, this.onTap);
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
}

String money(double amount) =>
    'TSh ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, required this.store});
  final BusinessStore store;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products & Stock')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: brandRed,
        foregroundColor: Colors.white,
        onPressed: _addProduct,
        icon: const Icon(Icons.add),
        label: const Text('Ongeza bidhaa'),
      ),
      body: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) {
          if (widget.store.products.isEmpty) {
            return const EmptyState(icon: Icons.inventory_2, text: 'Bado hakuna bidhaa. Bonyeza “Ongeza bidhaa”.');
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            itemCount: widget.store.products.length,
            itemBuilder: (context, index) {
              final p = widget.store.products[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.phone_android, color: brandRed, size: 32),
                  title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('RAM ${p.ram} • ${p.storage} • Bei: ${money(p.sellingPrice)}\nStock: ${p.quantity}'),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _addProduct() async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController();
    final ram = TextEditingController();
    final storage = TextEditingController();
    final selling = TextEditingController();
    final purchase = TextEditingController();
    final quantity = TextEditingController(text: '1');
    String? imagePath;

    Future<void> pickProductImage(
  ImageSource source,
  StateSetter updateDialog,
) async {
  final picker = ImagePicker();

  final picked = await picker.pickImage(
    source: source,
    imageQuality: 80,
    maxWidth: 1600,
  );

  if (picked == null) return;

  final directory = await getApplicationDocumentsDirectory();
  final dot = picked.path.lastIndexOf('.');
  final extension =
      dot >= 0 ? picked.path.substring(dot) : '.jpg';

  final savedImage = await File(picked.path).copy(
    '${directory.path}/product_${DateTime.now().microsecondsSinceEpoch}$extension',
  );

  updateDialog(() {
    imagePath = savedImage.path;
  });
}

    final result = await showDialog<Product>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
        title: const Text('Ongeza bidhaa'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
children: [
  if (imagePath != null)
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Image.file(
        File(imagePath!),
        height: 140,
        fit: BoxFit.contain,
      ),
    )
  else
    const Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Icon(
        Icons.add_a_photo,
        size: 64,
        color: Colors.grey,
      ),
    ),
  Row(
    children: [
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () async {
            await pickProductImage(
              ImageSource.camera,
              setDialogState,
            );
          },
          icon: const Icon(Icons.camera_alt),
          label: const Text('Camera'),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () async {
            await pickProductImage(
              ImageSource.gallery,
              setDialogState,
            );
          },
          icon: const Icon(Icons.photo_library),
          label: const Text('Gallery'),
        ),
      ),
    ],
  ),
  const SizedBox(height: 12),
  field(name, 'Jina la simu/bidhaa'),
                    field(ram, 'RAM (mf. 4GB)', required: false),
                  field(storage, 'Storage (mf. 64GB)', required: false),
                  field(selling, 'Bei ya kuuza (TSh)', number: true),
                  field(purchase, 'Bei ya kununulia (TSh)', number: true),
                  field(quantity, 'Idadi ya stock', number: true),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Ghairi'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;

              Navigator.pop(
                dialogContext,
                Product(
                  name: name.text.trim(),
                  ram: ram.text.trim().isEmpty ? '-' : ram.text.trim(),
                  storage: storage.text.trim().isEmpty
                      ? '-'
                      : storage.text.trim(),
                  sellingPrice: double.parse(selling.text.trim()),
                  purchasePrice: double.parse(purchase.text.trim()),
                  quantity: int.parse(quantity.text.trim()),
                  imagePath: imagePath,
                ),
              );
            },
            child: const Text('Hifadhi'),
          ),
        ],
      ),
    ),
  );

    if (result != null) {
       await widget.store.addProduct(result);
    }
  }

Widget field(
  TextEditingController controller,
  String label, {
  bool number = false,
  bool required = true,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: controller,
      keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) return 'Jaza taarifa hii';
        if (number && value != null && value.trim().isNotEmpty &&
            (double.tryParse(value.trim()) == null || double.parse(value.trim()) < 0)) {
          return 'Weka namba sahihi';
        }
        return null;
      },
    ),
  );
}
}

Widget field(
  TextEditingController controller,
  String label, {
  bool number = false,
  bool required = true,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: controller,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (required &&
            (value == null || value.trim().isEmpty)) {
          return 'Jaza taarifa hii';
        }
        if (number &&
            value != null &&
            value.trim().isNotEmpty &&
            (double.tryParse(value.trim()) == null ||
                double.parse(value.trim()) < 0)) {
          return 'Weka namba sahihi';
        }
        return null;
      },
    ),
  );
}

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key, required this.store});
  final BusinessStore store;

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customer Management')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: brandRed,
        foregroundColor: Colors.white,
        onPressed: _addCustomer,
        icon: const Icon(Icons.person_add),
        label: const Text('Ongeza mteja'),
      ),
      body: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) => widget.store.customers.isEmpty
            ? const EmptyState(icon: Icons.people, text: 'Bado hakuna wateja waliohifadhiwa.')
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                itemCount: widget.store.customers.length,
                itemBuilder: (context, i) {
                  final c = widget.store.customers[i];
                  return Card(child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(c.name),
                    subtitle: Text(c.phone),
                  ));
                },
              ),
      ),
    );
  }

  Future<void> _addCustomer() async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController();
    final phone = TextEditingController();
    final customer = await showDialog<Customer>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ongeza mteja'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            field(name, 'Jina la mteja'),
            field(phone, 'Namba ya simu'),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Ghairi')),
          FilledButton(onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.pop(ctx, Customer(name: name.text.trim(), phone: phone.text.trim()));
            }
          }, child: const Text('Hifadhi')),
        ],
      ),
    );
    if (customer != null) await widget.store.addCustomer(customer);
  }
}

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key, required this.store});
  final BusinessStore store;

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sales Management')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: brandRed,
        foregroundColor: Colors.white,
        onPressed: _addSale,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Rekodi mauzo'),
      ),
      body: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) => widget.store.sales.isEmpty
            ? const EmptyState(icon: Icons.point_of_sale, text: 'Bado hakuna mauzo yaliyorekodiwa.')
            : ListView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                children: [
                  Card(child: ListTile(
                    title: const Text('Jumla ya mauzo'),
                    titleTextStyle: const TextStyle(fontWeight:FontWeight.bold, color: Colors.black, fontSize: 16),
trailing: Text(money(widget.store.totalSales), style: const TextStyle(fontWeight: FontWeight.bold, color: brandRed)),
)),
...widget.store.sales.map((s) => Card(child: ListTile(
title: Text(s.productName),
subtitle: Text('Idadi: ${s.quantity} • Mteja: ${s.customerName}'),
trailing: Text(money(s.total)),
))),
],
),
),
);
}

Future<void> _addSale() async {
if (widget.store.products.isEmpty) {
showMessage(context, 'Ongeza bidhaa kwenye Stock kwanza.');
return;
}
final formKey = GlobalKey<FormState>();
Product selected = widget.store.products.first;
final qty = TextEditingController(text: '1');
final customer = TextEditingController(text: 'Cash customer');

final sale = await showDialog<SalesRecord>(  
  context: context,  
  builder: (ctx) => StatefulBuilder(  
    builder: (ctx, setDialogState) => AlertDialog(  
      title: const Text('Rekodi mauzo'),  
      content: SizedBox(  
        width: 420,  
        child: Form(  
          key: formKey,  
          child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [  
            DropdownButtonFormField<Product>(  
              value: selected,  
              isExpanded: true,  
              decoration: const InputDecoration(labelText: 'Bidhaa', border: OutlineInputBorder()),  
              items: widget.store.products.map((p) => DropdownMenuItem(value: p, child: Text('${p.name} (stock ${p.quantity})'))).toList(),  
              onChanged: (p) { if (p != null) setDialogState(() => selected = p); },  
            ),  
            const SizedBox(height: 10),  
            field(qty, 'Idadi ya kuuza', number: true),  
            field(customer, 'Jina la mteja'),  
          ])),  
        ),  
      ),  
      actions: [  
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Ghairi')),  
        FilledButton(onPressed: () {  
          if (!formKey.currentState!.validate()) return;  
          final count = int.tryParse(qty.text.trim()) ?? 0;  
          if (count < 1 || count > selected.quantity) {  
            showMessage(context, 'Idadi haipaswi kuzidi stock iliyopo.');  
            return;  
          }  
          Navigator.pop(ctx, SalesRecord(  
            productName: selected.name,  
            quantity: count,  
            unitPrice: selected.sellingPrice,  
            customerName: customer.text.trim(),  
          ));  
        }, child: const Text('Hifadhi mauzo')),  
      ],  
    ),  
  ),  
);  
if (sale != null) await widget.store.addSale(sale);

}
}

class InstalmentsScreen extends StatefulWidget {
  const InstalmentsScreen({super.key, required this.store});
  final BusinessStore store;

  @override
  State<InstalmentsScreen> createState() => _InstalmentsScreenState();
}

class _InstalmentsScreenState extends State<InstalmentsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Phone Instalment')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: brandRed,
        foregroundColor: Colors.white,
        onPressed: _addInstalment,
        icon: const Icon(Icons.add),
        label: const Text('Sajili instalment'),
      ),
      body: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) {
          if (widget.store.instalments.isEmpty) {
            return const EmptyState(
              icon: Icons.payments,
              text: 'Bado hakuna wateja wa instalment.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            itemCount: widget.store.instalments.length,
            itemBuilder: (context, i) {
              final item = widget.store.instalments[i];
              final paid = item.balance <= 0;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(
                          '${item.customer.name} • ${item.phoneModel}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          'Simu: ${item.customer.phone}\n'
                          'Bei: ${money(item.totalPrice)}\n'
                          'Kianzio: ${money(item.deposit)}\n'
                          'Salio: ${money(item.balance)}\n'
                          'Muda: miezi ${item.months}\n'
                          'Malipo: ${paid ? 'Yamekamilika' : 'Anaendelea'}\n'
                          'Makabidhiano: ${item.handedOver ? 'Imekabidhiwa' : 'Bado'}',
                        ),
                        isThreeLine: true,
                      ),
                      if (item.payments.isNotEmpty)
                        ExpansionTile(
                          title: const Text('Historia ya malipo'),
                          children: item.payments.map((payment) {
                            return ListTile(
                              dense: true,
                              title: Text(money(payment.amount)),
                              subtitle: Text(
                                '${payment.date.day}/${payment.date.month}/${payment.date.year}',
                              ),
                            );
                          }).toList(),
                        ),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: paid
                                ? null
                                : () => _recordPayment(item),
                            icon: const Icon(Icons.add_card),
                            label: const Text('Rekodi malipo'),
                          ),
                          FilledButton.icon(
                            onPressed: paid && !item.handedOver
                                ? () => _handover(item)
                                : null,
                            icon: const Icon(Icons.local_shipping),
                            label: const Text('Kamilisha makabidhiano'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _addInstalment() async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController();
    final phone = TextEditingController();
    final model = TextEditingController();
    final price = TextEditingController();
    final deposit = TextEditingController(text: '0');
    final months = TextEditingController(text: '3');

    final item = await showDialog<InstalmentRecord>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sajili instalment'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  field(name, 'Jina la mteja'),
                  const SizedBox(height: 10),
                  field(phone, 'Namba ya simu', number: true),
                  const SizedBox(height: 10),
                  field(model, 'Modeli ya simu'),
                  const SizedBox(height: 10),
                  field(price, 'Bei ya simu (TSh)', number: true),
                  const SizedBox(height: 10),
                  field(deposit, 'Kianzio (TSh)', number: true),
                  const SizedBox(height: 10),
                  field(months, 'Muda wa miezi', number: true),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Ghairi'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;

              final total = double.tryParse(price.text.trim()) ?? 0;
              final firstPayment =
                  double.tryParse(deposit.text.trim()) ?? 0;
              final period = int.tryParse(months.text.trim()) ?? 0;

              if (total <= 0 ||
                  firstPayment < 0 ||
                  firstPayment > total ||
                  period <= 0) {
                showMessage(
                  context,
                  'Weka bei, kianzio na muda sahihi.',
                );
                return;
              }

              Navigator.pop(
                ctx,
                InstalmentRecord(
                  customer: Customer(
                    name: name.text.trim(),
                    phone: phone.text.trim(),
                  ),
                  phoneModel: model.text.trim(),
                  totalPrice: total,
                  deposit: firstPayment,
                  months: period,
                ),
              );
            },
            child: const Text('Hifadhi'),
          ),
        ],
      ),
    );

    if (item != null) {
      await widget.store.addInstalment(item);
    }
  }

  Future<void> _recordPayment(InstalmentRecord item) async {
    final controller = TextEditingController();

    final amount = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rekodi malipo'),
        content: field(
          controller,
          'Kiasi kilicholipwa (TSh)',
          number: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Ghairi'),
          ),
          FilledButton(
            onPressed: () {
              final value =
                  double.tryParse(controller.text.trim());

              if (value == null ||
                  value <= 0 ||
                  value > item.balance) {
                showMessage(
                  context,
                  'Weka kiasi sahihi kisichozidi salio.',
                );
                return;
              }

              Navigator.pop(ctx, value);
            },
            child: const Text('Hifadhi malipo'),
          ),
        ],
      ),
    );

    if (amount != null) {
      await widget.store.addInstalmentPayment(item, amount);
    }
  }

  Future<void> _handover(InstalmentRecord item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thibitisha makabidhiano'),
        content: Text(
          'Malipo yamekamilika. Unathibitisha kuwa simu ya '
          '${item.phoneModel} imekabidhiwa kwa '
          '${item.customer.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Bado'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Thibitisha'),
          ),
        ],
      ),
    );

    if (confirmed == true && item.balance <= 0) {
      item.handedOver = true;
      await widget.store.saveData();
      widget.store.notifyListeners();

      if (mounted) {
        showMessage(context, 'Makabidhiano yamerekodiwa.');
      }
    }
  }
}

class ReportsScreen extends StatelessWidget {
const ReportsScreen({super.key, required this.store});
final BusinessStore store;

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Reports & Analytics')),
body: AnimatedBuilder(
animation: store,
builder: (context, _) => ListView(
padding: const EdgeInsets.all(16),
children: [
reportCard('Jumla ya mauzo yaliyorekodiwa', money(store.totalSales), Icons.point_of_sale),
reportCard('Aina za bidhaa', '${store.products.length}', Icons.inventory_2),
reportCard('Jumla ya stock iliyopo', '${store.products.fold<int>(0, (sum, p) => sum + p.quantity)}', Icons.warehouse),
reportCard('Wateja', '${store.customers.length}', Icons.people),
reportCard('Instalment', '${store.instalments.length}', Icons.payments),
const Padding(
padding: EdgeInsets.only(top: 12),
child: Text(
'Hizi ni takwimu za taarifa zilizoingizwa kwenye app hii wakati iko wazi. Uhifadhi wa kudumu na online sync bado vinahitaji kuongezwa.',
style: TextStyle(color: Colors.grey, fontSize: 12),
),
),
],
),
),
);
}

Widget reportCard(String title, String value, IconData icon) {
return Card(
child: ListTile(
leading: Icon(icon, color: brandRed, size: 30),
title: Text(title),
trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: brandRed)),
),
);
}
}

class EmptyState extends StatelessWidget {
const EmptyState({super.key, required this.icon, required this.text});
final IconData icon;
final String text;

@override
Widget build(BuildContext context) {
return Center(
child: Padding(
padding: const EdgeInsets.all(28),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
Icon(icon, size: 58, color: Colors.grey),
const SizedBox(height: 14),
Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
],
),
),
);
}
}
