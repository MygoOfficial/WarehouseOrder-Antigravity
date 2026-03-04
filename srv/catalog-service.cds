using { com.warehouse.ewm as ewm } from '../db/schema';

// ─────────────────────────────────────────────────────────────────────────────
// OData V4 Service: WarehouseOrderService
// URL: /odata/v4/warehouseorder/
// ─────────────────────────────────────────────────────────────────────────────
service WarehouseOrderService @(path: '/odata/v4/warehouseorder') {

    // ------------------------------------------------------------------
    // Main entity: WarehouseOrders
    // ------------------------------------------------------------------
    @Capabilities.Insertable: false
    @Capabilities.Deletable: false
    entity WarehouseOrders as projection on ewm.WarehouseOrder
        actions {
            /**
             * AssignWarehouseOrder: Assigns a resource (forklift / user) to this WO.
             * Bound action on WarehouseOrders entity.
             */
            @Common.IsActionCritical
            action AssignWarehouseOrder(
                EWMResource: String(18) @title: 'Resource'
            ) returns WarehouseOrders;

            /**
             * SetWarehouseOrderToInProcess: Moves WO status from Open(A) → In-Process(I).
             */
            @Common.IsActionCritical
            action SetWarehouseOrderToInProcess() returns WarehouseOrders;

            /**
             * UnassignWarehouseOrder: Clears the assigned executing resource.
             */
            @Common.IsActionCritical
            action UnassignWarehouseOrder() returns WarehouseOrders;
        };

    // ------------------------------------------------------------------
    // Composition: Pick Handling Units
    // ------------------------------------------------------------------
    @readonly
    entity WarehouseOrderPickHandlingUnits as projection on ewm.WarehouseOrderPickHandlingUnit;

    // ------------------------------------------------------------------
    // Composition: Warehouse Tasks
    // ------------------------------------------------------------------
    @Capabilities.Insertable: false
    @Capabilities.Deletable: false
    entity WarehouseTasks as projection on ewm.WarehouseTask;
}
