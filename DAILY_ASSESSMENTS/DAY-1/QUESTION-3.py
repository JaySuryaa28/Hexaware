
import csv
import os
import random
import time
from datetime import datetime, timedelta


# TASK 1: LINEAR SEARCH AND BINARY SEARCH

def generate_csv(file_path):
    random.seed(42)
    base = datetime(2026, 1, 1, 9, 0)

    with open(file_path, "w", newline="") as file:
        writer = csv.writer(file)

        writer.writerow([
            "patientId", "appointmentId", "doctorId",
            "urgency", "arrivalTime", "startTime", "endTime"
        ])

        for i in range(20000):
            patient_id = f"PAT{i + 1:06d}"
            appointment_id = f"APT{i + 1:06d}"
            doctor_id = f"DOC{random.randint(1, 10):03d}"

            urgency = random.randint(1, 5)

            arrival = base + timedelta(minutes=random.randint(0, 480))
            start = base + timedelta(minutes=random.randint(0, 480))
            duration = random.randint(15, 60)
            end = start + timedelta(minutes=duration)

            writer.writerow([
                patient_id,
                appointment_id,
                doctor_id,
                urgency,
                arrival.isoformat(),
                start.isoformat(),
                end.isoformat()
            ])

            # Add a second booking for the same patient and slot
            if i == 0:
                writer.writerow([
                    patient_id,
                    "APT-DUPLICATE",
                    doctor_id,
                    urgency,
                    arrival.isoformat(),
                    start.isoformat(),
                    end.isoformat()
                ])


def load_appointments():
    file_path = os.path.join(
        os.path.dirname(os.path.abspath(__file__)),
        "appointments.csv"
    )

    if not os.path.exists(file_path):
        print("Creating appointments.csv...")
        generate_csv(file_path)

    appointments = []

    with open(file_path, "r", newline="") as file:
        reader = csv.DictReader(file)

        required = {
            "patientId", "appointmentId", "doctorId",
            "urgency", "arrivalTime", "startTime", "endTime"
        }

        if not required.issubset(reader.fieldnames or []):
            raise ValueError("Invalid CSV columns.")

        for row in reader:
            appointments.append({
                "patientId": row["patientId"],
                "appointmentId": row["appointmentId"],
                "doctorId": row["doctorId"],
                "urgency": int(row["urgency"]),
                "arrivalTime": datetime.fromisoformat(row["arrivalTime"]),
                "startTime": datetime.fromisoformat(row["startTime"]),
                "endTime": datetime.fromisoformat(row["endTime"])
            })

    return appointments


def linear_search(patients, patient_id):
    for patient in patients:
        if patient["patientId"] == patient_id:
            return patient

    return None


def binary_search(patients, patient_id):
    low = 0
    high = len(patients) - 1

    while low <= high:
        mid = (low + high) // 2

        if patients[mid]["patientId"] == patient_id:
            return patients[mid]

        elif patients[mid]["patientId"] < patient_id:
            low = mid + 1

        else:
            high = mid - 1

    return None


def task1(appointments):
    print("\nTASK 1: LINEAR AND BINARY SEARCH")

    patients = {}

    for appointment in appointments:
        patients[appointment["patientId"]] = {
            "patientId": appointment["patientId"]
        }

    patient_list = list(patients.values())

    sorted_patients = sorted(
        patient_list,
        key=lambda x: x["patientId"]
    )

    targets = random.Random(42).choices(
        sorted_patients,
        k=1000
    )

    start = time.perf_counter()

    for patient in targets:
        linear_search(patient_list, patient["patientId"])

    linear_time = time.perf_counter() - start

    start = time.perf_counter()

    for patient in targets:
        binary_search(sorted_patients, patient["patientId"])

    binary_time = time.perf_counter() - start

    print("Total Patient Records:", len(patient_list))
    print("Total Lookups:", 1000)
    print(f"Linear Search Time: {linear_time:.6f} seconds")
    print(f"Binary Search Time: {binary_time:.6f} seconds")

    print("Linear Search Complexity: O(n)")
    print("Binary Search Complexity: O(log n)")
    print("Binary Search requires sorted patient IDs.")


