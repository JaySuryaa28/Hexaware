use("RetailReturnsSet3DB");
db.stores3.insertMany([
    { store_id: 1, store_name: "Chennai Central Store", region: "North" },
    { store_id: 2, store_name: "Coimbatore City Store", region: "North" },
    { store_id: 3, store_name: "Madurai Main Store", region: "South" },
    { store_id: 4, store_name: "Salem Retail Store", region: "South" }
]);

db.customers3.insertMany([
    { customer_id: 1, customer_name: "Arun Kumar", city: "Chennai" },
    { customer_id: 2, customer_name: "Priya Sharma", city: "Coimbatore" },
    { customer_id: 3, customer_name: "Rahul Raj", city: "Madurai" },
    { customer_id: 4, customer_name: "Divya Sri", city: "Salem" },
    { customer_id: 5, customer_name: "Meena Devi", city: "Chennai" }
]);

db.orders3.insertMany([
    { order_id: 1001, customer_id: 1, store_id: 1 },
    { order_id: 1002, customer_id: 2, store_id: 2 },
    { order_id: 1003, customer_id: 3, store_id: 3 },
    { order_id: 1004, customer_id: 4, store_id: 4 },
    { order_id: 1005, customer_id: 1, store_id: 2 },
    { order_id: 1006, customer_id: 5, store_id: 1 },
    { order_id: 1007, customer_id: 2, store_id: 3 },
    { order_id: 1008, customer_id: 3, store_id: 2 }
]);

db.returns3.insertMany([
    { return_id: 501, order_id: 1001, product_id: 201, return_quantity: 3, reason: "Damaged product" },
    { return_id: 502, order_id: 1002, product_id: 201, return_quantity: 2, reason: "Defective product" },
    { return_id: 503, order_id: 1003, product_id: 202, return_quantity: 1, reason: "Wrong item" },
    { return_id: 504, order_id: 1004, product_id: 202, return_quantity: 0, reason: "No return" },
    { return_id: 505, order_id: 1005, product_id: 203, return_quantity: 2, reason: "Quality issue" },
    { return_id: 506, order_id: 1006, product_id: 203, return_quantity: 0, reason: "No return" },
    { return_id: 507, order_id: 1007, product_id: 204, return_quantity: 2, reason: "Damaged product" },
    { return_id: 508, order_id: 1008, product_id: 204, return_quantity: 0, reason: "No return" }
]);

db.refunds3.insertMany([
    { refund_id: 701, return_id: 501, store_id: 1, refund_amount: 10000 },
    { refund_id: 702, return_id: 502, store_id: 2, refund_amount: 20000 },
    { refund_id: 703, return_id: 503, store_id: 3, refund_amount: 2000 },
    { refund_id: 704, return_id: 505, store_id: 2, refund_amount: 16000 },
    { refund_id: 705, return_id: 507, store_id: 1, refund_amount: 3000 }
]);

db.feedback3.insertMany([
    { feedback_id: 801, return_id: 501, customer_id: 1, feedback_text: "Product was damaged", rating: 2 },
    { feedback_id: 802, return_id: 502, customer_id: 2, feedback_text: "Replacement requested", rating: 3 },
    { feedback_id: 803, return_id: 503, customer_id: 3, feedback_text: "Wrong product delivered", rating: 2 },
    { feedback_id: 804, return_id: 505, customer_id: 1, feedback_text: "Quality was poor", rating: 1 },
    { feedback_id: 805, return_id: 507, customer_id: 2, feedback_text: "Received damaged item", rating: 2 }
]);

db.returns3.aggregate([
    {
        $lookup: {
            from: "feedback3",
            localField: "return_id",
            foreignField: "return_id",
            as: "feedbackDetails"
        }
    }
]);

db.returns3.aggregate([
    {
        $lookup: {
            from: "orders3",
            localField: "order_id",
            foreignField: "order_id",
            as: "orderDetails"
        }
    },
    {
        $unwind: "$orderDetails"
    },
    {
        $lookup: {
            from: "customers3",
            localField: "orderDetails.customer_id",
            foreignField: "customer_id",
            as: "customerDetails"
        }
    },
    {
        $lookup: {
            from: "feedback3",
            localField: "return_id",
            foreignField: "return_id",
            as: "feedbackDetails"
        }
    }
]);

db.stores3.aggregate([
    {
        $lookup: {
            from: "refunds3",
            localField: "store_id",
            foreignField: "store_id",
            as: "refundDetails"
        }
    },
    {
        $project: {
            _id: 0,
            store_id: 1,
            store_name: 1,
            region: 1,
            totalRefund: { $sum: "$refundDetails.refund_amount" }
        }
    },
    {
        $sort: {
            totalRefund: -1
        }
    }
]);