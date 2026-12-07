import 'package:cremora/core/theme/palette.dart';
import 'package:cremora/core/theme/theme_controller.dart';
import 'package:cremora/data/catalog.dart';
import 'package:cremora/data/models.dart';
import 'package:cremora/state/builder_controller.dart';
import 'package:cremora/state/shop_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BuilderController', () {
    test('base step follows wheel focus and advances on primary', () {
      final b = BuilderController();
      expect(b.step, BuildStep.base);
      b.focus(3);
      expect(b.creation.base, Catalog.bases[3]);
      expect(b.addFocused(), AddResult.advanced);
      expect(b.step, BuildStep.flavours);
    });

    test('scoops cap at three and price adds up', () {
      final b = BuilderController()..goTo(BuildStep.flavours);
      for (var i = 0; i < 3; i++) {
        expect(b.addFocused(), AddResult.added);
      }
      expect(b.addFocused(), AddResult.full);
      expect(b.creation.scoops.length, 3);
      expect(b.creation.price,
          closeTo(Catalog.waffleCone.price + 3 * Catalog.flavours.first.price, 1e-9));
    });

    test('toppings toggle and undo restores previous state', () {
      final b = BuilderController()..goTo(BuildStep.toppings);
      expect(b.addFocused(), AddResult.added);
      expect(b.creation.toppings, [Catalog.toppings.first]);
      expect(b.addFocused(), AddResult.removed);
      expect(b.creation.toppings, isEmpty);
      b.undo();
      expect(b.creation.toppings, [Catalog.toppings.first]);
    });

    test('load puts a signature into the builder', () {
      final b = BuilderController()..load(Catalog.signatures.first);
      expect(b.creation.displayName, 'The Midnight');
      expect(b.step, BuildStep.flavours);
      expect(b.canUndo, isFalse);
    });
  });

  group('ShopController', () {
    test('identical creations merge into one cart line', () {
      final s = ShopController();
      final c = Catalog.signatures[1];
      s.addToCart(c);
      s.addToCart(c, quantity: 2);
      expect(s.cart.length, 1);
      expect(s.cartCount, 3);
      expect(s.total, closeTo(c.price * 3 + ShopController.serviceFee, 1e-9));
    });

    test('placing an order empties the cart and records history', () {
      final s = ShopController()..addToCart(Catalog.signatures[0]);
      final o = s.placeOrder();
      expect(s.cart, isEmpty);
      expect(s.orders.single.id, o.id);
      expect(o.stageAt(o.placedAt), OrderStage.received);
      expect(o.stageAt(o.placedAt.add(const Duration(seconds: 20))), OrderStage.ready);
    });

    test('favourites toggle by recipe, not by instance', () {
      final s = ShopController();
      const a = Creation(base: Catalog.cup, scoops: [Catalog.mint]);
      const b = Creation(base: Catalog.cup, scoops: [Catalog.mint], name: 'Renamed');
      expect(s.toggleFavourite(a), isTrue);
      expect(s.isFavourite(b), isTrue);
      expect(s.toggleFavourite(b), isFalse);
      expect(s.favourites, isEmpty);
    });
  });

  group('ThemeController', () {
    test('accent changes and names presets', () {
      final t = ThemeController(null);
      expect(t.accentName, CremoraPalette.defaultPreset.name);
      t.setAccent(CremoraPalette.presets[2].color);
      expect(t.accentName, 'Raspberry');
      t.setAccent(const Color(0xFF123456));
      expect(t.accentName, 'Custom');
      t.toggleDark();
      expect(t.isDark, isTrue);
      t.reset();
      expect(t.isDark, isFalse);
      expect(t.accent, CremoraPalette.defaultPreset.color);
    });
  });
}
