import 'package:flutter/material.dart';

class AppLanguage {
  static String currentLang = 'ps';

  static final Map<String, String> languageNames = {
    'ps': 'پښتو (Pashto)',
    'fa': 'دری / فارسی (Persian)',
    'en': 'English',
    'ar': 'العربية (Arabic)',
    'ur': 'اردو (Urdu)',
    'tr': 'Türkçe (Turkish)',
    'de': 'Deutsch (German)',
    'fr': 'Français (French)',
    'es': 'Español (Spanish)',
    'zh': '中文 (Chinese)',
  };

  static final Map<String, Map<String, String>> _translations = {
    'ps': {
      'home': 'کور',
      'groups': 'ګروپونه',
      'business': 'کاروبار',
      'profile': 'پروفایل',
      'login_title': 'خپل حساب ته ننوځئ',
      'signup_title': 'د One World نوی حساب جوړ کړئ',
      'full_name': 'بشپړ نوم',
      'email': 'ایمیل',
      'phone': 'ټلیفون نمبر',
      'password': 'پاسورډ',
      'login_btn': 'ننوتل',
      'signup_btn': 'حساب جوړول',
      'no_account': 'حساب نه لرئ؟ نوی حساب جوړ کړئ',
      'have_account': 'مخکې حساب لرئ؟ دلته ننوځئ',
      'post_hint': 'په ذهن کې مو څه دي؟ دلته یې ولیکئ...',
      'post_btn': 'پوسټ کول',
      'photo': 'انځور',
      'like': 'خوښول',
      'comment': 'نظرونه',
      'share': 'شریکول',
      'popular_groups': 'مشهور ګروپونه',
      'new_group': 'نوی ګروپ',
      'join': 'ګډون کول',
      'joined': 'غړی یاست',
      'market_title': 'کاروبار او بازار',
      'new_ad': 'نوی اعلان',
      'logout': 'له حساب څخه وتل',
      'select_lang': 'ژبه انتخاب کړئ',
      'edit_profile': 'د پروفایل معلومات سمول',
      'my_ads': 'زما کاروباري اعلانونه',
      'settings': 'تنظیمات او امنیت',
      'posts_count': 'پوسټونه',
      'friends_count': 'ملګري',
      'members': 'غړي',
      'you_user': 'تاسو (کاروونکی)',
      'just_now': 'همدا اوس',
    },
    'en': {
      'home': 'Home',
      'groups': 'Groups',
      'business': 'Business',
      'profile': 'Profile',
      'login_title': 'Sign in to your account',
      'signup_title': 'Create a new One World account',
      'full_name': 'Full Name',
      'email': 'Email',
      'phone': 'Phone Number',
      'password': 'Password',
      'login_btn': 'Login',
      'signup_btn': 'Sign Up',
      'no_account': "Don't have an account? Sign Up",
      'have_account': 'Already have an account? Login',
      'post_hint': "What's on your mind? Write here...",
      'post_btn': 'Post',
      'photo': 'Photo',
      'like': 'Like',
      'comment': 'Comments',
      'share': 'Share',
      'popular_groups': 'Popular Groups',
      'new_group': 'New Group',
      'join': 'Join',
      'joined': 'Joined',
      'market_title': 'Business & Market',
      'new_ad': 'New Ad',
      'logout': 'Log Out',
      'select_lang': 'Select Language',
      'edit_profile': 'Edit Profile Info',
      'my_ads': 'My Business Ads',
      'settings': 'Settings & Security',
      'posts_count': 'Posts',
      'friends_count': 'Friends',
      'members': 'Members',
      'you_user': 'You (User)',
      'just_now': 'Just now',
    },
  };

  static String t(String key) {
    return _translations[currentLang]?[key] ??
        _translations['en']?[key] ??
        key;
  }

