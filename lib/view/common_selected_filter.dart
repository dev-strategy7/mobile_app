import 'dart:collection';

import 'package:REPAE/widgets/elevated_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/survey_cubit.dart';
import '../helper/color_helper.dart';
import '../helper/dependency.dart';
import '../helper/font_helper.dart';
import '../helper/responsive_helper.dart';

enum FilterType {
  sort,
  regions,
  municipalities,
  sections,
  dateRange,
  parcelNumbers,
  said,
  surveyType,
  surveyStatus
}

class CommonSelectedFilter extends StatefulWidget {
  FilterType? filterType;
  // final Function(dynamic)? onApply;
  // final Function()? onCancel;

  var initialSelections;
  bool? isFilterApply;

    CommonSelectedFilter(LinkedHashMap<dynamic, dynamic>? args,
      {super.key,
      this.filterType,
      // this.onApply,
      // this.onCancel,
      this.initialSelections,
      this.isFilterApply}) {
    if (args != null) {
      if (args.containsKey('data')) {
        filterType = args['data'];
      }
      if (args.containsKey('initialSelection')) {
        initialSelections = args['initialSelection'];
      }
      if (args.containsKey('isFilterApply')) {
        isFilterApply = args['isFilterApply'];
      }
    }
  }

  @override
  State<CommonSelectedFilter> createState() => _CommonSelectedFilterState();
}

class _CommonSelectedFilterState extends State<CommonSelectedFilter> {
  String? _selectedSortOption;
  String? _selectedRegion;
  String? _selectedMunicipality;
  String? _selectedType;
  List<String>? _selectedSaid = [];
  SurveyType? _selectedSurveyType;
  List? _selectedParcelNumbers;
  List<String>? _selectedSections = [];
  DateTime? _fromDate;
  DateTime? _toDate;
  final TextEditingController _searchController = TextEditingController();
  List<String> _filteredSections = [];
  var sectionsData;
  @override
  void initState() {
    super.initState();
    _loadSectionsData();

    if (widget.initialSelections != null) {
      switch (widget.filterType) {
        case FilterType.municipalities:
          _selectedMunicipality =
              widget.initialSelections.split(':').last.trim();
          break;
        case FilterType.sections:
          _selectedSections = widget.initialSelections;
        case FilterType.said:
          _selectedSaid = List<String>.from(widget.initialSelections);
        case FilterType.surveyType:
          _selectedSurveyType = widget.initialSelections;
        case FilterType.surveyStatus:
          _selectedType = widget.initialSelections;
        case FilterType.parcelNumbers:
          _selectedParcelNumbers=widget.initialSelections;

        case FilterType.regions:
          _selectedRegion = widget.initialSelections.split(':').last.trim();

        case FilterType.sort:
          _selectedSortOption = widget.initialSelections;
          case FilterType.dateRange:
            final format = DateFormat('dd-MM-yyyy');

            final parts = (widget.initialSelections ?? "").split('to');

            final String fromString = parts.isNotEmpty ? parts.first.trim() : "";
            final String toString = parts.length > 1 ? parts.last.trim() : "";

            _fromDate = fromString.isNotEmpty
                ? format.parse(fromString)
                : DateTime.now();

            _toDate = toString.isNotEmpty
                ? format.parse(toString)
                : DateTime.now();


            break;
        default:
          break;
      }
    }
  }

