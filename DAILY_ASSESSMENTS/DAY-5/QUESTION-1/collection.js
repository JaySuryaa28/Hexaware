use("RetailInventoryDB");

db.reviews.drop();

db.createCollection("reviews", {
    validator: {
        $jsonSchema: {
            bsonType: "object",
            required: [
                "reviewId",
                "sku",
                "customerName",
                "rating",
                "reviewText",
                "reviewDate"
            ],
            properties: {
                reviewId: {
                    bsonType: "int"
                },
                sku: {
                    bsonType: "string"
                },
                customerName: {
                    bsonType: "string"
                },
                rating: {
                    bsonType: "int",
                    minimum: 1,
                    maximum: 5
                },
                reviewText: {
                    bsonType: "string"
                },
                reviewDate: {
                    bsonType: "date"
                }
            }
        }
    },
    validationLevel: "strict",
    validationAction: "error"
});

db.reviews.insertMany([
    {
        reviewId: NumberInt(1),
        sku: "SKU001",
        customerName: "Arun",
        rating: NumberInt(5),
        reviewText: "Excellent laptop performance",
        reviewDate: new Date("2026-12-01")
    },
    {
        reviewId: NumberInt(2),
        sku: "SKU002",
        customerName: "Priya",
        rating: NumberInt(4),
        reviewText: "Comfortable office chair",
        reviewDate: new Date("2026-12-02")
    },
    {
        reviewId: NumberInt(3),
        sku: "SKU003",
        customerName: "Kumar",
        rating: NumberInt(3),
        reviewText: "Good cotton quality",
        reviewDate: new Date("2026-12-03")
    },
    {
        reviewId: NumberInt(4),
        sku: "SKU004",
        customerName: "Divya",
        rating: NumberInt(5),
        reviewText: "Good quality rice",
        reviewDate: new Date("2026-12-04")
    },
    {
        reviewId: NumberInt(5),
        sku: "SKU005",
        customerName: "Ravi",
        rating: NumberInt(4),
        reviewText: "Useful Python book",
        reviewDate: new Date("2026-12-05")
    },
    {
        reviewId: NumberInt(6),
        sku: "SKU006",
        customerName: "Meena",
        rating: NumberInt(5),
        reviewText: "Excellent football",
        reviewDate: new Date("2026-12-06")
    },
    {
        reviewId: NumberInt(7),
        sku: "SKU007",
        customerName: "Suresh",
        rating: NumberInt(3),
        reviewText: "Average mixer grinder",
        reviewDate: new Date("2026-12-07")
    },
    {
        reviewId: NumberInt(8),
        sku: "SKU008",
        customerName: "Anitha",
        rating: NumberInt(4),
        reviewText: "Nice face cream",
        reviewDate: new Date("2026-12-08")
    },
    {
        reviewId: NumberInt(9),
        sku: "SKU009",
        customerName: "Vijay",
        rating: NumberInt(5),
        reviewText: "Children loved this toy",
        reviewDate: new Date("2026-12-09")
    },
    {
        reviewId: NumberInt(10),
        sku: "SKU010",
        customerName: "Lakshmi",
        rating: NumberInt(4),
        reviewText: "Good notebook quality",
        reviewDate: new Date("2026-12-10")
    }
]);

db.reviews.find();

db.reviews.find({
    rating: NumberInt(5)
});

db.reviews.updateOne(
    { reviewId: NumberInt(3) },
    {
        $set: {
            reviewText: "Very good cotton quality",
            rating: NumberInt(4)
        }
    }
);

db.reviews.findOne({
    reviewId: NumberInt(3)
});

db.reviews.deleteOne({
    reviewId: NumberInt(10)
});

db.reviews.find();

db.reviews.countDocuments();