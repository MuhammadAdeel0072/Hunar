/// Initial categories (SRS Appendix A). The live list comes from Firestore `categories`
/// (admin editable, SRS FR-CAT-02). This is the offline/first-run fallback.
class Category {
  const Category(this.name, this.asset);
  final String name, asset;
}

const fallbackCategories = [
  Category('Electrician', 'assets/images/cat_electrician.png'),
  Category('Plumber', 'assets/images/cat_plumber.png'),
  Category('AC Repair', 'assets/images/cat_acrepair.png'),
  Category('Mechanic', 'assets/images/cat_mechanic.png'),
  Category('Painter', 'assets/images/cat_painter.png'),
  Category('Carpenter', 'assets/images/cat_carpenter.png'),
  Category('Cleaning', 'assets/images/cat_cleaning.png'),
  Category('Tutor', 'assets/images/cat_tutor.png'),
  Category('Tailor', 'assets/images/cat_tailor.png'),
  Category('Cook', 'assets/images/cat_cook.png'),
  Category('Gardener', 'assets/images/cat_gardener.png'),
  Category('More', 'assets/images/cat_more.png'),
];
