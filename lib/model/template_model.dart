class EnterPriseData {
  String? companyName;
  Map<String, dynamic>? formPostData;

  EnterPriseData({
    this.formPostData = const {},
    this.companyName,
  });
}

class Template {
  TemplateDocs? data;
  List<CustomTemplateData>? customTemplateData;

  Template({this.data, this.customTemplateData});

  Template.fromJson(json) {
    if (json['docs'] != null) {
      data = TemplateDocs.fromJson(json['docs']);
      customTemplateData = [];

      // Define the field names and their corresponding keys
      final List<String> fieldNames = [
        'tax_payer',
        'head_office',
        'activity',
        'observation'
      ];

      // Initialize the data range dictionary
      final Map<String, Map<String, int?>> dataRangeDict = {
        'tax_payer': {'start': null, 'end': null},
        'head_office': {'start': null, 'end': null},
        'activity': {'start': null, 'end': null},
        'observation': {'start': null, 'end': null},
      };

      // Populate the data range dictionary and field names
      for (int i = 0; i < (data?.docs![0].fields!.length ?? 0); i++) {
        final field = data?.docs![0].fields![i];
        switch (field?.fieldName) {
          case 'taxpayer_identification_tab':
            dataRangeDict['tax_payer']!['start'] = i + 1;

            break;
          case 'registered_office_and_property_owner':
            dataRangeDict['tax_payer']!['end'] = i;
            dataRangeDict['head_office']!['start'] = i + 1;
            {}
            break;
          case 'activities_tab':
            dataRangeDict['head_office']!['end'] = i;
            dataRangeDict['activity']!['start'] = i + 1;
            break;
          case 'additional_details_tab':
            dataRangeDict['activity']!['end'] = i;
            dataRangeDict['observation']!['start'] = i + 1;
            break;
          case 'workflow_details_tab':
            dataRangeDict['observation']!['end'] = i ;
            break;
        }
      }

      // Create CustomTemplateData using a loop
      for (int i = 0; i < fieldNames.length; i++) {
        final key = fieldNames[i];
        customTemplateData?.add(CustomTemplateData(
          fieldName: key,
          fields: data?.docs![0].fields?.sublist(
              dataRangeDict[key]!['start'] ?? 0,
              dataRangeDict[key]!['end'] ?? data?.docs![0].fields!.length),
        ));
      }
    }
  }
}

class TemplateDocs {
  List<TemplateData>? docs;

  TemplateDocs({this.docs});

