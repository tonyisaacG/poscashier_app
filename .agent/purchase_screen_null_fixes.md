# Purchase Screen Null Check Fixes

## Issue
```
Another exception was thrown: Null check operator used on a null value why this problem display when open purchase
```

## Root Causes

1. **PurchaseStats Widget**:
   - The widget was trying to access `stats!` properties (like `totalCount`) immediately upon build.
   - However, `purchaseProvider.purchaseStats` is initially `null` until the data loading completes.
   - This caused a crash when opening the screen before data was loaded.

2. **PurchaseList Widget**:
   - The search filter logic used `!purchase.supplierName!`.
   - `supplierName` is nullable in the `Purchase` model.
   - If a purchase had no supplier name, this would throw an exception during filtering (even if search query was empty, though less likely to be hit if short-circuited, it's unsafe).

## Fixes Applied

### 1. PurchaseStats (`lib/screens/purchases/widgets/purchase_list/purchase_stats.dart`)
- Added a null check for the `stats` object.
- If `stats` is null (loading), it now returns `SizedBox.shrink()` (empty widget) instead of crashing.
- Also updated labels to Arabic and currency to "ج.م".

```dart
if (stats == null) {
  return const SizedBox.shrink();
}
// ... safe access to stats properties
```

### 2. PurchaseList (`lib/screens/purchases/widgets/purchase_list/purchase_list.dart`)
- Updated the search filter to safely handle null `supplierName`.

```dart
// BEFORE
!purchase.supplierName!.toLowerCase()...

// AFTER
!(purchase.supplierName ?? '').toLowerCase()...
```

## Verification
- The "Null check operator" error should no longer appear when opening the Purchase screen.
- The stats card will appear once the data is loaded.
- Searching will work safely even for purchases without a supplier name.
