// lib/services/categorizer.dart
// ─────────────────────────────────────────────────────────────────────────────
// Rule-based categorizer — same keyword logic as the Python version.
// Checks description (case-insensitive) against keyword lists.
// ─────────────────────────────────────────────────────────────────────────────

class Categorizer {
  // Map of category → list of keywords
  static const Map<String, List<String>> _keywords = {
    '🍔 Food': [
      'swiggy', 'zomato', 'dunzo', 'dominos', 'pizza', 'burger', 'kfc',
      'mcdonald', 'mcdonalds', 'subway', 'burger king', 'food court',
      'foodcourt', 'restaurant', 'cafe', 'coffee', 'starbucks', 'chai',
      'chaiwala', 'tea', 'juice', 'lassi', 'smoothie', 'ccd', 'barista',
      'lunch', 'dinner', 'breakfast', 'snack', 'brunch', 'meal',
      'canteen', 'mess', 'dhaba', 'hotel', 'tiffin', 'parcel', 'takeaway',
      'biryani', 'thali', 'dosa', 'idli', 'chaat', 'noodles', 'pasta',
      'rolls', 'wrap', 'sandwich', 'bakery', 'ice cream', 'dessert',
      'sweet', 'mithai', 'chocolate', 'biscuit', 'chips',
    ],
    '🚗 Travel': [
      'uber', 'ola', 'rapido', 'meru', 'taxi', 'cab', 'auto',
      'bus', 'metro', 'train', 'local', 'bmtc', 'ksrtc', 'best bus',
      'fuel', 'petrol', 'diesel', 'cng',
      'irctc', 'flight', 'airways', 'indigo', 'spicejet', 'air india',
      'vistara', 'akasa', 'airport',
      'makemytrip', 'goibibo', 'yatra', 'redbus', 'abhibus',
      'toll', 'parking', 'ferry', 'bike rental',
    ],
    '🛒 Shopping': [
      'amazon', 'flipkart', 'myntra', 'ajio', 'meesho', 'nykaa',
      'snapdeal', 'shopsy', 'tata cliq', 'jiomart',
      'reliance', 'd-mart', 'dmart', 'mall', 'store', 'market',
      'bazaar', 'big bazaar', 'lifestyle', 'westside', 'max fashion',
      'shopping', 'clothes', 'clothing', 'shoes', 'shirt', 'jeans',
      'dress', 'kurti', 'saree', 'watch', 'bag', 'wallet',
      'jewellery', 'accessories', 'sunglasses', 'perfume', 'cosmetics',
    ],
    '🎬 Entertainment': [
      'netflix', 'amazon prime', 'hotstar', 'disney', 'sony liv',
      'zee5', 'jio cinema', 'apple tv', 'mubi', 'alt balaji',
      'spotify', 'gaana', 'wynk', 'jiosaavn', 'apple music',
      'movie', 'cinema', 'pvr', 'inox', 'cinepolis', 'ticket',
      'concert', 'show', 'event', 'stand-up', 'comedy',
      'game', 'gaming', 'ps5', 'xbox', 'steam', 'playstation',
      'nintendo', 'pubg', 'bgmi', 'kindle', 'audible',
    ],
    '💊 Health': [
      'pharmacy', 'chemist', 'medicine', 'medplus', 'apollo pharmacy',
      'netmeds', '1mg', 'pharmeasy', 'healthkart',
      'doctor', 'hospital', 'clinic', 'consultation', 'diagnostic',
      'lab', 'blood test', 'scan', 'xray', 'x-ray', 'ecg',
      'gym', 'fitness', 'cult fit', 'cultfit', 'crossfit',
      'yoga', 'zumba', 'pilates', 'meditation',
      'vitamin', 'supplement', 'protein', 'whey', 'ayurveda',
    ],
    '🏠 Bills': [
      'electricity', 'water', 'gas', 'lpg', 'cylinder', 'indane',
      'hp gas', 'bharat gas',
      'internet', 'wifi', 'broadband', 'airtel', 'jio', 'bsnl',
      'vodafone', 'phone', 'mobile', 'recharge', 'postpaid',
      'rent', 'maintenance', 'society', 'housing',
      'bill', 'insurance', 'emi', 'loan', 'tax', 'premium',
    ],
    '🥦 Groceries': [
      'bigbasket', 'blinkit', 'zepto', 'grofers', 'instamart',
      'milkbasket', 'jiomart',
      'grocery', 'supermarket', 'vegetables', 'fruits', 'sabzi', 'mandi',
      'milk', 'curd', 'paneer', 'butter', 'ghee', 'eggs',
      'rice', 'dal', 'atta', 'flour', 'maida',
      'oil', 'sugar', 'salt', 'masala', 'spices', 'bread', 'oats',
    ],
    '📚 Education': [
      'udemy', 'coursera', 'edx', 'skillshare', 'unacademy',
      'byju', 'vedantu', 'toppr', 'khan academy',
      'book', 'textbook', 'notebook', 'stationery',
      'course', 'class', 'tuition', 'coaching', 'school', 'college',
      'fees', 'admission', 'exam', 'certificate', 'workshop', 'seminar',
      'training', 'bootcamp',
    ],
  };

  static const String defaultCategory = '📦 Others';

  /// Returns the matching category for a description string.
  /// Falls back to '📦 Others' if no keyword matches.
  static String categorize(String description) {
    final lower = description.toLowerCase();
    for (final entry in _keywords.entries) {
      for (final keyword in entry.value) {
        if (lower.contains(keyword)) {
          return entry.key;
        }
      }
    }
    return defaultCategory;
  }

  /// All defined categories (for filters, etc.)
  static List<String> get allCategories =>
      [..._keywords.keys, defaultCategory];
}