  TemplateDocs.fromJson(json) {
    if (json != null) {
      if (json is Map) {
        docs = <TemplateData>[];
        docs?.add(TemplateData.fromJson(json["data"]));
      } else {
        docs = <TemplateData>[];
        json.forEach((v) {
          docs!.add(TemplateData.fromJson(v));
        });
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (docs != null) {
      data['docs'] = docs!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CustomTemplateData {
  String? fieldName;
  List<Fields>? fields;

  CustomTemplateData({this.fieldName, this.fields});
}

class TemplateData {
  List<Fields>? fields;
  Map<String, dynamic>? mMessages;

  TemplateData({this.fields, this.mMessages});

  TemplateData.fromJson(Map<String, dynamic> json) {
    mMessages = json['__messages'] != null ? (json['__messages']) : null;
    if (json['fields'] != null) {
      fields = (json['fields'] as List)
          .map((field) => Fields.fromJson(field, json))
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'fields': fields?.map((field) => field.toJson()).toList(),
    };
  }
}

class Fields {
  String? fieldName;
  String? label;
  String? fieldType;
  int? hidden;
  int? required;
  int? readOnly;
  String? docType;
  List<String>? options;
  String? description;

  Fields({
    this.fieldName,
    this.label,
    this.fieldType,
    this.hidden,
    this.required,
    this.readOnly,
    this.docType,
    this.options,
    this.description,
  });

  Fields.fromJson(Map<String, dynamic> json, data) {
    String labelKey = json['label'] ?? "";
    // Map the label to the corresponding message in __messages if exists
    label = (data['__messages'] != null && data['__messages'][labelKey] != null)
        ? data['__messages'][labelKey]
        : labelKey;

    fieldName = json['fieldname'] ??
        'defaultFieldName'; // Provide a default if fieldname is null

    fieldType =
        json['fieldname'] == "cadastral_parent" ? "data" : json['fieldtype'];
    hidden = json['hidden'];
    required = json['reqd'];
    readOnly = json['read_only'];
    docType = json['doctype'];
    if (json['options'] != null) {
      var optionData = splitStringByNewline(json['options'], data);
      options = optionData;
    }
    // description = json['description'];
  }

  Map<String, dynamic> toJson() {
    return {
      'fieldname': fieldName,
      'label': label,
      'fieldtype': fieldType,
      'reqd': required,
      'read_only': readOnly,
      'doctype': docType,
      'options': options,
      'description': description,
    };
  }
}

class Messages {
  String? activities;
  String? additionalInformation;
  String? industry;
  String? location;
  String? no;
  String? owner;
  String? property;
  String? systemManager;
  String? yes;
  String?
      residentialSingleFamilyHomeApartmentMultiFamilyBuildingSecondaryResidenceTownhouse;
  String?
      publicAdministrativeBuildingTrainStationAirportSportsCenterConcertHall;
  String? mixedResidentialAndCommercialBuildingResidentialComplexWithShops;
  String? institutionalSchoolHospitalTownHallUniversityLibraryMedicalCenter;
  String? industrialFactoryHangarLogisticsBuildingProductionSite;
  String?
      commercialStoreOfficeShoppingCenterHotelRestaurantWarehouseCoworkingSpace;
  String? agriculturalFarmAgriculturalBuildingBarnGreenhouse;
  String? singleMemberSimplifiedJointStockCompany;
  String? singlePersonPublicLimitedCompany;
  String? realEstateRentalCivilCompany;
  String? jointVenture;
  String? specialCivilCompany;
  String? singlePersonLimitedLiabilityCompany;
  String? opcvmMutualFunds;
  String? miscellaneous;
  String? internationalOrganizations;
  String? economicInterestGrouping;
  String? cooperative;
  String? liaisonOffice;
  String? deFactoCompany;
  String? generalPartnership;
  String? realEstateAllocationCivilCompany;
  String? realEstateConstructionAndSaleCivilCompany;
  String? jointOwnership;
  String? realEstateManagementCivilCompany;
  String? civilSociety;
  String? association;
  String? limitedPartnershipWithShares;
  String? branches;
  String? limitedPartnership;
  String? civilCompanyOfMeans;
  String? professionalPartnership;
  String? decentralizedPublicAuthorities;
  String? nationalPublicAuthorities;
  String? publicIndustrialAndCommercialEstablishment;
  String? semiPublicCompany;
  String? nonGovernmentalOrganizations;
  String? publicAdministrativeEstablishment;
  String? stateOwnedCompany;
  String? limitedLiabilityCompany;
  String? naturalPerson;
  String? other;
  String? maintenanceOfComputerHardwareOfficeEquipmentAndOtherAppliances;
  String? waterCatchmentTreatmentAndDistributionDistributedDrinkingWater;
  String?
      manufactureOfAudiovisualAndCommunicationsEquipmentTelevisionRadioCamerasVideoFixedAndMobileTelephonesEtc;
  String? manufactureOfSpecialPurposeMachinery;
  String?
      cementWorksConcreteOrStoneStructuresAsphaltProductsBituminousProductsEtc;
  String? smallMaquisGarbaAllocoKioskBraisedMeatBraisedFishEtc;
  String? fishSeaFishFreshwaterFishFreshOrChilledFishFryAndFarmedFish;
  String? poultryFarmingFarmingOfChickensGuineaFowlTurkeysQuailEtc;
  String? oilseedCropsPalmCoconutCopraSheaSoy;
  String?
      activitiesAncillaryToBreedingArtificialInseminationEtcAndAllServicesRenderedToBreedersExcludingVeterinaryServices;
  String? otherPersonalServicesFuneralServicesOtherThanBodyTransportEtc;
  String?
      employerProfessionalReligiousPoliticalTradeUnionSportsAndRecreationalOrganizationsNGOsSportsClubsEtc;
  String? streetCleaningAndWasteManagement;
  String? manufactureOfPhytosanitaryAndInsecticideProducts;
  String?
      manufactureOfAssembledWoodenArticlesPackagingAndMiscellaneousWoodenObjects;
  String? weavingJerseyManufacturingAndTextileFinishingDyeingPrinting;
  String? manufactureOfFruitAndVegetableProductsJuicesAndPreserves;
  String? productionOfRefinedOilsMargarinesAndFats;
  String? saleOfGeneralMerchandiseOtherGeneralTrade;
  String? tradeInOtherElectricalAndElectronicEquipment;
  String?
      tradeInHouseholdAppliancesRadioTelevisionOtherDomesticEquipmentAndSpareParts;
  String? tradeInNewAndSecondHandClothingThriftShop;
  String? salesOfUsedAutomotivePartsAndAccessoriesAndOtherEngines;
  String? tradeInAgriculturalForestryAndIndustrialEquipment;
  String? buyerOfAgriculturalAndProcessingProducts;
  String?
      finishingWorkTilingAndOtherFloorAndWallCoveringsJoineryGlazingPaintingEtc;
  String? funeralServicesMortuaryActivitiesOtherThanMortuaryTransportHearse;
  String? washingCarsCarpetsAndMiscellaneous;
  String? railTransport;
  String? maintenanceOfNetworksTelephoneElectricalITEtc;
  String? machineMaintenanceAndRepair;
  String? electricityGenerationCollectionTransmissionAndDistribution;
  String? manufactureOfOtherTransportEquipmentTrailersEtc;
  String? manufactureOfMedicalInstrumentsOpticsGlassesLensesAndWatchesEtc;
  String? manufactureOfGeneralPurposeMachineryAndMechanicalAppliances;
  String? manufactureOfOtherNonMetallicMineralProductsCeramicsFiredBricksEtc;
  String? manufactureOfPaintsVarnishesAdditivesAndPrintingInks;
  String? manufactureOfPharmaceuticalProducts;
  String? printingReproductionScreenPrintingCalligraphy;
  String? sawingSawmillsEtcSlicingPeelingVeneeringPlaningWoodImpregnation;
  String? clothingIndustry;
  String? nonAlcoholicBeverageProductionIncludingMineralWater;
  String? manufactureOfOtherNonDairyFoodProducts;
  String? productionOfPackagedMilkLiquidPowder;
  String? crudeOilAndOilcakeProduction;
  String? stationeryAndOfficeSuppliesBookstore;
  String?
      tradeInTelecommunicationsEquipmentAndAccessoriesFixedAndMobileTelephonesFaxMachinesEtc;
  String? hardwareDrugstorePaintThinnerColorantsEtc;
  String? salesOfCrockeryKitchenUtensilsAndContainers;
  String? tradeInNewAndSecondHandShoesAndFootwear;
  String? tradeInSanitaryMaterialsAndEquipment;
  String? oilCompaniesDistributingFuelsAndLubricants;
  String? salesOfAutomotivePartsAndAccessoriesAndOtherEngines;
  String? tradeInFishAndOtherSeawaterAndInlandSpecies;
  String? otherExportsSheaMahoganyCashewEtc;
  String? pineappleExports;
  String? generalTradeInImportedProducts;
  String? generalBuildingMaintenanceElectricityPaintingWaterproofing;
  String? civilEngineeringRoadConstructionEngineeringStructuresAndNetworksEtc;
  String? sitePreparationEarthworksEtc;
  String? manufacturerOfSoapsAndCosmetics;
  String? couturierModelMakerStylist;
  String? blacksmith;
  String? plasterer;
  String? buildingWaterproofing;
  String? machineOperator;
  String?
      otherFisheriesAndAquacultureFishFarmingTurtlesCrocodilesShellfishAndOtherMarineProductsSeaweedNaturalSpongesEtc;
  String? activitiesRelatedToFishingFishFarmingAndAquaculture;
  String? animalProductsEggsHoneyFreshMilkHuntingProductsEtc;
  String? horticulturePlantsAndSeedsFlowersCuttingsEtc;
  String? pineappleCultivation;
  String? cultivationOfOtherFoodCrops;
  String? cerealCropsIncludingWheat;
  String? tuberCultivationAndProcessing;
  String? growingAndProcessingOranges;
  String? soyAndSheaCultivationAndProcessing;
  String? publicEducationUniversitiesGrandesColes;
  String?
      recreationalCulturalAndSportingActivitiesSportsCentersGymnasiumsSportFishingYachtClubsEtc;
  String? cyberCafWordProcessingAndPhotocopyingPhoneBoothsCallCenters;
  String? textileWashingAndCleaningDryCleaning;
  String? agriculturalCooperatives;
  String? unknownActivity;
  String? miningContractors;
  String? researchAndDevelopmentInAgronomy;
  String? medicalAndPharmaceuticalRD;
  String? oilSuppliers;
  String? otherActivitiesITDataProcessingBankingRecruitmentAgenciesEtc;
  String? architectureEngineeringAndOtherTechnicalActivitiesTechnicalConsulting;
  String? legalAccountingTaxManagementConsultingAndDebtCollectionServices;
  String? iTConsultingAndSoftwareDevelopment;
  String? otherRentals;
  String?
      rentalOfPersonalAndHouseholdGoodsNECVideotapesCassettesFurnitureHouseholdEquipment;
  String? laborRental;
  String? constructionEquipmentRental;
  String? rentalOfCivilEngineeringEquipment;
  String? rentalOfOfficeMachinesAndComputerEquipment;
  String? rentalOfMachineryAndEquipmentNCAAgriculturalEquipment;
  String? rentalOfTransportEquipment;
  String? homeownersIndividuals;
  String? servicesProvidedByNonTradingPropertyCompanies;
  String? rentalOfRealEstateAndProductionOfHousingServicesRealEstateAgencies;
  String? moneyTransferCompanies;
  String? leasingCompanies;
  String? exchangeOffices;
  String? shareholdingCompanies;
  String? microfinanceInstitutionsFinancialCooperatives;
  String? financialAndInsuranceAuxiliaryActivitiesBrokerageEtc;
  String? insuranceAndReinsuranceExceptSocialSecurity;
  String? banks;
  String? financialAndStockMarketIntermediation;
  String? telecommunicationsInternetServiceProviders;
  String? postalAndCourierActivities;
  String? otherAuxiliaryTransportActivitiesBunkeringEtc;
  String? cashAndParcelTransport;
  String? freightTransportOrganizations;
  String? travelAgenciesMarketingOfAirAndSeaTicketsTouristGuidesEtc;
  String? airportActivitiesAirportFacilitiesAirConsignorsAirspaceControlEtc;
  String? portActivitiesPilotagePortTowageMaritimeConsignment;
  String?
      operationOfTransportInfrastructuresPortsAirportsBusStationsTemporaryParkingFacilitiesTollRoadsEtc;
  String? transit;
  String? pipelineTransport;
  String? roadHaulageIncludingMortuaryTransport;
  String? intercityPassengerRoadTransport;
  String? activitiesAuxiliaryToTransportHandlingAndStorage;
  String? airTransport;
  String? maritimeAndLagoonTransport;
  String? urbanRoadPassengerTransportCabsTransportCompaniesAndOthers;
  String? tourismAndLeisure;
  String? nightclubsAndCasinos;
  String? otherRestaurantsStructuredMaquisSnackBarsShawarmaEtc;
  String? restaurantsAndBars;
  String? motelsGuestRooms;
  String? hotels;
  String? repairsToPersonalAndHouseholdGoods;
  String? maintenanceAndRepairOfBicyclesAndMotorcycles;
  String? vehicleMaintenanceAndRepairGaragesMechanicsSheetMetalWorkPainting;
  String? iceCreamProduction;
  String? productionAndDistributionOfGaseousFuels;
  String? variousIndustries;
  String?
      joineryUpholsteryManufactureOfWoodenArticlesOtherThanFurnitureDoorsWindowsWoodenPanels;
  String? furnitureManufacturing;
  String? manufactureOfVehicleAccessoriesBodyworkSeatsTiresEtc;
  String? shipbuildingAndRepair;
  String? automotiveAssembly;
  String? roadVehicleManufacturing;
  String? manufactureOfElectricalMachineryAndEquipmentNEC;
  String? manufactureOfOfficeMachineryAndComputerEquipment;
  String? homeApplianceManufacturing;
  String? manufactureOfPolesAndTowers;
  String? weldingBoilermakingMetalworkingAndMetalCoating;
  String? metalFabrication;
  String? metallurgyPrimarySteelProcessing;
  String? manufactureOfBuildingMaterials;
  String? glassesAndGlassware;
  String? plasticShoeManufacturing;
  String? manufactureOfRubberProducts;
  String? manufactureOfPlasticArticles;
  String? manufactureOfDriedRubber;
  String? otherChemicalProducts;
  String? manufactureOfSoapsDetergentsAndCosmetics;
  String? manufactureOfFertilizersAndNitrogenProducts;
  String? basicChemicalIndustry;
  String? publishingReproductionAndDistributionOfMusicalWorks;
  String? publishingOfBooksBrochuresNewspapers;
  String? paperAndCardboardIndustryInclPackaging;
  String? manufactureOfFootwearExceptPlasticFootwear;
  String? manufactureOfLeatherAndLeatherProducts;
  String? manufactureOfOtherTextileProducts;
  String? textileFiberAndYarnManufacturing;
  String? tobaccoIndustryManufactureOfTobaccoProducts;
  String? productionOfOtherAlcoholicBeveragesWineChampagneGinEtc;
  String? brewingAndMalting;
  String? otherDairyIndustries;
  String? butterAndCheeseProduction;
  String? confectionerySweetsEtc;
  String? sugarProductionRawOrRefinedCaneSugarSugarSyrup;
  String? cookies;
  String? pastries;
  String? pastaManufacturing;
  String? bakery;
  String? coffeeProcessing;
  String? cocoaProcessingAndChocolateFactories;
  String? otherCerealBasedProducts;
  String? cattleFeedProduction;
  String? wheatFlourProduction;
  String? fishAndFishProductsIndustry;
  String? meatAndMeatProductsIndustryRawHidesAndSkinsEtc;
  String? manufactureOfLubricantsAndOtherPetroleumProducts;
  String? bitumenProduction;
  String? oilRefining;
  String? extractionOfOtherProducts;
  String? rawSaltExtraction;
  String?
      extractionOfPreciousMetalsGoldSilverEtcPreciousStonesDiamondsEmeraldsRubiesEtc;
  String? explorationAndExtractionOfHydrocarbonsAndNaturalGas;
  String? fruitAndCerealProcessing;
  String? cottonProcessing;
  String? riceMilling;
  String? coffeeAndCocoaProcessing;
  String? tradeInPackagingAndOtherPlastics;
  String? tradeInBeveragesWinesAndSpiritsCellarsDepotsSubDepot;
  String? layoutDecoration;
  String? toyTrade;
  String? jewelryWatchesGiftsLuxuryGoods;
  String? tradeInNaturalAndArtificialFlowers;
  String? otherSpecialtyStores;
  String? departmentStoresAndChainStores;
  String? officeFurnitureAndEquipment;
  String? tradeInMusicalInstrumentsAndConsumablesRecordsAudioCassettesEtc;
  String? tradeInComputerHardwareAndConsumables;
  String? saleOfPhotographicAndCinematographicEquipmentAndVideoCassettes;
  String? opticalEyewear;
  String? tradeInRechargeCardsTelecomsElectronicBankingEtc;
  String? tradeInElectricalSanitaryAndPlumbingMaterials;
  String? tradeInMetalsBuildingMaterialsAndBricksIronSheetMetalEtc;
  String? tradeInCoalAndFirewood;
  String? tradeInFlatPackFurnitureAndAssembledWoodProducts;
  String? timberTradeOtherThanExportsLogsLumberPlywood;
  String? leatherGoodsTravelGoods;
  String? clothingAccessories;
  String? tradeInFabricsAndLoincloths;
  String? pharmaciesTradeInPharmaceuticalAndVeterinaryProducts;
  String? tradeInFertilizersInsecticidesAndOtherChemicalProducts;
  String? perfumeryAndSalesOfBeautyAndCosmeticProducts;
  String? serviceStations;
  String? domesticGasTrade;
  String? tradeInIndustrialEquipmentAndSupplies;
  String? usedVehicleSales;
  String? saleOfCyclesMotorcyclesAndAccessories;
  String? tradeInNewMotorVehicles;
  String? livestockTradeBeefMuttonGoatsEtc;
  String? poultryAndPoultryProductsEggs;
  String? butcherSAndDelicatessen;
  String? latexExport;
  String? exportsOfPalmOilPeanutsSoybeansCottonCoconutEtc;
  String? cottonExports;
  String? bananaExports;
  String? timberExports;
  String? coffeeAndCocoaExports;
  String? petFoodTrade;
  String? livestockFeedTrade;
  String? groceryAndBreadDistribution;
  String? riceAndSugarTrade;
  String? generalFoodAndConvenienceProductsBoutiqueSupermarketEtc;
  String? foodAndTobacco;
  String? otherBuildingWork;
  String? installationWorkElectricityPlumbingTelephonyEtc;
  String? buildingConstructionMasonryStructuralWorkRepairs;
  String? realEstatePromotions;
  String? otherPublicWorks;
  String? drillingAndSounding;
  String? shoeShine;
  String? petGroomer;
  String? dyerLaunderer;
  String? traditionalPharmacopoeia;
  String? naturotherapist;
  String? masseur;
  String? esthetician;
  String? hairdresser;
  String? hatter;
  String? bonnetier;
  String? upholsterer;
  String? flooring;
  String? potter;
  String? artistPainter;
  String? decorativePainter;
  String? florist;
  String? pictureFramer;
  String? decorator;
  String? ceramist;
  String? latheMill;
  String? applianceAndElectronicsRepairer;
  String? cycleAndMotorcycleRepairer;
  String? vulcanizer;
  String? carRepairersSmallGaragesEtc;
  String? watchmaker;
  String? refrigerationSpecialist;
  String?
      manufacturerAndRepairerOfPlasticObjectsFlowerPotsMannequinsTarpaulinsSailsEtc;
  String? manufacturerOfTextileArticlesWeaversEtc;
  String? electricalTechnician;
  String? boilermaker;
  String? newspaperDispenser;
  String? screenPrinter;
  String? reporterPhotographerCameraman;
  String? graphicDesigner;
  String? charcoalProducer;
  String? tanner;
  String? woodturner;
  String? sculptor;
  String? jeweller;
  String? canoeBuilderAndRepairer;
  String? manufacturerOfCratesAndPackaging;
  String? carpenterCoffinMaker;
  String? leatherGoods;
  String? marbleMason;
  String? stoneEngraver;
  String? foundry;
  String? locksmith;
  String? ironmonger;
  String? cabinetmaker;
  String? shoemaker;
  String? plumber;
  String? housePainter;
  String? tileAndBrickManufacturer;
  String? mason;
  String? refrigerationTechnician;
  String? electronicElectrician;
  String? rooferSheetMetalTiles;
  String? carpenter;
  String? tilesetter;
  String? glazier;
  String? staffer;
  String? pipefitter;
  String? waterBaggingAndIceMaker;
  String? manufacturerOfBeveragesAlcoholicAndNonAlcoholic;
  String? oilProducer;
  String? fishSmoker;
  String? manufacturerOfAttiK;
  String? cerealVegetableAndTuberGrindersCoffeeAndCocoaDecorticatorsEtc;
  String? iceCreamMakerCurdManufacturer;
  String? pastryCook;
  String? baker;
  String? delicatessen;
  String? boucherChevillardButcher;
  String?
      activitiesAncillaryToAgricultureCropTreatmentAndProtectionLandPreparationEtc;
  String?
      breedingOfEquinesAndOtherAnimalsHorsesDogsSnailsOstrichesAndOtherLandAnimalsNotClassifiedElsewhere;
  String? pigFarming;
  String? sheepAndGoatFarming;
  String? cattleBreeding;
  String? forestryLogsTimberFirewoodIndustrialWood;
  String? forestry;
  String? otherExportCrops;
  String? sweetBananaCultivation;
  String? cottonGrowing;
  String? growingCoffee;
  String? growingCocoa;
  String? fishingAndFishFarming;
  String? fruitGrowing;
  String? growingVegetablesAndCondiments;
  String? tuberAndPlantainCultivation;
  String? otherCropsAndProcessingOfAgriculturalProducts;
  String? rubberTreeCultivationAndProcessing;
  String? cottonGrowingAndProcessing;
  String? growingAndProcessingSugarCane;
  String? growingAndProcessingCereals;
  String? growingAndProcessingOtherFruitsAndVegetables;
  String? mangoGrowingAndProcessing;
  String? pineappleGrowingAndProcessing;
  String? otherOilseedCropsAndProcessing;
  String? coconutAndCopraGrowingAndProcessing;
  String? growingAndProcessingPalmNuts;
  String? compulsorySocialSecurityCGRAE;
  String? otherPublicPrerogativeServices;
  String? publicHealthUniversityHospitalsHospitalsHealthCentersOthers;
  String? economicAdministrationEPICEPAResearchInstitutes;
  String? generalAdministrationInstitutionsEtc;
  String? domesticServices;
  String? gamblingCasinoPMULOTOEtc;
  String? activitiesOfMediaLibrariesMuseumsNatureReservesZooNationalParksEtc;
  String? photoLab;
  String? showPromotion;
  String? radioAndTelevisionIncludingLocal;
  String? filmActivities;
  String? pressAgencies;
  String? coutureAndHauteCouture;
  String? hairdressingBeautyCare;
  String? pruning;
  String? sewageTreatmentSewageCompaniesGarbageCollectorsCivilEngineeringEtc;
  String? socialActionCNPSEtc;
  String? veterinaryServices;
  String?
      humanHealthClinicsMedicalOrDentalPracticesLocalInfirmariesBiologicalAnalysisLaboratoriesEtc;
  String?
      continuingEducationAndOtherTeachingActivitiesDrivingSchoolSewingSchoolMusicDanceEtc;
  String? generalAndVocationalHigherEducation;
  String? generalAndVocationalSecondaryEducation;
  String? preSchoolAndPrimaryEducation;
  String? holdings;
  String? liaisonOffices;
  String? otherServicesAerialPhotographyEtc;
  String? privateDetectives;
  String? surveillanceSecurityAndGuarding;
  String? cleaningOfPremisesAndAreas;
  String? hostessAndModel;
  String? advertisingProductPromotion;
  String? carInspection;
  String? qualityControl;
  String? designOffice;
  String? socialScienceResearchAndDevelopmentEtc;
  String? services;
  String? trade;
  String? microenterpriseRegime;
  String? entrepreneurshipRegime;
  String? flatRateTaxForSmallTradersAndCraftsmen;
  String? transportersRegime;
  String? withoutAPlan;
  String? employersScheme;
  String? nonCommercialProfitsRegime;
  String? lumpSumTaxRegime;
  String? simplifiedRealTaxRegime;
  String? standardRealTaxRegime;
  String? createEnterprise;
  String? createdDateTime;
  String? cadastralParcelAddress;
  String? cadastralParcel;
  String? secondaryEstablishments;
  String? photosAndDocuments;
  String? taxRegime;
  String? turnover;
  String? numberOfEmployees;
  String? numberOfEstablishments;
  String? detailsOfSecondaryActivities;
  String? secondaryActivities;
  String? detailsOfTheMainActivity;
  String? activityType;
  String? startOfActivity;
  String? shareCapital;
  String? shareholderEmail;
  String? shareholderTelephone;
  String? nCC;
  String? lastNameAndFirstName;
  String? shareholderOrAssociate;
  String? occupationType;
  String? annualRentalValue;
  String? natureOfPremises;
  String? pADAAddressingProjectForRoadsAndPublicPlacesInTheDistrictOfAbidjan;
  String? uniqueLandIdentifierOfIvoryCoast;
  String? headOfficeOwner;
  String? nCCTAN;
  String? managerTelephone;
  String? nCCTaxpayerAccountNumber;
  String? postalAddress;
  String? email;
  String? telephone;
  String? rCCMTradeAndPersonalPropertyCreditRegister;
  String? legalForm;
  String? legalEntity;
  String? enterpriseCreationTime;
  String? acronym;
  String? nameOrBusinessName;
  String? taxpayerIdentification;

  Messages(
      {this.activities,
      this.additionalInformation,
      this.industry,
      this.location,
      this.no,
      this.owner,
      this.property,
      this.systemManager,
      this.yes,
      this.residentialSingleFamilyHomeApartmentMultiFamilyBuildingSecondaryResidenceTownhouse,
      this.publicAdministrativeBuildingTrainStationAirportSportsCenterConcertHall,
      this.mixedResidentialAndCommercialBuildingResidentialComplexWithShops,
      this.institutionalSchoolHospitalTownHallUniversityLibraryMedicalCenter,
      this.industrialFactoryHangarLogisticsBuildingProductionSite,
      this.commercialStoreOfficeShoppingCenterHotelRestaurantWarehouseCoworkingSpace,
      this.agriculturalFarmAgriculturalBuildingBarnGreenhouse,
      this.singleMemberSimplifiedJointStockCompany,
      this.singlePersonPublicLimitedCompany,
      this.realEstateRentalCivilCompany,
      this.jointVenture,
      this.specialCivilCompany,
      this.singlePersonLimitedLiabilityCompany,
      this.opcvmMutualFunds,
      this.miscellaneous,
      this.internationalOrganizations,
      this.economicInterestGrouping,
      this.cooperative,
      this.liaisonOffice,
      this.deFactoCompany,
      this.generalPartnership,
      this.realEstateAllocationCivilCompany,
      this.realEstateConstructionAndSaleCivilCompany,
      this.jointOwnership,
      this.realEstateManagementCivilCompany,
      this.civilSociety,
      this.association,
      this.limitedPartnershipWithShares,
      this.branches,
      this.limitedPartnership,
      this.civilCompanyOfMeans,
      this.professionalPartnership,
      this.decentralizedPublicAuthorities,
      this.nationalPublicAuthorities,
      this.publicIndustrialAndCommercialEstablishment,
      this.semiPublicCompany,
      this.nonGovernmentalOrganizations,
      this.publicAdministrativeEstablishment,
      this.stateOwnedCompany,
      this.limitedLiabilityCompany,
      this.naturalPerson,
      this.other,
      this.maintenanceOfComputerHardwareOfficeEquipmentAndOtherAppliances,
      this.waterCatchmentTreatmentAndDistributionDistributedDrinkingWater,
      this.manufactureOfAudiovisualAndCommunicationsEquipmentTelevisionRadioCamerasVideoFixedAndMobileTelephonesEtc,
      this.manufactureOfSpecialPurposeMachinery,
      this.cementWorksConcreteOrStoneStructuresAsphaltProductsBituminousProductsEtc,
      this.smallMaquisGarbaAllocoKioskBraisedMeatBraisedFishEtc,
      this.fishSeaFishFreshwaterFishFreshOrChilledFishFryAndFarmedFish,
      this.poultryFarmingFarmingOfChickensGuineaFowlTurkeysQuailEtc,
      this.oilseedCropsPalmCoconutCopraSheaSoy,
      this.activitiesAncillaryToBreedingArtificialInseminationEtcAndAllServicesRenderedToBreedersExcludingVeterinaryServices,
      this.otherPersonalServicesFuneralServicesOtherThanBodyTransportEtc,
      this.employerProfessionalReligiousPoliticalTradeUnionSportsAndRecreationalOrganizationsNGOsSportsClubsEtc,
      this.streetCleaningAndWasteManagement,
      this.manufactureOfPhytosanitaryAndInsecticideProducts,
      this.manufactureOfAssembledWoodenArticlesPackagingAndMiscellaneousWoodenObjects,
      this.weavingJerseyManufacturingAndTextileFinishingDyeingPrinting,
      this.manufactureOfFruitAndVegetableProductsJuicesAndPreserves,
      this.productionOfRefinedOilsMargarinesAndFats,
      this.saleOfGeneralMerchandiseOtherGeneralTrade,
      this.tradeInOtherElectricalAndElectronicEquipment,
      this.tradeInHouseholdAppliancesRadioTelevisionOtherDomesticEquipmentAndSpareParts,
      this.tradeInNewAndSecondHandClothingThriftShop,
      this.salesOfUsedAutomotivePartsAndAccessoriesAndOtherEngines,
      this.tradeInAgriculturalForestryAndIndustrialEquipment,
      this.buyerOfAgriculturalAndProcessingProducts,
      this.finishingWorkTilingAndOtherFloorAndWallCoveringsJoineryGlazingPaintingEtc,
      this.funeralServicesMortuaryActivitiesOtherThanMortuaryTransportHearse,
      this.washingCarsCarpetsAndMiscellaneous,
      this.railTransport,
      this.maintenanceOfNetworksTelephoneElectricalITEtc,
      this.machineMaintenanceAndRepair,
      this.electricityGenerationCollectionTransmissionAndDistribution,
      this.manufactureOfOtherTransportEquipmentTrailersEtc,
      this.manufactureOfMedicalInstrumentsOpticsGlassesLensesAndWatchesEtc,
      this.manufactureOfGeneralPurposeMachineryAndMechanicalAppliances,
      this.manufactureOfOtherNonMetallicMineralProductsCeramicsFiredBricksEtc,
      this.manufactureOfPaintsVarnishesAdditivesAndPrintingInks,
      this.manufactureOfPharmaceuticalProducts,
      this.printingReproductionScreenPrintingCalligraphy,
      this.sawingSawmillsEtcSlicingPeelingVeneeringPlaningWoodImpregnation,
      this.clothingIndustry,
      this.nonAlcoholicBeverageProductionIncludingMineralWater,
      this.manufactureOfOtherNonDairyFoodProducts,
      this.productionOfPackagedMilkLiquidPowder,
      this.crudeOilAndOilcakeProduction,
      this.stationeryAndOfficeSuppliesBookstore,
      this.tradeInTelecommunicationsEquipmentAndAccessoriesFixedAndMobileTelephonesFaxMachinesEtc,
      this.hardwareDrugstorePaintThinnerColorantsEtc,
      this.salesOfCrockeryKitchenUtensilsAndContainers,
      this.tradeInNewAndSecondHandShoesAndFootwear,
      this.tradeInSanitaryMaterialsAndEquipment,
      this.oilCompaniesDistributingFuelsAndLubricants,
      this.salesOfAutomotivePartsAndAccessoriesAndOtherEngines,
      this.tradeInFishAndOtherSeawaterAndInlandSpecies,
      this.otherExportsSheaMahoganyCashewEtc,
      this.pineappleExports,
      this.generalTradeInImportedProducts,
      this.generalBuildingMaintenanceElectricityPaintingWaterproofing,
      this.civilEngineeringRoadConstructionEngineeringStructuresAndNetworksEtc,
      this.sitePreparationEarthworksEtc,
      this.manufacturerOfSoapsAndCosmetics,
      this.couturierModelMakerStylist,
      this.blacksmith,
      this.plasterer,
      this.buildingWaterproofing,
      this.machineOperator,
      this.otherFisheriesAndAquacultureFishFarmingTurtlesCrocodilesShellfishAndOtherMarineProductsSeaweedNaturalSpongesEtc,
      this.activitiesRelatedToFishingFishFarmingAndAquaculture,
      this.animalProductsEggsHoneyFreshMilkHuntingProductsEtc,
      this.horticulturePlantsAndSeedsFlowersCuttingsEtc,
      this.pineappleCultivation,
      this.cultivationOfOtherFoodCrops,
      this.cerealCropsIncludingWheat,
      this.tuberCultivationAndProcessing,
      this.growingAndProcessingOranges,
      this.soyAndSheaCultivationAndProcessing,
      this.publicEducationUniversitiesGrandesColes,
      this.recreationalCulturalAndSportingActivitiesSportsCentersGymnasiumsSportFishingYachtClubsEtc,
      this.cyberCafWordProcessingAndPhotocopyingPhoneBoothsCallCenters,
      this.textileWashingAndCleaningDryCleaning,
      this.agriculturalCooperatives,
      this.unknownActivity,
      this.miningContractors,
      this.researchAndDevelopmentInAgronomy,
      this.medicalAndPharmaceuticalRD,
      this.oilSuppliers,
      this.otherActivitiesITDataProcessingBankingRecruitmentAgenciesEtc,
      this.architectureEngineeringAndOtherTechnicalActivitiesTechnicalConsulting,
      this.legalAccountingTaxManagementConsultingAndDebtCollectionServices,
      this.iTConsultingAndSoftwareDevelopment,
      this.otherRentals,
      this.rentalOfPersonalAndHouseholdGoodsNECVideotapesCassettesFurnitureHouseholdEquipment,
      this.laborRental,
      this.constructionEquipmentRental,
      this.rentalOfCivilEngineeringEquipment,
      this.rentalOfOfficeMachinesAndComputerEquipment,
      this.rentalOfMachineryAndEquipmentNCAAgriculturalEquipment,
      this.rentalOfTransportEquipment,
      this.homeownersIndividuals,
      this.servicesProvidedByNonTradingPropertyCompanies,
      this.rentalOfRealEstateAndProductionOfHousingServicesRealEstateAgencies,
      this.moneyTransferCompanies,
      this.leasingCompanies,
      this.exchangeOffices,
      this.shareholdingCompanies,
      this.microfinanceInstitutionsFinancialCooperatives,
      this.financialAndInsuranceAuxiliaryActivitiesBrokerageEtc,
      this.insuranceAndReinsuranceExceptSocialSecurity,
      this.banks,
      this.financialAndStockMarketIntermediation,
      this.telecommunicationsInternetServiceProviders,
      this.postalAndCourierActivities,
      this.otherAuxiliaryTransportActivitiesBunkeringEtc,
      this.cashAndParcelTransport,
      this.freightTransportOrganizations,
      this.travelAgenciesMarketingOfAirAndSeaTicketsTouristGuidesEtc,
      this.airportActivitiesAirportFacilitiesAirConsignorsAirspaceControlEtc,
      this.portActivitiesPilotagePortTowageMaritimeConsignment,
      this.operationOfTransportInfrastructuresPortsAirportsBusStationsTemporaryParkingFacilitiesTollRoadsEtc,
      this.transit,
      this.pipelineTransport,
      this.roadHaulageIncludingMortuaryTransport,
      this.intercityPassengerRoadTransport,
      this.activitiesAuxiliaryToTransportHandlingAndStorage,
      this.airTransport,
      this.maritimeAndLagoonTransport,
      this.urbanRoadPassengerTransportCabsTransportCompaniesAndOthers,
      this.tourismAndLeisure,
      this.nightclubsAndCasinos,
      this.otherRestaurantsStructuredMaquisSnackBarsShawarmaEtc,
      this.restaurantsAndBars,
      this.motelsGuestRooms,
      this.hotels,
      this.repairsToPersonalAndHouseholdGoods,
      this.maintenanceAndRepairOfBicyclesAndMotorcycles,
      this.vehicleMaintenanceAndRepairGaragesMechanicsSheetMetalWorkPainting,
      this.iceCreamProduction,
      this.productionAndDistributionOfGaseousFuels,
      this.variousIndustries,
      this.joineryUpholsteryManufactureOfWoodenArticlesOtherThanFurnitureDoorsWindowsWoodenPanels,
      this.furnitureManufacturing,
      this.manufactureOfVehicleAccessoriesBodyworkSeatsTiresEtc,
      this.shipbuildingAndRepair,
      this.automotiveAssembly,
      this.roadVehicleManufacturing,
      this.manufactureOfElectricalMachineryAndEquipmentNEC,
      this.manufactureOfOfficeMachineryAndComputerEquipment,
      this.homeApplianceManufacturing,
      this.manufactureOfPolesAndTowers,
      this.weldingBoilermakingMetalworkingAndMetalCoating,
      this.metalFabrication,
      this.metallurgyPrimarySteelProcessing,
      this.manufactureOfBuildingMaterials,
      this.glassesAndGlassware,
      this.plasticShoeManufacturing,
      this.manufactureOfRubberProducts,
      this.manufactureOfPlasticArticles,
      this.manufactureOfDriedRubber,
      this.otherChemicalProducts,
      this.manufactureOfSoapsDetergentsAndCosmetics,
      this.manufactureOfFertilizersAndNitrogenProducts,
      this.basicChemicalIndustry,
      this.publishingReproductionAndDistributionOfMusicalWorks,
      this.publishingOfBooksBrochuresNewspapers,
      this.paperAndCardboardIndustryInclPackaging,
      this.manufactureOfFootwearExceptPlasticFootwear,
      this.manufactureOfLeatherAndLeatherProducts,
      this.manufactureOfOtherTextileProducts,
      this.textileFiberAndYarnManufacturing,
      this.tobaccoIndustryManufactureOfTobaccoProducts,
      this.productionOfOtherAlcoholicBeveragesWineChampagneGinEtc,
      this.brewingAndMalting,
      this.otherDairyIndustries,
      this.butterAndCheeseProduction,
      this.confectionerySweetsEtc,
      this.sugarProductionRawOrRefinedCaneSugarSugarSyrup,
      this.cookies,
      this.pastries,
      this.pastaManufacturing,
      this.bakery,
      this.coffeeProcessing,
      this.cocoaProcessingAndChocolateFactories,
      this.otherCerealBasedProducts,
      this.cattleFeedProduction,
      this.wheatFlourProduction,
      this.fishAndFishProductsIndustry,
      this.meatAndMeatProductsIndustryRawHidesAndSkinsEtc,
      this.manufactureOfLubricantsAndOtherPetroleumProducts,
      this.bitumenProduction,
      this.oilRefining,
      this.extractionOfOtherProducts,
      this.rawSaltExtraction,
      this.extractionOfPreciousMetalsGoldSilverEtcPreciousStonesDiamondsEmeraldsRubiesEtc,
      this.explorationAndExtractionOfHydrocarbonsAndNaturalGas,
      this.fruitAndCerealProcessing,
      this.cottonProcessing,
      this.riceMilling,
      this.coffeeAndCocoaProcessing,
      this.tradeInPackagingAndOtherPlastics,
      this.tradeInBeveragesWinesAndSpiritsCellarsDepotsSubDepot,
      this.layoutDecoration,
      this.toyTrade,
      this.jewelryWatchesGiftsLuxuryGoods,
      this.tradeInNaturalAndArtificialFlowers,
      this.otherSpecialtyStores,
      this.departmentStoresAndChainStores,
      this.officeFurnitureAndEquipment,
      this.tradeInMusicalInstrumentsAndConsumablesRecordsAudioCassettesEtc,
      this.tradeInComputerHardwareAndConsumables,
      this.saleOfPhotographicAndCinematographicEquipmentAndVideoCassettes,
      this.opticalEyewear,
      this.tradeInRechargeCardsTelecomsElectronicBankingEtc,
      this.tradeInElectricalSanitaryAndPlumbingMaterials,
      this.tradeInMetalsBuildingMaterialsAndBricksIronSheetMetalEtc,
      this.tradeInCoalAndFirewood,
      this.tradeInFlatPackFurnitureAndAssembledWoodProducts,
      this.timberTradeOtherThanExportsLogsLumberPlywood,
      this.leatherGoodsTravelGoods,
      this.clothingAccessories,
      this.tradeInFabricsAndLoincloths,
      this.pharmaciesTradeInPharmaceuticalAndVeterinaryProducts,
      this.tradeInFertilizersInsecticidesAndOtherChemicalProducts,
      this.perfumeryAndSalesOfBeautyAndCosmeticProducts,
      this.serviceStations,
      this.domesticGasTrade,
      this.tradeInIndustrialEquipmentAndSupplies,
      this.usedVehicleSales,
      this.saleOfCyclesMotorcyclesAndAccessories,
      this.tradeInNewMotorVehicles,
      this.livestockTradeBeefMuttonGoatsEtc,
      this.poultryAndPoultryProductsEggs,
      this.butcherSAndDelicatessen,
      this.latexExport,
      this.exportsOfPalmOilPeanutsSoybeansCottonCoconutEtc,
      this.cottonExports,
      this.bananaExports,
      this.timberExports,
      this.coffeeAndCocoaExports,
      this.petFoodTrade,
      this.livestockFeedTrade,
      this.groceryAndBreadDistribution,
      this.riceAndSugarTrade,
      this.generalFoodAndConvenienceProductsBoutiqueSupermarketEtc,
      this.foodAndTobacco,
      this.otherBuildingWork,
      this.installationWorkElectricityPlumbingTelephonyEtc,
      this.buildingConstructionMasonryStructuralWorkRepairs,
      this.realEstatePromotions,
      this.otherPublicWorks,
      this.drillingAndSounding,
      this.shoeShine,
      this.petGroomer,
      this.dyerLaunderer,
      this.traditionalPharmacopoeia,
      this.naturotherapist,
      this.masseur,
      this.esthetician,
      this.hairdresser,
      this.hatter,
      this.bonnetier,
      this.upholsterer,
      this.flooring,
      this.potter,
      this.artistPainter,
      this.decorativePainter,
      this.florist,
      this.pictureFramer,
      this.decorator,
      this.ceramist,
      this.latheMill,
      this.applianceAndElectronicsRepairer,
      this.cycleAndMotorcycleRepairer,
      this.vulcanizer,
      this.carRepairersSmallGaragesEtc,
      this.watchmaker,
      this.refrigerationSpecialist,
      this.manufacturerAndRepairerOfPlasticObjectsFlowerPotsMannequinsTarpaulinsSailsEtc,
      this.manufacturerOfTextileArticlesWeaversEtc,
      this.electricalTechnician,
      this.boilermaker,
      this.newspaperDispenser,
      this.screenPrinter,
      this.reporterPhotographerCameraman,
      this.graphicDesigner,
      this.charcoalProducer,
      this.tanner,
      this.woodturner,
      this.sculptor,
      this.jeweller,
      this.canoeBuilderAndRepairer,
      this.manufacturerOfCratesAndPackaging,
      this.carpenterCoffinMaker,
      this.leatherGoods,
      this.marbleMason,
      this.stoneEngraver,
      this.foundry,
      this.locksmith,
      this.ironmonger,
      this.cabinetmaker,
      this.shoemaker,
      this.plumber,
      this.housePainter,
      this.tileAndBrickManufacturer,
      this.mason,
      this.refrigerationTechnician,
      this.electronicElectrician,
      this.rooferSheetMetalTiles,
      this.carpenter,
      this.tilesetter,
      this.glazier,
      this.staffer,
      this.pipefitter,
      this.waterBaggingAndIceMaker,
      this.manufacturerOfBeveragesAlcoholicAndNonAlcoholic,
      this.oilProducer,
      this.fishSmoker,
      this.manufacturerOfAttiK,
      this.cerealVegetableAndTuberGrindersCoffeeAndCocoaDecorticatorsEtc,
      this.iceCreamMakerCurdManufacturer,
      this.pastryCook,
      this.baker,
      this.delicatessen,
      this.boucherChevillardButcher,
      this.activitiesAncillaryToAgricultureCropTreatmentAndProtectionLandPreparationEtc,
      this.breedingOfEquinesAndOtherAnimalsHorsesDogsSnailsOstrichesAndOtherLandAnimalsNotClassifiedElsewhere,
      this.pigFarming,
      this.sheepAndGoatFarming,
      this.cattleBreeding,
      this.forestryLogsTimberFirewoodIndustrialWood,
      this.forestry,
      this.otherExportCrops,
      this.sweetBananaCultivation,
      this.cottonGrowing,
      this.growingCoffee,
      this.growingCocoa,
      this.fishingAndFishFarming,
      this.fruitGrowing,
      this.growingVegetablesAndCondiments,
      this.tuberAndPlantainCultivation,
      this.otherCropsAndProcessingOfAgriculturalProducts,
      this.rubberTreeCultivationAndProcessing,
      this.cottonGrowingAndProcessing,
      this.growingAndProcessingSugarCane,
      this.growingAndProcessingCereals,
      this.growingAndProcessingOtherFruitsAndVegetables,
      this.mangoGrowingAndProcessing,
      this.pineappleGrowingAndProcessing,
      this.otherOilseedCropsAndProcessing,
      this.coconutAndCopraGrowingAndProcessing,
      this.growingAndProcessingPalmNuts,
      this.compulsorySocialSecurityCGRAE,
      this.otherPublicPrerogativeServices,
      this.publicHealthUniversityHospitalsHospitalsHealthCentersOthers,
      this.economicAdministrationEPICEPAResearchInstitutes,
      this.generalAdministrationInstitutionsEtc,
      this.domesticServices,
      this.gamblingCasinoPMULOTOEtc,
      this.activitiesOfMediaLibrariesMuseumsNatureReservesZooNationalParksEtc,
      this.photoLab,
      this.showPromotion,
      this.radioAndTelevisionIncludingLocal,
      this.filmActivities,
      this.pressAgencies,
      this.coutureAndHauteCouture,
      this.hairdressingBeautyCare,
      this.pruning,
      this.sewageTreatmentSewageCompaniesGarbageCollectorsCivilEngineeringEtc,
      this.socialActionCNPSEtc,
      this.veterinaryServices,
      this.humanHealthClinicsMedicalOrDentalPracticesLocalInfirmariesBiologicalAnalysisLaboratoriesEtc,
      this.continuingEducationAndOtherTeachingActivitiesDrivingSchoolSewingSchoolMusicDanceEtc,
      this.generalAndVocationalHigherEducation,
      this.generalAndVocationalSecondaryEducation,
      this.preSchoolAndPrimaryEducation,
      this.holdings,
      this.liaisonOffices,
      this.otherServicesAerialPhotographyEtc,
      this.privateDetectives,
      this.surveillanceSecurityAndGuarding,
      this.cleaningOfPremisesAndAreas,
      this.hostessAndModel,
      this.advertisingProductPromotion,
      this.carInspection,
      this.qualityControl,
      this.designOffice,
      this.socialScienceResearchAndDevelopmentEtc,
      this.services,
      this.trade,
      this.microenterpriseRegime,
      this.entrepreneurshipRegime,
      this.flatRateTaxForSmallTradersAndCraftsmen,
      this.transportersRegime,
      this.withoutAPlan,
      this.employersScheme,
      this.nonCommercialProfitsRegime,
      this.lumpSumTaxRegime,
      this.simplifiedRealTaxRegime,
      this.standardRealTaxRegime,
      this.createEnterprise,
      this.createdDateTime,
      this.cadastralParcelAddress,
      this.cadastralParcel,
      this.secondaryEstablishments,
      this.photosAndDocuments,
      this.taxRegime,
      this.turnover,
      this.numberOfEmployees,
      this.numberOfEstablishments,
      this.detailsOfSecondaryActivities,
      this.secondaryActivities,
      this.detailsOfTheMainActivity,
      this.activityType,
      this.startOfActivity,
      this.shareCapital,
      this.shareholderEmail,
      this.shareholderTelephone,
      this.nCC,
      this.lastNameAndFirstName,
      this.shareholderOrAssociate,
      this.occupationType,
      this.annualRentalValue,
      this.natureOfPremises,
      this.pADAAddressingProjectForRoadsAndPublicPlacesInTheDistrictOfAbidjan,
      this.uniqueLandIdentifierOfIvoryCoast,
      this.headOfficeOwner,
      this.nCCTAN,
      this.managerTelephone,
      this.nCCTaxpayerAccountNumber,
      this.postalAddress,
      this.email,
      this.telephone,
      this.rCCMTradeAndPersonalPropertyCreditRegister,
      this.legalForm,
      this.legalEntity,
      this.enterpriseCreationTime,
      this.acronym,
      this.nameOrBusinessName,
      this.taxpayerIdentification});

  Messages.fromJson(Map<String, dynamic> json) {
    activities = json['Activities'];
    additionalInformation = json['Additional Information'];
    industry = json['Industry'];
    location = json['Location'];
    no = json['No'];
    owner = json['Owner'];
    property = json['Property'];
    systemManager = json['System Manager'];
    yes = json['Yes'];
    residentialSingleFamilyHomeApartmentMultiFamilyBuildingSecondaryResidenceTownhouse =
        json[
            'Residential: Single-family home, Apartment, Multi-family building, Secondary residence, Townhouse'];
    publicAdministrativeBuildingTrainStationAirportSportsCenterConcertHall = json[
        'Public: Administrative building, Train station, Airport, Sports center, Concert hall'];
    mixedResidentialAndCommercialBuildingResidentialComplexWithShops = json[
        'Mixed: Residential and commercial building, Residential complex with shops'];
    institutionalSchoolHospitalTownHallUniversityLibraryMedicalCenter = json[
        'Institutional: School, Hospital, Town hall, University, Library, Medical center'];
    industrialFactoryHangarLogisticsBuildingProductionSite = json[
        'Industrial: Factory, Hangar, Logistics building, Production site'];
    commercialStoreOfficeShoppingCenterHotelRestaurantWarehouseCoworkingSpace =
        json[
            'Commercial: Store, Office, Shopping center, Hotel, Restaurant, Warehouse, Coworking space'];
    agriculturalFarmAgriculturalBuildingBarnGreenhouse =
        json['Agricultural: Farm, Agricultural building, Barn, Greenhouse'];
    singleMemberSimplifiedJointStockCompany =
        json['Single-member simplified joint stock company'];
    singlePersonPublicLimitedCompany =
        json['Single-person public limited company'];
    realEstateRentalCivilCompany = json['Real estate rental civil company'];
    jointVenture = json['Joint venture'];
    specialCivilCompany = json['Special civil company'];
    singlePersonLimitedLiabilityCompany =
        json['Single-person limited liability company'];
    opcvmMutualFunds = json['Opcvm - mutual funds'];
    miscellaneous = json['Miscellaneous'];
    internationalOrganizations = json['International organizations'];
    economicInterestGrouping = json['Economic interest grouping'];
    cooperative = json['Cooperative'];
    liaisonOffice = json['Liaison office'];
    deFactoCompany = json['De facto company'];
    generalPartnership = json['General partnership'];
    realEstateAllocationCivilCompany =
        json['Real estate allocation civil company'];
    realEstateConstructionAndSaleCivilCompany =
        json['Real estate construction and sale civil company'];
    jointOwnership = json['Joint ownership'];
    realEstateManagementCivilCompany =
        json['Real estate management civil company'];
    civilSociety = json['Civil society'];
    association = json['Association'];
    limitedPartnershipWithShares = json['Limited partnership with shares'];
    branches = json['Branches'];
    limitedPartnership = json['Limited partnership'];
    civilCompanyOfMeans = json['Civil company of means'];
    professionalPartnership = json['Professional partnership'];
    decentralizedPublicAuthorities = json['Decentralized public authorities'];
    nationalPublicAuthorities = json['National public authorities'];
    publicIndustrialAndCommercialEstablishment =
        json['Public industrial and commercial establishment'];
    semiPublicCompany = json['Semi-public company'];
    nonGovernmentalOrganizations = json['Non-governmental organizations'];
    publicAdministrativeEstablishment =
        json['Public administrative establishment'];
    stateOwnedCompany = json['State-owned company'];
    limitedLiabilityCompany = json['Limited liability company'];
    naturalPerson = json['Natural person'];
    other = json['Other'];
    maintenanceOfComputerHardwareOfficeEquipmentAndOtherAppliances = json[
        'Maintenance of computer hardware, office equipment, and other appliances'];
    waterCatchmentTreatmentAndDistributionDistributedDrinkingWater = json[
        'Water catchment, treatment, and distribution (distributed drinking water)'];
    manufactureOfAudiovisualAndCommunicationsEquipmentTelevisionRadioCamerasVideoFixedAndMobileTelephonesEtc =
        json[
            'Manufacture of audiovisual and communications equipment (television, radio, cameras, video, fixed and mobile telephones, etc.)'];
    manufactureOfSpecialPurposeMachinery =
        json['Manufacture of special-purpose machinery'];
    cementWorksConcreteOrStoneStructuresAsphaltProductsBituminousProductsEtc = json[
        'Cement works, concrete or stone structures, asphalt products, bituminous products, etc.'];
    smallMaquisGarbaAllocoKioskBraisedMeatBraisedFishEtc = json[
        'Small maquis (Garba, alloco, kiosk, braised meat, braised fish, etc.)'];
    fishSeaFishFreshwaterFishFreshOrChilledFishFryAndFarmedFish = json[
        'Fish (sea fish, freshwater fish, fresh or chilled fish, fry, and farmed fish)'];
    poultryFarmingFarmingOfChickensGuineaFowlTurkeysQuailEtc = json[
        'Poultry farming (farming of chickens, guinea fowl, turkeys, quail, etc.)'];
    oilseedCropsPalmCoconutCopraSheaSoy =
        json['Oilseed crops (palm, coconut, copra, shea, soy)'];
    activitiesAncillaryToBreedingArtificialInseminationEtcAndAllServicesRenderedToBreedersExcludingVeterinaryServices =
        json[
            'Activities ancillary to breeding (artificial insemination, etc.) and all services rendered to breeders, excluding veterinary services.'];
    otherPersonalServicesFuneralServicesOtherThanBodyTransportEtc = json[
        'Other personal services (funeral services other than body transport, etc.)'];
    employerProfessionalReligiousPoliticalTradeUnionSportsAndRecreationalOrganizationsNGOsSportsClubsEtc =
        json[
            'Employer, professional, religious, political, trade union, sports, and recreational organizations (NGOs, sports clubs, etc.)'];
    streetCleaningAndWasteManagement =
        json['Street cleaning and waste management'];
    manufactureOfPhytosanitaryAndInsecticideProducts =
        json['Manufacture of phytosanitary and insecticide products'];
    manufactureOfAssembledWoodenArticlesPackagingAndMiscellaneousWoodenObjects =
        json[
            'Manufacture of assembled wooden articles, packaging, and miscellaneous wooden objects'];
    weavingJerseyManufacturingAndTextileFinishingDyeingPrinting = json[
        'Weaving, jersey manufacturing, and textile finishing (dyeing, printing)'];
    manufactureOfFruitAndVegetableProductsJuicesAndPreserves = json[
        'Manufacture of fruit and vegetable products (juices and preserves)'];
    productionOfRefinedOilsMargarinesAndFats =
        json['Production of refined oils, margarines, and fats'];
    saleOfGeneralMerchandiseOtherGeneralTrade =
        json['Sale of general merchandise (other general trade)'];
    tradeInOtherElectricalAndElectronicEquipment =
        json['Trade in other electrical and electronic equipment'];
    tradeInHouseholdAppliancesRadioTelevisionOtherDomesticEquipmentAndSpareParts =
        json[
            'Trade in household appliances, radio-television, other domestic equipment, and spare parts'];
    tradeInNewAndSecondHandClothingThriftShop =
        json['Trade in new and second-hand clothing (thrift shop)'];
    salesOfUsedAutomotivePartsAndAccessoriesAndOtherEngines = json[
        'Sales of used automotive parts and accessories and other engines'];
    tradeInAgriculturalForestryAndIndustrialEquipment =
        json['Trade in agricultural, forestry, and industrial equipment'];
    buyerOfAgriculturalAndProcessingProducts =
        json['Buyer of agricultural and processing products'];
    finishingWorkTilingAndOtherFloorAndWallCoveringsJoineryGlazingPaintingEtc =
        json[
            'Finishing work (tiling and other floor and wall coverings, joinery, glazing, painting, etc.)'];
    funeralServicesMortuaryActivitiesOtherThanMortuaryTransportHearse = json[
        'Funeral services (mortuary activities other than mortuary transport (hearse))'];
    washingCarsCarpetsAndMiscellaneous =
        json['Washing (cars, carpets, and miscellaneous)'];
    railTransport = json['Rail transport'];
    maintenanceOfNetworksTelephoneElectricalITEtc =
        json['Maintenance of networks (telephone, electrical, IT, etc.)'];
    machineMaintenanceAndRepair = json['Machine maintenance and repair'];
    electricityGenerationCollectionTransmissionAndDistribution = json[
        'Electricity generation, collection, transmission, and distribution'];
    manufactureOfOtherTransportEquipmentTrailersEtc =
        json['Manufacture of other transport equipment (trailers, etc.)'];
    manufactureOfMedicalInstrumentsOpticsGlassesLensesAndWatchesEtc = json[
        'Manufacture of medical instruments, optics (glasses, lenses), and watches, etc.'];
    manufactureOfGeneralPurposeMachineryAndMechanicalAppliances = json[
        'Manufacture of general-purpose machinery and mechanical appliances'];
    manufactureOfOtherNonMetallicMineralProductsCeramicsFiredBricksEtc = json[
        'Manufacture of other non-metallic mineral products (ceramics, fired bricks, etc.)'];
    manufactureOfPaintsVarnishesAdditivesAndPrintingInks =
        json['Manufacture of paints, varnishes, additives, and printing inks'];
    manufactureOfPharmaceuticalProducts =
        json['Manufacture of pharmaceutical products'];
    printingReproductionScreenPrintingCalligraphy =
        json['Printing, reproduction, screen printing, calligraphy'];
    sawingSawmillsEtcSlicingPeelingVeneeringPlaningWoodImpregnation = json[
        'Sawing (sawmills, etc.), slicing, peeling, veneering, planing, wood impregnation'];
    clothingIndustry = json['Clothing industry'];
    nonAlcoholicBeverageProductionIncludingMineralWater =
        json['Non-alcoholic beverage production (including mineral water)'];
    manufactureOfOtherNonDairyFoodProducts =
        json['Manufacture of other non-dairy food products'];
    productionOfPackagedMilkLiquidPowder =
        json['Production of packaged milk (liquid, powder)'];
    crudeOilAndOilcakeProduction = json['Crude oil and oilcake production'];
    stationeryAndOfficeSuppliesBookstore =
        json['Stationery and office supplies bookstore'];
    tradeInTelecommunicationsEquipmentAndAccessoriesFixedAndMobileTelephonesFaxMachinesEtc =
        json[
            'Trade in telecommunications equipment and accessories (fixed and mobile telephones, fax machines, etc.)'];
    hardwareDrugstorePaintThinnerColorantsEtc =
        json['Hardware, drugstore (paint, thinner, colorants, etc.)'];
    salesOfCrockeryKitchenUtensilsAndContainers =
        json['Sales of crockery, kitchen utensils, and containers'];
    tradeInNewAndSecondHandShoesAndFootwear =
        json['Trade in new and second-hand shoes and footwear'];
    tradeInSanitaryMaterialsAndEquipment =
        json['Trade in sanitary materials and equipment'];
    oilCompaniesDistributingFuelsAndLubricants =
        json['Oil companies distributing fuels and lubricants'];
    salesOfAutomotivePartsAndAccessoriesAndOtherEngines =
        json['Sales of automotive parts and accessories and other engines'];
    tradeInFishAndOtherSeawaterAndInlandSpecies =
        json['Trade in fish and other seawater and inland species'];
    otherExportsSheaMahoganyCashewEtc =
        json['Other exports (shea, mahogany, cashew, etc.)'];
    pineappleExports = json['Pineapple exports'];
    generalTradeInImportedProducts = json['General trade in imported products'];
    generalBuildingMaintenanceElectricityPaintingWaterproofing = json[
        'General building maintenance (electricity, painting, waterproofing)'];
    civilEngineeringRoadConstructionEngineeringStructuresAndNetworksEtc = json[
        'Civil engineering (road construction, engineering structures, and networks, etc.)'];
    sitePreparationEarthworksEtc = json['Site preparation (earthworks, etc.)'];
    manufacturerOfSoapsAndCosmetics =
        json['Manufacturer of soaps and cosmetics'];
    couturierModelMakerStylist = json['Couturier, model maker, stylist'];
    blacksmith = json['Blacksmith'];
    plasterer = json['Plasterer'];
    buildingWaterproofing = json['Building waterproofing'];
    machineOperator = json['Machine operator'];
    otherFisheriesAndAquacultureFishFarmingTurtlesCrocodilesShellfishAndOtherMarineProductsSeaweedNaturalSpongesEtc =
        json[
            'Other fisheries and aquaculture (fish farming, turtles, crocodiles, shellfish, and other marine products: seaweed, natural sponges, etc.)'];
    activitiesRelatedToFishingFishFarmingAndAquaculture =
        json['Activities related to fishing, fish farming, and aquaculture'];
    animalProductsEggsHoneyFreshMilkHuntingProductsEtc = json[
        'Animal products (eggs, honey, fresh milk, hunting products, etc.)'];
    horticulturePlantsAndSeedsFlowersCuttingsEtc =
        json['Horticulture, plants, and seeds (flowers, cuttings, etc.)'];
    pineappleCultivation = json['Pineapple cultivation'];
    cultivationOfOtherFoodCrops = json['Cultivation of other food crops'];
    cerealCropsIncludingWheat = json['Cereal crops (including wheat)'];
    tuberCultivationAndProcessing = json['Tuber cultivation and processing'];
    growingAndProcessingOranges = json['Growing and processing oranges'];
    soyAndSheaCultivationAndProcessing =
        json['Soy and shea cultivation and processing'];
    publicEducationUniversitiesGrandesColes =
        json['Public education (Universities, Grandes Écoles)'];
    recreationalCulturalAndSportingActivitiesSportsCentersGymnasiumsSportFishingYachtClubsEtc =
        json[
            'Recreational, cultural, and sporting activities (sports centers, gymnasiums, sport fishing, yacht clubs, etc.)'];
    cyberCafWordProcessingAndPhotocopyingPhoneBoothsCallCenters = json[
        'Cyber Café, word processing and photocopying, phone booths, call centers'];
    textileWashingAndCleaningDryCleaning =
        json['Textile washing and cleaning (dry cleaning)'];
    agriculturalCooperatives = json['Agricultural cooperatives'];
    unknownActivity = json['Unknown activity'];
    miningContractors = json['Mining contractors'];
    researchAndDevelopmentInAgronomy =
        json['Research and development in agronomy'];
    medicalAndPharmaceuticalRD = json['Medical and pharmaceutical R&D'];
    oilSuppliers = json['Oil suppliers'];
    otherActivitiesITDataProcessingBankingRecruitmentAgenciesEtc = json[
        'Other activities (IT, data processing, banking, recruitment agencies, etc.)'];
    architectureEngineeringAndOtherTechnicalActivitiesTechnicalConsulting = json[
        'Architecture, engineering, and other technical activities (technical consulting)'];
    legalAccountingTaxManagementConsultingAndDebtCollectionServices = json[
        'Legal, accounting, tax, management consulting, and debt collection services'];
    iTConsultingAndSoftwareDevelopment =
        json['IT consulting and software development'];
    otherRentals = json['Other rentals'];
    rentalOfPersonalAndHouseholdGoodsNECVideotapesCassettesFurnitureHouseholdEquipment =
        json[
            'Rental of personal and household goods n.e.c. (videotapes, cassettes, furniture, household equipment)'];
    laborRental = json['Labor rental'];
    constructionEquipmentRental = json['Construction equipment rental'];
    rentalOfCivilEngineeringEquipment =
        json['Rental of civil engineering equipment'];
    rentalOfOfficeMachinesAndComputerEquipment =
        json['Rental of office machines and computer equipment'];
    rentalOfMachineryAndEquipmentNCAAgriculturalEquipment = json[
        'Rental of machinery and equipment n.c.a. (agricultural equipment)'];
    rentalOfTransportEquipment = json['Rental of transport equipment'];
    homeownersIndividuals = json['Homeowners (Individuals)'];
    servicesProvidedByNonTradingPropertyCompanies =
        json['Services provided by non-trading property companies'];
    rentalOfRealEstateAndProductionOfHousingServicesRealEstateAgencies = json[
        'Rental of real estate and production of housing services (real estate agencies)'];
    moneyTransferCompanies = json['Money transfer companies'];
    leasingCompanies = json['Leasing companies'];
    exchangeOffices = json['Exchange offices'];
    shareholdingCompanies = json['Shareholding companies'];
    microfinanceInstitutionsFinancialCooperatives =
        json['Microfinance institutions (financial cooperatives)'];
    financialAndInsuranceAuxiliaryActivitiesBrokerageEtc =
        json['Financial and insurance auxiliary activities (brokerage, etc.)'];
    insuranceAndReinsuranceExceptSocialSecurity =
        json['Insurance and reinsurance (except social security)'];
    banks = json['Banks'];
    financialAndStockMarketIntermediation =
        json['Financial and stock market intermediation'];
    telecommunicationsInternetServiceProviders =
        json['Telecommunications, Internet service providers'];
    postalAndCourierActivities = json['Postal and courier activities'];
    otherAuxiliaryTransportActivitiesBunkeringEtc =
        json['Other auxiliary transport activities (bunkering, etc.)'];
    cashAndParcelTransport = json['Cash and parcel transport'];
    freightTransportOrganizations = json['Freight transport organizations'];
    travelAgenciesMarketingOfAirAndSeaTicketsTouristGuidesEtc = json[
        'Travel agencies (marketing of air and sea tickets, tourist guides, etc.)'];
    airportActivitiesAirportFacilitiesAirConsignorsAirspaceControlEtc = json[
        'Airport activities (airport facilities, air consignors, airspace control, etc.)'];
    portActivitiesPilotagePortTowageMaritimeConsignment =
        json['Port activities (pilotage, port towage, maritime consignment)'];
    operationOfTransportInfrastructuresPortsAirportsBusStationsTemporaryParkingFacilitiesTollRoadsEtc =
        json[
            'Operation of transport infrastructures (ports, airports, bus stations, temporary parking facilities, toll roads, etc.)'];
    transit = json['Transit'];
    pipelineTransport = json['Pipeline transport'];
    roadHaulageIncludingMortuaryTransport =
        json['Road haulage (including mortuary transport)'];
    intercityPassengerRoadTransport =
        json['Intercity passenger road transport'];
    activitiesAuxiliaryToTransportHandlingAndStorage =
        json['Activities auxiliary to transport: handling and storage'];
    airTransport = json['Air transport'];
    maritimeAndLagoonTransport = json['Maritime and lagoon transport'];
    urbanRoadPassengerTransportCabsTransportCompaniesAndOthers = json[
        'Urban road passenger transport (cabs, transport companies, and others)'];
    tourismAndLeisure = json['Tourism and leisure'];
    nightclubsAndCasinos = json['Nightclubs and casinos'];
    otherRestaurantsStructuredMaquisSnackBarsShawarmaEtc = json[
        'Other restaurants (structured maquis, snack bars, shawarma, etc.)'];
    restaurantsAndBars = json['Restaurants and bars'];
    motelsGuestRooms = json['Motels (guest rooms)'];
    hotels = json['Hotels'];
    repairsToPersonalAndHouseholdGoods =
        json['Repairs to personal and household goods'];
    maintenanceAndRepairOfBicyclesAndMotorcycles =
        json['Maintenance and repair of bicycles and motorcycles'];
    vehicleMaintenanceAndRepairGaragesMechanicsSheetMetalWorkPainting = json[
        'Vehicle maintenance and repair (garages, mechanics, sheet metal work, painting)'];
    iceCreamProduction = json['Ice cream production'];
    productionAndDistributionOfGaseousFuels =
        json['Production and distribution of gaseous fuels'];
    variousIndustries = json['Various industries'];
    joineryUpholsteryManufactureOfWoodenArticlesOtherThanFurnitureDoorsWindowsWoodenPanels =
        json[
            'Joinery, upholstery, manufacture of wooden articles other than furniture (doors, windows, wooden panels)'];
    furnitureManufacturing = json['Furniture manufacturing'];
    manufactureOfVehicleAccessoriesBodyworkSeatsTiresEtc = json[
        'Manufacture of vehicle accessories (bodywork, seats, tires, etc.)'];
    shipbuildingAndRepair = json['Shipbuilding and repair'];
    automotiveAssembly = json['Automotive assembly'];
    roadVehicleManufacturing = json['Road vehicle manufacturing'];
    manufactureOfElectricalMachineryAndEquipmentNEC =
        json['Manufacture of electrical machinery and equipment n.e.c.'];
    manufactureOfOfficeMachineryAndComputerEquipment =
        json['Manufacture of office machinery and computer equipment'];
    homeApplianceManufacturing = json['Home appliance manufacturing'];
    manufactureOfPolesAndTowers = json['Manufacture of poles and towers'];
    weldingBoilermakingMetalworkingAndMetalCoating =
        json['Welding, boilermaking, metalworking, and metal coating'];
    metalFabrication = json['Metal fabrication'];
    metallurgyPrimarySteelProcessing =
        json['Metallurgy: Primary steel processing'];
    manufactureOfBuildingMaterials = json['Manufacture of building materials'];
    glassesAndGlassware = json['Glasses and glassware'];
    plasticShoeManufacturing = json['Plastic shoe manufacturing'];
    manufactureOfRubberProducts = json['Manufacture of rubber products'];
    manufactureOfPlasticArticles = json['Manufacture of plastic articles'];
    manufactureOfDriedRubber = json['Manufacture of dried rubber'];
    otherChemicalProducts = json['Other chemical products'];
    manufactureOfSoapsDetergentsAndCosmetics =
        json['Manufacture of soaps, detergents, and cosmetics'];
    manufactureOfFertilizersAndNitrogenProducts =
        json['Manufacture of fertilizers and nitrogen products'];
    basicChemicalIndustry = json['Basic chemical industry'];
    publishingReproductionAndDistributionOfMusicalWorks =
        json['Publishing, reproduction, and distribution of musical works'];
    publishingOfBooksBrochuresNewspapers =
        json['Publishing of books, brochures, newspapers'];
    paperAndCardboardIndustryInclPackaging =
        json['Paper and cardboard industry (incl. packaging)'];
    manufactureOfFootwearExceptPlasticFootwear =
        json['Manufacture of footwear, except plastic footwear'];
    manufactureOfLeatherAndLeatherProducts =
        json['Manufacture of leather and leather products'];
    manufactureOfOtherTextileProducts =
        json['Manufacture of other textile products'];
    textileFiberAndYarnManufacturing =
        json['Textile fiber and yarn manufacturing'];
    tobaccoIndustryManufactureOfTobaccoProducts =
        json['Tobacco industry, manufacture of tobacco products'];
    productionOfOtherAlcoholicBeveragesWineChampagneGinEtc = json[
        'Production of other alcoholic beverages (wine, champagne, gin, etc.)'];
    brewingAndMalting = json['Brewing and malting'];
    otherDairyIndustries = json['Other dairy industries'];
    butterAndCheeseProduction = json['Butter and cheese production'];
    confectionerySweetsEtc = json['Confectionery (sweets, etc.)'];
    sugarProductionRawOrRefinedCaneSugarSugarSyrup =
        json['Sugar production (raw or refined cane sugar, sugar syrup)'];
    cookies = json['Cookies'];
    pastries = json['Pastries'];
    pastaManufacturing = json['Pasta manufacturing'];
    bakery = json['Bakery'];
    coffeeProcessing = json['Coffee processing'];
    cocoaProcessingAndChocolateFactories =
        json['Cocoa processing and chocolate factories'];
    otherCerealBasedProducts = json['Other cereal-based products'];
    cattleFeedProduction = json['Cattle feed production'];
    wheatFlourProduction = json['Wheat flour production'];
    fishAndFishProductsIndustry = json['Fish and fish products industry'];
    meatAndMeatProductsIndustryRawHidesAndSkinsEtc =
        json['Meat and meat products industry (raw hides and skins, etc.)'];
    manufactureOfLubricantsAndOtherPetroleumProducts =
        json['Manufacture of lubricants and other petroleum products'];
    bitumenProduction = json['Bitumen production'];
    oilRefining = json['Oil refining'];
    extractionOfOtherProducts = json['Extraction of other products'];
    rawSaltExtraction = json['Raw salt extraction'];
    extractionOfPreciousMetalsGoldSilverEtcPreciousStonesDiamondsEmeraldsRubiesEtc =
        json[
            'Extraction of precious metals (gold, silver, etc.), precious stones (diamonds, emeralds, rubies, etc.)'];
    explorationAndExtractionOfHydrocarbonsAndNaturalGas =
        json['Exploration and extraction of hydrocarbons and natural gas'];
    fruitAndCerealProcessing = json['Fruit and cereal processing'];
    cottonProcessing = json['Cotton processing'];
    riceMilling = json['Rice milling'];
    coffeeAndCocoaProcessing = json['Coffee and cocoa processing'];
    tradeInPackagingAndOtherPlastics =
        json['Trade in packaging and other plastics'];
    tradeInBeveragesWinesAndSpiritsCellarsDepotsSubDepot = json[
        'Trade in beverages, wines, and spirits (cellars, depots, sub-depot)'];
    layoutDecoration = json['Layout, decoration'];
    toyTrade = json['Toy trade'];
    jewelryWatchesGiftsLuxuryGoods =
        json['Jewelry, watches, gifts, luxury goods'];
    tradeInNaturalAndArtificialFlowers =
        json['Trade in natural and artificial flowers'];
    otherSpecialtyStores = json['Other specialty stores'];
    departmentStoresAndChainStores = json['Department stores and chain stores'];
    officeFurnitureAndEquipment = json['Office furniture and equipment'];
    tradeInMusicalInstrumentsAndConsumablesRecordsAudioCassettesEtc = json[
        'Trade in musical instruments and consumables (records, audio cassettes, etc.)'];
    tradeInComputerHardwareAndConsumables =
        json['Trade in computer hardware and consumables'];
    saleOfPhotographicAndCinematographicEquipmentAndVideoCassettes = json[
        'Sale of photographic and cinematographic equipment and video cassettes'];
    opticalEyewear = json['Optical eyewear'];
    tradeInRechargeCardsTelecomsElectronicBankingEtc =
        json['Trade in recharge cards (telecoms, electronic banking, etc.)'];
    tradeInElectricalSanitaryAndPlumbingMaterials =
        json['Trade in electrical, sanitary, and plumbing materials'];
    tradeInMetalsBuildingMaterialsAndBricksIronSheetMetalEtc = json[
        'Trade in metals, building materials, and bricks (iron, sheet metal, etc.)'];
    tradeInCoalAndFirewood = json['Trade in coal and firewood'];
    tradeInFlatPackFurnitureAndAssembledWoodProducts =
        json['Trade in flat-pack furniture and assembled wood products'];
    timberTradeOtherThanExportsLogsLumberPlywood =
        json['Timber trade other than exports (logs, lumber, plywood)'];
    leatherGoodsTravelGoods = json['Leather goods - travel goods'];
    clothingAccessories = json['Clothing accessories'];
    tradeInFabricsAndLoincloths = json['Trade in fabrics and loincloths'];
    pharmaciesTradeInPharmaceuticalAndVeterinaryProducts =
        json['Pharmacies, trade in pharmaceutical and veterinary products'];
    tradeInFertilizersInsecticidesAndOtherChemicalProducts =
        json['Trade in fertilizers, insecticides, and other chemical products'];
    perfumeryAndSalesOfBeautyAndCosmeticProducts =
        json['Perfumery and sales of beauty and cosmetic products'];
    serviceStations = json['Service stations'];
    domesticGasTrade = json['Domestic gas trade'];
    tradeInIndustrialEquipmentAndSupplies =
        json['Trade in industrial equipment and supplies'];
    usedVehicleSales = json['Used vehicle sales'];
    saleOfCyclesMotorcyclesAndAccessories =
        json['Sale of cycles, motorcycles, and accessories'];
    tradeInNewMotorVehicles = json['Trade in new motor vehicles'];
    livestockTradeBeefMuttonGoatsEtc =
        json['Livestock trade (beef, mutton, goats, etc.)'];
    poultryAndPoultryProductsEggs = json['Poultry and poultry products (eggs)'];
    butcherSAndDelicatessen = json["Butcher's and delicatessen"];
    latexExport = json['Latex export'];
    exportsOfPalmOilPeanutsSoybeansCottonCoconutEtc =
        json['Exports of palm oil, peanuts, soybeans, cotton, coconut, etc.'];
    cottonExports = json['Cotton exports'];
    bananaExports = json['Banana exports'];
    timberExports = json['Timber exports'];
    coffeeAndCocoaExports = json['Coffee and cocoa exports'];
    petFoodTrade = json['Pet food trade'];
    livestockFeedTrade = json['Livestock feed trade'];
    groceryAndBreadDistribution = json['Grocery and bread distribution'];
    riceAndSugarTrade = json['Rice and sugar trade'];
    generalFoodAndConvenienceProductsBoutiqueSupermarketEtc = json[
        'General food and convenience products (boutique, supermarket, etc.)'];
    foodAndTobacco = json['Food and tobacco'];
    otherBuildingWork = json['Other building work'];
    installationWorkElectricityPlumbingTelephonyEtc =
        json['Installation work (electricity, plumbing, telephony, etc.)'];
    buildingConstructionMasonryStructuralWorkRepairs =
        json['Building construction (masonry, structural work, repairs)'];
    realEstatePromotions = json['Real estate promotions'];
    otherPublicWorks = json['Other public works'];
    drillingAndSounding = json['Drilling and sounding'];
    shoeShine = json['Shoe shine'];
    petGroomer = json['Pet groomer'];
    dyerLaunderer = json['Dyer, launderer'];
    traditionalPharmacopoeia = json['Traditional pharmacopoeia'];
    naturotherapist = json['Naturotherapist'];
    masseur = json['Masseur'];
    esthetician = json['Esthetician'];
    hairdresser = json['Hairdresser'];
    hatter = json['Hatter'];
    bonnetier = json['Bonnetier'];
    upholsterer = json['Upholsterer'];
    flooring = json['Flooring'];
    potter = json['Potter'];
    artistPainter = json['Artist painter'];
    decorativePainter = json['Decorative painter'];
    florist = json['Florist'];
    pictureFramer = json['Picture framer'];
    decorator = json['Decorator'];
    ceramist = json['Ceramist'];
    latheMill = json['Lathe-mill'];
    applianceAndElectronicsRepairer =
        json['Appliance and electronics repairer'];
    cycleAndMotorcycleRepairer = json['Cycle and motorcycle repairer'];
    vulcanizer = json['Vulcanizer'];
    carRepairersSmallGaragesEtc = json['Car repairers (small garages, etc.)'];
    watchmaker = json['Watchmaker'];
    refrigerationSpecialist = json['Refrigeration specialist'];
    manufacturerAndRepairerOfPlasticObjectsFlowerPotsMannequinsTarpaulinsSailsEtc =
        json[
            'Manufacturer and repairer of plastic objects (flower pots, mannequins, tarpaulins, sails, etc.)'];
    manufacturerOfTextileArticlesWeaversEtc =
        json['Manufacturer of textile articles (weavers, etc.)'];
    electricalTechnician = json['Electrical technician'];
    boilermaker = json['Boilermaker'];
    newspaperDispenser = json['Newspaper dispenser'];
    screenPrinter = json['Screen printer'];
    reporterPhotographerCameraman = json['Reporter (Photographer, cameraman)'];
    graphicDesigner = json['Graphic designer'];
    charcoalProducer = json['Charcoal producer'];
    tanner = json['Tanner'];
    woodturner = json['Woodturner'];
    sculptor = json['Sculptor'];
    jeweller = json['Jeweller'];
    canoeBuilderAndRepairer = json['Canoe builder and repairer'];
    manufacturerOfCratesAndPackaging =
        json['Manufacturer of crates and packaging'];
    carpenterCoffinMaker = json['Carpenter, coffin maker'];
    leatherGoods = json['Leather goods'];
    marbleMason = json['Marble mason'];
    stoneEngraver = json['Stone engraver'];
    foundry = json['Foundry'];
    locksmith = json['Locksmith'];
    ironmonger = json['Ironmonger'];
    cabinetmaker = json['Cabinetmaker'];
    shoemaker = json['Shoemaker'];
    plumber = json['Plumber'];
    housePainter = json['House painter'];
    tileAndBrickManufacturer = json['Tile and brick manufacturer'];
    mason = json['Mason'];
    refrigerationTechnician = json['Refrigeration technician'];
    electronicElectrician = json['Electronic electrician'];
    rooferSheetMetalTiles = json['Roofer (sheet metal, tiles)'];
    carpenter = json['Carpenter'];
    tilesetter = json['Tilesetter'];
    glazier = json['Glazier'];
    staffer = json['Staffer'];
    pipefitter = json['Pipefitter'];
    waterBaggingAndIceMaker = json['Water bagging and ice maker'];
    manufacturerOfBeveragesAlcoholicAndNonAlcoholic =
        json['Manufacturer of beverages (alcoholic and non-alcoholic)'];
    oilProducer = json['Oil producer'];
    fishSmoker = json['Fish smoker'];
    manufacturerOfAttiK = json['Manufacturer of attiéké'];
    cerealVegetableAndTuberGrindersCoffeeAndCocoaDecorticatorsEtc = json[
        'Cereal, vegetable, and tuber grinders, coffee and cocoa decorticators, etc.'];
    iceCreamMakerCurdManufacturer = json['Ice cream maker, curd manufacturer'];
    pastryCook = json['Pastry cook'];
    baker = json['Baker'];
    delicatessen = json['Delicatessen'];
    boucherChevillardButcher = json['Boucher chevillard, butcher'];
    activitiesAncillaryToAgricultureCropTreatmentAndProtectionLandPreparationEtc =
        json[
            'Activities ancillary to agriculture (crop treatment and protection, land preparation, etc.)'];
    breedingOfEquinesAndOtherAnimalsHorsesDogsSnailsOstrichesAndOtherLandAnimalsNotClassifiedElsewhere =
        json[
            'Breeding of equines and other animals (horses, dogs, snails, ostriches, and other land animals not classified elsewhere)'];
    pigFarming = json['Pig farming'];
    sheepAndGoatFarming = json['Sheep and goat farming'];
    cattleBreeding = json['Cattle breeding'];
    forestryLogsTimberFirewoodIndustrialWood =
        json['Forestry (logs, timber, firewood, industrial wood)'];
    forestry = json['Forestry'];
    otherExportCrops = json['Other export crops'];
    sweetBananaCultivation = json['Sweet banana cultivation'];
    cottonGrowing = json['Cotton growing'];
    growingCoffee = json['Growing coffee'];
    growingCocoa = json['Growing cocoa'];
    fishingAndFishFarming = json['Fishing and fish farming'];
    fruitGrowing = json['Fruit growing'];
    growingVegetablesAndCondiments = json['Growing vegetables and condiments'];
    tuberAndPlantainCultivation = json['Tuber and plantain cultivation'];
    otherCropsAndProcessingOfAgriculturalProducts =
        json['Other crops and processing of agricultural products'];
    rubberTreeCultivationAndProcessing =
        json['Rubber tree cultivation and processing'];
    cottonGrowingAndProcessing = json['Cotton growing and processing'];
    growingAndProcessingSugarCane = json['Growing and processing sugar cane'];
    growingAndProcessingCereals = json['Growing and processing cereals'];
    growingAndProcessingOtherFruitsAndVegetables =
        json['Growing and processing other fruits and vegetables'];
    mangoGrowingAndProcessing = json['Mango growing and processing'];
    pineappleGrowingAndProcessing = json['Pineapple growing and processing'];
    otherOilseedCropsAndProcessing = json['Other oilseed crops and processing'];
    coconutAndCopraGrowingAndProcessing =
        json['Coconut and copra growing and processing'];
    growingAndProcessingPalmNuts = json['Growing and processing palm nuts'];
    compulsorySocialSecurityCGRAE = json['Compulsory social security (CGRAE)'];
    otherPublicPrerogativeServices = json['Other public prerogative services'];
    publicHealthUniversityHospitalsHospitalsHealthCentersOthers = json[
        'Public health (university hospitals, hospitals, health centers, others)'];
    economicAdministrationEPICEPAResearchInstitutes =
        json['Economic administration (EPIC, EPA Research institutes)'];
    generalAdministrationInstitutionsEtc =
        json['General administration (Institutions, etc.)'];
    domesticServices = json['Domestic services'];
    gamblingCasinoPMULOTOEtc = json['Gambling (casino, PMU, LOTO, etc.)'];
    activitiesOfMediaLibrariesMuseumsNatureReservesZooNationalParksEtc = json[
        'Activities of media libraries, museums, nature reserves (zoo, national parks, etc.)'];
    photoLab = json['Photo lab'];
    showPromotion = json['Show promotion'];
    radioAndTelevisionIncludingLocal =
        json['Radio and television (including local)'];
    filmActivities = json['Film activities'];
    pressAgencies = json['Press agencies'];
    coutureAndHauteCouture = json['Couture and haute couture'];
    hairdressingBeautyCare = json['Hairdressing, beauty care'];
    pruning = json['Pruning'];
    sewageTreatmentSewageCompaniesGarbageCollectorsCivilEngineeringEtc = json[
        'Sewage treatment (sewage companies, garbage collectors, civil engineering, etc.)'];
    socialActionCNPSEtc = json['Social action (CNPS, etc.)'];
    veterinaryServices = json['Veterinary services'];
    humanHealthClinicsMedicalOrDentalPracticesLocalInfirmariesBiologicalAnalysisLaboratoriesEtc =
        json[
            'Human health (clinics, medical or dental practices, local infirmaries, biological analysis laboratories, etc.)'];
    continuingEducationAndOtherTeachingActivitiesDrivingSchoolSewingSchoolMusicDanceEtc =
        json[
            'Continuing education and other teaching activities (driving school, sewing school, music, dance, etc.)'];
    generalAndVocationalHigherEducation =
        json['General and vocational higher education'];
    generalAndVocationalSecondaryEducation =
        json['General and vocational secondary education'];
    preSchoolAndPrimaryEducation = json['Pre-school and primary education'];
    holdings = json['Holdings'];
    liaisonOffices = json['Liaison offices'];
    otherServicesAerialPhotographyEtc =
        json['Other services (aerial photography, etc.)'];
    privateDetectives = json['Private detectives'];
    surveillanceSecurityAndGuarding =
        json['Surveillance, security, and guarding'];
    cleaningOfPremisesAndAreas = json['Cleaning of premises and areas'];
    hostessAndModel = json['Hostess and model'];
    advertisingProductPromotion = json['Advertising, product promotion'];
    carInspection = json['Car inspection'];
    qualityControl = json['Quality control'];
    designOffice = json['Design office'];
    socialScienceResearchAndDevelopmentEtc =
        json['Social science research and development, etc.'];
    services = json['Services'];
    trade = json['Trade'];
    microenterpriseRegime = json['Microenterprise regime'];
    entrepreneurshipRegime = json['Entrepreneurship regime'];
    flatRateTaxForSmallTradersAndCraftsmen =
        json['Flat-rate tax for small traders and craftsmen'];
    transportersRegime = json["Transporters' regime"];
    withoutAPlan = json['Without a plan'];
    employersScheme = json["Employers' scheme"];
    nonCommercialProfitsRegime = json['Non-commercial profits regime'];
    lumpSumTaxRegime = json['Lump-sum tax regime'];
    simplifiedRealTaxRegime = json['Simplified real tax regime'];
    standardRealTaxRegime = json['Standard real tax regime'];
    createEnterprise = json['Create Enterprise'];
    createdDateTime = json['Created DateTime'];
    cadastralParcelAddress = json['Cadastral Parcel Address'];
    cadastralParcel = json['Cadastral Parcel'];
    secondaryEstablishments = json['Secondary establishments'];
    photosAndDocuments = json['Photos and Documents'];
    taxRegime = json['Tax Regime'];
    turnover = json['Turnover'];
    numberOfEmployees = json['Number Of Employees'];
    numberOfEstablishments = json['Number Of Establishments'];
    detailsOfSecondaryActivities = json['Details Of Secondary Activities'];
    secondaryActivities = json['Secondary Activities'];
    detailsOfTheMainActivity = json['Details Of The Main Activity'];
    activityType = json['Activity type'];
    startOfActivity = json['Start Of Activity'];
    shareCapital = json['Share Capital'];
    shareholderEmail = json['Shareholder Email'];
    shareholderTelephone = json['Shareholder Telephone'];
    nCC = json['NCC'];
    lastNameAndFirstName = json['Last Name and First Name'];
    shareholderOrAssociate = json['Shareholder Or Associate'];
    occupationType = json['Occupation Type'];
    annualRentalValue = json['Annual Rental Value'];
    natureOfPremises = json['Nature Of Premises'];
    pADAAddressingProjectForRoadsAndPublicPlacesInTheDistrictOfAbidjan = json[
        'PADA (Addressing Project for Roads and Public Places in the District of Abidjan)'];
    uniqueLandIdentifierOfIvoryCoast =
        json['Unique Land Identifier of Ivory Coast'];
    headOfficeOwner = json['Head Office / Owner'];
    nCCTAN = json['NCC TAN'];
    managerTelephone = json['Manager Telephone'];
    nCCTaxpayerAccountNumber = json['NCC (Taxpayer Account Number)'];
    postalAddress = json['Postal Address'];
    email = json['Email'];
    telephone = json['Telephone'];
    rCCMTradeAndPersonalPropertyCreditRegister =
        json['RCCM (Trade and Personal Property Credit Register)'];
    legalForm = json['Legal Form'];
    legalEntity = json['Legal Entity'];
    naturalPerson = json['Natural Person'];
    enterpriseCreationTime = json['Enterprise Creation Time'];
    acronym = json['Acronym'];
    nameOrBusinessName = json['Name Or Business Name'];
    taxpayerIdentification = json['Taxpayer Identification'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Activities'] = activities;
    data['Additional Information'] = additionalInformation;
    data['Industry'] = industry;
    data['Location'] = location;
    data['No'] = no;
    data['Owner'] = owner;
    data['Property'] = property;
    data['System Manager'] = systemManager;
    data['Yes'] = yes;
    data['Residential: Single-family home, Apartment, Multi-family building, Secondary residence, Townhouse'] =
        residentialSingleFamilyHomeApartmentMultiFamilyBuildingSecondaryResidenceTownhouse;
    data['Public: Administrative building, Train station, Airport, Sports center, Concert hall'] =
        publicAdministrativeBuildingTrainStationAirportSportsCenterConcertHall;
    data['Mixed: Residential and commercial building, Residential complex with shops'] =
        mixedResidentialAndCommercialBuildingResidentialComplexWithShops;
    data['Institutional: School, Hospital, Town hall, University, Library, Medical center'] =
        institutionalSchoolHospitalTownHallUniversityLibraryMedicalCenter;
    data['Industrial: Factory, Hangar, Logistics building, Production site'] =
        industrialFactoryHangarLogisticsBuildingProductionSite;
    data['Commercial: Store, Office, Shopping center, Hotel, Restaurant, Warehouse, Coworking space'] =
        commercialStoreOfficeShoppingCenterHotelRestaurantWarehouseCoworkingSpace;
    data['Agricultural: Farm, Agricultural building, Barn, Greenhouse'] =
        agriculturalFarmAgriculturalBuildingBarnGreenhouse;
    data['Single-member simplified joint stock company'] =
        singleMemberSimplifiedJointStockCompany;
    data['Single-person public limited company'] =
        singlePersonPublicLimitedCompany;
    data['Real estate rental civil company'] = realEstateRentalCivilCompany;
    data['Joint venture'] = jointVenture;
    data['Special civil company'] = specialCivilCompany;
    data['Single-person limited liability company'] =
        singlePersonLimitedLiabilityCompany;
    data['Opcvm - mutual funds'] = opcvmMutualFunds;
    data['Miscellaneous'] = miscellaneous;
    data['International organizations'] = internationalOrganizations;
    data['Economic interest grouping'] = economicInterestGrouping;
    data['Cooperative'] = cooperative;
    data['Liaison office'] = liaisonOffice;
    data['De facto company'] = deFactoCompany;
    data['General partnership'] = generalPartnership;
    data['Real estate allocation civil company'] =
        realEstateAllocationCivilCompany;
    data['Real estate construction and sale civil company'] =
        realEstateConstructionAndSaleCivilCompany;
    data['Joint ownership'] = jointOwnership;
    data['Real estate management civil company'] =
        realEstateManagementCivilCompany;
    data['Civil society'] = civilSociety;
    data['Association'] = association;
    data['Limited partnership with shares'] = limitedPartnershipWithShares;
    data['Branches'] = branches;
    data['Limited partnership'] = limitedPartnership;
    data['Civil company of means'] = civilCompanyOfMeans;
    data['Professional partnership'] = professionalPartnership;
    data['Decentralized public authorities'] = decentralizedPublicAuthorities;
    data['National public authorities'] = nationalPublicAuthorities;
    data['Public industrial and commercial establishment'] =
        publicIndustrialAndCommercialEstablishment;
    data['Semi-public company'] = semiPublicCompany;
    data['Non-governmental organizations'] = nonGovernmentalOrganizations;
    data['Public administrative establishment'] =
        publicAdministrativeEstablishment;
    data['State-owned company'] = stateOwnedCompany;
    data['Limited liability company'] = limitedLiabilityCompany;
    data['Natural person'] = naturalPerson;
    data['Other'] = other;
    data['Maintenance of computer hardware, office equipment, and other appliances'] =
        maintenanceOfComputerHardwareOfficeEquipmentAndOtherAppliances;
    data['Water catchment, treatment, and distribution (distributed drinking water)'] =
        waterCatchmentTreatmentAndDistributionDistributedDrinkingWater;
    data['Manufacture of audiovisual and communications equipment (television, radio, cameras, video, fixed and mobile telephones, etc.)'] =
        manufactureOfAudiovisualAndCommunicationsEquipmentTelevisionRadioCamerasVideoFixedAndMobileTelephonesEtc;
    data['Manufacture of special-purpose machinery'] =
        manufactureOfSpecialPurposeMachinery;
    data['Cement works, concrete or stone structures, asphalt products, bituminous products, etc.'] =
        cementWorksConcreteOrStoneStructuresAsphaltProductsBituminousProductsEtc;
    data['Small maquis (Garba, alloco, kiosk, braised meat, braised fish, etc.)'] =
        smallMaquisGarbaAllocoKioskBraisedMeatBraisedFishEtc;
    data['Fish (sea fish, freshwater fish, fresh or chilled fish, fry, and farmed fish)'] =
        fishSeaFishFreshwaterFishFreshOrChilledFishFryAndFarmedFish;
    data['Poultry farming (farming of chickens, guinea fowl, turkeys, quail, etc.)'] =
        poultryFarmingFarmingOfChickensGuineaFowlTurkeysQuailEtc;
    data['Oilseed crops (palm, coconut, copra, shea, soy)'] =
        oilseedCropsPalmCoconutCopraSheaSoy;
    data['Activities ancillary to breeding (artificial insemination, etc.) and all services rendered to breeders, excluding veterinary services.'] =
        activitiesAncillaryToBreedingArtificialInseminationEtcAndAllServicesRenderedToBreedersExcludingVeterinaryServices;
    data['Other personal services (funeral services other than body transport, etc.)'] =
        otherPersonalServicesFuneralServicesOtherThanBodyTransportEtc;
    data['Employer, professional, religious, political, trade union, sports, and recreational organizations (NGOs, sports clubs, etc.)'] =
        employerProfessionalReligiousPoliticalTradeUnionSportsAndRecreationalOrganizationsNGOsSportsClubsEtc;
    data['Street cleaning and waste management'] =
        streetCleaningAndWasteManagement;
    data['Manufacture of phytosanitary and insecticide products'] =
        manufactureOfPhytosanitaryAndInsecticideProducts;
    data['Manufacture of assembled wooden articles, packaging, and miscellaneous wooden objects'] =
        manufactureOfAssembledWoodenArticlesPackagingAndMiscellaneousWoodenObjects;
    data['Weaving, jersey manufacturing, and textile finishing (dyeing, printing)'] =
        weavingJerseyManufacturingAndTextileFinishingDyeingPrinting;
    data['Manufacture of fruit and vegetable products (juices and preserves)'] =
        manufactureOfFruitAndVegetableProductsJuicesAndPreserves;
    data['Production of refined oils, margarines, and fats'] =
        productionOfRefinedOilsMargarinesAndFats;
    data['Sale of general merchandise (other general trade)'] =
        saleOfGeneralMerchandiseOtherGeneralTrade;
    data['Trade in other electrical and electronic equipment'] =
        tradeInOtherElectricalAndElectronicEquipment;
    data['Trade in household appliances, radio-television, other domestic equipment, and spare parts'] =
        tradeInHouseholdAppliancesRadioTelevisionOtherDomesticEquipmentAndSpareParts;
    data['Trade in new and second-hand clothing (thrift shop)'] =
        tradeInNewAndSecondHandClothingThriftShop;
    data['Sales of used automotive parts and accessories and other engines'] =
        salesOfUsedAutomotivePartsAndAccessoriesAndOtherEngines;
    data['Trade in agricultural, forestry, and industrial equipment'] =
        tradeInAgriculturalForestryAndIndustrialEquipment;
    data['Buyer of agricultural and processing products'] =
        buyerOfAgriculturalAndProcessingProducts;
    data['Finishing work (tiling and other floor and wall coverings, joinery, glazing, painting, etc.)'] =
        finishingWorkTilingAndOtherFloorAndWallCoveringsJoineryGlazingPaintingEtc;
    data['Funeral services (mortuary activities other than mortuary transport (hearse))'] =
        funeralServicesMortuaryActivitiesOtherThanMortuaryTransportHearse;
    data['Washing (cars, carpets, and miscellaneous)'] =
        washingCarsCarpetsAndMiscellaneous;
    data['Rail transport'] = railTransport;
    data['Maintenance of networks (telephone, electrical, IT, etc.)'] =
        maintenanceOfNetworksTelephoneElectricalITEtc;
    data['Machine maintenance and repair'] = machineMaintenanceAndRepair;
    data['Electricity generation, collection, transmission, and distribution'] =
        electricityGenerationCollectionTransmissionAndDistribution;
    data['Manufacture of other transport equipment (trailers, etc.)'] =
        manufactureOfOtherTransportEquipmentTrailersEtc;
    data['Manufacture of medical instruments, optics (glasses, lenses), and watches, etc.'] =
        manufactureOfMedicalInstrumentsOpticsGlassesLensesAndWatchesEtc;
    data['Manufacture of general-purpose machinery and mechanical appliances'] =
        manufactureOfGeneralPurposeMachineryAndMechanicalAppliances;
    data['Manufacture of other non-metallic mineral products (ceramics, fired bricks, etc.)'] =
        manufactureOfOtherNonMetallicMineralProductsCeramicsFiredBricksEtc;
    data['Manufacture of paints, varnishes, additives, and printing inks'] =
        manufactureOfPaintsVarnishesAdditivesAndPrintingInks;
    data['Manufacture of pharmaceutical products'] =
        manufactureOfPharmaceuticalProducts;
    data['Printing, reproduction, screen printing, calligraphy'] =
        printingReproductionScreenPrintingCalligraphy;
    data['Sawing (sawmills, etc.), slicing, peeling, veneering, planing, wood impregnation'] =
        sawingSawmillsEtcSlicingPeelingVeneeringPlaningWoodImpregnation;
    data['Clothing industry'] = clothingIndustry;
    data['Non-alcoholic beverage production (including mineral water)'] =
        nonAlcoholicBeverageProductionIncludingMineralWater;
    data['Manufacture of other non-dairy food products'] =
        manufactureOfOtherNonDairyFoodProducts;
    data['Production of packaged milk (liquid, powder)'] =
        productionOfPackagedMilkLiquidPowder;
    data['Crude oil and oilcake production'] = crudeOilAndOilcakeProduction;
    data['Stationery and office supplies bookstore'] =
        stationeryAndOfficeSuppliesBookstore;
    data['Trade in telecommunications equipment and accessories (fixed and mobile telephones, fax machines, etc.)'] =
        tradeInTelecommunicationsEquipmentAndAccessoriesFixedAndMobileTelephonesFaxMachinesEtc;
    data['Hardware, drugstore (paint, thinner, colorants, etc.)'] =
        hardwareDrugstorePaintThinnerColorantsEtc;
    data['Sales of crockery, kitchen utensils, and containers'] =
        salesOfCrockeryKitchenUtensilsAndContainers;
    data['Trade in new and second-hand shoes and footwear'] =
        tradeInNewAndSecondHandShoesAndFootwear;
    data['Trade in sanitary materials and equipment'] =
        tradeInSanitaryMaterialsAndEquipment;
    data['Oil companies distributing fuels and lubricants'] =
        oilCompaniesDistributingFuelsAndLubricants;
    data['Sales of automotive parts and accessories and other engines'] =
        salesOfAutomotivePartsAndAccessoriesAndOtherEngines;
    data['Trade in fish and other seawater and inland species'] =
        tradeInFishAndOtherSeawaterAndInlandSpecies;
    data['Other exports (shea, mahogany, cashew, etc.)'] =
        otherExportsSheaMahoganyCashewEtc;
    data['Pineapple exports'] = pineappleExports;
    data['General trade in imported products'] = generalTradeInImportedProducts;
    data['General building maintenance (electricity, painting, waterproofing)'] =
        generalBuildingMaintenanceElectricityPaintingWaterproofing;
    data['Civil engineering (road construction, engineering structures, and networks, etc.)'] =
        civilEngineeringRoadConstructionEngineeringStructuresAndNetworksEtc;
    data['Site preparation (earthworks, etc.)'] = sitePreparationEarthworksEtc;
    data['Manufacturer of soaps and cosmetics'] =
        manufacturerOfSoapsAndCosmetics;
    data['Couturier, model maker, stylist'] = couturierModelMakerStylist;
    data['Blacksmith'] = blacksmith;
    data['Plasterer'] = plasterer;
    data['Building waterproofing'] = buildingWaterproofing;
    data['Machine operator'] = machineOperator;
    data['Other fisheries and aquaculture (fish farming, turtles, crocodiles, shellfish, and other marine products: seaweed, natural sponges, etc.)'] =
        otherFisheriesAndAquacultureFishFarmingTurtlesCrocodilesShellfishAndOtherMarineProductsSeaweedNaturalSpongesEtc;
    data['Activities related to fishing, fish farming, and aquaculture'] =
        activitiesRelatedToFishingFishFarmingAndAquaculture;
    data['Animal products (eggs, honey, fresh milk, hunting products, etc.)'] =
        animalProductsEggsHoneyFreshMilkHuntingProductsEtc;
    data['Horticulture, plants, and seeds (flowers, cuttings, etc.)'] =
        horticulturePlantsAndSeedsFlowersCuttingsEtc;
    data['Pineapple cultivation'] = pineappleCultivation;
    data['Cultivation of other food crops'] = cultivationOfOtherFoodCrops;
    data['Cereal crops (including wheat)'] = cerealCropsIncludingWheat;
    data['Tuber cultivation and processing'] = tuberCultivationAndProcessing;
    data['Growing and processing oranges'] = growingAndProcessingOranges;
    data['Soy and shea cultivation and processing'] =
        soyAndSheaCultivationAndProcessing;
    data['Public education (Universities, Grandes Écoles)'] =
        publicEducationUniversitiesGrandesColes;
    data['Recreational, cultural, and sporting activities (sports centers, gymnasiums, sport fishing, yacht clubs, etc.)'] =
        recreationalCulturalAndSportingActivitiesSportsCentersGymnasiumsSportFishingYachtClubsEtc;
    data['Cyber Café, word processing and photocopying, phone booths, call centers'] =
        cyberCafWordProcessingAndPhotocopyingPhoneBoothsCallCenters;
    data['Textile washing and cleaning (dry cleaning)'] =
        textileWashingAndCleaningDryCleaning;
    data['Agricultural cooperatives'] = agriculturalCooperatives;
    data['Unknown activity'] = unknownActivity;
    data['Mining contractors'] = miningContractors;
    data['Research and development in agronomy'] =
        researchAndDevelopmentInAgronomy;
    data['Medical and pharmaceutical R&D'] = medicalAndPharmaceuticalRD;
    data['Oil suppliers'] = oilSuppliers;
    data['Other activities (IT, data processing, banking, recruitment agencies, etc.)'] =
        otherActivitiesITDataProcessingBankingRecruitmentAgenciesEtc;
    data['Architecture, engineering, and other technical activities (technical consulting)'] =
        architectureEngineeringAndOtherTechnicalActivitiesTechnicalConsulting;
    data['Legal, accounting, tax, management consulting, and debt collection services'] =
        legalAccountingTaxManagementConsultingAndDebtCollectionServices;
    data['IT consulting and software development'] =
        iTConsultingAndSoftwareDevelopment;
    data['Other rentals'] = otherRentals;
    data['Rental of personal and household goods n.e.c. (videotapes, cassettes, furniture, household equipment)'] =
        rentalOfPersonalAndHouseholdGoodsNECVideotapesCassettesFurnitureHouseholdEquipment;
    data['Labor rental'] = laborRental;
    data['Construction equipment rental'] = constructionEquipmentRental;
    data['Rental of civil engineering equipment'] =
        rentalOfCivilEngineeringEquipment;
    data['Rental of office machines and computer equipment'] =
        rentalOfOfficeMachinesAndComputerEquipment;
    data['Rental of machinery and equipment n.c.a. (agricultural equipment)'] =
        rentalOfMachineryAndEquipmentNCAAgriculturalEquipment;
    data['Rental of transport equipment'] = rentalOfTransportEquipment;
    data['Homeowners (Individuals)'] = homeownersIndividuals;
    data['Services provided by non-trading property companies'] =
        servicesProvidedByNonTradingPropertyCompanies;
    data['Rental of real estate and production of housing services (real estate agencies)'] =
        rentalOfRealEstateAndProductionOfHousingServicesRealEstateAgencies;
    data['Money transfer companies'] = moneyTransferCompanies;
    data['Leasing companies'] = leasingCompanies;
    data['Exchange offices'] = exchangeOffices;
    data['Shareholding companies'] = shareholdingCompanies;
    data['Microfinance institutions (financial cooperatives)'] =
        microfinanceInstitutionsFinancialCooperatives;
    data['Financial and insurance auxiliary activities (brokerage, etc.)'] =
        financialAndInsuranceAuxiliaryActivitiesBrokerageEtc;
    data['Insurance and reinsurance (except social security)'] =
        insuranceAndReinsuranceExceptSocialSecurity;
    data['Banks'] = banks;
    data['Financial and stock market intermediation'] =
        financialAndStockMarketIntermediation;
    data['Telecommunications, Internet service providers'] =
        telecommunicationsInternetServiceProviders;
    data['Postal and courier activities'] = postalAndCourierActivities;
    data['Other auxiliary transport activities (bunkering, etc.)'] =
        otherAuxiliaryTransportActivitiesBunkeringEtc;
    data['Cash and parcel transport'] = cashAndParcelTransport;
    data['Freight transport organizations'] = freightTransportOrganizations;
    data['Travel agencies (marketing of air and sea tickets, tourist guides, etc.)'] =
        travelAgenciesMarketingOfAirAndSeaTicketsTouristGuidesEtc;
    data['Airport activities (airport facilities, air consignors, airspace control, etc.)'] =
        airportActivitiesAirportFacilitiesAirConsignorsAirspaceControlEtc;
    data['Port activities (pilotage, port towage, maritime consignment)'] =
        portActivitiesPilotagePortTowageMaritimeConsignment;
    data['Operation of transport infrastructures (ports, airports, bus stations, temporary parking facilities, toll roads, etc.)'] =
        operationOfTransportInfrastructuresPortsAirportsBusStationsTemporaryParkingFacilitiesTollRoadsEtc;
    data['Transit'] = transit;
    data['Pipeline transport'] = pipelineTransport;
    data['Road haulage (including mortuary transport)'] =
        roadHaulageIncludingMortuaryTransport;
    data['Intercity passenger road transport'] =
        intercityPassengerRoadTransport;
    data['Activities auxiliary to transport: handling and storage'] =
        activitiesAuxiliaryToTransportHandlingAndStorage;
    data['Air transport'] = airTransport;
    data['Maritime and lagoon transport'] = maritimeAndLagoonTransport;
    data['Urban road passenger transport (cabs, transport companies, and others)'] =
        urbanRoadPassengerTransportCabsTransportCompaniesAndOthers;
    data['Tourism and leisure'] = tourismAndLeisure;
    data['Nightclubs and casinos'] = nightclubsAndCasinos;
    data['Other restaurants (structured maquis, snack bars, shawarma, etc.)'] =
        otherRestaurantsStructuredMaquisSnackBarsShawarmaEtc;
    data['Restaurants and bars'] = restaurantsAndBars;
    data['Motels (guest rooms)'] = motelsGuestRooms;
    data['Hotels'] = hotels;
    data['Repairs to personal and household goods'] =
        repairsToPersonalAndHouseholdGoods;
    data['Maintenance and repair of bicycles and motorcycles'] =
        maintenanceAndRepairOfBicyclesAndMotorcycles;
    data['Vehicle maintenance and repair (garages, mechanics, sheet metal work, painting)'] =
        vehicleMaintenanceAndRepairGaragesMechanicsSheetMetalWorkPainting;
    data['Ice cream production'] = iceCreamProduction;
    data['Production and distribution of gaseous fuels'] =
        productionAndDistributionOfGaseousFuels;
    data['Various industries'] = variousIndustries;
    data['Joinery, upholstery, manufacture of wooden articles other than furniture (doors, windows, wooden panels)'] =
        joineryUpholsteryManufactureOfWoodenArticlesOtherThanFurnitureDoorsWindowsWoodenPanels;
    data['Furniture manufacturing'] = furnitureManufacturing;
    data['Manufacture of vehicle accessories (bodywork, seats, tires, etc.)'] =
        manufactureOfVehicleAccessoriesBodyworkSeatsTiresEtc;
    data['Shipbuilding and repair'] = shipbuildingAndRepair;
    data['Automotive assembly'] = automotiveAssembly;
    data['Road vehicle manufacturing'] = roadVehicleManufacturing;
    data['Manufacture of electrical machinery and equipment n.e.c.'] =
        manufactureOfElectricalMachineryAndEquipmentNEC;
    data['Manufacture of office machinery and computer equipment'] =
        manufactureOfOfficeMachineryAndComputerEquipment;
    data['Home appliance manufacturing'] = homeApplianceManufacturing;
    data['Manufacture of poles and towers'] = manufactureOfPolesAndTowers;
    data['Welding, boilermaking, metalworking, and metal coating'] =
        weldingBoilermakingMetalworkingAndMetalCoating;
    data['Metal fabrication'] = metalFabrication;
    data['Metallurgy: Primary steel processing'] =
        metallurgyPrimarySteelProcessing;
    data['Manufacture of building materials'] = manufactureOfBuildingMaterials;
    data['Glasses and glassware'] = glassesAndGlassware;
    data['Plastic shoe manufacturing'] = plasticShoeManufacturing;
    data['Manufacture of rubber products'] = manufactureOfRubberProducts;
    data['Manufacture of plastic articles'] = manufactureOfPlasticArticles;
    data['Manufacture of dried rubber'] = manufactureOfDriedRubber;
    data['Other chemical products'] = otherChemicalProducts;
    data['Manufacture of soaps, detergents, and cosmetics'] =
        manufactureOfSoapsDetergentsAndCosmetics;
    data['Manufacture of fertilizers and nitrogen products'] =
        manufactureOfFertilizersAndNitrogenProducts;
    data['Basic chemical industry'] = basicChemicalIndustry;
    data['Publishing, reproduction, and distribution of musical works'] =
        publishingReproductionAndDistributionOfMusicalWorks;
    data['Publishing of books, brochures, newspapers'] =
        publishingOfBooksBrochuresNewspapers;
    data['Paper and cardboard industry (incl. packaging)'] =
        paperAndCardboardIndustryInclPackaging;
    data['Manufacture of footwear, except plastic footwear'] =
        manufactureOfFootwearExceptPlasticFootwear;
    data['Manufacture of leather and leather products'] =
        manufactureOfLeatherAndLeatherProducts;
    data['Manufacture of other textile products'] =
        manufactureOfOtherTextileProducts;
    data['Textile fiber and yarn manufacturing'] =
        textileFiberAndYarnManufacturing;
    data['Tobacco industry, manufacture of tobacco products'] =
        tobaccoIndustryManufactureOfTobaccoProducts;
    data['Production of other alcoholic beverages (wine, champagne, gin, etc.)'] =
        productionOfOtherAlcoholicBeveragesWineChampagneGinEtc;
    data['Brewing and malting'] = brewingAndMalting;
    data['Other dairy industries'] = otherDairyIndustries;
    data['Butter and cheese production'] = butterAndCheeseProduction;
    data['Confectionery (sweets, etc.)'] = confectionerySweetsEtc;
    data['Sugar production (raw or refined cane sugar, sugar syrup)'] =
        sugarProductionRawOrRefinedCaneSugarSugarSyrup;
    data['Cookies'] = cookies;
    data['Pastries'] = pastries;
    data['Pasta manufacturing'] = pastaManufacturing;
    data['Bakery'] = bakery;
    data['Coffee processing'] = coffeeProcessing;
    data['Cocoa processing and chocolate factories'] =
        cocoaProcessingAndChocolateFactories;
    data['Other cereal-based products'] = otherCerealBasedProducts;
    data['Cattle feed production'] = cattleFeedProduction;
    data['Wheat flour production'] = wheatFlourProduction;
    data['Fish and fish products industry'] = fishAndFishProductsIndustry;
    data['Meat and meat products industry (raw hides and skins, etc.)'] =
        meatAndMeatProductsIndustryRawHidesAndSkinsEtc;
    data['Manufacture of lubricants and other petroleum products'] =
        manufactureOfLubricantsAndOtherPetroleumProducts;
    data['Bitumen production'] = bitumenProduction;
    data['Oil refining'] = oilRefining;
    data['Extraction of other products'] = extractionOfOtherProducts;
    data['Raw salt extraction'] = rawSaltExtraction;
    data['Extraction of precious metals (gold, silver, etc.), precious stones (diamonds, emeralds, rubies, etc.)'] =
        extractionOfPreciousMetalsGoldSilverEtcPreciousStonesDiamondsEmeraldsRubiesEtc;
    data['Exploration and extraction of hydrocarbons and natural gas'] =
        explorationAndExtractionOfHydrocarbonsAndNaturalGas;
    data['Fruit and cereal processing'] = fruitAndCerealProcessing;
    data['Cotton processing'] = cottonProcessing;
    data['Rice milling'] = riceMilling;
    data['Coffee and cocoa processing'] = coffeeAndCocoaProcessing;
    data['Trade in packaging and other plastics'] =
        tradeInPackagingAndOtherPlastics;
    data['Trade in beverages, wines, and spirits (cellars, depots, sub-depot)'] =
        tradeInBeveragesWinesAndSpiritsCellarsDepotsSubDepot;
    data['Layout, decoration'] = layoutDecoration;
    data['Toy trade'] = toyTrade;
    data['Jewelry, watches, gifts, luxury goods'] =
        jewelryWatchesGiftsLuxuryGoods;
    data['Trade in natural and artificial flowers'] =
        tradeInNaturalAndArtificialFlowers;
    data['Other specialty stores'] = otherSpecialtyStores;
    data['Department stores and chain stores'] = departmentStoresAndChainStores;
    data['Office furniture and equipment'] = officeFurnitureAndEquipment;
    data['Trade in musical instruments and consumables (records, audio cassettes, etc.)'] =
        tradeInMusicalInstrumentsAndConsumablesRecordsAudioCassettesEtc;
    data['Trade in computer hardware and consumables'] =
        tradeInComputerHardwareAndConsumables;
    data['Sale of photographic and cinematographic equipment and video cassettes'] =
        saleOfPhotographicAndCinematographicEquipmentAndVideoCassettes;
    data['Optical eyewear'] = opticalEyewear;
    data['Trade in recharge cards (telecoms, electronic banking, etc.)'] =
        tradeInRechargeCardsTelecomsElectronicBankingEtc;
    data['Trade in electrical, sanitary, and plumbing materials'] =
        tradeInElectricalSanitaryAndPlumbingMaterials;
    data['Trade in metals, building materials, and bricks (iron, sheet metal, etc.)'] =
        tradeInMetalsBuildingMaterialsAndBricksIronSheetMetalEtc;
    data['Trade in coal and firewood'] = tradeInCoalAndFirewood;
    data['Trade in flat-pack furniture and assembled wood products'] =
        tradeInFlatPackFurnitureAndAssembledWoodProducts;
    data['Timber trade other than exports (logs, lumber, plywood)'] =
        timberTradeOtherThanExportsLogsLumberPlywood;
    data['Leather goods - travel goods'] = leatherGoodsTravelGoods;
    data['Clothing accessories'] = clothingAccessories;
    data['Trade in fabrics and loincloths'] = tradeInFabricsAndLoincloths;
    data['Pharmacies, trade in pharmaceutical and veterinary products'] =
        pharmaciesTradeInPharmaceuticalAndVeterinaryProducts;
    data['Trade in fertilizers, insecticides, and other chemical products'] =
        tradeInFertilizersInsecticidesAndOtherChemicalProducts;
    data['Perfumery and sales of beauty and cosmetic products'] =
        perfumeryAndSalesOfBeautyAndCosmeticProducts;
    data['Service stations'] = serviceStations;
    data['Domestic gas trade'] = domesticGasTrade;
    data['Trade in industrial equipment and supplies'] =
        tradeInIndustrialEquipmentAndSupplies;
    data['Used vehicle sales'] = usedVehicleSales;
    data['Sale of cycles, motorcycles, and accessories'] =
        saleOfCyclesMotorcyclesAndAccessories;
    data['Trade in new motor vehicles'] = tradeInNewMotorVehicles;
    data['Livestock trade (beef, mutton, goats, etc.)'] =
        livestockTradeBeefMuttonGoatsEtc;
    data['Poultry and poultry products (eggs)'] = poultryAndPoultryProductsEggs;
    data["Butcher's and delicatessen"] = butcherSAndDelicatessen;
    data['Latex export'] = latexExport;
    data['Exports of palm oil, peanuts, soybeans, cotton, coconut, etc.'] =
        exportsOfPalmOilPeanutsSoybeansCottonCoconutEtc;
    data['Cotton exports'] = cottonExports;
    data['Banana exports'] = bananaExports;
    data['Timber exports'] = timberExports;
    data['Coffee and cocoa exports'] = coffeeAndCocoaExports;
    data['Pet food trade'] = petFoodTrade;
    data['Livestock feed trade'] = livestockFeedTrade;
    data['Grocery and bread distribution'] = groceryAndBreadDistribution;
    data['Rice and sugar trade'] = riceAndSugarTrade;
    data['General food and convenience products (boutique, supermarket, etc.)'] =
        generalFoodAndConvenienceProductsBoutiqueSupermarketEtc;
    data['Food and tobacco'] = foodAndTobacco;
    data['Other building work'] = otherBuildingWork;
    data['Installation work (electricity, plumbing, telephony, etc.)'] =
        installationWorkElectricityPlumbingTelephonyEtc;
    data['Building construction (masonry, structural work, repairs)'] =
        buildingConstructionMasonryStructuralWorkRepairs;
    data['Real estate promotions'] = realEstatePromotions;
    data['Other public works'] = otherPublicWorks;
    data['Drilling and sounding'] = drillingAndSounding;
    data['Shoe shine'] = shoeShine;
    data['Pet groomer'] = petGroomer;
    data['Dyer, launderer'] = dyerLaunderer;
    data['Traditional pharmacopoeia'] = traditionalPharmacopoeia;
    data['Naturotherapist'] = naturotherapist;
    data['Masseur'] = masseur;
    data['Esthetician'] = esthetician;
    data['Hairdresser'] = hairdresser;
    data['Hatter'] = hatter;
    data['Bonnetier'] = bonnetier;
    data['Upholsterer'] = upholsterer;
    data['Flooring'] = flooring;
    data['Potter'] = potter;
    data['Artist painter'] = artistPainter;
    data['Decorative painter'] = decorativePainter;
    data['Florist'] = florist;
    data['Picture framer'] = pictureFramer;
    data['Decorator'] = decorator;
    data['Ceramist'] = ceramist;
    data['Lathe-mill'] = latheMill;
    data['Appliance and electronics repairer'] =
        applianceAndElectronicsRepairer;
    data['Cycle and motorcycle repairer'] = cycleAndMotorcycleRepairer;
    data['Vulcanizer'] = vulcanizer;
    data['Car repairers (small garages, etc.)'] = carRepairersSmallGaragesEtc;
    data['Watchmaker'] = watchmaker;
    data['Refrigeration specialist'] = refrigerationSpecialist;
    data['Manufacturer and repairer of plastic objects (flower pots, mannequins, tarpaulins, sails, etc.)'] =
        manufacturerAndRepairerOfPlasticObjectsFlowerPotsMannequinsTarpaulinsSailsEtc;
    data['Manufacturer of textile articles (weavers, etc.)'] =
        manufacturerOfTextileArticlesWeaversEtc;
    data['Electrical technician'] = electricalTechnician;
    data['Boilermaker'] = boilermaker;
    data['Newspaper dispenser'] = newspaperDispenser;
    data['Screen printer'] = screenPrinter;
    data['Reporter (Photographer, cameraman)'] = reporterPhotographerCameraman;
    data['Graphic designer'] = graphicDesigner;
    data['Charcoal producer'] = charcoalProducer;
    data['Tanner'] = tanner;
    data['Woodturner'] = woodturner;
    data['Sculptor'] = sculptor;
    data['Jeweller'] = jeweller;
    data['Canoe builder and repairer'] = canoeBuilderAndRepairer;
    data['Manufacturer of crates and packaging'] =
        manufacturerOfCratesAndPackaging;
    data['Carpenter, coffin maker'] = carpenterCoffinMaker;
    data['Leather goods'] = leatherGoods;
    data['Marble mason'] = marbleMason;
    data['Stone engraver'] = stoneEngraver;
    data['Foundry'] = foundry;
    data['Locksmith'] = locksmith;
    data['Ironmonger'] = ironmonger;
    data['Cabinetmaker'] = cabinetmaker;
    data['Shoemaker'] = shoemaker;
    data['Plumber'] = plumber;
    data['House painter'] = housePainter;
    data['Tile and brick manufacturer'] = tileAndBrickManufacturer;
    data['Mason'] = mason;
    data['Refrigeration technician'] = refrigerationTechnician;
    data['Electronic electrician'] = electronicElectrician;
    data['Roofer (sheet metal, tiles)'] = rooferSheetMetalTiles;
    data['Carpenter'] = carpenter;
    data['Tilesetter'] = tilesetter;
    data['Glazier'] = glazier;
    data['Staffer'] = staffer;
    data['Pipefitter'] = pipefitter;
    data['Water bagging and ice maker'] = waterBaggingAndIceMaker;
    data['Manufacturer of beverages (alcoholic and non-alcoholic)'] =
        manufacturerOfBeveragesAlcoholicAndNonAlcoholic;
    data['Oil producer'] = oilProducer;
    data['Fish smoker'] = fishSmoker;
    data['Manufacturer of attiéké'] = manufacturerOfAttiK;
    data['Cereal, vegetable, and tuber grinders, coffee and cocoa decorticators, etc.'] =
        cerealVegetableAndTuberGrindersCoffeeAndCocoaDecorticatorsEtc;
    data['Ice cream maker, curd manufacturer'] = iceCreamMakerCurdManufacturer;
    data['Pastry cook'] = pastryCook;
    data['Baker'] = baker;
    data['Delicatessen'] = delicatessen;
    data['Boucher chevillard, butcher'] = boucherChevillardButcher;
    data['Activities ancillary to agriculture (crop treatment and protection, land preparation, etc.)'] =
        activitiesAncillaryToAgricultureCropTreatmentAndProtectionLandPreparationEtc;
    data['Breeding of equines and other animals (horses, dogs, snails, ostriches, and other land animals not classified elsewhere)'] =
        breedingOfEquinesAndOtherAnimalsHorsesDogsSnailsOstrichesAndOtherLandAnimalsNotClassifiedElsewhere;
    data['Pig farming'] = pigFarming;
    data['Sheep and goat farming'] = sheepAndGoatFarming;
    data['Cattle breeding'] = cattleBreeding;
    data['Forestry (logs, timber, firewood, industrial wood)'] =
        forestryLogsTimberFirewoodIndustrialWood;
    data['Forestry'] = forestry;
    data['Other export crops'] = otherExportCrops;
    data['Sweet banana cultivation'] = sweetBananaCultivation;
    data['Cotton growing'] = cottonGrowing;
    data['Growing coffee'] = growingCoffee;
    data['Growing cocoa'] = growingCocoa;
    data['Fishing and fish farming'] = fishingAndFishFarming;
    data['Fruit growing'] = fruitGrowing;
    data['Growing vegetables and condiments'] = growingVegetablesAndCondiments;
    data['Tuber and plantain cultivation'] = tuberAndPlantainCultivation;
    data['Other crops and processing of agricultural products'] =
        otherCropsAndProcessingOfAgriculturalProducts;
    data['Rubber tree cultivation and processing'] =
        rubberTreeCultivationAndProcessing;
    data['Cotton growing and processing'] = cottonGrowingAndProcessing;
    data['Growing and processing sugar cane'] = growingAndProcessingSugarCane;
    data['Growing and processing cereals'] = growingAndProcessingCereals;
    data['Growing and processing other fruits and vegetables'] =
        growingAndProcessingOtherFruitsAndVegetables;
    data['Mango growing and processing'] = mangoGrowingAndProcessing;
    data['Pineapple growing and processing'] = pineappleGrowingAndProcessing;
    data['Other oilseed crops and processing'] = otherOilseedCropsAndProcessing;
    data['Coconut and copra growing and processing'] =
        coconutAndCopraGrowingAndProcessing;
    data['Growing and processing palm nuts'] = growingAndProcessingPalmNuts;
    data['Compulsory social security (CGRAE)'] = compulsorySocialSecurityCGRAE;
    data['Other public prerogative services'] = otherPublicPrerogativeServices;
    data['Public health (university hospitals, hospitals, health centers, others)'] =
        publicHealthUniversityHospitalsHospitalsHealthCentersOthers;
    data['Economic administration (EPIC, EPA Research institutes)'] =
        economicAdministrationEPICEPAResearchInstitutes;
    data['General administration (Institutions, etc.)'] =
        generalAdministrationInstitutionsEtc;
    data['Domestic services'] = domesticServices;
    data['Gambling (casino, PMU, LOTO, etc.)'] = gamblingCasinoPMULOTOEtc;
    data['Activities of media libraries, museums, nature reserves (zoo, national parks, etc.)'] =
        activitiesOfMediaLibrariesMuseumsNatureReservesZooNationalParksEtc;
    data['Photo lab'] = photoLab;
    data['Show promotion'] = showPromotion;
    data['Radio and television (including local)'] =
        radioAndTelevisionIncludingLocal;
    data['Film activities'] = filmActivities;
    data['Press agencies'] = pressAgencies;
    data['Couture and haute couture'] = coutureAndHauteCouture;
    data['Hairdressing, beauty care'] = hairdressingBeautyCare;
    data['Pruning'] = pruning;
    data['Sewage treatment (sewage companies, garbage collectors, civil engineering, etc.)'] =
        sewageTreatmentSewageCompaniesGarbageCollectorsCivilEngineeringEtc;
    data['Social action (CNPS, etc.)'] = socialActionCNPSEtc;
    data['Veterinary services'] = veterinaryServices;
    data['Human health (clinics, medical or dental practices, local infirmaries, biological analysis laboratories, etc.)'] =
        humanHealthClinicsMedicalOrDentalPracticesLocalInfirmariesBiologicalAnalysisLaboratoriesEtc;
    data['Continuing education and other teaching activities (driving school, sewing school, music, dance, etc.)'] =
        continuingEducationAndOtherTeachingActivitiesDrivingSchoolSewingSchoolMusicDanceEtc;
    data['General and vocational higher education'] =
        generalAndVocationalHigherEducation;
    data['General and vocational secondary education'] =
        generalAndVocationalSecondaryEducation;
    data['Pre-school and primary education'] = preSchoolAndPrimaryEducation;
    data['Holdings'] = holdings;
    data['Liaison offices'] = liaisonOffices;
    data['Other services (aerial photography, etc.)'] =
        otherServicesAerialPhotographyEtc;
    data['Private detectives'] = privateDetectives;
    data['Surveillance, security, and guarding'] =
        surveillanceSecurityAndGuarding;
    data['Cleaning of premises and areas'] = cleaningOfPremisesAndAreas;
    data['Hostess and model'] = hostessAndModel;
    data['Advertising, product promotion'] = advertisingProductPromotion;
    data['Car inspection'] = carInspection;
    data['Quality control'] = qualityControl;
    data['Design office'] = designOffice;
    data['Social science research and development, etc.'] =
        socialScienceResearchAndDevelopmentEtc;
    data['Services'] = services;
    data['Trade'] = trade;
    data['Microenterprise regime'] = microenterpriseRegime;
    data['Entrepreneurship regime'] = entrepreneurshipRegime;
    data['Flat-rate tax for small traders and craftsmen'] =
        flatRateTaxForSmallTradersAndCraftsmen;
    data["Transporters' regime"] = transportersRegime;
    data['Without a plan'] = withoutAPlan;
    data["Employers' scheme"] = employersScheme;
    data['Non-commercial profits regime'] = nonCommercialProfitsRegime;
    data['Lump-sum tax regime'] = lumpSumTaxRegime;
    data['Simplified real tax regime'] = simplifiedRealTaxRegime;
    data['Standard real tax regime'] = standardRealTaxRegime;
    data['Create Enterprise'] = createEnterprise;
    data['Created DateTime'] = createdDateTime;
    data['Cadastral Parcel Address'] = cadastralParcelAddress;
    data['Cadastral Parcel'] = cadastralParcel;
    data['Secondary establishments'] = secondaryEstablishments;
    data['Photos and Documents'] = photosAndDocuments;
    data['Tax Regime'] = taxRegime;
    data['Turnover'] = turnover;
    data['Number Of Employees'] = numberOfEmployees;
    data['Number Of Establishments'] = numberOfEstablishments;
    data['Details Of Secondary Activities'] = detailsOfSecondaryActivities;
    data['Secondary Activities'] = secondaryActivities;
    data['Details Of The Main Activity'] = detailsOfTheMainActivity;
    data['Activity type'] = activityType;
    data['Start Of Activity'] = startOfActivity;
    data['Share Capital'] = shareCapital;
    data['Shareholder Email'] = shareholderEmail;
    data['Shareholder Telephone'] = shareholderTelephone;
    data['NCC'] = nCC;
    data['Last Name and First Name'] = lastNameAndFirstName;
    data['Shareholder Or Associate'] = shareholderOrAssociate;
    data['Occupation Type'] = occupationType;
    data['Annual Rental Value'] = annualRentalValue;
    data['Nature Of Premises'] = natureOfPremises;
    data['PADA (Addressing Project for Roads and Public Places in the District of Abidjan)'] =
        pADAAddressingProjectForRoadsAndPublicPlacesInTheDistrictOfAbidjan;
    data['Unique Land Identifier of Ivory Coast'] =
        uniqueLandIdentifierOfIvoryCoast;
    data['Head Office / Owner'] = headOfficeOwner;
    data['NCC TAN'] = nCCTAN;
    data['Manager Telephone'] = managerTelephone;
    data['NCC (Taxpayer Account Number)'] = nCCTaxpayerAccountNumber;
    data['Postal Address'] = postalAddress;
    data['Email'] = email;
    data['Telephone'] = telephone;
    data['RCCM (Trade and Personal Property Credit Register)'] =
        rCCMTradeAndPersonalPropertyCreditRegister;
    data['Legal Form'] = legalForm;
    data['Legal Entity'] = legalEntity;
    data['Natural Person'] = naturalPerson;
    data['Enterprise Creation Time'] = enterpriseCreationTime;
    data['Acronym'] = acronym;
    data['Name Or Business Name'] = nameOrBusinessName;
    data['Taxpayer Identification'] = taxpayerIdentification;
    return data;
  }
}

List<String> splitStringByNewline(String input, data) {
  // Split the input string by '\n' and return as a list of strings
  return input.split('\n').map((s) => s.trim()).toList();
}

class FormFieldModel {
  String? key;
  String? value;

  FormFieldModel({this.value, this.key});
}

// Function to clean the key
String cleanKey(String key) {
  // Remove unwanted characters, symbols, and spaces
  return key.replaceAll(RegExp(r'[^\w]'),
      ''); // This regex keeps only word characters (alphanumeric and underscores)
}
