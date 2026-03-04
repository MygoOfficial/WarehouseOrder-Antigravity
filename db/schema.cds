namespace com.warehouse.ewm;

using { cuid, managed } from '@sap/cds/common';

// ─────────────────────────────────────────────────────────────────────────────
// Entity: WarehouseOrder
// Source: EDMX WarehouseOrderType  (Keys: EWMWarehouse, WarehouseOrder)
// ─────────────────────────────────────────────────────────────────────────────
entity WarehouseOrder {
    key EWMWarehouse                    : String(4)         @title: 'Warehouse Number'              @Common.Label: 'Warehouse Number';
    key WarehouseOrder                  : String(10)        @title: 'Warehouse Order'               @Common.Label: 'Warehouse Order';
        WarehouseOrderStatus            : String(1)         @title: 'Warehouse Order Status'        @Common.Label: 'WO Status';
        WhseOrderCreationDateTime       : Timestamp         @title: 'Creation Date/Time'            @readonly;
        WarehouseOrderStartDateTime     : Timestamp         @title: 'Start Date/Time'               @readonly;
        WhseOrderConfirmedDateTime      : Timestamp         @title: 'Confirmed Date/Time'           @readonly;
        WhseOrderLastChgUTCDateTime     : Timestamp         @title: 'Last Changed (UTC)'            @readonly  @odata.etag;
        WhseOrderLatestStartDateTime    : Timestamp         @title: 'Latest Start Date/Time';
        WarehouseOrderCreationRule      : String(4)         @title: 'WO Creation Rule';
        WhseOrderCreationRuleCategory   : String(1)         @title: 'Creation Rule Category';
        ActivityArea                    : String(4)         @title: 'Activity Area';
        Queue                           : String(10)        @title: 'Queue';
        Processor                       : String(12)        @title: 'Processor';
        ExecutingResource               : String(18)        @title: 'Executing Resource';
        WhseProcessTypeDocumentHdr      : String(4)         @title: 'Process Type (Doc. Hdr)';
        CreatedByUser                   : String(12)        @title: 'Created By'                    @readonly;
        LastChangedByUser               : String(12)        @title: 'Last Changed By'               @readonly;
        ConfirmedByUser                 : String(12)        @title: 'Confirmed By'                  @readonly;
        WhseOrderForSplitWhseOrder      : String(10)        @title: 'Split Warehouse Order';
        WarehouseOrderIsSplit           : Boolean           @title: 'Is Split Order';
        WarehouseOrderPlannedDuration   : Decimal(15, 3)    @title: 'Planned Duration';
        WhseOrderPlanDurationTimeUnit   : String(3)         @title: 'Duration Time Unit';

        // Compositions to child entities
        PickHandlingUnits               : Composition of many WarehouseOrderPickHandlingUnit
                                            on PickHandlingUnits.EWMWarehouse    = EWMWarehouse
                                            and PickHandlingUnits.WarehouseOrder = WarehouseOrder;
        Tasks                           : Composition of many WarehouseTask
                                            on Tasks.EWMWarehouse    = EWMWarehouse
                                            and Tasks.WarehouseOrder = WarehouseOrder;
}

// ─────────────────────────────────────────────────────────────────────────────
// Entity: WarehouseOrderPickHandlingUnit
// Source: EDMX WarehouseOrderPickHndlgUnit_Type
// ─────────────────────────────────────────────────────────────────────────────
entity WarehouseOrderPickHandlingUnit {
    key EWMWarehouse                : String(4)     @title: 'Warehouse Number'          @readonly;
    key WarehouseOrder              : String(10)    @title: 'Warehouse Order'           @readonly;
    key HandlingUnitExternalID      : String(20)    @title: 'Handling Unit';
        PackagingMaterial           : String(40)    @title: 'Product (Packaging Mat.)'  @readonly;
        EWMWhseOrderNmbrOfHndlgUnits : String(3)   @title: 'HU Identification'         @readonly;
}

