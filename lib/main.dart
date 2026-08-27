import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(TRSolutionsApp(prefs: prefs));
}

// ==========================================
// 1. MODELS
// ==========================================

enum UserRole { customer, restaurant, delivery, admin }

class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });
}

class Restaurant {
  final String id;
  final String name;
  final String image;
  final double rating;
  final int reviewsCount;
  final String cuisine;
  final int deliveryTimeMinutes;
  final double deliveryFee;
  final double minOrder;
  final String description;
  final String offerBadge;
  bool isFavorite;

  Restaurant({
    required this.id,
    required this.name,
    required this.image,
    required this.rating,
    required this.reviewsCount,
    required this.cuisine,
    required this.deliveryTimeMinutes,
    required this.deliveryFee,
    required this.minOrder,
    required this.description,
    this.offerBadge = '',
    this.isFavorite = false,
  });
}

class FoodItem {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final double price;
  final String image;
  final double rating;
  final bool isVeg;
  final String category;
  bool isAvailable;
  bool isFavorite;

  FoodItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.rating,
    required this.isVeg,
    required this.category,
    this.isAvailable = true,
    this.isFavorite = false,
  });
}

class CartItem {
  final FoodItem foodItem;
  int quantity;
  String size;
  List<String> addOns;
  String spiceLevel;
  String specialInstructions;

  CartItem({
    required this.foodItem,
    this.quantity = 1,
    this.size = 'Regular',
    List<String>? addOns,
    this.spiceLevel = 'Medium',
    this.specialInstructions = '',
  }) : addOns = addOns ?? [];

  double get totalPrice {
    double extra = 0;
    if (size == 'Medium') extra += 40;
    if (size == 'Large') extra += 80;
    extra += addOns.length * 30;
    return (foodItem.price + extra) * quantity;
  }
}

class Address {
  final String id;
  String fullName;
  String phone;
  String houseFlat;
  String street;
  String area;
  String city;
  String state;
  String pinCode;
  String type; // Home, Work, Other
  bool isDefault;

  Address({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.houseFlat,
    required this.street,
    required this.area,
    required this.city,
    required this.state,
    required this.pinCode,
    this.type = 'Home',
    this.isDefault = false,
  });

  String get formattedAddress => '$houseFlat, $street, $area, $city - $pinCode';
}

enum OrderStatus { placed, accepted, preparing, pickedUp, outForDelivery, delivered }

class OrderModel {
  final String id;
  final String restaurantName;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double tax;
  final double discount;
  final double total;
  final Address address;
  final String paymentMethod;
  final DateTime orderTime;
  OrderStatus status;

  OrderModel({
    required this.id,
    required this.restaurantName,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.discount,
    required this.total,
    required this.address,
    required this.paymentMethod,
    required this.orderTime,
    this.status = OrderStatus.placed,
  });
}

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });
}

// ==========================================
// 2. MOCK DATABASE (10+ RESTAURANTS, 50+ FOOD ITEMS)
// ==========================================

class MockDatabase {
  static List<Restaurant> getRestaurants() {
    return [
      Restaurant(
        id: 'r1',
        name: 'TR Gourmet Kitchen',
        image: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=600',
        rating: 4.8,
        reviewsCount: 1240,
        cuisine: 'North Indian, Mughlai',
        deliveryTimeMinutes: 25,
        deliveryFee: 30.0,
        minOrder: 150.0,
        description: 'Premium dining experience from TR Solutions culinary experts.',
        offerBadge: '20% OFF',
      ),
      Restaurant(
        id: 'r2',
        name: 'Urban Burger Club',
        image: 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=600',
        rating: 4.6,
        reviewsCount: 890,
        cuisine: 'Burgers, Fast Food, Shake',
        deliveryTimeMinutes: 20,
        deliveryFee: 25.0,
        minOrder: 100.0,
        description: 'Juicy handcrafted gourmet burgers and crispy sides.',
        offerBadge: 'Free Delivery',
      ),
      Restaurant(
        id: 'r3',
        name: 'Royal Biryani House',
        image: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=600',
        rating: 4.9,
        reviewsCount: 2300,
        cuisine: 'Biryani, Hyderabadi',
        deliveryTimeMinutes: 35,
        deliveryFee: 40.0,
        minOrder: 200.0,
        description: 'Authentic dum biryani prepared with slow-cooking spices.',
        offerBadge: 'Flat ₹100 OFF',
      ),
      Restaurant(
        id: 'r4',
        name: 'Pizza Horizon',
        image: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=600',
        rating: 4.5,
        reviewsCount: 750,
        cuisine: 'Pizza, Italian, Pasta',
        deliveryTimeMinutes: 30,
        deliveryFee: 20.0,
        minOrder: 250.0,
        description: 'Fresh wood-fired sourdough pizzas loaded with toppings.',
        offerBadge: 'BOGO Offer',
      ),
      Restaurant(
        id: 'r5',
        name: 'Dragon Wok Asian',
        image: 'https://images.unsplash.com/photo-1525755662778-989d0524087e?w=600',
        rating: 4.4,
        reviewsCount: 620,
        cuisine: 'Chinese, Asian, Noodles',
        deliveryTimeMinutes: 25,
        deliveryFee: 35.0,
        minOrder: 180.0,
        description: 'Authentic pan-Asian delicacies and wok-tossed favorites.',
      ),
      Restaurant(
        id: 'r6',
        name: 'Green Bowl Healthy',
        image: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=600',
        rating: 4.7,
        reviewsCount: 410,
        cuisine: 'Healthy Food, Salads, Juice',
        deliveryTimeMinutes: 20,
        deliveryFee: 15.0,
        minOrder: 150.0,
        description: 'Nutritious salad bowls, protein shakes, and organic meals.',
        offerBadge: '15% OFF',
      ),
      Restaurant(
        id: 'r7',
        name: 'Sweet Delights Bakery',
        image: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=600',
        rating: 4.8,
        reviewsCount: 950,
        cuisine: 'Desserts, Cakes, Bakery',
        deliveryTimeMinutes: 15,
        deliveryFee: 20.0,
        minOrder: 120.0,
        description: 'Artisanal pastries, custom cakes, and decadent desserts.',
      ),
      Restaurant(
        id: 'r8',
        name: 'Tandoori Nights',
        image: 'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?w=600',
        rating: 4.6,
        reviewsCount: 1100,
        cuisine: 'Indian, Kebabs, Grill',
        deliveryTimeMinutes: 30,
        deliveryFee: 30.0,
        minOrder: 200.0,
        description: 'Smoky charcoal kebabs and spiced tandoori platters.',
        offerBadge: '20% OFF',
      ),
      Restaurant(
        id: 'r9',
        name: 'Chai & Snacks Corner',
        image: 'https://images.unsplash.com/photo-1571934811356-5cc061b6821f?w=600',
        rating: 4.3,
        reviewsCount: 530,
        cuisine: 'Fast Food, Beverages, Tea',
        deliveryTimeMinutes: 15,
        deliveryFee: 10.0,
        minOrder: 50.0,
        description: 'Kulhad chai, samosas, rolls, and quick street bites.',
      ),
      Restaurant(
        id: 'r10',
        name: 'South Express',
        image: 'https://images.unsplash.com/photo-1610192244261-3f33de3f55e4?w=600',
        rating: 4.7,
        reviewsCount: 1800,
        cuisine: 'South Indian, Dosa, Idli',
        deliveryTimeMinutes: 20,
        deliveryFee: 20.0,
        minOrder: 100.0,
        description: 'Crispy ghee roast dosas and authentic filter coffee.',
        offerBadge: '10% OFF',
      ),
    ];
  }

