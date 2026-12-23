
import csv
import os
import random
import time
from datetime import datetime, timedelta


# TASK 1: BINARY SEARCH AND LINEAR SEARCH

def generate_csv(file_path):
    random.seed(42)
    start = datetime(2026, 1, 1)

    with open(file_path, "w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow([
            "transactionId", "account", "amount",
            "merchant", "postingDate"
        ])

        for i in range(100000):
            if i < 2:
                account = "ACC1001"
                amount = 1500.00
                merchant = "Amazon"
                posting_date = start
            else:
                account = f"ACC{random.randint(1000, 1999)}"
                amount = round(random.uniform(100, 50000), 2)
                merchant = random.choice(
                    ["Amazon", "Flipkart", "Walmart", "Target"]
                )
                posting_date = start + timedelta(
                    seconds=i * 120
                )

            writer.writerow([
                f"TXN{i + 1:06d}",
                account,
                amount,
                merchant,
                posting_date.isoformat()
            ])


def load_transactions():
    file_path = os.path.join(
        os.path.dirname(os.path.abspath(__file__)),
        "transactions.csv"
    )

    if not os.path.exists(file_path):
        print("Creating transactions.csv...")
        generate_csv(file_path)

    transactions = []

    with open(file_path, "r", newline="") as file:
        reader = csv.DictReader(file)

        required = {
            "transactionId", "account", "amount",
            "merchant", "postingDate"
        }

        if not required.issubset(reader.fieldnames or []):
            raise ValueError("Invalid CSV column names.")

        for row in reader:
            transactions.append({
                "transactionId": row["transactionId"],
                "account": row["account"],
                "amount": float(row["amount"]),
                "merchant": row["merchant"],
                "postingDate": datetime.fromisoformat(
                    row["postingDate"].replace("Z", "+00:00")
                )
            })

    return transactions


def binary_search(ids, target):
    low, high = 0, len(ids) - 1
    comparisons = 0

    while low <= high:
        mid = (low + high) // 2
        comparisons += 1

        if ids[mid] == target:
            return mid, comparisons

        elif ids[mid] < target:
            low = mid + 1

        else:
            high = mid - 1

    return -1, comparisons


def linear_search(ids, target):
    comparisons = 0

    for i, value in enumerate(ids):
        comparisons += 1

        if value == target:
            return i, comparisons

    return -1, comparisons


