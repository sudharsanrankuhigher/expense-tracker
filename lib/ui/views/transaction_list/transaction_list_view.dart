import 'package:expense_tracker/ui/common/category_constants.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:stacked/stacked.dart';

import 'transaction_list_viewmodel.dart';

class TransactionListView extends StackedView<TransactionListViewModel> {
  const TransactionListView({Key? key}) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    TransactionListViewModel viewModel,
    Widget? child,
  ) {
    final currencyFormat =
        NumberFormat.currency(symbol: '₹ ', decimalDigits: 2);
    final dateFormat = DateFormat('dd MMM yyyy');
    final grouped = viewModel.groupedTransactions;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Slate 900
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 20),
          onPressed: viewModel.goBack,
        ),
        title: Text(
          'All Transactions',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input Field
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: TextField(
                onChanged: viewModel.setSearchQuery,
                style: GoogleFonts.plusJakartaSans(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search by title, category, or note...',
                  hintStyle: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF64748B)),
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: Color(0xFF64748B)),
                  suffixIcon: viewModel.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded,
                              color: Color(0xFF64748B)),
                          onPressed: () => viewModel.setSearchQuery(''),
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFF1E293B),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16.0),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF334155)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: Color(0xFF6366F1), width: 1.5),
                  ),
                ),
              ),
            ),

            // Main List Content
            Expanded(
              child: viewModel.isBusy
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF6366F1)),
                    )
                  : grouped.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(40.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.receipt_long_outlined,
                                  size: 64,
                                  color: Color(0xFF475569),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  viewModel.searchQuery.isEmpty
                                      ? 'No transactions yet'
                                      : 'No matching transactions',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  viewModel.searchQuery.isEmpty
                                      ? 'Tap the "+" button on the dashboard to add transactions.'
                                      : 'Try searching for something else.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: const Color(0xFF94A3B8),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          color: const Color(0xFF6366F1),
                          onRefresh: () async => Future.delayed(Duration.zero),
                          child: CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            slivers: [
                              for (final entry in grouped.entries) ...[
                                // Month Section Header
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                        20.0, 20.0, 20.0, 10.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          entry.key,
                                          style: GoogleFonts.plusJakartaSans(
                                            color: const Color(0xFF94A3B8),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        Text(
                                          '${entry.value.length} ${entry.value.length == 1 ? "tx" : "txs"}',
                                          style: GoogleFonts.plusJakartaSans(
                                            color: const Color(0xFF64748B),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // Month Transactions List
                                SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final transaction = entry.value[index];
                                      final category =
                                          getCategoryInfo(transaction.category);
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20.0, vertical: 6.0),
                                        child: Dismissible(
                                          key: Key(
                                              'transaction-list-${transaction.id}'),
                                          direction:
                                              DismissDirection.endToStart,
                                          background: Container(
                                            alignment: Alignment.centerRight,
                                            padding: const EdgeInsets.only(
                                                right: 20.0),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEF4444)
                                                  .withOpacity(0.2),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border.all(
                                                  color: const Color(0xFFEF4444)
                                                      .withOpacity(0.5)),
                                            ),
                                            child: const Icon(
                                              Icons.delete_outline_rounded,
                                              color: Color(0xFFEF4444),
                                              size: 28,
                                            ),
                                          ),
                                          confirmDismiss: (_) => viewModel
                                              .confirmDeleteTransaction(
                                                  transaction),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF1E293B),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border.all(
                                                  color:
                                                      const Color(0xFF334155)),
                                            ),
                                            child: ListTile(
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 16.0,
                                                      vertical: 8.0),
                                              leading: Container(
                                                width: 48,
                                                height: 48,
                                                decoration: BoxDecoration(
                                                  color: category.color
                                                      .withOpacity(0.15),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Icon(
                                                  category.icon,
                                                  color: category.color,
                                                  size: 24,
                                                ),
                                              ),
                                              title: Text(
                                                transaction.title,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              subtitle: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '${transaction.category} • ${dateFormat.format(transaction.date)}',
                                                    style: GoogleFonts
                                                        .plusJakartaSans(
                                                      color: const Color(
                                                          0xFF94A3B8),
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  if (transaction.note !=
                                                          null &&
                                                      transaction.note!
                                                          .isNotEmpty) ...[
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      transaction.note!,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: GoogleFonts
                                                          .plusJakartaSans(
                                                        color: const Color(
                                                            0xFF64748B),
                                                        fontSize: 12,
                                                        fontStyle:
                                                            FontStyle.italic,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              trailing: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    '${transaction.isExpense ? '-' : '+'}${currencyFormat.format(transaction.amount)}',
                                                    style: GoogleFonts
                                                        .plusJakartaSans(
                                                      color:
                                                          transaction.isExpense
                                                              ? const Color(
                                                                  0xFFEF4444)
                                                              : const Color(
                                                                  0xFF10B981),
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.edit_note_rounded,
                                                      color: Color(0xFF94A3B8),
                                                      size: 22,
                                                    ),
                                                    onPressed: () => viewModel
                                                        .navigateToEditTransaction(
                                                            transaction),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    childCount: entry.value.length,
                                  ),
                                ),
                              ],
                              const SliverToBoxAdapter(
                                  child: SizedBox(height: 20)),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  TransactionListViewModel viewModelBuilder(BuildContext context) =>
      TransactionListViewModel();
}
