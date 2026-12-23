use("BankTransferDay8MongoDB_Final");

print("DAY 8 - SET 1 - TASK 5");
print("MONGODB SNAPSHOT ISOLATION DEMONSTRATION");

if (!db.hello().isWritablePrimary) {
    throw new Error("MongoDB is not PRIMARY. Wait until the replica set becomes PRIMARY.");
}

db.task5IsolationDemo_D8.drop();

db.task5IsolationDemo_D8.insertOne({
    accountId: 101,
    accountHolder: "Arun",
    balance: 1000
});

print("\nINITIAL ACCOUNT BALANCE:");
printjson(db.task5IsolationDemo_D8.findOne({ accountId: 101 }));

const sessionA = db.getMongo().startSession();
const sessionB = db.getMongo().startSession();

const dbA = sessionA.getDatabase("BankTransferDay8MongoDB_Final");
const dbB = sessionB.getDatabase("BankTransferDay8MongoDB_Final");

print("\nSESSION A: START SNAPSHOT TRANSACTION");

sessionA.startTransaction({
    readConcern: { level: "snapshot" },
    writeConcern: { w: "majority" }
});

const firstRead = dbA.task5IsolationDemo_D8.findOne({ accountId: 101 });

print("SESSION A - FIRST READ:");
printjson(firstRead);

print("\nSESSION B: START TRANSACTION");

sessionB.startTransaction({
    readConcern: { level: "snapshot" },
    writeConcern: { w: "majority" }
});

dbB.task5IsolationDemo_D8.updateOne(
    { accountId: 101 },
    { $inc: { balance: 100 } }
);

sessionB.commitTransaction();

print("SESSION B COMMITTED: BALANCE INCREASED BY 100");

print("\nSESSION A: READ AGAIN");

const secondRead = dbA.task5IsolationDemo_D8.findOne({ accountId: 101 });

print("SESSION A - SECOND READ:");
printjson(secondRead);

sessionA.commitTransaction();

print("\nAFTER SESSION A COMMIT:");

printjson(
    db.task5IsolationDemo_D8.findOne({ accountId: 101 })
);

sessionA.endSession();
sessionB.endSession();

print("\nTASK 5 COMPLETED");
print("SNAPSHOT ISOLATION DEMONSTRATED");