def task1(transactions):
    print("\nTASK 1: BINARY SEARCH AND LINEAR SEARCH")

    ids = sorted(t["transactionId"] for t in transactions)
    n = len(ids)

    target = ids[n // 2]

    position, comparisons = binary_search(ids, target)

    print("Search Transaction ID:", target)
    print("Binary Search Position:", position)
    print("Binary Search Comparisons:", comparisons)

    best = 1
    total = 0
    worst = 0

    for transaction_id in ids:
        _, count = binary_search(ids, transaction_id)
        total += count
        worst = max(worst, count)

    average = total / n

    print("\nBINARY SEARCH COMPARISONS")
    print("Best Case:", best)
    print("Average Case:", round(average, 2))
    print("Worst Case:", worst)

    print("\nLINEAR SEARCH COMPARISONS")
    print("Best Case:", 1)
    print("Average Case:", (n + 1) / 2)
    print("Worst Case:", n)

    start = time.perf_counter()
    linear_search(ids, ids[-1])
    linear_time = time.perf_counter() - start

    start = time.perf_counter()
    binary_search(ids, ids[-1])
    binary_time = time.perf_counter() - start

    print("\nSEARCH TIME")
    print(f"Linear Search: {linear_time:.6f} seconds")
    print(f"Binary Search: {binary_time:.6f} seconds")

    print("\nComplexity:")
    print("Linear Search: O(n)")
    print("Binary Search: O(log n)")


# TASK 2: INSERTION SORT AND MERGE SORT

def insertion_sort(data):
    data = data.copy()

    for i in range(1, len(data)):
        key = data[i]
        j = i - 1

        while j >= 0 and data[j]["postingDate"] > key["postingDate"]:
            data[j + 1] = data[j]
            j -= 1

        data[j + 1] = key

    return data


def merge_sort(data):
    if len(data) <= 1:
        return data

    mid = len(data) // 2

    left = merge_sort(data[:mid])
    right = merge_sort(data[mid:])

    result = []
    i = j = 0

    while i < len(left) and j < len(right):

        if left[i]["postingDate"] <= right[j]["postingDate"]:
            result.append(left[i])
            i += 1

        else:
            result.append(right[j])
            j += 1

    return result + left[i:] + right[j:]


def task2(transactions):
    print("\nTASK 2: INSERTION SORT AND MERGE SORT")

    customer_statement = [
        t for t in transactions if t["account"] == "ACC1001"
    ]

    print("Customer Account: ACC1001")
    print("Statement Records:", len(customer_statement))

    start = time.perf_counter()
    insertion_result = insertion_sort(customer_statement)
    insertion_time = time.perf_counter() - start

    start = time.perf_counter()
    merge_result = merge_sort(customer_statement)
    merge_time = time.perf_counter() - start

    print("\nSORTING RESULTS")
    print(f"Insertion Sort: {insertion_time:.6f} seconds")
    print(f"Merge Sort: {merge_time:.6f} seconds")

    print("\nFIRST FIVE SORTED TRANSACTIONS")

    for transaction in merge_result[:5]:
        print(transaction)

    print("\nSTABILITY DEMONSTRATION")

    same_time = [
        t for t in customer_statement
        if t["postingDate"] == customer_statement[0]["postingDate"]
    ]

    print("Original Transaction Order:",
          [t["transactionId"] for t in same_time])

    print("After Insertion Sort:",
          [t["transactionId"] for t in insertion_result
           if t["postingDate"] == customer_statement[0]["postingDate"]])

    print("After Merge Sort:",
          [t["transactionId"] for t in merge_result
           if t["postingDate"] == customer_statement[0]["postingDate"]])

    print("\nStability:")
    print("Both algorithms are stable.")
    print("Transactions with equal timestamps retain their original order.")

    print("\nComplexity:")
    print("Insertion Sort: Best O(n), Average/Worst O(n^2)")
    print("Merge Sort: O(n log n)")
    print("Merge Sort Space: O(n)")


# TASK 3: DUPLICATE TRANSACTION DETECTION

def task3(transactions):
    print("\nTASK 3: DUPLICATE POSTING DETECTION")

    sorted_transactions = sorted(
        transactions,
        key=lambda t: t["postingDate"]
    )

    seen = {}
    duplicates = []

    for transaction in sorted_transactions:
        key = (
            transaction["account"],
            transaction["amount"],
            transaction["merchant"]
        )

        current_time = transaction["postingDate"]

        if key in seen:
            previous = seen[key]

            difference = (
                current_time - previous["postingDate"]
            ).total_seconds()

            if 0 <= difference <= 60:
                duplicates.append((previous, transaction))

        seen[key] = transaction

    print("Total Transactions:", len(transactions))
    print("Duplicate Postings:", len(duplicates))

    for original, duplicate in duplicates[:10]:
        print("\nOriginal:", original["transactionId"])
        print("Duplicate:", duplicate["transactionId"])
        print("Account:", duplicate["account"])
        print("Amount:", duplicate["amount"])
        print("Merchant:", duplicate["merchant"])

    print("\nData Structure: Dictionary (Hash Table)")
    print("Time Complexity: O(n log n) including sorting")
    print("Hash lookup: O(1) average")
    print("Space Complexity: O(n)")


# TASK 4: CUSTOM QUEUE AND STACK

class Node:
    def __init__(self, data):
        self.data = data
        self.next = None


class CustomQueue:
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


class CustomStack:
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


def task4(transactions):
    print("\nTASK 4: CUSTOM QUEUE AND STACK")


    queue = CustomQueue()

    for transaction in transactions[:5]:
        queue.enqueue(transaction["transactionId"])

    print("Manual Review Queue:")

    print("First Transaction Reviewed:", queue.dequeue())
    print("Second Transaction Reviewed:", queue.dequeue())


    stack = CustomStack()

    account_balance = 10000

    adjustment = 1000

    stack.push(adjustment)
    account_balance -= adjustment

    print("\nBalance After Adjustment:", account_balance)

    last_adjustment = stack.pop()

    if last_adjustment is not None:
        account_balance += last_adjustment

    print("Balance After Reversal:", account_balance)

    print("\nComplexity:")
    print("Queue Enqueue: O(1)")
    print("Queue Dequeue: O(1)")
    print("Stack Push: O(1)")
    print("Stack Pop: O(1)")


# TASK 5: DIVIDE AND CONQUER MINIMUM AND MAXIMUM

def divide_min_max(data, low, high):
    if low == high:
        return data[low]["amount"], data[low]["amount"]

    if high == low + 1:
        a = data[low]["amount"]
        b = data[high]["amount"]
        return min(a, b), max(a, b)

    mid = (low + high) // 2

    left_min, left_max = divide_min_max(data, low, mid)
    right_min, right_max = divide_min_max(data, mid + 1, high)

    return min(left_min, right_min), max(left_max, right_max)


def brute_force_min_max(data):
    minimum = maximum = data[0]["amount"]

    for transaction in data:
        amount = transaction["amount"]

        if amount < minimum:
            minimum = amount

        if amount > maximum:
            maximum = amount

    return minimum, maximum


def task5(transactions):
    print("\nTASK 5: DIVIDE AND CONQUER")

    start = time.perf_counter()

    minimum, maximum = divide_min_max(
        transactions, 0, len(transactions) - 1
    )

    divide_time = time.perf_counter() - start

    print("Divide and Conquer:")
    print("Lowest Transaction Amount:", minimum)
    print("Highest Transaction Amount:", maximum)

    start = time.perf_counter()

    brute_min, brute_max = brute_force_min_max(transactions)

    brute_time = time.perf_counter() - start

    print("\nBrute Force:")
    print("Lowest Transaction Amount:", brute_min)
    print("Highest Transaction Amount:", brute_max)

    print("\nExecution Time:")
    print(f"Divide and Conquer: {divide_time:.6f} seconds")
    print(f"Brute Force: {brute_time:.6f} seconds")

    print("\nComplexity:")
    print("Divide and Conquer: O(n)")
    print("Brute Force: O(n)")
    print("Divide and Conquer uses O(log n) recursion stack space.")


def main():
    try:
        transactions = load_transactions()

        if not transactions:
            print("No transactions found.")
            return

        print("RETAIL BANKING TRANSACTION REVIEW")
        print("Total Transactions Loaded:", len(transactions))

        task1(transactions)
        task2(transactions)
        task3(transactions)
        task4(transactions)
        task5(transactions)

        print("\nALL FIVE TASKS COMPLETED")

    except (OSError, ValueError, KeyError, IndexError) as error:
        print("Error:", error)


if __name__ == "__main__":
    main()
