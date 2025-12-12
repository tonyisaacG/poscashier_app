# Purchase Return Fixes

## Issues Addressed
1. **Returns List Not Showing**: The returns tab was empty because `PurchaseProvider` wasn't separating purchases and returns correctly.
2. **Payments on Returns**: Payments on returns might fail if the return wasn't found in the `_purchases` list.
3. **Return Creation Usability**: Users couldn't select specific items to return; the app blindly picked the first item.

## Fixes Applied

### 1. PurchaseProvider (`lib/providers/purchase_provider.dart`)
- **Updated `loadPurchases`**: Now correctly filters items into `_purchases` (PurchaseType.Purchase) and `_returns` (PurchaseType.ReturnPurchase).
  ```dart
  _purchases = items.where((p) => !p.isReturn).toList();
  _returns = items.where((p) => p.isReturn).toList();
  ```
- **Updated `processPayment`**: Now searches for the transaction ID in BOTH `_purchases` and `_returns` lists.
  ```dart
  final purchase = [..._purchases, ..._returns].firstWhere((p) => p.id == purchaseId);
  ```
- **Fixed Null Check**: Removed unnecessary null check on `remainingAmount`.

### 2. AddPurchaseReturnScreen (`lib/screens/purchases/add_purchase_return_screen.dart`)
- **Updated `_addReturnItem`**: Replaced the direct addition of the first item with a **Selection Dialog**.
- Users can now see a list of all items in the original purchase.
- Items already added to the return are disabled/marked.
- Selecting an item opens the `ReturnItemDialog` to specify quantity and price.

## Verification
- **Listing**: The "Returns" tab in `PurchasesScreen` should now populate correctly.
- **Creation**: When creating a return, you can now choose exactly which products to return.
- **Payments**: Adding a payment (refund/credit) to a return record should now work without "element not found" errors.
- **Filtering**: The purchase selection dropdown in the return form correctly shows only purchases (not other returns).

## Next Steps
- Verify that the inventory updates correctly when a return is created (should decrease inventory).
- Verify that deleting a return restores the inventory (increases it).
