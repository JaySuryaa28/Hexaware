
use("AirlineBookingDay8MongoDB_Set2_J8");

db.seats.drop();
db.bookings.drop();

db.seats.insertMany([
    { flightId: 101, seatNo: "1A", status: "AVAILABLE" },
    { flightId: 101, seatNo: "1B", status: "AVAILABLE" },
    { flightId: 101, seatNo: "1C", status: "AVAILABLE" }
]);

print("INITIAL SEAT DETAILS:");
db.seats.find().forEach(printjson);

const session = db.getMongo().startSession();
const airlineDB = session.getDatabase("AirlineBookingDay8MongoDB_Set2_J8");

try {
    session.startTransaction({
        readConcern: { level: "snapshot" },
        writeConcern: { w: "majority" }
    });

    print("STARTING BOOKING TRANSACTION");

    const seat = airlineDB.seats.findOne({
        flightId: 101,
        seatNo: "1A",
        status: "AVAILABLE"
    });

    if (!seat) {
        throw new Error("Seat is not available");
    }

    const seatUpdate = airlineDB.seats.updateOne(
        {
            flightId: 101,
            seatNo: "1A",
            status: "AVAILABLE"
        },
        {
            $set: {
                status: "BOOKED",
                passengerName: "Arun"
            }
        }
    );

    if (seatUpdate.modifiedCount !== 1) {
        throw new Error("Seat booking failed");
    }

    airlineDB.bookings.insertOne({
        bookingId: 1001,
        flightId: 101,
        seatNo: "1A",
        passengerName: "Arun",
        fare: 700,
        bookingStatus: "CONFIRMED",
        bookingDate: new Date()
    });

    session.commitTransaction();

    print("TRANSACTION COMMITTED SUCCESSFULLY");

} catch (error) {
    session.abortTransaction();
    print("TRANSACTION FAILED: " + error.message);
    print("ALL CHANGES ROLLED BACK");

} finally {
    session.endSession();
}

print("FINAL SEAT DETAILS:");
db.seats.find().sort({ seatNo: 1 }).forEach(printjson);

print("FINAL BOOKING DETAILS:");
db.bookings.find().forEach(printjson);

print("TASK 5 COMPLETED");
