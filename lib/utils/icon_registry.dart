// FILE: lib/utils/icon_registry.dart
import 'package:flutter/material.dart';

class KategoriInfo {
  final String nama;
  final String iconName;
  final int colorValue;
  final String emoji;

  const KategoriInfo({
    required this.nama,
    required this.iconName,
    required this.colorValue,
    required this.emoji,
  });
}

const List<KategoriInfo> kategoriPengeluaran = <KategoriInfo>[
  KategoriInfo(
    nama: 'Makan',
    iconName: 'restaurant',
    colorValue: 0xFFE55934,
    emoji: '🍛',
  ),
  KategoriInfo(
    nama: 'Belanja',
    iconName: 'shopping_bag',
    colorValue: 0xFF8E44AD,
    emoji: '🛍️',
  ),
  KategoriInfo(
    nama: 'Transportasi',
    iconName: 'directions_car',
    colorValue: 0xFF28607C,
    emoji: '🚗',
  ),
  KategoriInfo(
    nama: 'Tagihan',
    iconName: 'receipt_long',
    colorValue: 0xFF16A085,
    emoji: '🧾',
  ),
  KategoriInfo(
    nama: 'Kesehatan',
    iconName: 'medical_services',
    colorValue: 0xFFB84233,
    emoji: '🏥',
  ),
  KategoriInfo(
    nama: 'Anak',
    iconName: 'child_care',
    colorValue: 0xFFD97706,
    emoji: '🧸',
  ),
  KategoriInfo(
    nama: 'Hiburan',
    iconName: 'movie',
    colorValue: 0xFF1E7A4D,
    emoji: '🎬',
  ),
  KategoriInfo(
    nama: 'Lainnya',
    iconName: 'category',
    colorValue: 0xFF5D655E,
    emoji: '📦',
  ),
];

const List<KategoriInfo> kategoriPemasukan = <KategoriInfo>[
  KategoriInfo(
    nama: 'Gaji',
    iconName: 'payments',
    colorValue: 0xFF16794F,
    emoji: '💼',
  ),
  KategoriInfo(
    nama: 'Usaha',
    iconName: 'storefront',
    colorValue: 0xFF0B3D2E,
    emoji: '🏪',
  ),
  KategoriInfo(
    nama: 'Bonus',
    iconName: 'card_giftcard',
    colorValue: 0xFFC9A227,
    emoji: '🎁',
  ),
  KategoriInfo(
    nama: 'Lainnya',
    iconName: 'category',
    colorValue: 0xFF5D655E,
    emoji: '📦',
  ),
];

