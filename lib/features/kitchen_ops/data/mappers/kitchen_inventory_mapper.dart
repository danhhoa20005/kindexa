import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import 'kitchen_json_helpers.dart';

/// Mapper cho kho FEFO, nguyên liệu, giao dịch kho, đề xuất, NCC và thiết bị bếp.
abstract final class KitchenInventoryMapper {
  static List<KitchenIngredient> ingredients(Object? body) =>
      requireDataList(body).map(ingredient).toList(growable: false);

  static KitchenIngredient ingredient(JsonMap json) => KitchenIngredient(
    id: json.id('_id') ?? '',
    name: json.strOr('name'),
    code: json.strOr('code'),
    category: json.strOr('category', 'other'),
    unit: json.strOr('unit', 'kg'),
    minStockAlert: json.strictNonNegativeDoubleOr('minStockAlert'),
    standardPrice: json.optionalNonNegativeMoney('standardPrice'),
    description: json.strOr('description'),
  );

  static List<KitchenInventoryLot> inventoryLots(Object? body) =>
      requireDataList(body).map(inventoryLot).toList(growable: false);

  static KitchenInventoryLot inventoryLot(JsonMap json) {
    final populatedIngredient = json.obj('ingredientId');
    return KitchenInventoryLot(
      id: json.id('_id') ?? '',
      ingredientId: json.id('ingredientId') ?? '',
      ingredientName: json.strOr('ingredientName', populatedIngredient?.strOr('name') ?? ''),
      batchNumber: json.strOr('batchNumber'),
      quantity: json.strictNonNegativeDoubleOr('quantity'),
      unit: json.strOr('unit', populatedIngredient?.strOr('unit') ?? ''),
      costPerUnit: json.optionalNonNegativeMoney('costPerUnit'),
      expiryDate: json.dateTime('expiryDate'),
      supplierId: json.id('supplierId'),
      supplierName: json.strOr('supplierName'),
      storageLocation: json.strOr('storageLocation'),
      status: json.strOr('status', 'unknown'),
      createdAt: json.dateTime('createdAt'),
      updatedAt: json.dateTime('updatedAt'),
    );
  }

  static KitchenInventoryAlerts inventoryAlerts(Object? body) {
    final data = requireDataMap(body);
    return KitchenInventoryAlerts(
      expiredItems: data.objList('expiredItems').map(inventoryLot).toList(growable: false),
      expiringItems: data.objList('expiringItems').map(inventoryLot).toList(growable: false),
      lowStockAlerts: data
          .objList('lowStockAlerts')
          .map(
            (item) => KitchenLowStockAlert(
              ingredientId: item.id('ingredientId') ?? '',
              name: item.strOr('name'),
              code: item.strOr('code'),
              unit: item.strOr('unit'),
              currentStock: item.strictNonNegativeDoubleOr('currentStock'),
              minStockAlert: item.strictNonNegativeDoubleOr('minStockAlert'),
            ),
          )
          .toList(growable: false),
    );
  }

  static List<KitchenInventoryTransaction> transactions(Object? body) =>
      requireDataList(body).map(transaction).toList(growable: false);

  static KitchenInventoryTransaction transaction(JsonMap json) {
    final type = json.strOr('type');
    final allowNegative = type == 'spoilage' || type == 'adjustment';
    return KitchenInventoryTransaction(
      id: json.id('_id') ?? '',
      type: type,
      ingredientId: json.id('ingredientId') ?? '',
      ingredientName: json.strOr('ingredientName'),
      batchNumber: json.strOr('batchNumber'),
      quantity: json.strictInventoryQuantityOr('quantity', allowNegative: allowNegative),
      unit: json.strOr('unit'),
      totalAmount: json.optionalInventoryMoney('totalAmount', allowNegative: allowNegative),
      supplierName: json.strOr('supplierName'),
      storageLocation: json.strOr('storageLocation'),
      mealType: json.strOr('mealType', 'general'),
      reason: json.strOr('reason'),
      performedByName: json.strOr('performedByName'),
      lotAllocations: json
          .objList('lotAllocations')
          .map(
            (l) => KitchenLotAllocation(
              inventoryId: l.id('inventoryId') ?? '',
              batchNumber: l.strOr('batchNumber'),
              quantity: l.strictNonNegativeDoubleOr('quantity'),
              unit: l.strOr('unit'),
            ),
          )
          .toList(growable: false),
      createdAt: json.dateTime('createdAt'),
    );
  }

  static List<KitchenSupplier> suppliers(Object? body) => requireDataList(body).map(supplier).toList(growable: false);