  static List<FoodItem> getFoodItems() {
    return [
      // TR Gourmet Kitchen (r1)
      FoodItem(id: 'f1', restaurantId: 'r1', name: 'Butter Chicken', description: 'Tender chicken in rich creamy tomato butter gravy.', price: 340, image: 'https://images.unsplash.com/photo-1588166524941-3bf61a9c41db?w=500', rating: 4.9, isVeg: false, category: 'Main Course'),
      FoodItem(id: 'f2', restaurantId: 'r1', name: 'Paneer Tikka Masala', description: 'Grilled paneer cubes simmered in spiced onion gravy.', price: 290, image: 'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?w=500', rating: 4.8, isVeg: true, category: 'Main Course'),
      FoodItem(id: 'f3', restaurantId: 'r1', name: 'Dal Makhani', description: 'Slow-cooked black lentils with cream and butter.', price: 240, image: 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=500', rating: 4.7, isVeg: true, category: 'Main Course'),
      FoodItem(id: 'f4', restaurantId: 'r1', name: 'Garlic Butter Naan', description: 'Leavened flatbread topped with minced garlic & butter.', price: 60, image: 'https://images.unsplash.com/photo-1626074353765-517a681e40be?w=500', rating: 4.6, isVeg: true, category: 'Starters'),
      FoodItem(id: 'f5', restaurantId: 'r1', name: 'Gulab Jamun (2 pcs)', description: 'Soft fried dough balls soaked in rose sugar syrup.', price: 90, image: 'https://images.unsplash.com/photo-1590080875515-8a3a8dc5735e?w=500', rating: 4.9, isVeg: true, category: 'Desserts'),

      // Urban Burger Club (r2)
      FoodItem(id: 'f6', restaurantId: 'r2', name: 'TR Signature Smash Burger', description: 'Double beef patty, cheddar, caramelized onions, secret sauce.', price: 280, image: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500', rating: 4.8, isVeg: false, category: 'Burgers'),
      FoodItem(id: 'f7', restaurantId: 'r2', name: 'Crispy Paneer Burger', description: 'Spicy paneer patty with mint mayo and crunchy lettuce.', price: 190, image: 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=500', rating: 4.5, isVeg: true, category: 'Burgers'),
      FoodItem(id: 'f8', restaurantId: 'r2', name: 'Peri Peri Loaded Fries', description: 'Crispy fries topped with melted cheese and peri peri seasoning.', price: 150, image: 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=500', rating: 4.6, isVeg: true, category: 'Fast Food'),
      FoodItem(id: 'f9', restaurantId: 'r2', name: 'Chocolate Thick Shake', description: 'Rich Dutch chocolate blended with premium ice cream.', price: 160, image: 'https://images.unsplash.com/photo-1572490122747-3968b75cc699?w=500', rating: 4.7, isVeg: true, category: 'Beverages'),

      // Royal Biryani House (r3)
      FoodItem(id: 'f10', restaurantId: 'r3', name: 'Hyderabadi Chicken Biryani', description: 'Fragrant basmati rice dum-cooked with marinated chicken.', price: 320, image: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=500', rating: 4.9, isVeg: false, category: 'Biryani'),
      FoodItem(id: 'f11', restaurantId: 'r3', name: 'Mutton Dum Biryani', description: 'Tender mutton pieces layered with saffron rice.', price: 420, image: 'https://images.unsplash.com/photo-1633945274405-b6c8069047b0?w=500', rating: 4.9, isVeg: false, category: 'Biryani'),
      FoodItem(id: 'f12', restaurantId: 'r3', name: 'Special Veg Dum Biryani', description: 'Assorted vegetables cooked with aromatic spices and basmati rice.', price: 250, image: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=500', rating: 4.6, isVeg: true, category: 'Biryani'),
      FoodItem(id: 'f13', restaurantId: 'r3', name: 'Mirchi Ka Salan & Raita', description: 'Spicy peanut curry accompanied by chilled cucumber raita.', price: 80, image: 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=500', rating: 4.4, isVeg: true, category: 'Starters'),

      // Pizza Horizon (r4)
      FoodItem(id: 'f14', restaurantId: 'r4', name: 'TR Super Supreme Pizza', description: 'Pepperoni, grilled chicken, bell peppers, olives, extra mozzarella.', price: 450, image: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500', rating: 4.8, isVeg: false, category: 'Pizza'),
      FoodItem(id: 'f15', restaurantId: 'r4', name: 'Margherita Classics', description: 'San Marzano tomato sauce, fresh basil, and buffalo mozzarella.', price: 290, image: 'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=500', rating: 4.6, isVeg: true, category: 'Pizza'),
      FoodItem(id: 'f16', restaurantId: 'r4', name: 'Cheesy Garlic Breadsticks', description: 'Warm breadsticks brushed with garlic butter and melted cheese.', price: 170, image: 'https://images.unsplash.com/photo-1573140247632-f8fd74997d5c?w=500', rating: 4.7, isVeg: true, category: 'Starters'),

      // Dragon Wok Asian (r5)
      FoodItem(id: 'f17', restaurantId: 'r5', name: 'Hakka Noodles Chicken', description: 'Wok-tossed noodles with shredded chicken and veggies.', price: 230, image: 'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=500', rating: 4.5, isVeg: false, category: 'Chinese'),
      FoodItem(id: 'f18', restaurantId: 'r5', name: 'Veg Schezwan Fried Rice', description: 'Spicy fried rice tossed in homemade Schezwan sauce.', price: 200, image: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=500', rating: 4.4, isVeg: true, category: 'Chinese'),
      FoodItem(id: 'f19', restaurantId: 'r5', name: 'Steamed Chicken Momos (8pcs)', description: 'Juicy chicken dumplings served with spicy tomato chutney.', price: 180, image: 'https://images.unsplash.com/photo-1625220194771-7ebdea0b70b9?w=500', rating: 4.7, isVeg: false, category: 'Chinese'),

      // Green Bowl Healthy (r6)
      FoodItem(id: 'f20', restaurantId: 'r6', name: 'Avocado Protein Salad', description: 'Fresh greens, avocado, quinoa, chickpeas, and lemon dressing.', price: 290, image: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=500', rating: 4.8, isVeg: true, category: 'Healthy Food'),
      FoodItem(id: 'f21', restaurantId: 'r6', name: 'Cold Pressed Detox Green Juice', description: 'Spinach, green apple, cucumber, mint, and ginger blend.', price: 140, image: 'https://images.unsplash.com/photo-1613478223719-2ab802602423?w=500', rating: 4.7, isVeg: true, category: 'Healthy Food'),

      // Sweet Delights Bakery (r7)
      FoodItem(id: 'f22', restaurantId: 'r7', name: 'Belgian Choco Lava Cake', description: 'Warm chocolate cake with a molten chocolate center.', price: 130, image: 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=500', rating: 4.9, isVeg: true, category: 'Desserts'),
      FoodItem(id: 'f23', restaurantId: 'r7', name: 'New York Cheesecake Slice', description: 'Classic creamy baked cheesecake on graham cracker crust.', price: 210, image: 'https://images.unsplash.com/photo-1533134242443-d4fd215305ad?w=500', rating: 4.8, isVeg: true, category: 'Desserts'),

      // Tandoori Nights (r8)
      FoodItem(id: 'f24', restaurantId: 'r8', name: 'Tandoori Chicken (Half)', description: 'Chicken marinated in yogurt & spices, charred in clay oven.', price: 310, image: 'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?w=500', rating: 4.8, isVeg: false, category: 'Indian'),
      FoodItem(id: 'f25', restaurantId: 'r8', name: 'Seekh Kebab Platter', description: 'Minced lamb spiced with fresh herbs and grilled on skewers.', price: 380, image: 'https://images.unsplash.com/photo-1618160702438-9b02ab6515c9?w=500', rating: 4.7, isVeg: false, category: 'Indian'),

      // Chai & Snacks Corner (r9)
      FoodItem(id: 'f26', restaurantId: 'r9', name: 'Special Masala Chai (2 Cups)', description: 'Brewed black tea with aromatic spices and fresh milk.', price: 60, image: 'https://images.unsplash.com/photo-1571934811356-5cc061b6821f?w=500', rating: 4.6, isVeg: true, category: 'Beverages'),
      FoodItem(id: 'f27', restaurantId: 'r9', name: 'Crispy Samosa (2 pcs)', description: 'Spiced potato and green pea filling wrapped in flaky pastry.', price: 50, image: 'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=500', rating: 4.5, isVeg: true, category: 'Fast Food'),

      // South Express (r10)
      FoodItem(id: 'f28', restaurantId: 'r10', name: 'Masala Dosa with Sambar', description: 'Crispy rice crepe filled with spiced potato mash.', price: 140, image: 'https://images.unsplash.com/photo-1610192244261-3f33de3f55e4?w=500', rating: 4.8, isVeg: true, category: 'Indian'),
      FoodItem(id: 'f29', restaurantId: 'r10', name: 'Steamed Idli (3 pcs)', description: 'Soft steamed rice cakes served with coconut chutney.', price: 90, image: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=500', rating: 4.7, isVeg: true, category: 'Indian'),
    ];
  }
}

// ==========================================
// 3. STATE MANAGEMENT (PROVIDERS)
// ==========================================

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  final SharedPreferences prefs;

  AuthProvider(this.prefs) {
    _loadUserSession();
  }

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  void _loadUserSession() {
    final userJson = prefs.getString('tr_user');
    if (userJson != null) {
      final map = jsonDecode(userJson);
      _currentUser = User(
        id: map['id'],
        name: map['name'],
        email: map['email'],
        phone: map['phone'],
        role: UserRole.values[map['role']],
      );
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password, {UserRole? forcedRole}) async {
    UserRole role = forcedRole ?? UserRole.customer;
    String name = 'Demo Customer';

    if (email == 'customer@trsolutions.com') {
      role = UserRole.customer;
      name = 'John Doe (Customer)';
    } else if (email == 'restaurant@trsolutions.com') {
      role = UserRole.restaurant;
      name = 'TR Gourmet Manager';
    } else if (email == 'delivery@trsolutions.com') {
      role = UserRole.delivery;
      name = 'Alex Rider (Driver)';
    } else if (email == 'admin@trsolutions.com') {
      role = UserRole.admin;
      name = 'TR Solutions Admin';
    }

    _currentUser = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      phone: '+91 98765 43210',
      role: role,
    );

    final map = {
      'id': _currentUser!.id,
      'name': _currentUser!.name,
      'email': _currentUser!.email,
      'phone': _currentUser!.phone,
      'role': _currentUser!.role.index,
    };
    await prefs.setString('tr_user', jsonEncode(map));
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _currentUser = null;
    await prefs.remove('tr_user');
    notifyListeners();
  }
}

class AppStateProvider extends ChangeNotifier {
  List<Restaurant> _restaurants = MockDatabase.getRestaurants();
  List<FoodItem> _foodItems = MockDatabase.getFoodItems();
  final List<CartItem> _cart = [];
  final List<Address> _addresses = [
    Address(
      id: 'a1',
      fullName: 'John Doe',
      phone: '+91 98765 43210',
      houseFlat: 'Flat 402, Building 7',
      street: 'Tech Park Avenue',
      area: 'Cyber City',
      city: 'Hyderabad',
      state: 'Telangana',
      pinCode: '500081',
      type: 'Home',
      isDefault: true,
    ),
    Address(
      id: 'a2',
      fullName: 'John Doe',
      phone: '+91 98765 43210',
      houseFlat: 'Floor 3, TR Solutions HQ',
      street: 'Innovation Way',
      area: 'HITEC City',
      city: 'Hyderabad',
      state: 'Telangana',
      pinCode: '500081',
      type: 'Work',
      isDefault: false,
    ),
  ];
  final List<OrderModel> _orders = [];
  final List<NotificationModel> _notifications = [
    NotificationModel(
      id: 'n1',
      title: 'Welcome to TR Solutions!',
      message: 'Use coupon WELCOME to get ₹100 flat discount on your first order.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    NotificationModel(
      id: 'n2',
      title: 'Weekend Special Offer',
      message: 'Get 20% cashback on all Biryani orders today!',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
    ),
  ];

  String _appliedCoupon = '';
  double _couponDiscount = 0.0;
  bool _isDarkMode = false;
  String _selectedCategory = 'All';

  AppStateProvider() {
    _createInitialMockOrder();
  }

  // Getters
  List<Restaurant> get restaurants => _restaurants;
  List<FoodItem> get foodItems => _foodItems;
  List<CartItem> get cart => _cart;
  List<Address> get addresses => _addresses;
  List<OrderModel> get orders => _orders;
  List<NotificationModel> get notifications => _notifications;
  String get appliedCoupon => _appliedCoupon;
  double get couponDiscount => _couponDiscount;
  bool get isDarkMode => _isDarkMode;
  String get selectedCategory => _selectedCategory;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void selectCategory(String cat) {
    _selectedCategory = cat;
    notifyListeners();
  }

  void toggleFavoriteRestaurant(String id) {
    final idx = _restaurants.indexWhere((r) => r.id == id);
    if (idx != -1) {
      _restaurants[idx].isFavorite = !_restaurants[idx].isFavorite;
      notifyListeners();
    }
  }

  void toggleFavoriteFood(String id) {
    final idx = _foodItems.indexWhere((f) => f.id == id);
    if (idx != -1) {
      _foodItems[idx].isFavorite = !_foodItems[idx].isFavorite;
      notifyListeners();
    }
  }

  // Cart operations
  void addToCart(FoodItem item, {int quantity = 1, String size = 'Regular', List<String>? addOns, String spice = 'Medium', String instructions = ''}) {
    _cart.add(CartItem(
      foodItem: item,
      quantity: quantity,
      size: size,
      addOns: addOns ?? [],
      spiceLevel: spice,
      specialInstructions: instructions,
    ));
    notifyListeners();
  }

  void updateCartQuantity(int index, int delta) {
    _cart[index].quantity += delta;
    if (_cart[index].quantity <= 0) {
      _cart.removeAt(index);
    }
    notifyListeners();
  }

  void removeFromCart(int index) {
    _cart.removeAt(index);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _appliedCoupon = '';
    _couponDiscount = 0.0;
    notifyListeners();
  }

  double get cartSubtotal => _cart.fold(0, (sum, item) => sum + item.totalPrice);
  double get cartDeliveryFee => _cart.isEmpty ? 0 : 30.0;
  double get cartTax => cartSubtotal * 0.05; // 5% tax

  double get cartFinalTotal {
    double t = cartSubtotal + cartDeliveryFee + cartTax - _couponDiscount;
    return t < 0 ? 0 : t;
  }

  bool applyCoupon(String code) {
    code = code.trim().toUpperCase();
    if (code == 'TR20') {
      _appliedCoupon = 'TR20';
      _couponDiscount = cartSubtotal * 0.20;
      notifyListeners();
      return true;
    } else if (code == 'WELCOME') {
      _appliedCoupon = 'WELCOME';
      _couponDiscount = 100.0;
      notifyListeners();
      return true;
    } else if (code == 'FREEDEL') {
      _appliedCoupon = 'FREEDEL';
      _couponDiscount = cartDeliveryFee;
      notifyListeners();
      return true;
    }
    return false;
  }

  void removeCoupon() {
    _appliedCoupon = '';
    _couponDiscount = 0.0;
    notifyListeners();
  }

  // Address operations
  void addAddress(Address address) {
    if (address.isDefault) {
      for (var a in _addresses) {
        a.isDefault = false;
      }
    }
    _addresses.add(address);
    notifyListeners();
  }

  void setDefaultAddress(String id) {
    for (var a in _addresses) {
      a.isDefault = (a.id == id);
    }
    notifyListeners();
  }

  Address get defaultAddress => _addresses.firstWhere((a) => a.isDefault, orElse: () => _addresses.first);

  // Order Placement
  OrderModel placeOrder(Address address, String paymentMethod) {
    final order = OrderModel(
      id: 'TR-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      restaurantName: _cart.isNotEmpty ? _restaurants.firstWhere((r) => r.id == _cart.first.foodItem.restaurantId, orElse: () => _restaurants.first).name : 'TR Solutions Partner',
      items: List.from(_cart),
      subtotal: cartSubtotal,
      deliveryFee: cartDeliveryFee,
      tax: cartTax,
      discount: _couponDiscount,
      total: cartFinalTotal,
      address: address,
      paymentMethod: paymentMethod,
      orderTime: DateTime.now(),
      status: OrderStatus.placed,
    );

    _orders.insert(0, order);
    clearCart();

    _notifications.insert(
      0,
      NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Order Placed #${order.id}',
        message: 'Your order has been placed with ${order.restaurantName}!',
        timestamp: DateTime.now(),
      ),
    );

    _simulateOrderProgress(order);
    notifyListeners();
    return order;
  }

  void _simulateOrderProgress(OrderModel order) {
    Timer(const Duration(seconds: 8), () {
      order.status = OrderStatus.accepted;
      notifyListeners();
    });
    Timer(const Duration(seconds: 16), () {
      order.status = OrderStatus.preparing;
      notifyListeners();
    });
    Timer(const Duration(seconds: 24), () {
      order.status = OrderStatus.pickedUp;
      notifyListeners();
    });
    Timer(const Duration(seconds: 32), () {
      order.status = OrderStatus.outForDelivery;
      notifyListeners();
    });
    Timer(const Duration(seconds: 40), () {
      order.status = OrderStatus.delivered;
      notifyListeners();
    });
  }

  void updateOrderStatus(String orderId, OrderStatus status) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      _orders[idx].status = status;
      notifyListeners();
    }
  }

  void reorder(OrderModel order) {
    for (var item in order.items) {
      _cart.add(item);
    }
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx].isRead = true;
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void _createInitialMockOrder() {
    final sampleItems = [
      CartItem(foodItem: _foodItems[0], quantity: 1),
      CartItem(foodItem: _foodItems[3], quantity: 2),
    ];
    _orders.add(
      OrderModel(
        id: 'TR-98231',
        restaurantName: 'TR Gourmet Kitchen',
        items: sampleItems,
        subtotal: 460,
        deliveryFee: 30,
        tax: 23,
        discount: 50,
        total: 463,
        address: _addresses.first,
        paymentMethod: 'UPI',
        orderTime: DateTime.now().subtract(const Duration(days: 1)),
        status: OrderStatus.delivered,
      ),
    );
  }
}

// ==========================================
// 4. MAIN APPLICATION ROOT
// ==========================================

class TRSolutionsApp extends StatelessWidget {
  final SharedPreferences prefs;
  const TRSolutionsApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(prefs)),
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
      ],
      child: Consumer2<AuthProvider, AppStateProvider>(
        builder: (context, auth, appState, _) {
          return MaterialApp(
            title: 'TR Solutions Food',
            debugShowCheckedModeBanner: false,
            themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF0D47A1), // TR Deep Blue
                primary: const Color(0xFF0D47A1),
                secondary: const Color(0xFFFF6F00), // Vibrant Orange
                surface: const Color(0xFFF8F9FA),
              ),
              scaffoldBackgroundColor: const Color(0xFFF4F6F9),
              cardTheme: CardThemeData(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              appBarTheme: const AppBarTheme(
                elevation: 0,
                centerTitle: false,
                backgroundColor: Color(0xFF0D47A1),
                foregroundColor: Colors.white,
              ),
            ),
            darkTheme: ThemeData.dark().copyWith(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                brightness: Brightness.dark,
                seedColor: const Color(0xFF0D47A1),
                primary: const Color(0xFF42A5F5),
                secondary: const Color(0xFFFF9800),
              ),
              cardTheme: CardThemeData(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            home: auth.isAuthenticated
                ? _getRoleShell(auth.currentUser!.role)
                : const LoginScreen(),
          );
        },
      ),
    );
  }

  Widget _getRoleShell(UserRole role) {
    switch (role) {
      case UserRole.customer:
        return const CustomerMainShell();
      case UserRole.restaurant:
        return const RestaurantDashboardScreen();
      case UserRole.delivery:
        return const DeliveryDashboardScreen();
      case UserRole.admin:
        return const AdminDashboardScreen();
    }
  }
}

// ==========================================
// 5. AUTHENTICATION & QUICK DEMO LOGIN SCREEN
// ==========================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController(text: 'customer@trsolutions.com');
  final _passCtrl = TextEditingController(text: '123456');

  void _doLogin([UserRole? role, String? email]) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    auth.login(email ?? _emailCtrl.text, _passCtrl.text, forcedRole: role);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // TR Solutions Logo Placeholder
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0D47A1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text('TR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6F00),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text('R', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text('TR SOLUTIONS FOOD', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                      const Text('Enterprise Food Delivery Platform', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _emailCtrl,
                        decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D47A1),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => _doLogin(),
                          child: const Text('LOGIN', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 12),
                      const Text('QUICK DEMO ROLES', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          ActionChip(
                            avatar: const Icon(Icons.person, size: 16),
                            label: const Text('Customer'),
                            onPressed: () => _doLogin(UserRole.customer, 'customer@trsolutions.com'),
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.restaurant, size: 16),
                            label: const Text('Restaurant'),
                            onPressed: () => _doLogin(UserRole.restaurant, 'restaurant@trsolutions.com'),
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.two_wheeler, size: 16),
                            label: const Text('Delivery'),
                            onPressed: () => _doLogin(UserRole.delivery, 'delivery@trsolutions.com'),
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.admin_panel_settings, size: 16),
                            label: const Text('Admin'),
                            onPressed: () => _doLogin(UserRole.admin, 'admin@trsolutions.com'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 6. CUSTOMER MAIN SHELL (RESPONSIVE NAVIGATION)
// ==========================================

class CustomerMainShell extends StatefulWidget {
  const CustomerMainShell({super.key});

  @override
  State<CustomerMainShell> createState() => _CustomerMainShellState();
}

class _CustomerMainShellState extends State<CustomerMainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    SearchScreen(),
    OrdersHistoryScreen(),
    FavoritesScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<AppStateProvider>().cart.length;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          const NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          const NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
          const NavigationDestination(icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: 'Favorites'),
          const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      floatingActionButton: cartCount > 0
          ? FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF6F00),
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
        },
        icon: Badge(
          label: Text('$cartCount'),
          child: const Icon(Icons.shopping_bag_outlined),
        ),
        label: const Text('View Cart', style: TextStyle(fontWeight: FontWeight.bold)),
      )
          : null,
    );
  }
}