const Map<String, IconData> _iconMap = <String, IconData>{
  'account_balance_wallet': Icons.account_balance_wallet,
  'wallet': Icons.account_balance_wallet,
  'dompet': Icons.account_balance_wallet,
  'shopping_basket': Icons.shopping_basket,
  'kantong': Icons.shopping_basket,
  'savings': Icons.savings,
  'tabungan': Icons.savings,
  'target': Icons.flag,
  'utang': Icons.request_quote,
  'piutang': Icons.handshake_outlined,
  'keluarga': Icons.family_restroom,
  'family': Icons.family_restroom,
  'restaurant': Icons.restaurant,
  'makan': Icons.restaurant,
  'food': Icons.restaurant,
  'shopping_bag': Icons.shopping_bag,
  'belanja': Icons.shopping_bag,
  'shopping': Icons.shopping_bag,
  'directions_car': Icons.directions_car,
  'transportasi': Icons.directions_car,
  'car': Icons.directions_car,
  'receipt_long': Icons.receipt_long,
  'tagihan': Icons.receipt_long,
  'bill': Icons.receipt_long,
  'medical_services': Icons.medical_services,
  'kesehatan': Icons.medical_services,
  'health': Icons.medical_services,
  'child_care': Icons.child_care,
  'anak': Icons.child_care,
  'movie': Icons.movie,
  'hiburan': Icons.movie,
  'entertainment': Icons.movie,
  'category': Icons.category,
  'lainnya': Icons.category,
  'payments': Icons.payments,
  'gaji': Icons.payments,
  'salary': Icons.payments,
  'storefront': Icons.storefront,
  'usaha': Icons.storefront,
  'business': Icons.storefront,
  'card_giftcard': Icons.card_giftcard,
  'bonus': Icons.card_giftcard,
  'gift': Icons.card_giftcard,
  'savings_goal': Icons.savings,
  'piggy_bank': Icons.savings,
  'credit_card': Icons.credit_card,
  'payment': Icons.payment,
  'money': Icons.attach_money,
  'cash': Icons.payments,
  'home': Icons.home,
  'rumah': Icons.home,
  'school': Icons.school,
  'pendidikan': Icons.school,
  'flight': Icons.flight,
  'liburan': Icons.flight,
  'vacation': Icons.flight,
  'pets': Icons.pets,
  'peliharaan': Icons.pets,
  'phone': Icons.phone_iphone,
  'pulsa': Icons.phone_iphone,
  'wifi': Icons.wifi,
  'internet': Icons.wifi,
  'electric_bolt': Icons.bolt,
  'listrik': Icons.bolt,
  'water_drop': Icons.water_drop,
  'air': Icons.water_drop,
  'gas': Icons.local_fire_department,
  'local_fire_department': Icons.local_fire_department,
  'fitness': Icons.fitness_center,
  'olahraga': Icons.fitness_center,
  'coffee': Icons.local_cafe,
  'ngopi': Icons.local_cafe,
  'bakery': Icons.bakery_dining,
  'cake': Icons.cake,
  'birthday': Icons.cake,
  'grocery': Icons.local_grocery_store,
  'market': Icons.local_grocery_store,
  'park': Icons.park,
  'nature': Icons.park,
  'church': Icons.church,
  'mosque': Icons.mosque,
  'volunteer': Icons.volunteer_activism,
  'donasi': Icons.volunteer_activism,
  'donation': Icons.volunteer_activism,
  'repair': Icons.build,
  'servis': Icons.build,
  'build': Icons.build,
  'tools': Icons.build,
  'work': Icons.work,
  'kerja': Icons.work,
  'briefcase': Icons.work,
  'description': Icons.description,
  'dokumen': Icons.description,
  'document': Icons.description,
  'inventory': Icons.inventory_2,
  'stok': Icons.inventory_2,
  'trending_up': Icons.trending_up,
  'investasi': Icons.trending_up,
  'investment': Icons.trending_up,
  'account_tree': Icons.account_tree,
  'graph': Icons.show_chart,
  'chart': Icons.show_chart,
  'show_chart': Icons.show_chart,
  'insights': Icons.insights,
  'event': Icons.event,
  'kalender': Icons.event,
  'calendar': Icons.event,
  'alarm': Icons.alarm,
  'pengingat': Icons.alarm,
  'reminder': Icons.alarm,
  'lock': Icons.lock,
  'kunci': Icons.lock,
  'security': Icons.security,
  'keamanan': Icons.security,
  'shield': Icons.shield,
  'verified': Icons.verified,
  'check': Icons.check_circle,
  'done': Icons.done,
  'pending': Icons.pending,
  'schedule': Icons.schedule,
  'time': Icons.schedule,
};

IconData iconForName(String name) {
  final key = name.trim().toLowerCase();
  if (key.isEmpty) return Icons.account_balance_wallet;
  return _iconMap[key] ?? Icons.account_balance_wallet;
}

KategoriInfo? kategoriByName(String name) {
  final key = name.trim().toLowerCase();
  if (key.isEmpty) return null;
  for (final KategoriInfo k in kategoriPengeluaran) {
    if (k.nama.toLowerCase() == key) return k;
  }
  for (final KategoriInfo k in kategoriPemasukan) {
    if (k.nama.toLowerCase() == key) return k;
  }
  return null;
}

KategoriInfo? kategoriByNameAndType(
  String name,
  bool isIncome,
) {
  final key = name.trim().toLowerCase();
  if (key.isEmpty) return null;
  final list = isIncome ? kategoriPemasukan : kategoriPengeluaran;
  for (final KategoriInfo k in list) {
    if (k.nama.toLowerCase() == key) return k;
  }
  return kategoriByName(name);
}

KategoriInfo defaultKategoriPengeluaran() => kategoriPengeluaran.last;
KategoriInfo defaultKategoriPemasukan() => kategoriPemasukan.last;
