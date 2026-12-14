import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ibilling/filter/filter_config.dart';
import 'package:ibilling/filter/filter_result.dart';
import 'package:ibilling/utils/date_formatter.dart';
import 'package:ibilling/widgets/filter_widget.dart';

import 'package:ibilling/screens/contracts/bloc/contract_bloc.dart';
import 'package:ibilling/screens/contracts/bloc/contract_event.dart';
import 'package:ibilling/screens/contracts/bloc/contract_state.dart';
import 'package:ibilling/screens/contracts/home/the_top_design.dart';
import 'package:ibilling/widgets/Calendar/calendar_widget.dart';
import 'package:ibilling/screens/contracts/home/contracts_and_incoive_screen.dart';
import 'package:ibilling/widgets/contract_detail_widget.dart';

class ContractsScreen extends StatelessWidget {
  const ContractsScreen({super.key});

  static const Color backgroundColor = Color.fromRGBO(20, 20, 22, 1);
  static const Color mainColor = Color.fromRGBO(22, 127, 112, 1);

  // FILTER OYNASINI OCHISH
  Future<void> openFilter(BuildContext context) async {
    final bloc = context.read<ContractsBloc>();
    final currentState = bloc.state;

    if (currentState is! ContractsLoaded) return;

    final result = await Navigator.push<FilterResult>(
      context,
      MaterialPageRoute(
        builder: (context) => FilterWidget(
          config: const FilterConfig(
            statuses: [
              'Paid',
              'In process',
              'Rejected by IQ',
              'Rejected by Payme',
            ],
          ),
          initialResult: currentState.selectedTab == 0
              ? bloc.contractFilterResult
              : bloc.invoiceFilterResult,
        ),
      ),
    );

    if (result != null) {
      bloc.add(ApplyContractsFilter(result));
    }
  }

  void loadMore(BuildContext context) {
    context.read<ContractsBloc>().add(LoadMoreContracts());
  }

  void changeTab(BuildContext context, int index) {
    final bloc = context.read<ContractsBloc>();
    final state = bloc.state;

    if (state is! ContractsLoaded || state.selectedTab == index) return;

    bloc.add(ChangeContractsTab(index));
  }

  Widget tabButton(
    BuildContext context,
    String title,
    int index,
    int selectedTab,
  ) {
    final isSelected = selectedTab == index;

    return GestureDetector(
      onTap: () => changeTab(context, index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? mainColor : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget buildContractCard(BuildContext context, Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ContractDetailWidget(contract: item),
          ),
        );
      },
      child: ContractsAndIncoiveScreen(
        nomber: '№ ${item['number'] ?? ''}',
        fish: 'Fish:',
        amount: 'Amount:',
        lastInvoice: 'Last invoice:',
        aaa: item['fish']?.toString() ?? '',
        bbb: item['amount']?.toString() ?? '',
        ccc: '№ ${item['invoice'] ?? ''}',
        ddd: item['status']?.toString() ?? '',
        eee: item['invoices']?.toString() ?? '',
        date: formatDate(item['date']),
      ),
    );
  }

  Widget buildInvoiceCard(Map<String, dynamic> item) {
    return ContractsAndIncoiveScreen(
      nomber: '№ ${item['number'] ?? ''}',
      fish: 'Service:',
      amount: 'Amount:',
      lastInvoice: 'Contract:',
      aaa: item['description']?.toString() ??
          item['serviceName']?.toString() ??
          '',
      bbb: item['amount']?.toString() ?? '',
      ccc: '№ ${item['contractNumber'] ?? ''}',
      ddd: item['status']?.toString() ?? '',
      eee: '',
      date: formatDate(item['date']),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      child: Column(
        children: [
          TheTopDesign(
            title: 'Contracts',
            onFilterTap: () => openFilter(context),
          ),

          const CalendarWidget(),

          const SizedBox(height: 40),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BlocBuilder<ContractsBloc, ContractsState>(
                    builder: (context, state) {
                      final selectedTab = state is ContractsLoaded
                          ? state.selectedTab
                          : 0;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          children: [
                            tabButton(context, 'Contracts', 0, selectedTab),
                            const SizedBox(width: 8),
                            tabButton(context, 'Invoice', 1, selectedTab),
                          ],
                        ),
                      );
                    },
                  ),

                  BlocBuilder<ContractsBloc, ContractsState>(
                    builder: (context, state) {
                      if (state is ContractsLoading ||
                          state is ContractsInitial) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(30),
                            child: CircularProgressIndicator(color: mainColor),
                          ),
                        );
                      }

                      if (state is ContractsLoaded) {
                        final items = state.selectedTab == 0
                            ? state.contracts
                            : state.invoices;

                        return Column(
                          children: [
                            if (items.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(30),
                                child: Text(
                                  'No data found',
                                  style: TextStyle(color: Colors.white),
                                ),
                              )
                            else
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: items.length,
                                itemBuilder: (context, index) {
                                  if (state.selectedTab == 1) {
                                    return buildInvoiceCard(items[index]);
                                  }

                                  return buildContractCard(
                                    context,
                                    items[index],
                                  );
                                },
                              ),

                            if (state.isLoadingMore)
                              const Padding(
                                padding: EdgeInsets.all(20),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: mainColor,
                                  ),
                                ),
                              ),

                            if (!state.isLoadingMore && state.hasMore)
                              Padding(
                                padding: const EdgeInsets.all(20),
                                child: Center(
                                  child: ElevatedButton(
                                    onPressed: () => loadMore(context),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: mainColor,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Load More'),
                                  ),
                                ),
                              ),

                            const SizedBox(height: 20),
                          ],
                        );
                      }

                      if (state is ContractsError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              state.message,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        );
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
