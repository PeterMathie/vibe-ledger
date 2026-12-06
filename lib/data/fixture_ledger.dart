import '../domain/allocation.dart';

// Entirely synthetic, static November design specimen. No Monzo or real records.
// Financial calculations and persistence are intentionally outside this preview.
abstract interface class LedgerPreviewRepository {
  List<AllocationSummary> get allocations;
  List<CategorySummary> get categories;
  List<int> get weekSpendingMinor;
}

class FixtureLedger implements LedgerPreviewRepository {
  const FixtureLedger();
  @override
  List<AllocationSummary> get allocations => const [
    AllocationSummary(Allocation.living, 150000, 124500),
    AllocationSummary(Allocation.fun, 60000, 87000),
    AllocationSummary(Allocation.saving, 90000, 108000),
  ];
  @override
  List<CategorySummary> get categories => const [
    CategorySummary('Rent', Allocation.living, 93500),
    CategorySummary('Investments', Allocation.saving, 66000),
    CategorySummary('Eating out', Allocation.fun, 35200),
    CategorySummary('House saving', Allocation.saving, 33000),
    CategorySummary('Entertainment', Allocation.fun, 29700),
    CategorySummary('Shopping', Allocation.fun, 22100),
    CategorySummary('Groceries', Allocation.living, 16000),
    CategorySummary('Emergency fund', Allocation.saving, 9000),
    CategorySummary('Transport', Allocation.living, 8000),
    CategorySummary('Bills', Allocation.living, 7000),
  ];
  @override
  List<int> get weekSpendingMinor => const [0,6700,1500,2300,8400,3800,700];
}
