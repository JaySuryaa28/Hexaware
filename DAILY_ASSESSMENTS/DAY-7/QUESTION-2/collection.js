use("BankLoanSet2DB");
db.loans2.insertMany([
    { loanId: 1001, customerId: 101, branchId: 1, loanAmount: 500000, loanDate: ISODate("2025-01-10") },
    { loanId: 1002, customerId: 101, branchId: 2, loanAmount: 300000, loanDate: ISODate("2025-03-15") },
    { loanId: 1003, customerId: 102, branchId: 2, loanAmount: 700000, loanDate: ISODate("2025-02-01") },
    { loanId: 1004, customerId: 103, branchId: 3, loanAmount: 400000, loanDate: ISODate("2025-04-10") },
    { loanId: 1005, customerId: 104, branchId: 1, loanAmount: 250000, loanDate: ISODate("2025-05-20") },
    { loanId: 1006, customerId: 105, branchId: 3, loanAmount: 900000, loanDate: ISODate("2025-06-15") },
    { loanId: 1007, customerId: 106, branchId: 2, loanAmount: 350000, loanDate: ISODate("2025-07-01") },
    { loanId: 1008, customerId: 103, branchId: 1, loanAmount: 600000, loanDate: ISODate("2025-08-10") }
]);

db.customers2.insertMany([
    { customerId: 101, customerName: "Arun Kumar", city: "Chennai" },
    { customerId: 102, customerName: "Priya Sharma", city: "Coimbatore" },
    { customerId: 103, customerName: "Rahul Raj", city: "Madurai" },
    { customerId: 104, customerName: "Divya Sri", city: "Salem" },
    { customerId: 105, customerName: "Karthik Raja", city: "Chennai" },
    { customerId: 106, customerName: "Meena Devi", city: "Coimbatore" }
]);

db.repayments2.insertMany([
    { repaymentId: 1, loanId: 1001, repaymentDate: ISODate("2026-11-01"), amount: 10000 },
    { repaymentId: 2, loanId: 1001, repaymentDate: ISODate("2026-10-01"), amount: 10000 },
    { repaymentId: 3, loanId: 1002, repaymentDate: ISODate("2026-11-15"), amount: 12000 },
    { repaymentId: 4, loanId: 1003, repaymentDate: ISODate("2026-11-20"), amount: 15000 },
    { repaymentId: 5, loanId: 1004, repaymentDate: ISODate("2026-08-01"), amount: 10000 },
    { repaymentId: 6, loanId: 1005, repaymentDate: ISODate("2026-07-01"), amount: 8000 },
    { repaymentId: 7, loanId: 1006, repaymentDate: ISODate("2026-11-25"), amount: 20000 },
    { repaymentId: 8, loanId: 1007, repaymentDate: ISODate("2026-10-10"), amount: 9000 },
    { repaymentId: 9, loanId: 1008, repaymentDate: ISODate("2026-06-01"), amount: 15000 }
]);

db.loans2.aggregate([
    {
        $lookup: {
            from: "customers2",
            localField: "customerId",
            foreignField: "customerId",
            as: "customerDetails"
        }
    },
    {
        $lookup: {
            from: "repayments2",
            localField: "loanId",
            foreignField: "loanId",
            as: "repaymentDetails"
        }
    }
]);

db.loans2.aggregate([
    {
        $lookup: {
            from: "customers2",
            localField: "customerId",
            foreignField: "customerId",
            as: "customerDetails"
        }
    },
    {
        $unwind: "$customerDetails"
    },
    {
        $project: {
            _id: 0,
            loanId: 1,
            loanAmount: 1,
            customerName: "$customerDetails.customerName",
            city: "$customerDetails.city"
        }
    }
]);

db.loans2.aggregate([
    {
        $lookup: {
            from: "repayments2",
            let: { currentLoanId: "$loanId" },
            pipeline: [
                {
                    $match: {
                        $expr: { $eq: ["$loanId", "$$currentLoanId"] }
                    }
                },
                { $sort: { repaymentDate: -1 } },
                { $limit: 1 }
            ],
            as: "lastRepayment"
        }
    },
    {
        $project: {
            _id: 0,
            loanId: 1,
            loanAmount: 1,
            lastRepayment: 1
        }
    }
]);