
use("BankBranchDB");

// TASK 5: CUSTOMER ACTIVITY LOGS

// 1. Drop the existing collection if it exists
db.customerActivity.drop();

// 2. Create a capped collection
db.createCollection("customerActivity", {
    capped: true,
    size: 1048576,
    max: 1000
});

// 3. Insert 20 customer activity documents
db.customerActivity.insertMany([
    { logId: 1, customerId: 1, customerName: "Arun Kumar", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T08:00:00Z") },
    { logId: 2, customerId: 2, customerName: "Priya Sharma", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T08:05:00Z") },
    { logId: 3, customerId: 1, customerName: "Arun Kumar", eventType: "logout", activity: "Customer logged out", eventTime: new Date("2026-12-19T08:10:00Z") },
    { logId: 4, customerId: 3, customerName: "Rahul Raj", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T08:15:00Z") },
    { logId: 5, customerId: 1, customerName: "Arun Kumar", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T08:20:00Z") },
    { logId: 6, customerId: 4, customerName: "Divya Devi", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T08:25:00Z") },
    { logId: 7, customerId: 1, customerName: "Arun Kumar", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T08:30:00Z") },
    { logId: 8, customerId: 2, customerName: "Priya Sharma", eventType: "logout", activity: "Customer logged out", eventTime: new Date("2026-12-19T08:35:00Z") },
    { logId: 9, customerId: 3, customerName: "Rahul Raj", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T08:40:00Z") },
    { logId: 10, customerId: 1, customerName: "Arun Kumar", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T08:45:00Z") },
    { logId: 11, customerId: 4, customerName: "Divya Devi", eventType: "logout", activity: "Customer logged out", eventTime: new Date("2026-12-19T08:50:00Z") },
    { logId: 12, customerId: 1, customerName: "Arun Kumar", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T09:00:00Z") },
    { logId: 13, customerId: 2, customerName: "Priya Sharma", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T09:05:00Z") },
    { logId: 14, customerId: 3, customerName: "Rahul Raj", eventType: "logout", activity: "Customer logged out", eventTime: new Date("2026-12-19T09:10:00Z") },
    { logId: 15, customerId: 1, customerName: "Arun Kumar", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T09:15:00Z") },
    { logId: 16, customerId: 4, customerName: "Divya Devi", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T09:20:00Z") },
    { logId: 17, customerId: 2, customerName: "Priya Sharma", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T09:25:00Z") },
    { logId: 18, customerId: 1, customerName: "Arun Kumar", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T09:30:00Z") },
    { logId: 19, customerId: 3, customerName: "Rahul Raj", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T09:35:00Z") },
    { logId: 20, customerId: 1, customerName: "Arun Kumar", eventType: "login", activity: "Customer logged in", eventTime: new Date("2026-12-19T09:40:00Z") }
]);

// 4. Display all customer activity documents
print("ALL CUSTOMER ACTIVITY RECORDS:");
db.customerActivity.find().sort({ logId: 1 }).forEach(printjson);

// 5. Display total number of documents
print("TOTAL NUMBER OF DOCUMENTS:");
print(db.customerActivity.countDocuments());

// 6. Display the last five login events of customer ID 1
print("LAST FIVE LOGIN EVENTS OF CUSTOMER ID 1:");

db.customerActivity.find({
    customerId: 1,
    eventType: "login"
}).sort({
    eventTime: -1
}).limit(5).forEach(printjson);

// 7. Verify that the collection is capped
print("IS COLLECTION CAPPED?");
print(db.customerActivity.isCapped());
