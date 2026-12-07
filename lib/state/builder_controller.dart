import 'package:flutter/foundation.dart';

import '../data/catalog.dart';
import '../data/models.dart';

enum BuildStep { base, flavours, toppings, finish }

extension BuildStepX on BuildStep {
  String get label => switch (this) {
        BuildStep.base => 'Base',
        BuildStep.flavours => 'Flavours',
        BuildStep.toppings => 'Toppings',
        BuildStep.finish => 'Finish',
      };

  MenuCategory? get category => switch (this) {
        BuildStep.base => MenuCategory.base,
        BuildStep.flavours => MenuCategory.flavour,
        BuildStep.toppings => MenuCategory.topping,
        BuildStep.finish => null,
      };
}

/// Result of trying to add the focused item, so the UI can give feedback.
enum AddResult { added, removed, full, advanced }

/// Drives the "build your ice cream" flow: the current step, which wheel item
/// is in focus, and the creation being assembled. Keeps an undo history.
class BuilderController extends ChangeNotifier {
  BuilderController() : _creation = Catalog.starter;

  Creation _creation;
  BuildStep _step = BuildStep.base;
  final Map<BuildStep, int> _focus = {
    BuildStep.base: 0,
    BuildStep.flavours: 0,
    BuildStep.toppings: 0,
  };
  final List<Creation> _history = [];

  Creation get creation => _creation;
  BuildStep get step => _step;
  bool get canUndo => _history.isNotEmpty;

  List<MenuItem> get items {
    final c = _step.category;
    return c == null ? const [] : Catalog.forCategory(c);
  }

  int get focusIndex => _focus[_step] ?? 0;

  MenuItem? get focused => items.isEmpty ? null : items[focusIndex];

  bool isSelected(MenuItem item) => switch (item.category) {
        MenuCategory.base => _creation.base == item,
        MenuCategory.flavour => _creation.scoops.contains(item),
        MenuCategory.topping => _creation.toppings.contains(item),
      };

  int scoopCount(MenuItem item) =>
      _creation.scoops.where((s) => s == item).length;

  void goTo(BuildStep step) {
    if (step == _step) return;
    _step = step;
    if (step == BuildStep.base) {
      _focus[step] = Catalog.bases.indexOf(_creation.base);
    }
    notifyListeners();
  }

  void next() {
    if (_step.index < BuildStep.values.length - 1) {
      goTo(BuildStep.values[_step.index + 1]);
    }
  }

  void back() {
    if (_step.index > 0) goTo(BuildStep.values[_step.index - 1]);
  }

  /// Called by the wheel. On the base step the base follows focus live,
  /// matching the "spin to choose your cone" interaction.
  void focus(int index) {
    if (items.isEmpty) return;
    final i = index.clamp(0, items.length - 1);
    if (_focus[_step] == i) return;
    _focus[_step] = i;
    if (_step == BuildStep.base && _creation.base != items[i]) {
      _commit(_creation.copyWith(base: items[i]), record: false);
    } else {
      notifyListeners();
    }
  }

  /// The primary "+" action for the focused item.
  AddResult addFocused() {
    final item = focused;
    if (item == null) return AddResult.full;
    switch (item.category) {
      case MenuCategory.base:
        next();
        return AddResult.advanced;
      case MenuCategory.flavour:
        if (_creation.scoopsFull) return AddResult.full;
        _commit(_creation.copyWith(scoops: [..._creation.scoops, item]));
        return AddResult.added;
      case MenuCategory.topping:
        if (_creation.toppings.contains(item)) {
          _commit(_creation.copyWith(
            toppings: _creation.toppings.where((t) => t != item).toList(),
          ));
          return AddResult.removed;
        }
        if (_creation.toppingsFull) return AddResult.full;
        _commit(_creation.copyWith(toppings: [..._creation.toppings, item]));
        return AddResult.added;
    }
  }

  void removeScoopAt(int index) {
    final s = [..._creation.scoops]..removeAt(index);
    _commit(_creation.copyWith(scoops: s));
  }

  void removeTopping(MenuItem t) => _commit(_creation.copyWith(
      toppings: _creation.toppings.where((x) => x != t).toList()));

  void rename(String name) {
    _creation = _creation.copyWith(name: name);
    notifyListeners();
  }

  void undo() {
    if (_history.isEmpty) return;
    _creation = _history.removeLast();
    notifyListeners();
  }

  /// Start over with an empty creation on the same base.
  void clear() {
    if (_creation.isEmpty) return;
    _commit(Creation(base: _creation.base));
  }

  /// Load a signature/favourite creation for remixing.
  void load(Creation c, {BuildStep step = BuildStep.flavours}) {
    _history.clear();
    _creation = c;
    _focus[BuildStep.base] = Catalog.bases.indexOf(c.base);
    _step = step;
    notifyListeners();
  }

  void reset() {
    _history.clear();
    _creation = Catalog.starter;
    _step = BuildStep.base;
    _focus.updateAll((key, value) => 0);
    notifyListeners();
  }

  void _commit(Creation next, {bool record = true}) {
    if (record) {
      _history.add(_creation);
      if (_history.length > 40) _history.removeAt(0);
    }
    _creation = next;
    notifyListeners();
  }
}
