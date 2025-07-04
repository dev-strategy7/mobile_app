import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';

import '../bloc/survey_cubit.dart';
import '../helper/color_helper.dart';
import '../helper/nav_helper.dart';
import '../helper/dependency.dart';
import '../view/common_filter_screen.dart';
import '../widgets/elevated_button.dart';

class MultiFilterWidget extends StatefulWidget {
  const MultiFilterWidget({super.key});

  @override
  State<MultiFilterWidget> createState() => _MultiFilterWidgetState();
}

class _MultiFilterWidgetState extends State<MultiFilterWidget> {
  bool isLoading = false;

  Future<void> applyFilters() async {
    final cubit = getCtx()!.read<SurveyCubit>();
    setState(() {
      cubit.state.filterOn = true;
      cubit.getCadastralParcelsWithFilters();
      Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(
      builder: (ctx, state) {
        final surveyCubit = getCtx()!.read<SurveyCubit>();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Stack(
                  children: [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          tr('Filtrer et trier'),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: IconButton(
                        icon: const Icon(Icons.close, size: 28),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
                const Divider(color: ColorHelper.containerBorder),

                const SizedBox(height: 12),

                // Filters
                Expanded(
                  child: ListView(
                    children: [
                      _buildFilterTile(
                        title: "Trier les résultats",
                        label: "Sort By",
                        onTap: () => openScreen(
                          commonSelectedFilter,
                          args: LinkedHashMap.from({"data": FilterType.sort}),
                        ),
                      ),
                      _buildFilterTile(
                        title: "Filtrer les résultats",
                        label: "Region",
                        value: surveyCubit.showSelectedRegionFilter(),
                        onTap: () => openScreen(
                          commonSelectedFilter,
                          args: LinkedHashMap.from({
                            "data": FilterType.regions,
                            "initialSelection": surveyCubit.showSelectedRegionFilter(),
                          }),
                        ),
                      ),
                      _buildFilterTile(
                        label: "Municipality",
                        value: surveyCubit.showSelectedMunicipalityFilter(),
                        onTap: () => openScreen(
                          commonSelectedFilter,
                          args: LinkedHashMap.from({
                            "data": FilterType.municipalities,
                            "initialSelection": surveyCubit.showSelectedMunicipalityFilter(),
                          }),
                        ),
                      ),
                      _buildFilterTile(
                        label: "Section",
                        value: surveyCubit.showSelectedSectionFilter().join(', '),
                        onTap: () => openScreen(
                          commonSelectedFilter,
                          args: LinkedHashMap.from({
                            "data": FilterType.sections,
                            "initialSelection": surveyCubit.showSelectedSectionFilter(),
                          }),
                        ),
                      ),
                      _buildFilterTile(
                        label: "Date Range",
                        value: surveyCubit.showSelectedDateFilter(),
                        onTap: () => openScreen(
                          commonSelectedFilter,
                          args: LinkedHashMap.from({
                            "data": FilterType.dateRange,
                            "initialSelection": surveyCubit.showSelectedDateFilter(),
                          }),
                        ),
                      ),
                    ],
                  ),
                ),

                // Apply Button
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: MyButton(
                    width: double.infinity,
                    height: 48,
                    gradient: LinearGradient(
                      colors: [ColorHelper.buttonBrown, ColorHelper.buttonBrown],
                    ),
                    onPressed: applyFilters,
                    child: isLoading
                        ? const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    )
                        : Text(
                      'Afficher +{xxx} résultats',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                // Reset Button
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: MyButton(
                    width: double.infinity,
                    height: 48,
                    gradient: const LinearGradient(colors: [Colors.transparent, Colors.transparent]),
                    onPressed: () {
                      final cubit = getCtx()!.read<SurveyCubit>();
                      cubit.state.currentFilter = [];
                      cubit.state.filterOn = false;
                      cubit.getCadastralParcels();
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Réinitialiser',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: ColorHelper.buttonBrown,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterTile({
    String? title,
    required String label,
    String? value,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ColorHelper.textTitle,
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_outlined, size: 18),
                ],
              ),
            ),
          ),
          if (value != null && value.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                value,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: ColorHelper.text,
                ),
              ),
            ),
          const Divider(color: ColorHelper.containerBorder),
        ],
      ),
    );
  }
}
