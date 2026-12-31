import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguage {
  static String currentLang = 'ps';
  static final ValueNotifier<String> langNotifier = ValueNotifier<String>('ps');

  static Future<void> loadSavedLang() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('app_lang') ?? 'ps';
    currentLang = saved;
    langNotifier.value = saved;
  }

  static Future<void> changeLang(String code) async {
    currentLang = code;
    langNotifier.value = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_lang', code);
  }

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
      'home': 'کور', 'groups': 'ګروپونه', 'business': 'کاروبار', 'profile': 'پروفایل',
      'post_hint': 'په ذهن کې مو څه دي؟ دلته یې ولیکئ...', 'post_btn': 'پوسټ کول',
      'photo': 'انځور', 'like': 'خوښول', 'msg_call': 'میسج او کال',
      'write_msg': 'پیغام ولیکئ...', 'voice_call': 'غږیز کال روان دی...',
      'f_normal': 'نورمال', 'f_bw': 'تور او سپین', 'f_bright': 'روښانه',
    },
    'fa': {
      'home': 'خانه', 'groups': 'گروه‌ها', 'business': 'تجارت', 'profile': 'پروفایل',
      'post_hint': 'چه در ذهن دارید؟ اینجا بنویسید...', 'post_btn': 'پست کردن',
      'photo': 'عکس', 'like': 'پسندیدن', 'msg_call': 'پیام و تماس',
      'write_msg': 'پیام بنویسید...', 'voice_call': 'تماس صوتی در جریان است...',
      'f_normal': 'عادی', 'f_bw': 'سیاه و سفید', 'f_bright': 'روشن',
    },
    'en': {
      'home': 'Home', 'groups': 'Groups', 'business': 'Business', 'profile': 'Profile',
      'post_hint': "What's on your mind? Write here...", 'post_btn': 'Post',
      'photo': 'Photo', 'like': 'Like', 'msg_call': 'Message & Call',
      'write_msg': 'Write a message...', 'voice_call': 'Voice call in progress...',
      'f_normal': 'Normal', 'f_bw': 'B&W', 'f_bright': 'Bright',
    },
    'ar': {
      'home': 'الرئيسية', 'groups': 'المجموعات', 'business': 'الأعمال', 'profile': 'الملف الشخصي',
      'post_hint': 'بماذا تفكر؟ اكتب هنا...', 'post_btn': 'نشر',
      'photo': 'صورة', 'like': 'إعجاب', 'msg_call': 'رسالة ومكالمة',
      'write_msg': 'اكتب رسالة...', 'voice_call': 'مكالمة صوتية جارية...',
      'f_normal': 'عادي', 'f_bw': 'أبيض وأسود', 'f_bright': 'ساطع',
    },
    'ur': {
      'home': 'ہوم', 'groups': 'گروپس', 'business': 'کاروبار', 'profile': 'پروفائل',
      'post_hint': 'آپ کے ذہن میں کیا ہے؟ یہاں لکھیں...', 'post_btn': 'پوسٹ کریں',
      'photo': 'تصویر', 'like': 'پسند', 'msg_call': 'میسج اور کال',
      'write_msg': 'پیغام لکھیں...', 'voice_call': 'وائس کال جاری ہے...',
      'f_normal': 'نارمل', 'f_bw': 'بلیک اینڈ وائٹ', 'f_bright': 'روشن',
    },
    'tr': {
      'home': 'Ana Sayfa', 'groups': 'Gruplar', 'business': 'İş', 'profile': 'Profil',
      'post_hint': 'Aklınızda ne var? Buraya yazın...', 'post_btn': 'Paylaş',
      'photo': 'Fotoğraf', 'like': 'Beğen', 'msg_call': 'Mesaj ve Arama',
      'write_msg': 'Mesaj yazın...', 'voice_call': 'Sesli arama devam ediyor...',
      'f_normal': 'Normal', 'f_bw': 'Siyah Beyaz', 'f_bright': 'Parlak',
    },
    'de': {
      'home': 'Startseite', 'groups': 'Gruppen', 'business': 'Geschäft', 'profile': 'Profil',
      'post_hint': 'Was denkst du gerade? Schreib hier...', 'post_btn': 'Posten',
      'photo': 'Foto', 'like': 'Gefällt mir', 'msg_call': 'Nachricht & Anruf',
      'write_msg': 'Nachricht schreiben...', 'voice_call': 'Sprachanruf läuft...',
      'f_normal': 'Normal', 'f_bw': 'Schwarzweiß', 'f_bright': 'Hell',
    },
    'fr': {
      'home': 'Accueil', 'groups': 'Groupes', 'business': 'Affaires', 'profile': 'Profil',
      'post_hint': 'À quoi pensez-vous ? Écrivez ici...', 'post_btn': 'Publier',
      'photo': 'Photo', 'like': "J'aime", 'msg_call': 'Message et Appel',
      'write_msg': 'Écrire un message...', 'voice_call': 'Appel vocal en cours...',
      'f_normal': 'Normal', 'f_bw': 'Noir et Blanc', 'f_bright': 'Lumineux',
    },
    'es': {
      'home': 'Inicio', 'groups': 'Grupos', 'business': 'Negocios', 'profile': 'Perfil',
      'post_hint': '¿Qué estás pensando? Escribe aquí...', 'post_btn': 'Publicar',
      'photo': 'Foto', 'like': 'Me gusta', 'msg_call': 'Mensaje y Llamada',
      'write_msg': 'Escribe un mensaje...', 'voice_call': 'Llamada de voz en curso...',
      'f_normal': 'Normal', 'f_bw': 'Blanco y Negro', 'f_bright': 'Brillante',
    },
    'zh': {
      'home': '首页', 'groups': '群组', 'business': '商业', 'profile': '个人资料',
      'post_hint': '你在想什么？写在这里...', 'post_btn': '发布',
      'photo': '照片', 'like': '点赞', 'msg_call': '消息与通话',
      'write_msg': '输入消息...', 'voice_call': '语音通话中...',
      'f_normal': '正常', 'f_bw': '黑白', 'f_bright': '明亮',
    },
  };

  static String t(String key) {
    return _translations[currentLang]?[key] ?? _translations['en']?[key] ?? key;
  }

  static TextDirection get textDirection {
    if (currentLang == 'ps' || currentLang == 'fa' || currentLang == 'ar' || currentLang == 'ur') {
      return TextDirection.rtl;
    }
    return TextDirection.ltr;
  }
}
