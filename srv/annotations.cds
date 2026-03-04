using WarehouseOrderService as service from './catalog-service';

// ─────────────────────────────────────────────────────────────────────────────
// UI Annotations for WarehouseOrders (List Report + Object Page)
// ─────────────────────────────────────────────────────────────────────────────
annotate service.WarehouseOrders with @(
    UI.HeaderInfo: {
        $Type           : 'UI.HeaderInfoType',
        TypeName        : 'Warehouse Order',
        TypeNamePlural  : 'Warehouse Orders',
        Title           : { Value: WarehouseOrder },
        Description     : { Value: EWMWarehouse }
    },

    // ── List Report Filter Bar ──────────────────────────────────────────────
    UI.SelectionFields: [
        EWMWarehouse,
        WarehouseOrderStatus,
        ActivityArea,
        Queue,
        ExecutingResource,
        WhseOrderCreationDateTime,
        WhseOrderLatestStartDateTime
    ],

    // ── List Report Table Columns ───────────────────────────────────────────
    UI.LineItem: [
        { $Type: 'UI.DataField', Value: EWMWarehouse,                   Label: 'Warehouse',         ![@UI.Importance]: #High },
        { $Type: 'UI.DataField', Value: WarehouseOrder,                 Label: 'Order',             ![@UI.Importance]: #High },
        {
            $Type: 'UI.DataFieldForAnnotation',
            Target: '@UI.DataPoint#StatusCriticality',
            Label: 'Status',
            ![@UI.Importance]: #High
        },
        { $Type: 'UI.DataField', Value: ActivityArea,                   Label: 'Activity Area',     ![@UI.Importance]: #Medium },
        { $Type: 'UI.DataField', Value: Queue,                          Label: 'Queue',             ![@UI.Importance]: #Medium },
        { $Type: 'UI.DataField', Value: ExecutingResource,              Label: 'Resource',          ![@UI.Importance]: #Medium },
        { $Type: 'UI.DataField', Value: WhseOrderCreationDateTime,      Label: 'Created At',        ![@UI.Importance]: #Low },
        { $Type: 'UI.DataField', Value: WhseOrderLatestStartDateTime,   Label: 'Latest Start',      ![@UI.Importance]: #Low },
        {
            $Type: 'UI.DataFieldForAction',
            Action: 'WarehouseOrderService.AssignWarehouseOrder',
            Label: 'Assign Resource',
            ![@UI.Importance]: #High
        },
        {
            $Type: 'UI.DataFieldForAction',
            Action: 'WarehouseOrderService.SetWarehouseOrderToInProcess',
            Label: 'Set In Process',
            ![@UI.Importance]: #High
        }
    ],

    // ── Status Data Point with Criticality ─────────────────────────────────
    UI.DataPoint #StatusCriticality: {
        $Type       : 'UI.DataPointType',
        Value       : WarehouseOrderStatus,
        Title       : 'Status',
        Criticality : {
            $edmJson: {
                $If: [
                    { $Eq: [ { $Path: 'WarehouseOrderStatus' }, 'C' ] }, 3,
                    { $If: [
                        { $Eq: [ { $Path: 'WarehouseOrderStatus' }, 'I' ] }, 2,
                        0
                    ]}
                ]
            }
        }
    },

    // ── Object Page Identification (Header Actions) ─────────────────────────
    UI.Identification: [
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'WarehouseOrderService.AssignWarehouseOrder',
            Label : 'Assign to Resource'
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'WarehouseOrderService.SetWarehouseOrderToInProcess',
            Label : 'Set to In Process'
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'WarehouseOrderService.UnassignWarehouseOrder',
            Label : 'Unassign Resource'
        }
    ],

    // ── Object Page Facets ──────────────────────────────────────────────────
    UI.Facets: [
        {
            $Type       : 'UI.CollectionFacet',
            Label       : 'General Information',
            ID          : 'GeneralInfo',
            Facets      : [
                {
                    $Type   : 'UI.ReferenceFacet',
                    Label   : 'Order Details',
                    ID      : 'OrderDetails',
                    Target  : '@UI.FieldGroup#OrderDetails'
                },
                {
                    $Type   : 'UI.ReferenceFacet',
                    Label   : 'Scheduling',
                    ID      : 'Scheduling',
                    Target  : '@UI.FieldGroup#Scheduling'
                },
                {
                    $Type   : 'UI.ReferenceFacet',
                    Label   : 'Resource & Users',
                    ID      : 'ResourceUsers',
                    Target  : '@UI.FieldGroup#ResourceUsers'
                }
            ]
        },
        {
            $Type   : 'UI.ReferenceFacet',
            Label   : 'Warehouse Tasks',
            ID      : 'WarehouseTasks',
            Target  : 'Tasks/@UI.LineItem'
        },
        {
            $Type   : 'UI.ReferenceFacet',
            Label   : 'Pick Handling Units',
            ID      : 'PickHUs',
            Target  : 'PickHandlingUnits/@UI.LineItem'
        }
    ],

    // ── Field Groups ────────────────────────────────────────────────────────
    UI.FieldGroup #OrderDetails: {
        $Type : 'UI.FieldGroupType',
        Data  : [
            { $Type: 'UI.DataField', Value: EWMWarehouse },
            { $Type: 'UI.DataField', Value: WarehouseOrder },
            { $Type: 'UI.DataField', Value: WarehouseOrderStatus },
            { $Type: 'UI.DataField', Value: ActivityArea },
            { $Type: 'UI.DataField', Value: Queue },
            { $Type: 'UI.DataField', Value: WarehouseOrderCreationRule },
            { $Type: 'UI.DataField', Value: WhseProcessTypeDocumentHdr },
            { $Type: 'UI.DataField', Value: WarehouseOrderIsSplit },
            { $Type: 'UI.DataField', Value: WhseOrderForSplitWhseOrder }
        ]
    },

    UI.FieldGroup #Scheduling: {
        $Type : 'UI.FieldGroupType',
        Data  : [
            { $Type: 'UI.DataField', Value: WhseOrderCreationDateTime },
            { $Type: 'UI.DataField', Value: WarehouseOrderStartDateTime },
            { $Type: 'UI.DataField', Value: WhseOrderLatestStartDateTime },
            { $Type: 'UI.DataField', Value: WhseOrderConfirmedDateTime },
            { $Type: 'UI.DataField', Value: WarehouseOrderPlannedDuration },
            { $Type: 'UI.DataField', Value: WhseOrderPlanDurationTimeUnit }
        ]
    },

    UI.FieldGroup #ResourceUsers: {
        $Type : 'UI.FieldGroupType',
        Data  : [
            { $Type: 'UI.DataField', Value: ExecutingResource },
            { $Type: 'UI.DataField', Value: Processor },
            { $Type: 'UI.DataField', Value: CreatedByUser },
            { $Type: 'UI.DataField', Value: LastChangedByUser },
            { $Type: 'UI.DataField', Value: ConfirmedByUser },
            { $Type: 'UI.DataField', Value: WhseOrderLastChgUTCDateTime }
        ]
    }
);

// ── Tasks sub-table annotations ─────────────────────────────────────────────
annotate service.WarehouseTasks with @(
    UI.LineItem: [
        { $Type: 'UI.DataField', Value: WarehouseTask,          Label: 'Task',              ![@UI.Importance]: #High },
        { $Type: 'UI.DataField', Value: WarehouseTaskItem,      Label: 'Item',              ![@UI.Importance]: #High },
        { $Type: 'UI.DataField', Value: WarehouseTaskStatus,    Label: 'Status',            ![@UI.Importance]: #High },
        { $Type: 'UI.DataField', Value: Product,                Label: 'Product',           ![@UI.Importance]: #High },
        { $Type: 'UI.DataField', Value: TargetQuantityInBaseUnit, Label: 'Target Qty',      ![@UI.Importance]: #Medium },
        { $Type: 'UI.DataField', Value: ActualQuantityInBaseUnit, Label: 'Actual Qty',      ![@UI.Importance]: #Medium },
        { $Type: 'UI.DataField', Value: SourceStorageBin,       Label: 'Source Bin',        ![@UI.Importance]: #Medium },
        { $Type: 'UI.DataField', Value: DestinationStorageBin,  Label: 'Dest. Bin',         ![@UI.Importance]: #Medium },
        { $Type: 'UI.DataField', Value: ExecutingResource,      Label: 'Resource',          ![@UI.Importance]: #Low }
    ]
);

// ── PickHandlingUnits sub-table annotations ──────────────────────────────────
annotate service.WarehouseOrderPickHandlingUnits with @(
    UI.LineItem: [
        { $Type: 'UI.DataField', Value: HandlingUnitExternalID,         Label: 'Handling Unit',     ![@UI.Importance]: #High },
        { $Type: 'UI.DataField', Value: PackagingMaterial,              Label: 'Packaging Material',![@UI.Importance]: #High },
        { $Type: 'UI.DataField', Value: EWMWhseOrderNmbrOfHndlgUnits,   Label: 'HU Identification', ![@UI.Importance]: #Medium }
    ]
);
