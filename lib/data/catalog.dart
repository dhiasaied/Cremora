import 'package:flutter/material.dart';

import 'models.dart';

/// The Cremora menu. In production this would come from an API; it is kept
/// in one place so screens never hard-code ingredients.
abstract final class Catalog {
  // ── Bases ────────────────────────────────────────────────────────────────
  static const waffleCone = MenuItem(
    id: 'b_waffle',
    name: 'Waffle cone',
    description: 'Hand-rolled, crisp and buttery',
    price: 3.00,
    category: MenuCategory.base,
    color: Color(0xFFD99A4E),
    shade: Color(0xFFA9662A),
    base: BaseKind.waffleCone,
    tag: 'Classic',
  );
  static const sugarCone = MenuItem(
    id: 'b_sugar',
    name: 'Sugar cone',
    description: 'Light, golden & extra crunchy',
    price: 2.50,
    category: MenuCategory.base,
    color: Color(0xFFE8BD7A),
    shade: Color(0xFFC08A43),
    base: BaseKind.sugarCone,
  );
  static const dippedCone = MenuItem(
    id: 'b_dipped',
    name: 'Choco-dipped cone',
    description: 'Waffle cone dunked in dark chocolate',
    price: 3.50,
    category: MenuCategory.base,
    color: Color(0xFFD99A4E),
    shade: Color(0xFF3B2116),
    base: BaseKind.dippedCone,
    tag: 'Bestseller',
  );
  static const cup = MenuItem(
    id: 'b_cup',
    name: 'Signature cup',
    description: 'Compostable cup in your colour',
    price: 2.00,
    category: MenuCategory.base,
    color: Color(0xFFFFFFFF),
    base: BaseKind.cup,
  );
  static const waffleBowl = MenuItem(
    id: 'b_bowl',
    name: 'Waffle bowl',
    description: 'A fluted bowl you can eat',
    price: 3.75,
    category: MenuCategory.base,
    color: Color(0xFFDCA257),
    shade: Color(0xFFA9662A),
    base: BaseKind.waffleBowl,
  );

  static const bases = [waffleCone, sugarCone, dippedCone, cup, waffleBowl];

  // ── Flavours ─────────────────────────────────────────────────────────────
  static const vanilla = MenuItem(
    id: 'f_vanilla',
    name: 'Vanilla bean',
    description: 'Madagascan pods, slow-churned',
    price: 2.00,
    category: MenuCategory.flavour,
    color: Color(0xFFF7E6BF),
    shade: Color(0xFFDDBE85),
    detail: Color(0xFF3A2A1E),
    pattern: ScoopPattern.specks,
  );
  static const chocolate = MenuItem(
    id: 'f_choc',
    name: 'Dark chocolate',
    description: '70% single-origin cacao',
    price: 2.00,
    category: MenuCategory.flavour,
    color: Color(0xFF6B3A24),
    shade: Color(0xFF3F1F12),
    detail: Color(0xFF2A130A),
    pattern: ScoopPattern.plain,
    tag: 'Bestseller',
  );
  static const caramel = MenuItem(
    id: 'f_caramel',
    name: 'Salted caramel',
    description: 'Burnt sugar & sea salt ribbon',
    price: 2.00,
    category: MenuCategory.flavour,
    color: Color(0xFFE2A048),
    shade: Color(0xFFB36D22),
    detail: Color(0xFF9A5514),
    pattern: ScoopPattern.ripple,
  );
  static const strawberry = MenuItem(
    id: 'f_straw',
    name: 'Strawberry fields',
    description: 'Real berries folded in',
    price: 2.00,
    category: MenuCategory.flavour,
    color: Color(0xFFF59AAE),
    shade: Color(0xFFD9607D),
    detail: Color(0xFFC0284A),
    pattern: ScoopPattern.chunks,
  );
  static const pistachio = MenuItem(
    id: 'f_pista',
    name: 'Sicilian pistachio',
    description: 'Bronte nuts, lightly roasted',
    price: 2.50,
    category: MenuCategory.flavour,
    color: Color(0xFFC3D193),
    shade: Color(0xFF93A85E),
    detail: Color(0xFF5F7A2E),
    pattern: ScoopPattern.chunks,
    tag: 'Premium',
  );
  static const mint = MenuItem(
    id: 'f_mint',
    name: 'Mint chip',
    description: 'Fresh mint & dark shards',
    price: 2.00,
    category: MenuCategory.flavour,
    color: Color(0xFFC4EBD6),
    shade: Color(0xFF8DCDAE),
    detail: Color(0xFF2E1B12),
    pattern: ScoopPattern.chips,
  );
  static const cookies = MenuItem(
    id: 'f_cookie',
    name: 'Cookies & cream',
    description: 'Cocoa biscuits in sweet cream',
    price: 2.25,
    category: MenuCategory.flavour,
    color: Color(0xFFEFEAE2),
    shade: Color(0xFFCFC6B8),
    detail: Color(0xFF231C1A),
    pattern: ScoopPattern.chips,
  );
  static const mango = MenuItem(
    id: 'f_mango',
    name: 'Mango sorbet',
    description: 'Alphonso mango · dairy-free',
    price: 2.00,
    category: MenuCategory.flavour,
    color: Color(0xFFFFBC4A),
    shade: Color(0xFFF08A1C),
    detail: Color(0xFFE06E00),
    pattern: ScoopPattern.plain,
    tag: 'Vegan',
  );
  static const blueberry = MenuItem(
    id: 'f_blue',
    name: 'Blueberry cheesecake',
    description: 'Cream cheese & berry swirl',
    price: 2.50,
    category: MenuCategory.flavour,
    color: Color(0xFFF1E9DA),
    shade: Color(0xFFD2C3AB),
    detail: Color(0xFF6A49B8),
    pattern: ScoopPattern.swirl,
  );
  static const coffee = MenuItem(
    id: 'f_coffee',
    name: 'Espresso',
    description: 'Double shot, cold-infused',
    price: 2.25,
    category: MenuCategory.flavour,
    color: Color(0xFFBE8F68),
    shade: Color(0xFF8D5E3C),
    detail: Color(0xFF4A2D19),
    pattern: ScoopPattern.specks,
  );

