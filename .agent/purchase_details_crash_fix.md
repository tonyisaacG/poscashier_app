# Purchase Details Crash Fix

## Issue
```
Another exception was thrown: Null check operator used on a null value when try open or paied on purchase and return
```

## Root Cause
The `PurchaseDetailsScreen` was attempting to access `_purchaseDetails!.isReturn` in the `build` method **before** the data was loaded.
- `_purchaseDetails` is initially `null`.
- The `AppBar` title and background color logic used `!` operator on it.
- This caused a crash immediately upon opening the screen (or reloading after payment).

## Fix
Updated `lib/screens/purchases/purchase_details_screen.dart`:
- Added a safe check for `_purchaseDetails`.
- If data is loading (null), it defaults `isReturn` to `false` and shows "Loading..." title.

```dart
// BEFORE
final isReturn = _purchaseDetails!.isReturn; // CRASH if null

// AFTER
final isReturn = _purchaseDetails?.isReturn ?? false; // Safe
```

## Bonus Fix
- Fixed `PurchaseInfoCard` to correctly display the payment type (Cash/Credit) in Arabic. It was previously showing the raw enum string (e.g., "PaymentType.Cash").

## Verification
- Opening a purchase or return details should no longer crash.
- Adding a payment (which triggers a reload) should no longer crash.
