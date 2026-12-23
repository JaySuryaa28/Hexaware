db.usageEvents3.insertMany([
    { eventId: 1, subscriberId: 101, eventTime: ISODate("2026-12-01T08:10:00Z"), dataUsedGB: 1.2, sessionDurationMinutes: 20, cellTower: "Tower-A" },
    { eventId: 2, subscriberId: 101, eventTime: ISODate("2026-12-01T08:40:00Z"), dataUsedGB: 0.8, sessionDurationMinutes: 15, cellTower: "Tower-A" },
    { eventId: 3, subscriberId: 102, eventTime: ISODate("2026-12-01T08:20:00Z"), dataUsedGB: 2.0, sessionDurationMinutes: 30, cellTower: "Tower-B" },
    { eventId: 4, subscriberId: 102, eventTime: ISODate("2026-12-01T09:30:00Z"), dataUsedGB: 1.5, sessionDurationMinutes: 25, cellTower: "Tower-B" },
    { eventId: 5, subscriberId: 103, eventTime: ISODate("2026-12-01T09:15:00Z"), dataUsedGB: 4.0, sessionDurationMinutes: 45, cellTower: "Tower-A" },
    { eventId: 6, subscriberId: 103, eventTime: ISODate("2026-12-01T10:00:00Z"), dataUsedGB: 3.5, sessionDurationMinutes: 40, cellTower: "Tower-C" },
    { eventId: 7, subscriberId: 104, eventTime: ISODate("2026-12-01T10:30:00Z"), dataUsedGB: 0.5, sessionDurationMinutes: 10, cellTower: "Tower-C" },
    { eventId: 8, subscriberId: 105, eventTime: ISODate("2026-12-01T11:00:00Z"), dataUsedGB: 8.0, sessionDurationMinutes: 60, cellTower: "Tower-A" },
    { eventId: 9, subscriberId: 105, eventTime: ISODate("2026-12-01T11:30:00Z"), dataUsedGB: 7.5, sessionDurationMinutes: 55, cellTower: "Tower-B" },
    { eventId: 10, subscriberId: 106, eventTime: ISODate("2026-12-01T12:00:00Z"), dataUsedGB: 2.5, sessionDurationMinutes: 25, cellTower: "Tower-B" },
    { eventId: 11, subscriberId: 107, eventTime: ISODate("2026-12-01T12:20:00Z"), dataUsedGB: 5.0, sessionDurationMinutes: 35, cellTower: "Tower-C" },
    { eventId: 12, subscriberId: 108, eventTime: ISODate("2026-12-01T13:00:00Z"), dataUsedGB: 10.0, sessionDurationMinutes: 70, cellTower: "Tower-A" }
]);

db.usageEvents3.aggregate([
    {
        $group: {
            _id: {
                date: { $dateToString: { format: "%Y-%m-%d", date: "$eventTime" } },
                hour: { $hour: "$eventTime" }
            },
            totalDataUsedGB: { $sum: "$dataUsedGB" },
            totalSessions: { $sum: 1 }
        }
    },
    { $sort: { "_id.date": 1, "_id.hour": 1 } }
]);

db.usageEvents3.aggregate([
    {
        $group: {
            _id: null,
            averageSessionLengthMinutes: { $avg: "$sessionDurationMinutes" },
            totalSessions: { $sum: 1 }
        }
    }
]);

db.usageEvents3.aggregate([
    {
        $group: {
            _id: "$cellTower",
            totalEvents: { $sum: 1 },
            totalDataUsedGB: { $sum: "$dataUsedGB" }
        }
    },
    { $sort: { totalEvents: -1, _id: 1 } },
    { $limit: 1 }
]);