  //
  Future<void> _loadSectionsData() async {
    try {

      await getCtx()!.read<SurveyCubit>().getUserSections();
      setState(() {
        sectionsData=getCtx()!.read<SurveyCubit>().state.userSections;
      });
    } catch (e) {
      debugPrint('Error loading sections data: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildSortFilter() {
    return Column(
      children: [
        _buildSortOption('Tri par ordre croissant', 'ascending'),
        Divider(height: 1, thickness: 1),
        _buildSortOption('Tri par ordre décroissant', 'descending'),
        Divider(height: 1, thickness: 1),
      ],
    );
  }

  Widget _buildSortOption(String label, String value) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedSortOption = value;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: FontHelper.captionStyle(isTab: DeviceType.isTablet(context),fontWeight: FontWeight.w400,color: ColorHelper.textTitle)),
            Radio<String>(
              activeColor: ColorHelper.buttonBrown,
              value: value,
              groupValue: _selectedSortOption,
              onChanged: (val) {
                setState(() {
                  _selectedSortOption = val!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegionsFilter() {
    final municipalitiesRegions =
        getCtx()!.read<SurveyCubit>().state.municipalitiesRegions ?? [];
    final regions = municipalitiesRegions
        .map((e) => e['region'] as String)
        .toSet()
        .toList();

    return Column(
      children: [
        Text(
          "Sélectionnez la région à afficher",
          style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),
        ),
        Column(
          children: regions.map((region) {
            return Column(
              children: [
                InkWell(
                  onTap: () {
                    setState(() {
                      _selectedRegion = region;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(region,
                            style: FontHelper.captionStyle(isTab: DeviceType.isTablet(context),fontWeight: FontWeight.w400,
                                color: ColorHelper.textTitle)),
                        Radio<String>(
                          value: region,
                          groupValue: _selectedRegion,
                          activeColor: ColorHelper.buttonBrown,
                          onChanged: (val) {
                            setState(() {
                              _selectedRegion = val!;
                              var filterData=getCtx()!.read<SurveyCubit>().state.currentFilter;
                              filterData?.removeWhere((f) => f[0] == 'said');
                              getCtx()!.read<SurveyCubit>().updateFilter();
                            });


                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, thickness: 1),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMunicipalitiesFilter() {
    final municipalitiesRegions =
        getCtx()!.read<SurveyCubit>().state.municipalitiesRegions ?? [];
    var municipalities = municipalitiesRegions.map((e) => e['municipality']).toList();
    final currentFilters = getCtx()!.read<SurveyCubit>().state.currentFilter ?? [];

    final selectedRegion = currentFilters
        .firstWhere(
          (f) => f[0] == 'region',
      orElse: () => [null, null, ''],
    )[2] as String;

   if(selectedRegion.isNotEmpty){
      municipalities = municipalitiesRegions
         .where((e) => e['region'] == selectedRegion)
         .map((e) => e['municipality'] as String)
         .toList();
   }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: Text(
            "Sélectionnez la commune à afficher",
            style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),
          ),
        ),
        ...municipalities.map((municipality) {
          return Column(
            children: [
              Padding(
                padding:  EdgeInsets.symmetric(vertical: DeviceType.isTablet(context)? 16 : 0),
                child: CheckboxListTile(
                  activeColor: ColorHelper.buttonBrown,
                  title: Text(municipality,style:FontHelper.captionStyle(isTab: DeviceType.isTablet(context),fontWeight: FontWeight.w400,
                      color: ColorHelper.textTitle),),
                  value: _selectedMunicipality == municipality,
                  onChanged: (bool? value) {
                    var filterData=getCtx()!.read<SurveyCubit>().state.currentFilter;
                    filterData?.removeWhere((f) => f[0] == 'section');
                    getCtx()!.read<SurveyCubit>().updateFilter();

                    setState(() {
                      if (value == true) {
                        _selectedMunicipality = municipality;
                      } else {
                        _selectedMunicipality = '';
                         var filterData=getCtx()!.read<SurveyCubit>().state.currentFilter;
                         filterData?.removeWhere((f) => f[0] == 'municipality');
                        getCtx()!.read<SurveyCubit>().updateFilter();
                      }
                    });
                  },
                ),
              ),
              const Divider(height: 1, thickness: 1),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildSurveyStatusFilter() {
    final municipalities =
        ['Toutes', 'Visitées', 'À visiter'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: Text(
            "Sélectionner le statut de la parcelle cadastrale à afficher",
            style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),
          ),
        ),
        ...municipalities.map((municipality) {
          return Column(
            children: [
              Padding(
                padding:  EdgeInsets.symmetric(vertical: DeviceType.isTablet(context)? 16 : 0),
                child: CheckboxListTile(
                  activeColor: ColorHelper.buttonBrown,
                  title: Text(municipality,style:FontHelper.captionStyle(isTab: DeviceType.isTablet(context),fontWeight: FontWeight.w400,
                      color: ColorHelper.textTitle),),
                  value: _selectedType == municipality,
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        _selectedType = municipality;
                      } else {
                        _selectedType = '';
                      }
                    });
                  },
                ),
              ),
              const Divider(height: 1, thickness: 1),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildSaidFilter(){

    return BlocBuilder<SurveyCubit, SurveyState>(
      builder: (context,state) {
        if(state.cadState == ProcessState.loading){
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final municipalities =
            getCtx()!.read<SurveyCubit>().state.saidFilterOptions ?? [];
        if(municipalities.isEmpty){
          return const Center(
            child: Padding(padding: EdgeInsets.all(16),child: Text('not found', style: TextStyle(fontSize: 16),),),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
              child: Text(
                "Sélectionnez le SAID à afficher",
                style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),
              ),
            ),
            ...municipalities.map((municipality) {
              return Column(
                children: [
                  Padding(
                    padding:  EdgeInsets.symmetric(vertical: DeviceType.isTablet(context)? 16 : 0),
                    child: CheckboxListTile(
                      activeColor: ColorHelper.buttonBrown,
                      title: Text(municipality,style:FontHelper.captionStyle(isTab: DeviceType.isTablet(context),fontWeight: FontWeight.w400,
                          color: ColorHelper.textTitle),),
                      value: _selectedSaid?.contains(municipality),
                      onChanged: (bool? value) {

                        setState(() {
                          if (value == true) {
                            _selectedSaid?.add(municipality);
                          } else {
                            _selectedSaid?.remove(municipality);
                          }
                        });
                      },
                    ),
                  ),
                  const Divider(height: 1, thickness: 1),
                ],
              );
            }),
          ],
        );
      }
    );
  }

  Widget _buildSurveyTypeFilter() {
    final List<SurveyType> surveyTypes = [
      SurveyType.control,
      SurveyType.identification,
      SurveyType.absenceOfActivity,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: Text(
            "Sélectionner le type d'enquête à afficher",
            style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),
          ),
        ),
        ...surveyTypes.map((municipality) {
          return Column(
            children: [
              Padding(
                padding:  EdgeInsets.symmetric(vertical: DeviceType.isTablet(context)? 16 : 0),
                child: CheckboxListTile(
                  activeColor: ColorHelper.buttonBrown,
                  title: Text(municipality.label,style:FontHelper.captionStyle(isTab: DeviceType.isTablet(context),fontWeight: FontWeight.w400,
                      color: ColorHelper.textTitle),),
                  value: _selectedSurveyType == municipality,
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        _selectedSurveyType = municipality;
                      } else {
                        _selectedSurveyType = null;
                      }
                    });
                  },
                ),
              ),
              const Divider(height: 1, thickness: 1),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildSectionsFilter() {
    if (sectionsData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // ✅ Make sure sectionsData is typed as Map<String, List<String>>?
    // If not, explicitly cast when you read from it.

    final municipalities = sectionsData!.keys.toList();

    final currentFilters =
        getCtx()!.read<SurveyCubit>().state.currentFilter ?? [];

    final selectedMunicipalities = currentFilters
        .where((f) => f[0] == 'municipality')
        .map((f) => f[2])
        .toSet();

    final filteredMunicipalities = selectedMunicipalities.isNotEmpty
        ? municipalities
        .where((m) => selectedMunicipalities.contains(m))
        .toList()
        : municipalities;

    // ✅ Cast the inner lists to List<String> so the any/where callbacks receive String
    final hasAnySection = (filteredMunicipalities).any((m) =>
        List<String>.from(sectionsData![m] ?? [])
            .any((s) => _searchController.text.isEmpty ||
            s.toLowerCase()
                .contains(_searchController.text.toLowerCase())));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Liste des sections",
              style: FontHelper.bodyStyle(
                isTab: DeviceType.isTablet(context),
                color: ColorHelper.textTitle,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.left,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Sélectionnez toutes les sections à afficher",
              style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),
              textAlign: TextAlign.left,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: _searchController,
            style: FontHelper.captionStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),
            decoration: InputDecoration(
              hintStyle:  FontHelper.captionStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),
              hintText: 'Rechercher des sections',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
              )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: ColorHelper.borderButton),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: ColorHelper.borderButton),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: ColorHelper.buttonBrown),
              ),
            ),
            onChanged: (_) => setState(() {}), // Refresh UI on search
          ),
        ),

        Expanded(
          child: hasAnySection
              ? ListView.builder(
            itemCount: filteredMunicipalities.length,
            itemBuilder: (context, index) {
              final municipality = filteredMunicipalities[index];

              // ✅ Cast here as well
              final allSections =
              List<String>.from(sectionsData![municipality] ?? []);

              final filteredSections = _searchController.text.isEmpty
                  ? allSections
                  : allSections
                  .where((section) => section
                  .toLowerCase()
                  .contains(_searchController.text.toLowerCase()))
                  .toList();

              return ExpansionTile(
                initiallyExpanded: filteredMunicipalities.length == 1,
                title: Text(
                  municipality,
                  style: FontHelper.bodyStyle(
                    isTab: DeviceType.isTablet(context),
                    color: ColorHelper.textTitle,
                  ),
                ),

                children: [
                  CheckboxListTile(
                    title: Text(
                      "Tout sélectionner",
                      style: FontHelper.captionStyle(
                        isTab: DeviceType.isTablet(context),
                        fontWeight: FontWeight.bold,
                        color: ColorHelper.textTitle,
                      ),
                    ),

                    value: filteredSections.every(
                          (s) => _selectedSections?.contains(s) ?? false,
                    ),
                    activeColor: ColorHelper.buttonBrown,

                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          for (var s in filteredSections) {
                            if (!(_selectedSections?.contains(s) ?? false)) {
                              _selectedSections?.add(s);
                            }
                          }
                        } else {
                          for (var s in filteredSections) {
                            _selectedSections?.remove(s);
                          }
                        }
                      });
                    },
                  ),

                  const Divider(height: 1, thickness: 1),

                  ...filteredSections.map((section) {
                    return Column(
                      children: [
                        CheckboxListTile(
                          title: Text(
                            '$municipality - $section',
                            style: FontHelper.captionStyle(
                              isTab: DeviceType.isTablet(context),
                              fontWeight: FontWeight.w400,
                              color: ColorHelper.textTitle,
                            ),
                          ),
                          value: _selectedSections?.contains(section),
                          activeColor: ColorHelper.buttonBrown,
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true) {
                                _selectedSections?.add(section);
                              } else {
                                _selectedSections?.remove(section);
                              }
                            });
                          },
                        ),
                        const Divider(height: 1, thickness: 1),
                      ],
                    );
                  }).toList(),
                ],
              );

            },
          )
              :  Center(child: Text("Aucune section disponible",style:  FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),)),
        ),
      ],
    );
  }



