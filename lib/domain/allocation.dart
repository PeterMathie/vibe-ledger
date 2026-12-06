// Pure Dart presentation contracts; not a second financial calculation engine.
enum Allocation { living, fun, saving }

extension AllocationLabel on Allocation {
  String get label => switch (this) {
    Allocation.living => 'Living',
    Allocation.fun => 'Fun',
    Allocation.saving => 'Saving',
  };
}

class AllocationSummary {
  const AllocationSummary(this.allocation, this.targetMinor, this.actualMinor);
  final Allocation allocation;
  final int targetMinor;
  final int actualMinor;
}

class CategorySummary {
  const CategorySummary(this.name, this.allocation, this.amountMinor);
  final String name;
  final Allocation allocation;
  final int amountMinor;
}
