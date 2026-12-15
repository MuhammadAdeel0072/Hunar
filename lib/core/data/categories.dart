/// Service categories are live, administrator-managed data
/// (Firestore `categories`, SRS FR-CAT-001..004): professionals select
/// from the live list, never from hardcoded trades, and only physical
/// services may be offered (FR-CAT-005).
///
/// There is therefore NO bundled/static category catalogue: the old
/// hardcoded list was not SRS-approved static config (it even included
/// the non-physical "Tutor") and silently substituted for an empty or
/// unreachable live list. When no live categories exist, callers must
/// show an empty/error state with retry — never invented categories.
class Category {
  const Category(this.name, this.asset);
  final String name, asset;
}
