using WarehouseOrderService as service from '../../srv/catalog-service';

// Fiori Launchpad / AppRouter integration for app: warehouse-orders
annotate service.WarehouseOrders with @(
    Common.Label: 'Warehouse Orders'
);