  static TextDirection get textDirection {
    if (currentLang == 'ps' ||
        currentLang == 'fa' ||
        currentLang == 'ar' ||
        currentLang == 'ur') {
      return TextDirection.rtl;
    }
    return TextDirection.ltr;
  }
}    'en': {
      'home': 'Home',
      'groups': 'Groups',
      'business': 'Business',
      'profile': 'Profile',
      'login_title': 'Sign in to your account',
      'signup_title': 'Create a new One World account',
      'full_name': 'Full Name',
      'email': 'Email',
      'phone': 'Phone Number',
      'password': 'Password',
      'login_btn': 'Login',
      'signup_btn': 'Sign Up',
      'no_account': "Don't have an account? Sign Up",
      'have_account': 'Already have an account? Login',
      'post_hint': "What's on your mind? Write here...",
      'post_btn': 'Post',
      'photo': 'Photo',
      'like': 'Like',
      'comment': 'Comments',
      'share': 'Share',
      'popular_groups': 'Popular Groups',
      'new_group': 'New Group',
      'join': 'Join',
      'joined': 'Joined',
      'market_title': 'Business & Market',
      'new_ad': 'New Ad',
      'logout': 'Log Out',
      'select_lang': 'Select Language',
      'edit_profile': 'Edit Profile Info',
      'my_ads': 'My Business Ads',
      'settings': 'Settings & Security',
      'posts_count': 'Posts',
      'friends_count': 'Friends',
      'members': 'Members',
      'you_user': 'You (User)',
      'just_now': 'Just now',
    },
  };

  static String t(String key) {
    return _translations[currentLang]?[key] ??
        _translations['en']?[key] ??
        key;
  }

  static TextDirection get textDirection {
    if (currentLang == 'ps' ||
        currentLang == 'fa' ||
        currentLang == 'ar' ||
        currentLang == 'ur') {
      return TextDirection.rtl;
    }
    return TextDirection.ltr;
  }
}
    'en': {
      'home': 'Home',
      'groups': 'Groups',
      'business': 'Business',
      'profile': 'Profile',
      'login_title': 'Sign in to your account',
      'signup_title': 'Create a new One World account',
      'full_name': 'Full Name',
      'email': 'Email',
      'phone': 'Phone Number',
      'password': 'Password',
      'login_btn': 'Login',
      'signup_btn': 'Sign Up',
      'no_account': "Don't have an account? Sign Up",
      'have_account': 'Already have an account? Login',
      'post_hint': "What's on your mind? Write here...",
      'post_btn': 'Post',
      'photo': 'Photo',
      'like': 'Like',
      'comment': 'Comments',
      'share': 'Share',
      'popular_groups': 'Popular Groups',
      'new_group': 'New Group',
      'join': 'Join',
      'joined': 'Joined',
      'market_title': 'Business & Market',
      'new_ad': 'New Ad',
      'logout': 'Log Out',
      'select_lang': 'Select Language',
      'edit_profile': 'Edit Profile Info',
      'my_ads': 'My Business Ads',
      'settings': 'Settings & Security',
      'posts_count': 'Posts',
      'friends_count': 'Friends',
      'members': 'Members',
      'you_user': 'You (User)',
      'just_now': 'Just now',
    },
  };

  static String t(String key) {
    return _translations[currentLang]?[key] ??
        _translations['en']?[key] ??
        key;
  }

  static TextDirection get textDirection {
    if (currentLang == 'ps' ||
        currentLang == 'fa' ||
        currentLang == 'ar' ||
        currentLang == 'ur') {
      return TextDirection.rtl;
    }
    return TextDirection.ltr;
  }
}
    'en': {
      'home': 'Home',
      'groups': 'Groups',
      'business': 'Business',
      'profile': 'Profile',
      'login_title': 'Sign in to your account',
      'signup_title': 'Create a new One World account',
      'full_name': 'Full Name',
      'email': 'Email',
      'phone': 'Phone Number',
      'password': 'Password',
      'login_btn': 'Login',
      'signup_btn': 'Sign Up',
      'no_account': "Don't have an account? Sign Up",
      'have_account': 'Already have an account? Login',
      'post_hint': "What's on your mind? Write here...",
      'post_btn': 'Post',
      'photo': 'Photo',
      'like': 'Like',
      'comment': 'Comments',
      'share': 'Share',
      'popular_groups': 'Popular Groups',
      'new_group': 'New Group',
      'join': 'Join',
      'joined': 'Joined',
      'market_title': 'Business & Market',
      'new_ad': 'New Ad',
      'logout': 'Log Out',
      'select_lang': 'Select Language',
      'edit_profile': 'Edit Profile Info',
      'my_ads': 'My Business Ads',
      'settings': 'Settings & Security',
      'posts_count': 'Posts',
      'friends_count': 'Friends',
      'members': 'Members',
      'you_user': 'You (User)',
      'just_now': 'Just now',
    },
  };

  static String t(String key) {
    return _translations[currentLang]?[key] ??
        _translations['en']?[key] ??
        key;
  }

  static TextDirection get textDirection {
    if (currentLang == 'ps' ||
        currentLang == 'fa' ||
        currentLang == 'ar' ||
        currentLang == 'ur') {
      return TextDirection.rtl;
    }
    return TextDirection.ltr;
  }
}

