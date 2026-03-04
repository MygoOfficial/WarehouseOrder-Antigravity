'use strict';

const cds = require('@sap/cds');

/**
 * Warehouse Order Service Implementation
 *
 * Bound actions:
 *   - AssignWarehouseOrder      → Sets ExecutingResource, updates LastChg timestamp
 *   - SetWarehouseOrderToInProcess → Sets WarehouseOrderStatus = 'I', stamps StartDateTime
 *   - UnassignWarehouseOrder    → Clears ExecutingResource, updates LastChg timestamp
 *
 * Optimistic concurrency via @odata.etag on WhseOrderLastChgUTCDateTime
 */
module.exports = cds.service.impl(async function () {

    const { WarehouseOrders } = this.entities;

    // ─────────────────────────────────────────────────────────────────────────
    // Utility: get current UTC timestamp as ISO string
    // ─────────────────────────────────────────────────────────────────────────
    const nowUTC = () => new Date().toISOString();

    // ─────────────────────────────────────────────────────────────────────────
    // Utility: fetch a single warehouse order by composite key, throw 404 if missing
    // ─────────────────────────────────────────────────────────────────────────
    const fetchOrder = async (req) => {
        const { EWMWarehouse, WarehouseOrder } = req.params[0];
        const order = await SELECT.one.from(WarehouseOrders)
            .where({ EWMWarehouse, WarehouseOrder });
        if (!order) {
            req.error(404, `Warehouse Order ${WarehouseOrder} in warehouse ${EWMWarehouse} not found.`);
            return null;
        }
        return order;
    };

    // ─────────────────────────────────────────────────────────────────────────
    // Action: AssignWarehouseOrder
    // Sets ExecutingResource and stamps WhseOrderLastChgUTCDateTime
    // ─────────────────────────────────────────────────────────────────────────
    this.on('AssignWarehouseOrder', async (req) => {
        const { EWMResource } = req.data;

        if (!EWMResource || EWMResource.trim() === '') {
            req.error(400, 'EWMResource must not be empty.');
            return;
        }

        const order = await fetchOrder(req);
        if (!order) return;

        // Validate: can only assign if status is Open (A) or In-Process (I)
        if (!['A', 'I'].includes(order.WarehouseOrderStatus)) {
            req.error(409, `Cannot assign resource: Warehouse Order is in status '${order.WarehouseOrderStatus}'.`);
            return;
        }

        const now = nowUTC();
        const { EWMWarehouse, WarehouseOrder } = req.params[0];

        await UPDATE(WarehouseOrders)
            .set({
                ExecutingResource: EWMResource,
                WhseOrderLastChgUTCDateTime: now
            })
            .where({ EWMWarehouse, WarehouseOrder });

        const updated = await SELECT.one.from(WarehouseOrders)
            .where({ EWMWarehouse, WarehouseOrder });

        req.info(200, `Resource '${EWMResource}' assigned to Warehouse Order ${WarehouseOrder}.`);
        return updated;
    });

    // ─────────────────────────────────────────────────────────────────────────
    // Action: SetWarehouseOrderToInProcess
    // Transitions WarehouseOrderStatus: A → I  and stamps WarehouseOrderStartDateTime
    // ─────────────────────────────────────────────────────────────────────────
    this.on('SetWarehouseOrderToInProcess', async (req) => {
        const order = await fetchOrder(req);
        if (!order) return;

        if (order.WarehouseOrderStatus !== 'A') {
            req.error(409, `Cannot set to In-Process: Warehouse Order status is '${order.WarehouseOrderStatus}'. Expected 'A' (Open).`);
            return;
        }

        const now = nowUTC();
        const { EWMWarehouse, WarehouseOrder } = req.params[0];

        await UPDATE(WarehouseOrders)
            .set({
                WarehouseOrderStatus: 'I',
                WarehouseOrderStartDateTime: now,
                WhseOrderLastChgUTCDateTime: now
            })
            .where({ EWMWarehouse, WarehouseOrder });

        const updated = await SELECT.one.from(WarehouseOrders)
            .where({ EWMWarehouse, WarehouseOrder });

        req.info(200, `Warehouse Order ${WarehouseOrder} set to In-Process.`);
        return updated;
    });

    // ─────────────────────────────────────────────────────────────────────────
    // Action: UnassignWarehouseOrder
    // Clears ExecutingResource and stamps WhseOrderLastChgUTCDateTime
    // ─────────────────────────────────────────────────────────────────────────
    this.on('UnassignWarehouseOrder', async (req) => {
        const order = await fetchOrder(req);
        if (!order) return;

        // Validate: can only unassign if there is actually a resource assigned
        if (!order.ExecutingResource || order.ExecutingResource.trim() === '') {
            req.error(409, 'Cannot unassign: No resource is currently assigned to this Warehouse Order.');
            return;
        }

        // Validate: cannot unassign a confirmed order
        if (order.WarehouseOrderStatus === 'C') {
            req.error(409, `Cannot unassign resource: Warehouse Order is already Confirmed (status 'C').`);
            return;
        }

        const now = nowUTC();
        const { EWMWarehouse, WarehouseOrder } = req.params[0];

        await UPDATE(WarehouseOrders)
            .set({
                ExecutingResource: '',
                WhseOrderLastChgUTCDateTime: now
            })
            .where({ EWMWarehouse, WarehouseOrder });

        const updated = await SELECT.one.from(WarehouseOrders)
            .where({ EWMWarehouse, WarehouseOrder });

        req.info(200, `Resource unassigned from Warehouse Order ${WarehouseOrder}.`);
        return updated;
    });

    // ─────────────────────────────────────────────────────────────────────────
    // READ handler: Enhance WarehouseOrders reads (e.g., expansion)
    // CAP handles $expand automatically via Compositions defined in schema.cds.
    // ─────────────────────────────────────────────────────────────────────────

    // Error handler for unhandled rejections in service
    this.on('error', (err, req) => {
        if (err.code === 'ERR_EMPTY_ETAG' || err.code === 'PRECONDITION_FAILED') {
            req.error(409, 'Conflict: The Warehouse Order has been modified by another user. Please refresh and try again.');
        }
    });
});
