import 'dart:typed_data';

import '../../core/utils/random_hex.dart';
import 'password_category.dart';
import 'password_vault.dart';

class PasswordEntry {
  const PasswordEntry({
    required this.id,
    required this.title,
    required this.username,
    required this.password,
    required this.website,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.icon,
    this.category,
    this.favorite = false,
    this.copyCount = 0,
    this.lastUsedAt,
    this.deletedAt,
    this.vault = PasswordVault.personal,
  });

  factory PasswordEntry.create({
    required String title,
    required String username,
    required String password,
    required String website,
    required String notes,
    Uint8List? icon,
    PasswordCategory? category,
  }) {
    final now = DateTime.now();
    return PasswordEntry(
      id: randomHex(16),
      title: title,
      username: username,
      password: password,
      website: website,
      notes: notes,
      createdAt: now,
      updatedAt: now,
      icon: icon,
      category: category,
    );
  }

  factory PasswordEntry.fromJson(Map<String, dynamic> json) {
    return PasswordEntry(
      id: json['id'] as String,
      title: json['title'] as String,
      username: json['username'] as String? ?? '',
      password: json['password'] as String,
      website: json['website'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  final String id;
  final String title;
  final String username;
  final String password;
  final String website;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Uint8List? icon;
  final PasswordCategory? category;
  final bool favorite;
  final int copyCount;
  final DateTime? lastUsedAt;
  final DateTime? deletedAt;
  final PasswordVault vault;

  PasswordEntry copyWith({
    String? title,
    String? username,
    String? password,
    String? website,
    String? notes,
    Uint8List? icon,
    bool clearIcon = false,
    PasswordCategory? category,
    bool clearCategory = false,
  }) {
    return PasswordEntry(
      id: id,
      title: title ?? this.title,
      username: username ?? this.username,
      password: password ?? this.password,
      website: website ?? this.website,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      icon: clearIcon ? null : icon ?? this.icon,
      category: clearCategory ? null : category ?? this.category,
      favorite: favorite,
      copyCount: copyCount,
      lastUsedAt: lastUsedAt,
      deletedAt: deletedAt,
      vault: vault,
    );
  }
}