// ==========================================
// 7. CUSTOMER HOME SCREEN
// ==========================================

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final unreadNotifs = appState.notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
              child: const Text('TR', style: TextStyle(color: Color(0xFF0D47A1), fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('DELIVER TO', style: TextStyle(fontSize: 10, color: Colors.white70)),
                Row(
                  children: [
                    Text(appState.defaultAddress.type, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    const Icon(Icons.keyboard_arrow_down, size: 16),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: unreadNotifs > 0,
              label: Text('$unreadNotifs'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.local_offer_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OffersScreen())),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Trigger Bar
            GestureDetector(
              onTap: () {
                // Navigate to search tab
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: Colors.grey),
                    SizedBox(width: 12),
                    Text('Search for "Biryani", "Burgers" or "Pizza"', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Promo Banner Carousel
            SizedBox(
              height: 140,
              child: PageView(
                children: [
                  _buildPromoCard('TR SOLUTIONS SPECIAL', 'Get 20% OFF on all orders', 'Use Code: TR20', Colors.deepOrange),
                  _buildPromoCard('WELCOME OFFER', 'Flat ₹100 Discount for new users', 'Use Code: WELCOME', Colors.indigo),
                  _buildPromoCard('FREE DELIVERY', 'On orders above ₹299', 'Use Code: FREEDEL', Colors.teal),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Food Categories
            const Text('Food Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 90,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  'All', 'Pizza', 'Burgers', 'Biryani', 'Chinese', 'Indian', 'Desserts', 'Beverages', 'Fast Food', 'Healthy Food'
                ].map((cat) {
                  final isSelected = appState.selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () => appState.selectCategory(cat),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: isSelected ? const Color(0xFF0D47A1) : Colors.white,
                            child: Icon(
                              _getCategoryIcon(cat),
                              color: isSelected ? Colors.white : const Color(0xFF0D47A1),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(cat, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Top Restaurants
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Popular Restaurants', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton(onPressed: () {}, child: const Text('View All')),
              ],
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: appState.restaurants.length,
              itemBuilder: (context, idx) {
                final r = appState.restaurants[idx];
                if (appState.selectedCategory != 'All' && !r.cuisine.contains(appState.selectedCategory)) {
                  return const SizedBox.shrink();
                }
                return RestaurantCard(restaurant: r);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCard(String title, String subtitle, String code, Color color) {
    return Card(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(6)),
              child: Text(code, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Pizza': return Icons.local_pizza;
      case 'Burgers': return Icons.lunch_dining;
      case 'Biryani': return Icons.rice_bowl;
      case 'Chinese': return Icons.ramen_dining;
      case 'Indian': return Icons.dinner_dining;
      case 'Desserts': return Icons.cake;
      case 'Beverages': return Icons.local_cafe;
      case 'Fast Food': return Icons.fastfood;
      case 'Healthy Food': return Icons.eco;
      default: return Icons.restaurant_menu;
    }
  }
}

// ==========================================
// 8. REUSABLE RESTAURANT CARD & DETAILS SCREEN
// ==========================================

class RestaurantCard extends StatelessWidget {
  final Restaurant restaurant;
  const RestaurantCard({super.key, required this.restaurant});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => RestaurantDetailsScreen(restaurant: restaurant)));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.network(
                  restaurant.image,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(height: 160, color: Colors.grey[300], child: const Icon(Icons.restaurant, size: 50)),
                ),
                if (restaurant.offerBadge.isNotEmpty)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFFF6F00), borderRadius: BorderRadius.circular(6)),
                      child: Text(restaurant.offerBadge, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                    ),
                  ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.9),
                    child: IconButton(
                      icon: Icon(restaurant.isFavorite ? Icons.favorite : Icons.favorite_border, color: restaurant.isFavorite ? Colors.red : Colors.grey),
                      onPressed: () => appState.toggleFavoriteRestaurant(restaurant.id),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(restaurant.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(6)),
                        child: Row(
                          children: [
                            Text('${restaurant.rating}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(width: 2),
                            const Icon(Icons.star, color: Colors.white, size: 12),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(restaurant.cuisine, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('${restaurant.deliveryTimeMinutes} mins', style: const TextStyle(fontSize: 12)),
                      const SizedBox(width: 16),
                      const Icon(Icons.two_wheeler, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('₹${restaurant.deliveryFee.toInt()} Delivery', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RestaurantDetailsScreen extends StatelessWidget {
  final Restaurant restaurant;
  const RestaurantDetailsScreen({super.key, required this.restaurant});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final menuItems = appState.foodItems.where((f) => f.restaurantId == restaurant.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(restaurant.name),
        actions: [
          IconButton(
            icon: Icon(restaurant.isFavorite ? Icons.favorite : Icons.favorite_border, color: restaurant.isFavorite ? Colors.red : Colors.white),
            onPressed: () => appState.toggleFavoriteRestaurant(restaurant.id),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(restaurant.image, height: 200, width: double.infinity, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(restaurant.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(restaurant.cuisine, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 8),
                  Text(restaurant.description, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Chip(avatar: const Icon(Icons.star, color: Colors.amber, size: 16), label: Text('${restaurant.rating} (${restaurant.reviewsCount}+)')),
                      const SizedBox(width: 8),
                      Chip(avatar: const Icon(Icons.timer, size: 16), label: Text('${restaurant.deliveryTimeMinutes} mins')),
                    ],
                  ),
                  const Divider(height: 30),
                  const Text('Menu Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  menuItems.isEmpty
                      ? const Padding(padding: EdgeInsets.all(20), child: Text('No menu items available.'))
                      : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: menuItems.length,
                    itemBuilder: (context, idx) {
                      final food = menuItems[idx];
                      return FoodItemCard(food: food);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodItemCard extends StatelessWidget {
  final FoodItem food;
  const FoodItemCard({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.grey[200]),
              clipBehavior: Clip.antiAlias,
              child: Image.network(food.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.fastfood)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.circle, color: food.isVeg ? Colors.green : Colors.red, size: 12),
                      const SizedBox(width: 4),
                      Expanded(child: Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('₹${food.price.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                  const SizedBox(height: 4),
                  Text(food.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D47A1),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => FoodCustomizationDialog(food: food),
                );
              },
              child: const Text('ADD'),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 9. FOOD CUSTOMIZATION DIALOG
// ==========================================

class FoodCustomizationDialog extends StatefulWidget {
  final FoodItem food;
  const FoodCustomizationDialog({super.key, required this.food});

  @override
  State<FoodCustomizationDialog> createState() => _FoodCustomizationDialogState();
}

class _FoodCustomizationDialogState extends State<FoodCustomizationDialog> {
  String _selectedSize = 'Regular';
  final List<String> _selectedAddOns = [];
  String _spiceLevel = 'Medium';
  int _quantity = 1;

  double get calculatedPrice {
    double extra = 0;
    if (_selectedSize == 'Medium') extra += 40;
    if (_selectedSize == 'Large') extra += 80;
    extra += _selectedAddOns.length * 30;
    return (widget.food.price + extra) * _quantity;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 24,
        left: 20,
        right: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.food.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const Divider(),
          const Text('Select Portion Size', style: TextStyle(fontWeight: FontWeight.bold)),
          Row(
            children: ['Regular', 'Medium', 'Large'].map((s) {
              return ChoiceChip(
                label: Text(s),
                selected: _selectedSize == s,
                onSelected: (sel) => setState(() => _selectedSize = s),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          const Text('Add-ons (+₹30 each)', style: TextStyle(fontWeight: FontWeight.bold)),
          CheckboxListTile(
            title: const Text('Extra Cheese'),
            value: _selectedAddOns.contains('Extra Cheese'),
            onChanged: (val) {
              setState(() {
                val! ? _selectedAddOns.add('Extra Cheese') : _selectedAddOns.remove('Extra Cheese');
              });
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Quantity', style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                children: [
                  IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null),
                  Text('$_quantity', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => setState(() => _quantity++)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6F00),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                context.read<AppStateProvider>().addToCart(
                  widget.food,
                  quantity: _quantity,
                  size: _selectedSize,
                  addOns: _selectedAddOns,
                  spice: _spiceLevel,
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${widget.food.name} added to cart!'), duration: const Duration(seconds: 2)),
                );
              },
              child: Text('Add to Cart - ₹${calculatedPrice.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ==========================================
// 10. SEARCH & FILTER SCREEN
// ==========================================

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  bool _vegOnly = false;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final filtered = appState.foodItems.where((f) {
      final matchesQuery = f.name.toLowerCase().contains(_query.toLowerCase()) || f.category.toLowerCase().contains(_query.toLowerCase());
      final matchesVeg = _vegOnly ? f.isVeg : true;
      return matchesQuery && matchesVeg;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search food or cuisines...',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
          onChanged: (val) => setState(() => _query = val),
        ),
        actions: [
          FilterChip(
            label: const Text('Veg Only'),
            selected: _vegOnly,
            onSelected: (val) => setState(() => _vegOnly = val),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: filtered.isEmpty
          ? const Center(child: Text('No food items found.'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filtered.length,
        itemBuilder: (context, idx) => FoodItemCard(food: filtered[idx]),
      ),
    );
  }
}

// ==========================================
// 11. CART & COUPON SYSTEM
// ==========================================

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final couponCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Your Cart')),
      body: appState.cart.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Your cart is empty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Browse Restaurants'),
            ),
          ],
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: appState.cart.length,
              itemBuilder: (context, idx) {
                final item = appState.cart[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.foodItem.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('Size: ${item.size} | Add-ons: ${item.addOns.isEmpty ? 'None' : item.addOns.join(', ')}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              const SizedBox(height: 4),
                              Text('₹${item.totalPrice.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => appState.updateCartQuantity(idx, -1)),
                            Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => appState.updateCartQuantity(idx, 1)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            // Coupon Box
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Apply Coupon', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: couponCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Enter code (TR20, WELCOME, FREEDEL)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            if (!appState.applyCoupon(couponCtrl.text)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Invalid coupon code!'), backgroundColor: Colors.red),
                              );
                            }
                          },
                          child: const Text('APPLY'),
                        ),
                      ],
                    ),
                    if (appState.appliedCoupon.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Applied: ${appState.appliedCoupon}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                            TextButton(onPressed: () => appState.removeCoupon(), child: const Text('Remove', style: TextStyle(color: Colors.red))),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Bill Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Bill Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const Divider(),
                    _buildPriceRow('Item Subtotal', '₹${appState.cartSubtotal.toInt()}'),
                    _buildPriceRow('Delivery Fee', '₹${appState.cartDeliveryFee.toInt()}'),
                    _buildPriceRow('Taxes & Charges (5%)', '₹${appState.cartTax.toStringAsFixed(1)}'),
                    if (appState.couponDiscount > 0)
                      _buildPriceRow('Discount', '-₹${appState.couponDiscount.toStringAsFixed(1)}', color: Colors.green),
                    const Divider(),
                    _buildPriceRow('To Pay', '₹${appState.cartFinalTotal.toStringAsFixed(1)}', isBold: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D47A1),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutScreen()));
                },
                child: const Text('PROCEED TO CHECKOUT', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String title, String val, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(val, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color)),
        ],
      ),
    );
  }
}

// ==========================================
// 12. CHECKOUT & PAYMENT SIMULATION
// ==========================================

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedPayment = 'UPI';

  void _processPayment() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Text('Processing Payment...'),
          ],
        ),
      ),
    );

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    Navigator.pop(context); // Close loading dialog

    final appState = Provider.of<AppStateProvider>(context, listen: false);
    final order = appState.placeOrder(appState.defaultAddress, _selectedPayment);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => OrderConfirmationScreen(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final addr = appState.defaultAddress;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Delivery Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_on, color: Color(0xFF0D47A1)),
                title: Text('${addr.fullName} (${addr.type})'),
                subtitle: Text(addr.formattedAddress),
                trailing: TextButton(onPressed: () {}, child: const Text('Change')),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: ['UPI', 'Credit/Debit Card', 'Cash on Delivery', 'TR Wallet'].map((method) {
                  return RadioListTile<String>(
                    title: Text(method),
                    value: method,
                    groupValue: _selectedPayment,
                    onChanged: (val) => setState(() => _selectedPayment = val!),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6F00),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _processPayment,
                child: Text('PLACE ORDER - ₹${appState.cartFinalTotal.toStringAsFixed(1)}', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 13. ORDER CONFIRMATION & TRACKING
// ==========================================

class OrderConfirmationScreen extends StatelessWidget {
  final OrderModel order;
  const OrderConfirmationScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(radius: 40, backgroundColor: Colors.green, child: Icon(Icons.check, color: Colors.white, size: 50)),
              const SizedBox(height: 20),
              const Text('Order Placed Successfully!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Order ID: ${order.id}', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.navigation),
                label: const Text('TRACK ORDER LIVE'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D47A1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                onPressed: () {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OrderTrackingScreen(orderId: order.id)));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final order = appState.orders.firstWhere((o) => o.id == orderId, orElse: () => appState.orders.first);

    return Scaffold(
      appBar: AppBar(title: Text('Track Order #${order.id}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: const Color(0xFF0D47A1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.two_wheeler, color: Colors.white, size: 40),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Estimated Delivery', style: TextStyle(color: Colors.white70)),
                        Text('25 - 30 Minutes', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Order Status Timeline', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildTimelineStep('Order Placed', OrderStatus.placed, order.status),
            _buildTimelineStep('Restaurant Accepted', OrderStatus.accepted, order.status),
            _buildTimelineStep('Food Preparing', OrderStatus.preparing, order.status),
            _buildTimelineStep('Picked Up by Driver', OrderStatus.pickedUp, order.status),
            _buildTimelineStep('Out for Delivery', OrderStatus.outForDelivery, order.status),
            _buildTimelineStep('Delivered', OrderStatus.delivered, order.status),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStep(String title, OrderStatus stepStatus, OrderStatus currentStatus) {
    final isDone = currentStatus.index >= stepStatus.index;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked, color: isDone ? Colors.green : Colors.grey),
          const SizedBox(width: 12),
          Text(title, style: TextStyle(fontWeight: isDone ? FontWeight.bold : FontWeight.normal, fontSize: 15)),
        ],
      ),
    );
  }
}

// ==========================================
// 14. ORDER HISTORY & REORDER
// ==========================================

class OrdersHistoryScreen extends StatelessWidget {
  const OrdersHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: appState.orders.isEmpty
          ? const Center(child: Text('No previous orders.'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appState.orders.length,
        itemBuilder: (context, idx) {
          final order = appState.orders[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(order.restaurantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Chip(label: Text(order.status.name.toUpperCase()), backgroundColor: Colors.green[100]),
                    ],
                  ),
                  Text('Order ID: ${order.id} | Total: ₹${order.total.toStringAsFixed(1)}'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () => appState.reorder(order),
                        child: const Text('REORDER'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => OrderTrackingScreen(orderId: order.id)));
                        },
                        child: const Text('TRACK'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==========================================
// 15. FAVORITES SCREEN
// ==========================================

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final favs = appState.restaurants.where((r) => r.isFavorite).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Your Favorites')),
      body: favs.isEmpty
          ? const Center(child: Text('No favorite restaurants added yet.'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: favs.length,
        itemBuilder: (context, idx) => RestaurantCard(restaurant: favs[idx]),
      ),
    );
  }
}

// ==========================================
// 16. OFFERS & NOTIFICATIONS SCREENS
// ==========================================

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TR Solutions Offers')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(
            child: ListTile(
              title: Text('TR20 - 20% OFF'),
              subtitle: Text('Get 20% discount on all orders up to ₹150'),
              trailing: Icon(Icons.local_offer, color: Colors.orange),
            ),
          ),
          Card(
            child: ListTile(
              title: Text('WELCOME - Flat ₹100 OFF'),
              subtitle: Text('Flat ₹100 discount on your first order'),
              trailing: Icon(Icons.local_offer, color: Colors.blue),
            ),
          ),
          Card(
            child: ListTile(
              title: Text('FREEDEL - Free Delivery'),
              subtitle: Text('Free delivery on orders above ₹299'),
              trailing: Icon(Icons.local_offer, color: Colors.teal),
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () => appState.markAllNotificationsRead(),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: appState.notifications.length,
        itemBuilder: (context, idx) {
          final n = appState.notifications[idx];
          return ListTile(
            leading: Icon(Icons.notifications, color: n.isRead ? Colors.grey : const Color(0xFF0D47A1)),
            title: Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold)),
            subtitle: Text(n.message),
            onTap: () => appState.markNotificationRead(n.id),
          );
        },
      ),
    );
  }
}

// ==========================================
// 17. CUSTOMER PROFILE SCREEN
// ==========================================

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final appState = context.watch<AppStateProvider>();
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const CircleAvatar(radius: 28, child: Icon(Icons.person, size: 30)),
            title: Text(user?.name ?? 'Guest User', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Text(user?.email ?? ''),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: appState.isDarkMode,
            onChanged: (val) => appState.toggleTheme(),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            onTap: () => auth.logout(),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 18. RESTAURANT OWNER DASHBOARD
// ==========================================

class RestaurantDashboardScreen extends StatelessWidget {
  const RestaurantDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('TR Restaurant Portal'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => auth.logout())],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Incoming Orders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            appState.orders.isEmpty
                ? const Text('No incoming orders.')
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: appState.orders.length,
              itemBuilder: (context, idx) {
                final order = appState.orders[idx];
                return Card(
                  child: ListTile(
                    title: Text('Order #${order.id} - ${order.items.length} items'),
                    subtitle: Text('Status: ${order.status.name}'),
                    trailing: DropdownButton<OrderStatus>(
                      value: order.status,
                      onChanged: (newStatus) {
                        if (newStatus != null) {
                          appState.updateOrderStatus(order.id, newStatus);
                        }
                      },
                      items: OrderStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name))).toList(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 19. DELIVERY PARTNER DASHBOARD
// ==========================================

class DeliveryDashboardScreen extends StatelessWidget {
  const DeliveryDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('TR Delivery Fleet'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => auth.logout())],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Card(
              color: Colors.green,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Today\'s Earnings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text('₹1,450.00', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Assigned Deliveries', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: appState.orders.length,
              itemBuilder: (context, idx) {
                final order = appState.orders[idx];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Order #${order.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('Pickup: ${order.restaurantName}'),
                        Text('Drop: ${order.address.formattedAddress}'),
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: () => appState.updateOrderStatus(order.id, OrderStatus.outForDelivery),
                              child: const Text('OUT FOR DELIVERY'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                              onPressed: () => appState.updateOrderStatus(order.id, OrderStatus.delivered),
                              child: const Text('MARK DELIVERED'),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 20. ADMIN DASHBOARD
// ==========================================

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('TR Solutions Admin Panel'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => auth.logout())],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStatCard('Total Restaurants', '${appState.restaurants.length}', Colors.blue),
                _buildStatCard('Total Foods', '${appState.foodItems.length}', Colors.orange),
                _buildStatCard('Total Orders', '${appState.orders.length}', Colors.green),
                _buildStatCard('Platform Revenue', '₹12,450', Colors.purple),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Manage Restaurants', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: appState.restaurants.length,
              itemBuilder: (context, idx) {
                final r = appState.restaurants[idx];
                return ListTile(
                  title: Text(r.name),
                  subtitle: Text(r.cuisine),
                  trailing: const Icon(Icons.edit),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String val, Color color) {
    return Card(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(val, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