  static const flavours = [
    vanilla,
    chocolate,
    caramel,
    strawberry,
    pistachio,
    mint,
    cookies,
    mango,
    blueberry,
    coffee,
  ];

  // ── Toppings ─────────────────────────────────────────────────────────────
  static const sprinkles = MenuItem(
    id: 't_sprinkles',
    name: 'Rainbow sprinkles',
    description: 'A party in every bite',
    price: 0.50,
    category: MenuCategory.topping,
    color: Color(0xFFFF6FA0),
    topping: ToppingKind.sprinkles,
  );
  static const curls = MenuItem(
    id: 't_curls',
    name: 'Chocolate curls',
    description: 'Shaved dark couverture',
    price: 0.75,
    category: MenuCategory.topping,
    color: Color(0xFF4A2616),
    topping: ToppingKind.curls,
  );
  static const caramelSauce = MenuItem(
    id: 't_caramel',
    name: 'Caramel drizzle',
    description: 'Warm, salted & glossy',
    price: 0.75,
    category: MenuCategory.topping,
    color: Color(0xFFCB7D24),
    topping: ToppingKind.caramel,
  );
  static const fudge = MenuItem(
    id: 't_fudge',
    name: 'Hot fudge',
    description: 'Thick chocolate shell',
    price: 0.75,
    category: MenuCategory.topping,
    color: Color(0xFF3A1D10),
    topping: ToppingKind.fudge,
    tag: 'Bestseller',
  );
  static const almonds = MenuItem(
    id: 't_almond',
    name: 'Toasted almonds',
    description: 'Flaked & honey-roasted',
    price: 0.90,
    category: MenuCategory.topping,
    color: Color(0xFFE0B27A),
    topping: ToppingKind.almonds,
  );
  static const whipped = MenuItem(
    id: 't_whip',
    name: 'Whipped cream',
    description: 'Fresh chantilly cloud',
    price: 0.60,
    category: MenuCategory.topping,
    color: Color(0xFFFFFFFF),
    topping: ToppingKind.whipped,
  );
  static const berries = MenuItem(
    id: 't_berries',
    name: 'Fresh berries',
    description: 'Blueberries & raspberries',
    price: 1.20,
    category: MenuCategory.topping,
    color: Color(0xFF3E3C9A),
    topping: ToppingKind.berries,
  );
  static const cherry = MenuItem(
    id: 't_cherry',
    name: 'Cherry on top',
    description: 'The finishing touch',
    price: 0.50,
    category: MenuCategory.topping,
    color: Color(0xFFD4142E),
    topping: ToppingKind.cherry,
  );

  static const toppings = [
    fudge,
    caramelSauce,
    sprinkles,
    curls,
    almonds,
    whipped,
    berries,
    cherry,
  ];

  // ── Signature creations ──────────────────────────────────────────────────
  static const signatures = <Creation>[
    Creation(
      name: 'The Midnight',
      base: dippedCone,
      scoops: [chocolate, cookies],
      toppings: [fudge, cherry],
    ),
    Creation(
      name: 'Golden Hour',
      base: waffleCone,
      scoops: [vanilla, caramel, mango],
      toppings: [caramelSauce, almonds],
    ),
    Creation(
      name: 'Garden Party',
      base: cup,
      scoops: [pistachio, strawberry],
      toppings: [whipped, berries],
    ),
    Creation(
      name: 'Minty Fresh',
      base: sugarCone,
      scoops: [mint, chocolate],
      toppings: [curls, sprinkles],
    ),
    Creation(
      name: 'Berry Cloud',
      base: waffleBowl,
      scoops: [blueberry, strawberry, vanilla],
      toppings: [whipped, berries, cherry],
    ),
  ];

  static List<MenuItem> forCategory(MenuCategory c) => switch (c) {
        MenuCategory.base => bases,
        MenuCategory.flavour => flavours,
        MenuCategory.topping => toppings,
      };

  static Creation get starter => const Creation(base: waffleCone);
}
