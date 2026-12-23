
use("InsuranceSet2DB");

db.claimsNotes.drop();

db.claimsNotes.insertMany([
    { claimId:501, status:"Settled", claimDate:ISODate("2026-02-10"), settlementDate:ISODate("2026-02-20"), damageCategory:"Hospitalization" },
    { claimId:502, status:"Settled", claimDate:ISODate("2026-07-10"), settlementDate:ISODate("2026-07-25"), damageCategory:"Medical" },
    { claimId:503, status:"Pending", claimDate:ISODate("2026-04-10"), settlementDate:null, damageCategory:"Accident" },
    { claimId:504, status:"Settled", claimDate:ISODate("2026-02-15"), settlementDate:ISODate("2026-03-05"), damageCategory:"Vehicle Damage" },
    { claimId:505, status:"Pending", claimDate:ISODate("2026-06-10"), settlementDate:null, damageCategory:"Hospitalization" },
    { claimId:506, status:"Settled", claimDate:ISODate("2026-07-01"), settlementDate:ISODate("2026-07-15"), damageCategory:"Medical" }
]);

db.claimsNotes.aggregate([
    {
        $match: {
            status: { $exists: true }
        }
    },
    {
        $group: {
            _id: "$status",
            totalClaims: { $sum: 1 }
        }
    },
    {
        $sort: {
            totalClaims: -1
        }
    }
]);

db.claimsNotes.aggregate([
    {
        $match: {
            settlementDate: { $ne: null }
        }
    },
    {
        $group: {
            _id: null,
            averageSettlementDays: {
                $avg: {
                    $dateDiff: {
                        startDate: "$claimDate",
                        endDate: "$settlementDate",
                        unit: "day"
                    }
                }
            }
        }
    }
]);

db.claimsNotes.aggregate([
    {
        $match: {
            damageCategory: { $exists: true }
        }
    },
    {
        $group: {
            _id: "$damageCategory",
            totalClaims: { $sum: 1 }
        }
    },
    {
        $sort: {
            totalClaims: -1
        }
    },
    {
        $limit: 3
    }
]);
