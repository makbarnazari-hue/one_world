import 'package:flutter/material.dart';

class AppLanguage {
  static String currentLang = 'ps'; // اصلي ژبه: پښتو

  static final Map<String, String> languageNames = {
    'ps': 'پښتو (Pashto)',
    'fa': 'دری / فارسی (Persian)',
    'en': 'English (انګلیسي)',
    'ar': 'العربية (عربي)',
    'ur': 'اردو (Urdu)',
    'tr': 'Türkçe (ترکي)',
    'de': 'Deutsch (الماني)',
    'fr': 'Français (فرانسوي)',
    'es': 'Español (هسپانوي)',
    'zh': '中文 (چینایي)',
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
    },
    'fa': {
      'home': 'خانه',
      'groups': 'گروپ‌ها',
      'business': 'تجارت',
      'profile': 'پروفایل',
      'login_title': 'وارد حساب خود شوید',
      'signup_title': 'ساخت حساب جدید One World',
      'full_name': 'نام کامل',
      'email': 'ایمیل',
      'phone': 'شماره تماس',
      'password': 'رمز عبور',
      'login_btn': 'ورود',
      'signup_btn': 'ثبت نام',
      'no_account': 'حساب ندارید؟ ثبت نام کنید',
      'have_account': 'قبلاً ثبت نام کرده‌اید؟ وارد شوید',
      'post_hint': 'چه در ذهن دارید؟ اینجا بنویسید...',
      'post_btn': 'پست کردن',
      'photo': 'تصویر',
      'like': 'پسندیدن',
      'comment': 'نظرات',
      'share': 'اشتراک‌گذاری',
      'popular_groups': 'گروپ‌های مشهور',
      'new_group': 'گروپ جدید',
      'join': 'عضویت',
      'joined': 'عضو هستید',
      'market_title': 'تجارت و بازار',
      'new_ad': 'آگهی جدید',
      'logout': 'خروج از حساب',
      'select_lang': 'انتخاب زبان',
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
    },
    'ar': {
      'home': 'الرئيسية',
      'groups': 'المجموعات',
      'business': 'الأعمال',
      'profile': 'الملف الشخصي',
      'login_title': 'تسجيل الدخول إلى حسابك',
      'signup_title': 'إنشاء حساب One World جديد',
      'full_name': 'الاسم الكامل',
      'email': 'البريد الإلكتروني',
      'phone': 'رقم الهاتف',
      'password': 'كلمة المرور',
      'login_btn': 'دخول',
      'signup_btn': 'تسجيل',
      'no_account': 'ليس لديك حساب؟ أنشئ حساباً جديداً',
      'have_account': 'لديك حساب بالفعل؟ تسجيل الدخول',
      'post_hint': 'بماذا تفكر؟ اكتب هنا...',
      'post_btn': 'نشر',
      'photo': 'صورة',
      'like': 'إعجاب',
      'comment': 'تعليقات',
      'share': 'مشاركة',
      'popular_groups': 'مجموعات مشهورة',
      'new_group': 'مجموعة جديدة',
      'join': 'انضمام',
      'joined': 'منضم',
      'market_title': 'الأعمال والسوق',
      'new_ad': 'إعلان جديد',
      'logout': 'تسجيل الخروج',
      'select_lang': 'اختر اللغة',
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
