import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../models/purchase.dart';
import '../../../../providers/purchase_provider.dart';
import 'purchase_card.dart';

class PurchaseList extends StatelessWidget {
  final String searchQuery;
  final bool showCreditOnly;
  final bool isReturnsTab;
  final ScrollController scrollController;
  final Function(Purchase) onTap;
  final Function() onLoadMore;

  const PurchaseList({
    super.key,
    required this.searchQuery,
    required this.showCreditOnly,
    required this.isReturnsTab,
    required this.scrollController,
    required this.onTap,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<PurchaseProvider>(
      builder: (context, purchaseProvider, _) {
        final purchases = isReturnsTab
            ? purchaseProvider.returns
            : purchaseProvider.purchases;

        if (purchases.isEmpty) {
          return const Center(
            child: Text('No purchases found'),
          );
        }

        return ListView.builder(
          controller: scrollController,
          itemCount: purchases.length + 1,
          itemBuilder: (context, index) {
            if (index < purchases.length) {
              final purchase = purchases[index];
              // Apply filters
              if (searchQuery.isNotEmpty &&
                  !(purchase.supplierName ?? '')
                      .toLowerCase()
                      .contains(searchQuery.toLowerCase()) &&
                  !purchase.id.toString().contains(searchQuery)) {
                return const SizedBox.shrink();
              }

              if (showCreditOnly && purchase.remainingAmount <= 0) {
                return const SizedBox.shrink();
              }

              return PurchaseCard(
                purchase: purchase,
                isReturn: purchase.isReturn,
                onTap: () => onTap(purchase),
              );
            } else {
              // Show loading indicator at the bottom when loading more
              return purchaseProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : const SizedBox.shrink();
            }
          },
        );
      },
    );
  }
}
