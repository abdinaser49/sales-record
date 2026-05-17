import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'dashboard': 'Dashboard',
      'inventory': 'Inventory',
      'sales': 'Sales',
      'expenses': 'Expenses',
      'settings': 'Settings',
      'logout': 'Logout',
      'add_product': 'Add Product',
      'edit_product': 'Edit Product',
      'product_name': 'Product Name',
      'price': 'Price',
      'stock': 'Stock',
      'category': 'Category',
      'barcode': 'Barcode',
      'save': 'Save',
      'cancel': 'Cancel',
      'update': 'Update',
      'delete': 'Delete',
      'search': 'Search',
      'low_stock': 'Low Stock',
      'all_categories': 'All Categories',
      'welcome': 'Welcome',
      'sign_in': 'Sign In',
      'email': 'Email',
      'password': 'Password',
      // Categories
      'cat_baby': 'Baby Products',
      'cat_accessories': 'Accessories',
      'cat_automotive': 'Automotive',
      'cat_cosmetics': 'Cosmetics',
      'cat_stationery': 'Stationery',
      'cat_industrial': 'Industrial',
      'cat_office': 'Office',
      'cat_pets': 'Pet Supplies',
      'cat_digital': 'Digital Products',
      'cat_furniture': 'Furniture',
      'cat_gardening': 'Gardening',
      'cat_toys': 'Toys',
      'cat_books': 'Books',
      'cat_health': 'Health',
      'cat_gaming': 'Gaming',
      'cat_food': 'Food & Drinks',
      'cat_jewelry': 'Jewelry',
      'cat_pharma': 'Pharma',
      'cat_clothing': 'Clothing',
      'cat_electronics': 'Electronics',
      'cat_art': 'Art & Craft',
      'cat_hardware': 'Hardware',
      'cat_sports': 'Sports',
      'cat_kitchen': 'Kitchenware',
      'cat_audio': 'Audio',
      'cat_building': 'Building Materials',
      'cat_tools': 'Tools',
      'cat_appliances': 'Home Appliances',
      'cat_musical': 'Musical Instruments',
      'cat_beauty': 'Beauty & Care',
      'cat_groceries': 'Groceries',
      'cat_services': 'Services',
      'cat_software': 'Software',
      'cat_other': 'Other',
    },
    'so': {
      'dashboard': 'Dashboard-ka',
      'inventory': 'Kaydka',
      'sales': 'Iibka',
      'expenses': 'Kharashyada',
      'settings': 'Settings',
      'logout': 'Ka Bax',
      'add_product': 'Ku dar Alaab',
      'edit_product': 'Beddel Alaabta',
      'product_name': 'Magaca Alaabta',
      'price': 'Qiimaha',
      'stock': 'Kaydka',
      'category': 'Qaybta',
      'barcode': 'Barcode',
      'save': 'Keydi',
      'cancel': 'Ka noqo',
      'update': 'Cusboonaysii',
      'delete': 'Tirtir',
      'search': 'Raadi',
      'low_stock': 'Kaydka hooseeya',
      'all_categories': 'Dhammaan Qaybaha',
      'welcome': 'Ku soo dhawaada',
      'sign_in': 'Soo Gal',
      'email': 'Iimaylka',
      'password': 'Furaha',
      // Categories
      'cat_baby': 'Agabka Carruurta',
      'cat_accessories': 'Agabka Dheeraadka ah',
      'cat_automotive': 'Agabka Gawaarida',
      'cat_cosmetics': 'Agabka Isqurxinta',
      'cat_stationery': 'Agabka Qoraalka',
      'cat_industrial': 'Agabka Warshadaha',
      'cat_office': 'Agabka Xafiiska',
      'cat_pets': 'Agabka Xayawaanka',
      'cat_digital': 'Alaabta Dhijitaalka ah',
      'cat_furniture': 'Alaabta Guriga',
      'cat_gardening': 'Beeraynta',
      'cat_toys': 'Boombalooyinka Carruurta',
      'cat_books': 'Buugaagta',
      'cat_health': 'Caafimaadka',
      'cat_gaming': 'Ciyaaraha & Games',
      'cat_food': 'Cunto & Cabitaan',
      'cat_jewelry': 'Dahabka & Quruxda',
      'cat_pharma': 'Dawooyinka',
      'cat_clothing': 'Dharka',
      'cat_electronics': 'Elektaroonig',
      'cat_art': 'Farshaxanka',
      'cat_hardware': 'Hardware',
      'cat_sports': 'Isboortiga',
      'cat_kitchen': 'Maacuunta Jikada',
      'cat_audio': 'Maqalka & Codka',
      'cat_building': 'Qalabka Dhismaha',
      'cat_tools': 'Qalabka Hawsha',
      'cat_appliances': 'Qalabka Korontada Guriga',
      'cat_musical': 'Qalabka Muusikada',
      'cat_beauty': 'Quruxda & Daryeelka',
      'cat_groceries': 'Raashinka',
      'cat_services': 'Adeegyada',
      'cat_software': 'Software',
      'cat_other': 'Kuwo kale',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]![key] ?? key;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'so'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