// ─────────────────────────────────────────────────────────────────────────────
// Entity: WarehouseTask
// Source: EDMX WarehouseTaskType
// ─────────────────────────────────────────────────────────────────────────────
entity WarehouseTask {
    key EWMWarehouse                    : String(4)         @title: 'Warehouse Number'              @readonly;
    key WarehouseTask                   : String(12)        @title: 'Warehouse Task'                @readonly;
    key WarehouseTaskItem               : String(4)         @title: 'WT Item'                       @readonly;
        WarehouseOrder                  : String(10)        @title: 'Warehouse Order';
        WhseTaskCrtnUTCDateTime         : Timestamp         @title: 'Created (UTC)'                 @readonly;
        WhseTaskLastChgUTCDateTime      : Timestamp         @title: 'Last Changed (UTC)'            @readonly;
        WhseTaskConfUTCDateTime         : Timestamp         @title: 'Confirmed (UTC)'               @readonly;
        ConfirmedByUser                 : String(12)        @title: 'Confirmed By'                  @readonly;
        WhseTaskPlannedClosingDateTime  : Timestamp         @title: 'Planned Closing Date/Time';
        WhseTaskGoodsReceiptDateTime    : Timestamp         @title: 'GR Date/Time';
        WarehouseTaskStatus             : String(1)         @title: 'WT Status';
        WarehouseProcessType            : String(4)         @title: 'Warehouse Process Type';
        WarehouseProcessCategory        : String(1)         @title: 'Warehouse Process Category';
        IsHandlingUnitWarehouseTask     : Boolean           @title: 'Is HU Warehouse Task';
        EWMHandlingUnitType             : String(4)         @title: 'Handling Unit Type';
        HandlingUnitTypeGroup           : String(4)         @title: 'HU Type Group';
        HomogeneousFullPalletPick       : String(1)         @title: 'Homogeneous Full Pallet Pick';
        EWMPutAwayPhysInvtryPlnSts      : String(1)         @title: 'Putaway PI Plan.';
        EWMWhseTskLowStkChkPlnSts       : String(1)         @title: 'L.StkChk Plan.';
        EWMPutAwayPhysInvtryExecSts     : String(1)         @title: 'Ptwy PI Done';
        EWMWhseTskLowStkChkExecSts      : String(1)         @title: 'L.StkChk Done';
        Product                         : String(40)        @title: 'Product';
        Batch                           : String(10)        @title: 'Batch';
        BatchChangeIsNotAllowed         : Boolean           @title: 'Batch Change Not Allowed';
        CountryOfOrigin                 : String(3)         @title: 'Country/Region of Origin';
        ShelfLifeExpirationDate         : Date              @title: 'Shelf Life Expiration Date';
        EWMStockType                    : String(2)         @title: 'Stock Type';
        EWMStockUsage                   : String(1)         @title: 'Stock Usage';
        EWMStockOwner                   : String(10)        @title: 'Stock Owner';
        EntitledToDisposeParty          : String(10)        @title: 'Disposal Party';
        WBSElementInternalID            : String(8)         @title: 'WBS Internal ID';
        WBSElementExternalID            : String(24)        @title: 'WBS Element';
        SpecialStockIdfgSalesOrder      : String(10)        @title: 'Special Stock Sales Order';
        SpecialStockIdfgSalesOrderItem  : String(6)         @title: 'Special Stock Sales Order Item';
        EWMSupToProdnJITCallNmbr        : String(10)        @title: 'S2P JIT Call';
        EWMSupToProdnJITCallItmNmbr     : String(6)         @title: 'S2P JIT Call Item';
        EWMSupToCustJITCallNmbr         : String(10)        @title: 'S2C JIT Call';
        EWMSupToCustJITCallItmNmbr      : String(6)         @title: 'S2C JIT Call Item';
        ExecutingResource               : String(18)        @title: 'Executing Resource';
        WarehouseMovementsReason        : String(4)         @title: 'Movement Reason';
        ProductionOrder                 : String(12)        @title: 'Manufacturing Order';
        EWMProductionSupplyArea         : String(15)        @title: 'Production Supply Area';
        EWMDocumentCategory             : String(3)         @title: 'Document Category';
        EWMReferenceDocumentCategory    : String(3)         @title: 'Reference Doc. Category';
        EWMDelivery                     : String(35)        @title: 'Delivery Document';
        EWMDeliveryItem                 : String(10)        @title: 'Delivery Item';
        PurchasingDocument              : String(10)        @title: 'Purchasing Document';
        PurchasingDocumentItem          : String(5)         @title: 'Purchasing Document Item';
        SalesDocument                   : String(10)        @title: 'Sales Document';
        SalesDocumentItem               : String(6)         @title: 'Sales Document Item';
        BaseUnit                        : String(3)         @title: 'Base Unit of Measure'          @Measures.Unit;
        EWMBaseUnitISOCode              : String(3)         @title: 'Base Unit ISO Code';
        AlternativeUnit                 : String(3)         @title: 'Alternative Unit of Measure'   @Measures.Unit;
        EWMAlternativeUnitISOCode       : String(3)         @title: 'Alt. Unit ISO Code';
        TargetQuantityInBaseUnit        : Decimal(31, 14)   @title: 'Target Quantity (Base)';
        TargetQuantityInAltvUnit        : Decimal(31, 14)   @title: 'Target Quantity (Alt.)';
        ActualQuantityInBaseUnit        : Decimal(31, 14)   @title: 'Actual Quantity (Base)';
        ActualQuantityInAltvUnit        : Decimal(31, 14)   @title: 'Actual Quantity (Alt.)';
        DifferenceQuantityInBaseUnit    : Decimal(31, 14)   @title: 'Difference Quantity (Base)';
        DifferenceQuantityInAltvUnit    : Decimal(31, 14)   @title: 'Difference Quantity (Alt.)';
        WhseTaskNetWeightUnitOfMeasure  : String(3)         @title: 'Weight Unit';
        WhseTaskNetWeight               : Decimal(15, 3)    @title: 'Net Weight';
        WhseTaskNetVolumeUnitOfMeasure  : String(3)         @title: 'Volume Unit';
        WhseTaskNetVolume               : Decimal(15, 3)    @title: 'Net Volume';
        SourceStorageType               : String(4)         @title: 'Source Storage Type';
        SourceStorageSection            : String(4)         @title: 'Source Storage Section';
        SourceStorageBin                : String(18)        @title: 'Source Storage Bin';
        SourceResource                  : String(18)        @title: 'Source Resource';
        DestinationStorageType          : String(4)         @title: 'Destination Storage Type';
        DestinationStorageSection       : String(4)         @title: 'Destination Storage Section';
        DestinationStorageBin           : String(18)        @title: 'Destination Storage Bin';
        DestinationResource             : String(18)        @title: 'Destination Resource';
        WhseTaskTwoStepPickingType      : String(1)         @title: 'Two-Step Picking Type';
        WhseTaskTwoStepPickingRlvnce    : String(1)         @title: 'Two-Step Picking Relevance';
        ActivityArea                    : String(4)         @title: 'Activity Area';
        SourceHandlingUnit              : String(20)        @title: 'Source Handling Unit';
        DestinationHandlingUnit         : String(20)        @title: 'Destination Handling Unit';
        WarehouseTaskExceptionCode      : String(4)         @title: 'Exception Code';
        WhseTaskSortingSequenceValue    : Decimal(10, 0)    @title: 'Sorting Sequence';
        WarehouseOrderSequenceValue     : Double            @title: 'WO Sequence Value';
        WarehouseOrderActivityArea      : String(4)         @title: 'WO Activity Area';
        WarehouseOrderCreationRule      : String(4)         @title: 'WO Creation Rule';
        WarehouseOrderQueue             : String(10)        @title: 'WO Queue';
        WarehouseActivityType           : String(4)         @title: 'Activity Type';
        EWMConsolidationGroup           : String(10)        @title: 'Consolidation Group';
        EWMWarehouseTaskPriority        : Integer           @title: 'WT Priority';
        CreatedByUser                   : String(12)        @title: 'Created By';
        EWMRoute                        : String(10)        @title: 'Route';
        EWMCanceledWarehouseTask        : String(12)        @title: 'Canceled WH Task';
        SerialNumberRequiredLevel       : String(1)         @title: 'Serial Number Requirement';
}