# TASK 2: SELECTION SORT AND QUICK SORT

def sort_key(appointment):
    return (
        -appointment["urgency"],
        appointment["arrivalTime"]
    )


def selection_sort(data):
    data = data.copy()
    swaps = 0

    for i in range(len(data)):
        best = i

        for j in range(i + 1, len(data)):
            if sort_key(data[j]) < sort_key(data[best]):
                best = j

        if best != i:
            data[i], data[best] = data[best], data[i]
            swaps += 1

    return data, swaps


def quick_sort(data):
    data = data.copy()
    swaps = [0]

    def partition(low, high):
        pivot_index = random.randint(low, high)

        data[pivot_index], data[high] = (
            data[high], data[pivot_index]
        )

        if pivot_index != high:
            swaps[0] += 1

        pivot = sort_key(data[high])
        i = low - 1

        for j in range(low, high):
            if sort_key(data[j]) <= pivot:
                i += 1

                if i != j:
                    data[i], data[j] = data[j], data[i]
                    swaps[0] += 1

        if i + 1 != high:
            data[i + 1], data[high] = (
                data[high], data[i + 1]
            )
            swaps[0] += 1

        return i + 1

    def sort(low, high):
        if low < high:
            pivot = partition(low, high)
            sort(low, pivot - 1)
            sort(pivot + 1, high)

    sort(0, len(data) - 1)

    return data, swaps[0]


def task2(appointments):
    print("\nTASK 2: SELECTION SORT AND QUICK SORT")

    # Use 1000 appointments for practical sorting comparison
    sample = appointments[:1000]

    start = time.perf_counter()
    selection, selection_swaps = selection_sort(sample)
    selection_time = time.perf_counter() - start

    start = time.perf_counter()
    quick, quick_swaps = quick_sort(sample)
    quick_time = time.perf_counter() - start

    print("Appointments Sorted:", len(sample))

    print("\nSELECTION SORT")
    print(f"Swaps: {selection_swaps}")
    print(f"Time: {selection_time:.6f} seconds")

    print("\nQUICK SORT")
    print(f"Swaps: {quick_swaps}")
    print(f"Time: {quick_time:.6f} seconds")

    print("\nFIRST FIVE SORTED APPOINTMENTS")

    for appointment in quick[:5]:
        print(
            appointment["patientId"],
            "Urgency:", appointment["urgency"],
            "Arrival:", appointment["arrivalTime"]
        )

    print("\nComplexity:")
    print("Selection Sort: O(n^2)")
    print("Quick Sort: Average O(n log n), Worst O(n^2)")
    print("Both sort by highest urgency first, then earliest arrival.")


# TASK 3: DOUBLE-BOOKED SLOT DETECTION

def task3(appointments):
    print("\nTASK 3: DOUBLE-BOOKED APPOINTMENT DETECTION")

    seen = set()
    duplicates = []

    for appointment in appointments:
        key = (
            appointment["patientId"],
            appointment["startTime"],
            appointment["endTime"]
        )

        if key in seen:
            duplicates.append(appointment)
        else:
            seen.add(key)

    print("Total Appointments:", len(appointments))
    print("Double-Booked Slots:", len(duplicates))

    for appointment in duplicates[:10]:
        print(
            "Patient:", appointment["patientId"],
            "Appointment:", appointment["appointmentId"],
            "Slot:", appointment["startTime"],
            "to", appointment["endTime"]
        )

    print("\nData Structure: Set (Hash Table)")
    print("Time Complexity: O(n) average")
    print("Space Complexity: O(n)")
    print("A hash set avoids repeated list scanning.")


# TASK 4: CUSTOM QUEUE AND STACK

class Node:
    def __init__(self, data):
        self.data = data
        self.next = None


class Queue:
    def __init__(self):
        self.front = None
        self.rear = None

    def enqueue(self, data):
        node = Node(data)

        if self.rear is None:
            self.front = self.rear = node
        else:
            self.rear.next = node
            self.rear = node

    def dequeue(self):
        if self.front is None:
            return None

        data = self.front.data
        self.front = self.front.next

        if self.front is None:
            self.rear = None

        return data