  static KitchenSupplier supplier(JsonMap json) => KitchenSupplier(
    id: json.id('_id') ?? '',
    name: json.strOr('name'),
    code: json.strOr('code'),
    contactPerson: json.strOr('contactPerson'),
    phone: json.strOr('phone'),
    email: json.strOr('email'),
    address: json.strOr('address'),
    categories: json.strList('categories'),
    rating: json.intOr('rating', 5),
    status: json.strOr('status', 'active'),
    note: json.strOr('note'),
  );

  static List<KitchenEquipment> equipments(Object? body) =>
      requireDataList(body).map(equipment).toList(growable: false);

  static KitchenEquipment equipment(JsonMap json) => KitchenEquipment(
    id: json.id('_id') ?? '',
    name: json.strOr('name'),
    code: json.strOr('code'),
    category: json.strOr('category', 'other'),
    condition: json.strOr('condition', 'unknown'),
    location: json.strOr('location', PureL10n.pKitchDefaultMainKitchen()),
    notes: json.strOr('notes'),
    maintenanceLogs: json
        .objList('maintenanceLogs')
        .map(
          (m) => KitchenEquipmentMaintenanceLog(
            maintenanceDate: m.dateTime('maintenanceDate'),
            description: m.strOr('description'),
            cost: m.optionalNonNegativeMoney('cost'),
            technician: m.strOr('technician'),
            notes: m.strOr('notes'),
          ),
        )
        .toList(growable: false),
  );

  static List<KitchenRequest> kitchenRequests(Object? body) =>
      requireDataList(body).map(kitchenRequest).toList(growable: false);

  static KitchenRequest kitchenRequest(JsonMap json) => KitchenRequest(
    id: json.id('_id') ?? '',
    requestCode: json.strOr('requestCode'),
    requestType: json.strOr('requestType', 'ingredient_purchase'),
    title: json.strOr('title'),
    requestedByName: json.strOr('requestedByName'),
    items: json
        .objList('items')
        .map(
          (i) => KitchenRequestItem(
            name: i.strOr('name'),
            quantity: i.strictNonNegativeDoubleOr('quantity'),
            unit: i.strOr('unit'),
            estimatedCost: i.optionalNonNegativeMoney('estimatedCost'),
            notes: i.strOr('notes'),
          ),
        )
        .toList(growable: false),
    totalEstimatedCost: json.optionalNonNegativeMoney('totalEstimatedCost'),
    priority: json.strOr('priority', 'medium'),
    neededByDate: json.dateTime('neededByDate'),
    status: json.strOr('status', 'pending'),
    approvedByName: json.strOr('approvedByName'),
    approvalNotes: json.strOr('approvalNotes'),
    createdAt: json.dateTime('createdAt'),
  );

  static List<ProcurementCatalogItem> procurementItems(Object? body) => requireDataList(body)
      .map(
        (j) => ProcurementCatalogItem(
          id: j.id('_id') ?? '',
          name: j.strOr('name'),
          category: j.strOr('category', 'food'),
          unit: j.strOr('unit', PureL10n.pKitchDefaultUnitPiece()),
          defaultUnitPrice: j.optionalNonNegativeMoney(
            'defaultUnitPrice',
            j.optionalNonNegativeMoney('referencePrice'),
          ),
        ),
      )
      .toList(growable: false);

  static List<KitchenProcurementRequest> procurementRequests(Object? body) =>
      requireDataList(body).map(procurementRequest).toList(growable: false);

  static KitchenProcurementRequest procurementRequest(JsonMap json) => KitchenProcurementRequest(
    id: json.id('_id') ?? '',
    category: json.strOr('category', 'food'),
    reason: json.strOr('reason'),
    requesterName: json.strOr('requesterName'),
    requesterDepartment: json.strOr('requesterDepartment'),
    items: json
        .objList('items')
        .map(
          (i) => ProcurementRequestItem(
            itemId: i.id('itemId'),
            itemName: i.strOr('itemName'),
            quantity: i.strictNonNegativeDoubleOr('quantity'),
            unit: i.strOr('unit', PureL10n.pKitchDefaultUnitPiece()),
            estimatedPrice: i.optionalNonNegativeMoney('estimatedPrice'),
            totalEstimated: i.optionalNonNegativeMoney('totalEstimated'),
            note: i.strOr('note'),
          ),
        )
        .toList(growable: false),
    totalEstimatedCost: json.optionalNonNegativeMoney('totalEstimatedCost'),
    urgency: json.strOr('urgency', 'normal'),
    status: json.strOr('status', 'pending'),
    rejectionReason: json.strOr('rejectionReason'),
    createdAt: json.dateTime('createdAt'),
  );
}
