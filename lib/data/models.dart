import 'package:flutter/material.dart';

enum MenuCategory { base, flavour, topping }

enum BaseKind { waffleCone, sugarCone, dippedCone, cup, waffleBowl }

enum ScoopPattern { plain, specks, chips, chunks, swirl, ripple }

enum ToppingKind {
  fudge,
  caramel,
  sprinkles,
  curls,
  almonds,
  whipped,
  berries,
  cherry,
}

/// One selectable ingredient on the Cremora menu.
@immutable
class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.color,
    this.shade,
    this.detail,
    this.base,
    this.pattern = ScoopPattern.plain,
    this.topping,
    this.tag,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final MenuCategory category;

  /// Main colour, plus optional darker shade and pattern/detail colour.
  final Color color;
  final Color? shade;
  final Color? detail;

  final BaseKind? base;
  final ScoopPattern pattern;
  final ToppingKind? topping;

  /// Small badge such as "Bestseller" or "Vegan".
  final String? tag;

  @override
  bool operator ==(Object other) => other is MenuItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// A complete ice cream: one base, up to [maxScoops] scoops and toppings.
@immutable
class Creation {
  const Creation({
    required this.base,
    this.scoops = const [],
    this.toppings = const [],
    this.name,
  });

  static const maxScoops = 3;
  static const maxToppings = 4;

  final MenuItem base;
  final List<MenuItem> scoops;
  final List<MenuItem> toppings;
  final String? name;

  double get price =>
      base.price +
      scoops.fold<double>(0, (s, i) => s + i.price) +
      toppings.fold<double>(0, (s, i) => s + i.price);

  bool get isEmpty => scoops.isEmpty && toppings.isEmpty;
  bool get scoopsFull => scoops.length >= maxScoops;
  bool get toppingsFull => toppings.length >= maxToppings;

  String get displayName => name?.trim().isNotEmpty == true
      ? name!.trim()
      : scoops.isEmpty
          ? base.name
          : '${scoops.first.name}${scoops.length > 1 ? ' + ${scoops.length - 1}' : ''}';

  String get summary {
    final parts = <String>[
      base.name,
      ...scoops.map((s) => s.name),
      ...toppings.map((t) => t.name),
    ];
    return parts.join(' · ');
  }

  /// Stable identity used to merge identical cart lines and favourites.
  String get signature =>
      '${base.id}|${scoops.map((s) => s.id).join(',')}|${(toppings.map((t) => t.id).toList()..sort()).join(',')}';

  Creation copyWith({
    MenuItem? base,
    List<MenuItem>? scoops,
    List<MenuItem>? toppings,
    String? name,
  }) =>
      Creation(
        base: base ?? this.base,
        scoops: scoops ?? this.scoops,
        toppings: toppings ?? this.toppings,
        name: name ?? this.name,
      );
}

class CartLine {
  CartLine({required this.id, required this.creation, this.quantity = 1});

  final String id;
  final Creation creation;
  int quantity;

  double get total => creation.price * quantity;
}

enum OrderStage { received, scooping, ready, collected }

class Order {
  Order({
    required this.id,
    required this.lines,
    required this.total,
    required this.placedAt,
    required this.pickupName,
  });

  final String id;
  final List<CartLine> lines;
  final double total;
  final DateTime placedAt;
  final String pickupName;

  int get itemCount => lines.fold(0, (s, l) => s + l.quantity);

  /// Simulated kitchen progress based on elapsed time.
  OrderStage stageAt(DateTime now) {
    final s = now.difference(placedAt).inSeconds;
    if (s < 6) return OrderStage.received;
    if (s < 16) return OrderStage.scooping;
    if (s < 60 * 30) return OrderStage.ready;
    return OrderStage.collected;
  }
}

String money(double v) => '\$${v.toStringAsFixed(2)}';
