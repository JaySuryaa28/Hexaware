use("LogisticsSet1DB");

db.shipments.insertMany([
    { shipmentId: 1001, customerId: 1, carrierId: 1, originHubId: 1, destinationHubId: 2, shipDate: ISODate("2026-01-01"), expectedDate: ISODate("2026-01-03"), actualDate: ISODate("2026-01-07"), shippingCost: 500, status: "Delivered" },
    { shipmentId: 1002, customerId: 2, carrierId: 2, originHubId: 2, destinationHubId: 3, shipDate: ISODate("2026-01-05"), expectedDate: ISODate("2026-01-08"), actualDate: ISODate("2026-01-09"), shippingCost: 700, status: "Delivered" },
    { shipmentId: 1003, customerId: 3, carrierId: 1, originHubId: 1, destinationHubId: 3, shipDate: ISODate("2026-01-10"), expectedDate: ISODate("2026-01-12"), actualDate: ISODate("2026-01-12"), shippingCost: 450, status: "Delivered" },
    { shipmentId: 1004, customerId: 1, carrierId: 3, originHubId: 3, destinationHubId: 1, shipDate: ISODate("2026-01-11"), expectedDate: ISODate("2026-01-13"), actualDate: ISODate("2026-01-18"), shippingCost: 900, status: "Delivered" },
    { shipmentId: 1005, customerId: 4, carrierId: 2, originHubId: 2, destinationHubId: 1, shipDate: ISODate("2026-01-15"), expectedDate: ISODate("2026-01-18"), actualDate: null, shippingCost: 650, status: "In Transit" },
    { shipmentId: 1006, customerId: 2, carrierId: 3, originHubId: 1, destinationHubId: 4, shipDate: ISODate("2026-01-20"), expectedDate: ISODate("2026-01-22"), actualDate: ISODate("2026-01-25"), shippingCost: 800, status: "Delivered" },
    { shipmentId: 1007, customerId: 3, carrierId: 1, originHubId: 3, destinationHubId: 2, shipDate: ISODate("2026-01-21"), expectedDate: ISODate("2026-01-24"), actualDate: ISODate("2026-01-24"), shippingCost: 550, status: "Delivered" },
    { shipmentId: 1008, customerId: 4, carrierId: 2, originHubId: 2, destinationHubId: 3, shipDate: ISODate("2026-01-25"), expectedDate: ISODate("2026-01-27"), actualDate: ISODate("2026-01-31"), shippingCost: 750, status: "Delivered" },
    { shipmentId: 1009, customerId: 1, carrierId: 1, originHubId: 1, destinationHubId: 4, shipDate: ISODate("2026-01-26"), expectedDate: ISODate("2026-01-28"), actualDate: ISODate("2026-01-28"), shippingCost: 600, status: "Delivered" },
    { shipmentId: 1010, customerId: 1, carrierId: 2, originHubId: 1, destinationHubId: 3, shipDate: ISODate("2026-01-27"), expectedDate: ISODate("2026-01-29"), actualDate: ISODate("2026-01-29"), shippingCost: 400, status: "Delivered" }
]);

db.deliveryEvents.insertMany([
    { eventId: 1, shipmentId: 1001, eventDate: ISODate("2026-01-01"), eventStatus: "Picked Up", remarks: "Shipment collected" },
    { eventId: 2, shipmentId: 1001, eventDate: ISODate("2026-01-07"), eventStatus: "Delivered", remarks: "Delivered late" },
    { eventId: 3, shipmentId: 1002, eventDate: ISODate("2026-01-05"), eventStatus: "Picked Up", remarks: "Shipment collected" },
    { eventId: 4, shipmentId: 1002, eventDate: ISODate("2026-01-09"), eventStatus: "Delivered", remarks: "Delivered" },
    { eventId: 5, shipmentId: 1003, eventDate: ISODate("2026-01-10"), eventStatus: "Picked Up", remarks: "Shipment collected" },
    { eventId: 6, shipmentId: 1003, eventDate: ISODate("2026-01-12"), eventStatus: "Delivered", remarks: "Delivered on time" },
    { eventId: 7, shipmentId: 1004, eventDate: ISODate("2026-01-11"), eventStatus: "Picked Up", remarks: "Shipment collected" },
    { eventId: 8, shipmentId: 1004, eventDate: ISODate("2026-01-18"), eventStatus: "Delivered", remarks: "Delivery delayed" },
    { eventId: 9, shipmentId: 1005, eventDate: ISODate("2026-01-15"), eventStatus: "Picked Up", remarks: "Shipment collected" },
    { eventId: 10, shipmentId: 1006, eventDate: ISODate("2026-01-20"), eventStatus: "Picked Up", remarks: "Shipment collected" },
    { eventId: 11, shipmentId: 1006, eventDate: ISODate("2026-01-25"), eventStatus: "Delivered", remarks: "Delivered late" },
    { eventId: 12, shipmentId: 1007, eventDate: ISODate("2026-01-21"), eventStatus: "Delivered", remarks: "Delivered on time" },
    { eventId: 13, shipmentId: 1008, eventDate: ISODate("2026-01-25"), eventStatus: "Delivered", remarks: "Delivered late" },
    { eventId: 14, shipmentId: 1009, eventDate: ISODate("2026-01-26"), eventStatus: "Delivered", remarks: "Delivered on time" },
    { eventId: 15, shipmentId: 1010, eventDate: ISODate("2026-01-27"), eventStatus: "Delivered", remarks: "Delivered on time" }
]);

db.customers.insertMany([
    { customerId: 1, customerName: "Arun Kumar", city: "Chennai" },
    { customerId: 2, customerName: "Priya Sharma", city: "Coimbatore" },
    { customerId: 3, customerName: "Rahul Raj", city: "Madurai" },
    { customerId: 4, customerName: "Divya Sri", city: "Salem" }
]);

db.carriers.insertMany([
    { carrierId: 1, carrierName: "FastTrack Logistics" },
    { carrierId: 2, carrierName: "SafeShip Express" },
    { carrierId: 3, carrierName: "QuickMove Couriers" }
]);

db.shipments.aggregate([
    {
        $lookup: {
            from: "deliveryEvents",
            localField: "shipmentId",
            foreignField: "shipmentId",
            as: "deliveryDetails"
        }
    },
    {
        $project: {
            _id: 0,
            shipmentId: 1,
            customerId: 1,
            status: 1,
            deliveryDetails: 1
        }
    }
]);

db.customers.aggregate([
    {
        $lookup: {
            from: "shipments",
            localField: "customerId",
            foreignField: "customerId",
            as: "customerShipments"
        }
    },
    {
        $project: {
            _id: 0,
            customerName: 1,
            city: 1,
            customerShipments: 1
        }
    }
]);

db.carriers.aggregate([
    {
        $lookup: {
            from: "shipments",
            localField: "carrierId",
            foreignField: "carrierId",
            as: "carrierShipments"
        }
    },
    {
        $unwind: "$carrierShipments"
    },
    {
        $match: {
            "carrierShipments.actualDate": { $ne: null }
        }
    },
    {
        $group: {
            _id: "$carrierName",
            totalShipments: { $sum: 1 },
            averageDelayDays: {
                $avg: {
                    $dateDiff: {
                        startDate: "$carrierShipments.expectedDate",
                        endDate: "$carrierShipments.actualDate",
                        unit: "day"
                    }
                }
            }
        }
    },
    {
        $sort: { averageDelayDays: -1 }
    }
]);