use("RetailInventoryDay8MongoDB_Set3_J8");

db.products.drop();

db.products.insertMany([
    {
        productId: 1,
        productName: "Laptop",
        category: "Electronics",
        stock: 20
    },
    {
        productId: 2,
        productName: "Mobile",
        category: "Electronics",
        stock: 15
    },
    {
        productId: 3,
        productName: "Headphones",
        category: "Electronics",
        stock: 8
    }
]);

print("BEFORE STOCK UPDATE:");
db.products.find({}, { _id: 0 }).forEach(printjson);

db.products.updateOne(
    { productId: 1, stock: { $gte: 2 } },
    { $inc: { stock: -2 } }
);

print("AFTER STOCK UPDATE:");
db.products.find({}, { _id: 0 }).forEach(printjson);