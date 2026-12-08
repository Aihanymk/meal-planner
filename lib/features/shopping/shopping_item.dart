class ShoppingItem {
  const ShoppingItem({required this.name, required this.uses});

  final String name;
  final List<String> uses;

  String get key => keyOf(name);

  static String keyOf(String name) => name.trim().toLowerCase();
}