class Stack:
    def __init__(self):
        self.top = None

    def push(self, data):
        node = Node(data)
        node.next = self.top
        self.top = node

    def pop(self):
        if self.top is None:
            return None

        data = self.top.data
        self.top = self.top.next

        return data


def task4(appointments):
    print("\nTASK 4: CUSTOM QUEUE AND STACK")

    # Queue: Walk-in Token Line

    queue = Queue()

    for appointment in appointments[:5]:
        queue.enqueue(appointment["patientId"])

    print("Walk-in Queue:")

    print("First Patient:", queue.dequeue())
    print("Second Patient:", queue.dequeue())

    # Stack: Recently Viewed Patients

    stack = Stack()

    for appointment in appointments[:5]:
        stack.push(appointment["patientId"])

    print("\nRecently Viewed Patients:")
    print("Last Viewed Patient:", stack.pop())
    print("Previous Patient:", stack.pop())

    print("\nComplexity:")
    print("Queue Enqueue: O(1)")
    print("Queue Dequeue: O(1)")
    print("Stack Push: O(1)")
    print("Stack Pop: O(1)")


# TASK 5: DYNAMIC PROGRAMMING AND GREEDY COMPARISON

def maximum_appointments_dp(appointments):
    data = sorted(
        appointments,
        key=lambda x: x["endTime"]
    )

    n = len(data)

    if n == 0:
        return 0

    previous = []

    for i in range(n):
        low = 0
        high = i - 1
        compatible = -1

        while low <= high:
            mid = (low + high) // 2

            if data[mid]["endTime"] <= data[i]["startTime"]:
                compatible = mid
                low = mid + 1
            else:
                high = mid - 1

        previous.append(compatible)

    dp = [0] * (n + 1)

    for i in range(1, n + 1):
        include = 1 + dp[previous[i - 1] + 1]
        exclude = dp[i - 1]

        dp[i] = max(include, exclude)

    return dp[n]


def maximum_appointments_greedy(appointments):
    data = sorted(
        appointments,
        key=lambda x: x["endTime"]
    )

    count = 0
    last_end = None

    for appointment in data:
        if last_end is None or appointment["startTime"] >= last_end:
            count += 1
            last_end = appointment["endTime"]

    return count


def task5(appointments):
    print("\nTASK 5: DYNAMIC PROGRAMMING")

    doctor_appointments = [
        a for a in appointments
        if a["doctorId"] == "DOC001"
    ]

    print("Doctor ID: DOC001")
    print("Total Appointments:", len(doctor_appointments))

    start = time.perf_counter()
    dp_result = maximum_appointments_dp(doctor_appointments)
    dp_time = time.perf_counter() - start

    start = time.perf_counter()
    greedy_result = maximum_appointments_greedy(
        doctor_appointments
    )
    greedy_time = time.perf_counter() - start

    print("\nDYNAMIC PROGRAMMING RESULT")
    print("Maximum Appointments:", dp_result)
    print(f"Execution Time: {dp_time:.6f} seconds")

    print("\nGREEDY RESULT")
    print("Maximum Appointments:", greedy_result)
    print(f"Execution Time: {greedy_time:.6f} seconds")

    print("\nComplexity:")
    print("DP Time: O(n log n)")
    print("DP Space: O(n)")
    print("Greedy Time: O(n log n)")
    print("Greedy Space: O(n) including sorted data")

    print("\nComparison:")
    print("Both methods find the maximum number of")
    print("non-overlapping appointments for equal-value slots.")


# MAIN PROGRAM

def main():
    try:
        appointments = load_appointments()

        if not appointments:
            print("No appointments found.")
            return

        print("HOSPITAL APPOINTMENT DESK")
        print("Total Appointment Records:", len(appointments))

        task1(appointments)
        task2(appointments)
        task3(appointments)
        task4(appointments)
        task5(appointments)

        print("\nALL FIVE TASKS COMPLETED")

    except (OSError, ValueError, KeyError, IndexError) as error:
        print("Error:", error)


if __name__ == "__main__":
    main()