  Widget _buildParcelNumbers() {
    final parcelNumbers =
        getCtx()!.read<SurveyCubit>().state.parcelNumbers ?? [];

    // Extract only the right-side number ("123" from "ABC-123")
    final parsedNumbers = parcelNumbers
        .map((e) => e.split("-")[1])
        .toList();

    final bool isAllSelected = parsedNumbers.isNotEmpty &&
        parsedNumbers.every((n) => _selectedParcelNumbers?.contains(n) ?? false);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Text(
              "Sélectionner le numéro de parcelle",
              style: FontHelper.bodyStyle(
                  isTab: DeviceType.isTablet(context),
                  color: ColorHelper.textTitle),
            ),
          ),


          if (parcelNumbers.isNotEmpty)
            Column(
              children: [
                CheckboxListTile(
                  activeColor: ColorHelper.buttonBrown,
                  title: Text(
                    "Tout sélectionner",
                    style: FontHelper.captionStyle(
                      isTab: DeviceType.isTablet(context),
                      fontWeight: FontWeight.bold,
                      color: ColorHelper.textTitle,
                    ),
                  ),
                  value: isAllSelected,
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        _selectedParcelNumbers = [...parsedNumbers];
                      } else {
                        _selectedParcelNumbers?.clear();

                        var filterData = getCtx()!
                            .read<SurveyCubit>()
                            .state
                            .currentFilter;
                        filterData?.removeWhere(
                                (f) => f[0] == 'cadastral_parcel_number');
                      }
                    });
                  },
                ),
                const Divider(height: 1, thickness: 1),
              ],
            ),

          ...parcelNumbers.map((number) {
            final right = number.split("-")[1];

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: DeviceType.isTablet(context) ? 16 : 0),
                  child: CheckboxListTile(
                    activeColor: ColorHelper.buttonBrown,
                    title: Text(
                      number.toString(),
                      style: FontHelper.captionStyle(
                        isTab: DeviceType.isTablet(context),
                        fontWeight: FontWeight.w400,
                        color: ColorHelper.textTitle,
                      ),
                    ),
                    value: _selectedParcelNumbers?.contains(right),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          _selectedParcelNumbers?.add(right);
                        } else {
                          _selectedParcelNumbers?.remove(right);

                          if ((_selectedParcelNumbers ?? []).isEmpty) {
                            var filterData = getCtx()!
                                .read<SurveyCubit>()
                                .state
                                .currentFilter;
                            filterData?.removeWhere(
                                    (f) => f[0] == 'cadastral_parcel_number');
                          }
                        }
                      });
                    },
                  ),
                ),
                const Divider(height: 1, thickness: 1),
              ],
            );
          }),
        ],
      ),
    );
  }



  Widget _buildDateRangeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Date de début",
                style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),
                  color: ColorHelper.textTitle,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _fromDate ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary: ColorHelper.buttonBrown,
                            onPrimary: Colors.white,
                            surface: Colors.white,
                            onSurface: Colors.black,
                          ),
                          textButtonTheme: TextButtonThemeData(
                            style: TextButton.styleFrom(
                              foregroundColor: ColorHelper.buttonBrown,
                            ),
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (date != null) {
                    setState(() {
                      _fromDate = date;
                    });
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: ColorHelper.borderButton),
                    // borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _fromDate != null
                            ? '${_fromDate!.day.toString().padLeft(2, '0')}/${_fromDate!.month.toString().padLeft(2, '0')}/${_fromDate!.year}'
                            : 'Sélectionner une date',
                        style:
                            FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),
                      ),
                      Icon(Icons.calendar_today,
                          color: ColorHelper.buttonBrown),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Date de fin",
                style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),
                  color: ColorHelper.textTitle,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _toDate ?? DateTime.now(),
                    firstDate: _fromDate ?? DateTime(2020),
                    lastDate: DateTime.now(),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary: ColorHelper.buttonBrown,
                            onPrimary: Colors.white,
                            surface: Colors.white,
                            onSurface: Colors.black,
                          ),
                          textButtonTheme: TextButtonThemeData(
                            style: TextButton.styleFrom(
                              foregroundColor: ColorHelper.buttonBrown,
                            ),
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (date != null) {
                    setState(() {
                      _toDate = date;
                    });
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: ColorHelper.borderButton),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _toDate != null
                            ? '${_toDate!.day.toString().padLeft(2, '0')}/${_toDate!.month.toString().padLeft(2, '0')}/${_toDate!.year}'
                            : 'Sélectionner une date',
                        style:
                            FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),
                      ),
                      Icon(Icons.calendar_today,
                          color: ColorHelper.buttonBrown),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterContent() {
    switch (widget.filterType) {
      case FilterType.sort:
        return _buildSortFilter();
      case FilterType.regions:
        return _buildRegionsFilter();
      case FilterType.municipalities:
        return _buildMunicipalitiesFilter();
      case FilterType.said:
        return _buildSaidFilter();
      case FilterType.sections:
        return _buildSectionsFilter();
      case FilterType.parcelNumbers:
        return _buildParcelNumbers();
      case FilterType.dateRange:
        return _buildDateRangeFilter();
      case FilterType.surveyType:
        return _buildSurveyTypeFilter();
      case FilterType.surveyStatus:
        return _buildSurveyStatusFilter();
      case null:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  dynamic _getSelectedValue() {
    final currentFilters = getCtx()!.read<SurveyCubit>().state.currentFilter;
    switch (widget.filterType) {
      case FilterType.sort:
        return _selectedSortOption;
      case FilterType.regions:
        if (currentFilters != null) {
          currentFilters.removeWhere((filter) =>
              filter is List && filter.length >= 3 && filter[0] == 'region');
        }
        currentFilters?.add(["region", "like", _selectedRegion]);
        getCtx()!.read<SurveyCubit>().state.saidList?.clear();
        // getCtx()!.read<SurveyCubit>().updateFilter(filter: ["region", "like", _selectedRegion]);


      case FilterType.municipalities:

        if (currentFilters != null) {
          currentFilters.removeWhere((filter) =>
              filter is List &&
              filter.length >= 3 &&
              filter[0] == 'municipality');
        }
      if((_selectedMunicipality??"").isNotEmpty) {
        currentFilters?.add(["municipality", "like", _selectedMunicipality]);

        // getCtx()!.read<SurveyCubit>().updateFilter(filter: ["municipality", "like", _selectedMunicipality]);

      }

      case FilterType.said:
        if((_selectedSaid??[]).isNotEmpty) {
          getCtx()!.read<SurveyCubit>().addSaidList(_selectedSaid ?? []);

          // getCtx()!.read<SurveyCubit>().updateFilter(filter: ["municipality", "like", _selectedMunicipality]);

        }
      case FilterType.sections:
        if (currentFilters != null) {
          currentFilters.removeWhere((filter) =>
              filter is List && filter.length >= 3 && filter[0] == 'section');
        }

        if((_selectedSections??[]).isNotEmpty){
          // getCtx()!
          //     .read<SurveyCubit>()
          //     .state
          //     .currentFilter
          //     ?.add(["section", "in", _selectedSections]);
          currentFilters?.add( ["section", "in", _selectedSections]);

          // getCtx()!.read<SurveyCubit>().updateFilter(filter: ["section", "in", _selectedSections]);

        }

      case FilterType.parcelNumbers:
        getCtx()!
            .read<SurveyCubit>()
            .state
            .currentFilter?.removeWhere((f) => f[0] == 'cadastral_parcel_number');
        if ((_selectedParcelNumbers ?? []).isNotEmpty) {
          currentFilters?.add(  ["cadastral_parcel_number", "in", _selectedParcelNumbers]);


        }

      case FilterType.dateRange:
        if (currentFilters != null) {
          currentFilters.removeWhere((filter) =>
              filter is List &&
              filter.length >= 3 &&
              filter[0] == 'created_datetime');
        }
        currentFilters?.add( [
            "created_datetime",
            "Between",
            [
              formatDate(_fromDate ?? DateTime.now()).toString(),
              formatDate(_toDate ?? DateTime.now()).toString()
            ]

          ]);

      case FilterType.surveyType:
        getCtx()!.read<SurveyCubit>().updateSurveyType(_selectedSurveyType);
      case FilterType.surveyStatus:
        getCtx()!.read<SurveyCubit>().updateSurveyStatus(_selectedType);

      case null:
        throw UnimplementedError();
    }
  }


  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      top: false,
      minimum: EdgeInsets.only(bottom: Responsive.padding(context, 3)),
      child: Scaffold(
        appBar: AppBar(
            title: Text(
          'Filtre',
          style: FontHelper.subtitleStyle(color: Colors.black),
          textAlign: TextAlign.center,
        )),
        body: Column(
          children: [
            Expanded(
              child: _buildFilterContent(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MyButton(
                    width: Responsive.boxW(context, 45),
                    height: Responsive.boxH(context, 5),
                    // style: ElevatedButton.styleFrom(
                    //   backgroundColor: Colors.grey[300],
                    // ),
                    borderColor: ColorHelper.borderButton,
                    onPressed: () {
                      Navigator.pop(context); // Cancel
                    },
                    child: Text(
                      'Annuler',
                      style:
                          FontHelper.subtitleStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.buttonBrown),
                    ),
                  ),
                  MyButton(
                    gradient: LinearGradient(colors: [
                      ColorHelper.buttonBrown,
                      ColorHelper.buttonBrown
                    ]),
                    width: Responsive.boxW(context, 45),
                    height: Responsive.boxH(context, 5),
                    onPressed: () async {
                     _getSelectedValue();
                      if(widget.filterType==FilterType.sections){
                        String? sections=_selectedSections?.join(",");
                        await getCtx()!.read<SurveyCubit>().getParcelNumbers(sections);
                      }

                      getCtx()!.read<SurveyCubit>().updateFilter(sort: _selectedSortOption);
                      print(getCtx()!.read<SurveyCubit>().state.currentFilter);
                      if (widget.isFilterApply ?? false) {
                        getCtx()!.read<SurveyCubit>().state.filterOn = true;
                        getCtx()!
                            .read<SurveyCubit>()
                            .getCadastralParcelsWithFilters();
                      }

                      Navigator.pop(context); // Apply
                    },
                    child: Text('Appliquer',
                        style: FontHelper.subtitleStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.white)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
