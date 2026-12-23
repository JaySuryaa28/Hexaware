use("HospitalDB_Tasks234");

// TASK 5: CLINICAL NOTES

// Step 1: Drop existing collection
db.clinicalNotes.drop();

// Step 2: Create collection with JSON Schema validation
db.createCollection("clinicalNotes", {
    validator: {
        $jsonSchema: {
            bsonType: "object",
            required: [
                "patientId",
                "visitId",
                "diagnosis",
                "noteType",
                "noteDate"
            ],
            properties: {
                patientId: {
                    bsonType: "int"
                },
                visitId: {
                    bsonType: "int"
                },
                diagnosis: {
                    bsonType: "string"
                },
                noteType: {
                    bsonType: "string"
                },
                noteDate: {
                    bsonType: "date"
                },
                doctorName: {
                    bsonType: "string"
                },
                symptoms: {
                    bsonType: "array"
                },
                examination: {
                    bsonType: "string"
                },
                treatment: {
                    bsonType: "string"
                },
                observations: {
                    bsonType: "string"
                },
                followUpDate: {
                    bsonType: "date"
                },
                prescription: {
                    bsonType: "array"
                }
            }
        }
    },
    validationAction: "error"
});

// Step 3: Insert clinical notes with two different document structures

db.clinicalNotes.insertMany([
    {
        patientId: NumberInt(1),
        visitId: NumberInt(1),
        diagnosis: "Heart Checkup",
        noteType: "Consultation",
        noteDate: new Date("2026-12-01"),
        doctorName: "Dr Kumar",
        symptoms: ["Chest discomfort", "Fatigue"],
        examination: "Blood pressure and ECG checked",
        treatment: "Regular monitoring advised",
        prescription: ["Medicine A", "Medicine B"]
    },
    {
        patientId: NumberInt(2),
        visitId: NumberInt(2),
        diagnosis: "Headache",
        noteType: "Follow-up",
        noteDate: new Date("2026-12-05"),
        observations: "Patient reports reduced headache",
        followUpDate: new Date("2026-12-20"),
        prescription: ["Medicine C"]
    },
    {
        patientId: NumberInt(3),
        visitId: NumberInt(3),
        diagnosis: "Knee Pain",
        noteType: "Consultation",
        noteDate: new Date("2026-11-10"),
        doctorName: "Dr Raj",
        symptoms: ["Joint pain", "Swelling"],
        examination: "Knee movement examined",
        treatment: "Physiotherapy recommended",
        prescription: ["Pain relief medicine"]
    },
    {
        patientId: NumberInt(4),
        visitId: NumberInt(4),
        diagnosis: "Skin Allergy",
        noteType: "Follow-up",
        noteDate: new Date("2026-12-12"),
        observations: "Skin irritation has reduced",
        followUpDate: new Date("2026-12-26"),
        prescription: ["Cream A", "Medicine D"]
    },
    {
        patientId: NumberInt(5),
        visitId: NumberInt(5),
        diagnosis: "Blood Pressure",
        noteType: "Consultation",
        noteDate: new Date("2026-10-15"),
        doctorName: "Dr Kumar",
        symptoms: ["Dizziness"],
        examination: "Blood pressure reading recorded",
        treatment: "Lifestyle changes recommended",
        prescription: ["Medicine E"]
    }
]);

// Step 4: Display all clinical notes

print("ALL CLINICAL NOTES:");
db.clinicalNotes.find().forEach(printjson);

// Step 5: Display total number of documents

print("TOTAL CLINICAL NOTES:");
print(db.clinicalNotes.countDocuments());

// Step 6: Query clinical notes by diagnosis

print("CLINICAL NOTES FOR HEART CHECKUP:");
db.clinicalNotes.find({
    diagnosis: "Heart Checkup"
}).forEach(printjson);

// Step 7: Query all follow-up records

print("FOLLOW-UP CLINICAL NOTES:");
db.clinicalNotes.find({
    noteType: "Follow-up"
}).forEach(printjson);

// Step 8: Check collection name and count

print("COLLECTION VALIDATION COMPLETED:");
print(db.clinicalNotes.countDocuments());