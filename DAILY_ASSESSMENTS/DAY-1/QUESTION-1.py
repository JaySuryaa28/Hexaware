import os
import random
from datetime import timedelta
import csv
import time
from datetime import datetime
from collections import deque


# TASK 1: CSV, LINEAR SEARCH AND BINARY SEARCH

def load_orders():
    file_path = os.path.join(
        os.path.dirname(os.path.abspath(__file__)),
        "orders.csv"
    )

    if not os.path.exists(file_path):
        print("Creating sample orders.csv with 50,000 records...")

        random.seed(42)
        start_date = datetime(2026, 1, 1)

        with open(file_path, "w", newline="") as file:
            writer = csv.writer(file)

            writer.writerow([
                "orderId", "customerId", "amount", "createdAt"
            ])

            for i in range(50000):
                if i == 49999:
                    customer_id = "CUST1001"
                    amount = 1500.00
                    created_at = start_date
                else:
                    customer_id = f"CUST{random.randint(1000, 9999)}"
                    amount = round(random.uniform(100, 10000), 2)
                    created_at = start_date + timedelta(
                        minutes=random.randint(0, 100000),
                        seconds=random.randint(0, 59)
                    )

                writer.writerow([
                    f"ORD{i + 1:06d}",
                    customer_id,
                    amount,
                    created_at.isoformat()
                ])

        print("Sample CSV created successfully.")

    orders = []

    with open(file_path, "r", newline="") as file:
        reader = csv.DictReader(file)

        for row in reader:
            orders.append({
                "orderId": row["orderId"],
                "customerId": row["customerId"],
                "amount": float(row["amount"]),
                "createdAt": datetime.fromisoformat(
                    row["createdAt"].replace("Z", "+00:00")
                )
            })

    return orders

def linear_search(orders, order_id):
    for order in orders:
        if order["orderId"] == order_id:
            return order
    return None


def binary_search(orders, order_id):
    low, high = 0, len(orders) - 1

    while low <= high:
        mid = (low + high) // 2

        if orders[mid]["orderId"] == order_id:
            return orders[mid]
        elif orders[mid]["orderId"] < order_id:
            low = mid + 1
        else:
            high = mid - 1

    return None


def task1(orders):
    print("\nTASK 1: SEARCHING")

    target = orders[-1]["orderId"]
    sorted_orders = sorted(orders, key=lambda x: x["orderId"])

    print("Linear Search:", linear_search(orders, target))
    print("Binary Search:", binary_search(sorted_orders, target))

    start = time.perf_counter()
    for _ in range(100):
        linear_search(orders, target)
    linear_time = time.perf_counter() - start

    start = time.perf_counter()
    for _ in range(100):
        binary_search(sorted_orders, target)
    binary_time = time.perf_counter() - start

    print(f"Linear Search Time: {linear_time:.6f} seconds")
    print(f"Binary Search Time: {binary_time:.6f} seconds")
    print("Linear Search: O(n)")
    print("Binary Search: O(log n)")


# TASK 2: SELECTION SORT, MERGE SORT AND BUILT-IN SORT

def selection_sort(data):
    data = data.copy()

    for i in range(len(data)):
        max_index = i

        for j in range(i + 1, len(data)):
            if data[j]["amount"] > data[max_index]["amount"]:
                max_index = j

        data[i], data[max_index] = data[max_index], data[i]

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
        if left[i]["amount"] >= right[j]["amount"]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1

    return result + left[i:] + right[j:]


def task2(orders):
    print("\nTASK 2: SORTING")

    sample = orders[:10000]

    trace = sample[:6].copy()

    print("First Three Selection Sort Passes:")

    for i in range(3):
        max_index = i

        for j in range(i + 1, len(trace)):
            if trace[j]["amount"] > trace[max_index]["amount"]:
                max_index = j

        trace[i], trace[max_index] = trace[max_index], trace[i]

        print(f"Pass {i + 1}:",
              [x["amount"] for x in trace])

    start = time.perf_counter()
    selection = selection_sort(sample)
    selection_time = time.perf_counter() - start

    start = time.perf_counter()
    merged = merge_sort(sample)
    merge_time = time.perf_counter() - start

    start = time.perf_counter()
    builtin = sorted(
        sample,
        key=lambda x: x["amount"],
        reverse=True
    )
    builtin_time = time.perf_counter() - start

    print("\nSorting Results:")
    print(f"Selection Sort: {selection_time:.6f} seconds")
    print(f"Merge Sort: {merge_time:.6f} seconds")
    print(f"Built-in Sort: {builtin_time:.6f} seconds")

    print("Selection Sort Correct:",
          [x["amount"] for x in selection] ==
          [x["amount"] for x in builtin])

    print("Merge Sort Correct:",
          [x["amount"] for x in merged] ==
          [x["amount"] for x in builtin])

    print("Selection Sort: O(n^2)")
    print("Merge Sort: O(n log n)")
    print("Built-in Sort: O(n log n) worst case")


# TASK 3: HASH-BASED DUPLICATE DETECTION

def task3(orders):
    print("\nTASK 3: DUPLICATE ORDER DETECTION")

    seen = {}
    duplicates = []

    for order in orders:
        minute = order["createdAt"].replace(
            second=0, microsecond=0
        )

        key = (
            order["customerId"],
            order["amount"],
            minute
        )

        if key in seen:
            duplicates.append((seen[key], order))
        else:
            seen[key] = order

    print("Total Orders:", len(orders))
    print("Duplicates Found:", len(duplicates))

    for original, duplicate in duplicates[:10]:
        print("Original:", original["orderId"],
              "Duplicate:", duplicate["orderId"])

    print("Time Complexity: O(n) average")
    print("Space Complexity: O(n)")
    print("Data Structure: Dictionary (Hash Table)")


# TASK 4: CUSTOM STACK AND QUEUE

class Stack:
    def __init__(self):
        self.items = []

    def push(self, item):
        self.items.append(item)

    def pop(self):
        return self.items.pop() if self.items else None


class Queue:
    def __init__(self):
        self.items = []
        self.front = 0

    def enqueue(self, item):
        self.items.append(item)

    def dequeue(self):
        if self.front == len(self.items):
            return None

        item = self.items[self.front]
        self.front += 1
        return item


def task4(orders):
    print("\nTASK 4: STACK AND QUEUE")

    # Custom Stack: Undo Last Order Edit
    order = {"orderId": "ORD001", "amount": 1000}

    stack = Stack()
    stack.push(order["amount"])

    order["amount"] = 1500
    print("After Edit:", order)

    order["amount"] = stack.pop()
    print("After Undo:", order)

    # Custom Queue: Dispatch Line
    queue = Queue()

    for order in orders[:5]:
        queue.enqueue(order["orderId"])

    print("Custom Queue:", queue.items)
    print("Dispatched:", queue.dequeue())

    # Built-in Stack
    builtin_stack = []

    builtin_stack.append("EDIT 1")
    builtin_stack.append("EDIT 2")

    print("Built-in Stack:", builtin_stack)
    print("Undo:", builtin_stack.pop())

    # Built-in Queue
    builtin_queue = deque()

    builtin_queue.append("ORDER 1")
    builtin_queue.append("ORDER 2")

    print("Built-in Queue:", list(builtin_queue))
    print("Dispatched:", builtin_queue.popleft())

    print("Stack Push/Pop: O(1) amortized")
    print("Custom Queue Enqueue/Dequeue: O(1) amortized")
    print("Built-in Queue: deque")


# TASK 5: GREEDY AND DYNAMIC PROGRAMMING

def greedy(amount, coins):
    result = {}
    remaining = amount

    for coin in sorted(coins, reverse=True):
        count, remaining = divmod(remaining, coin)

        if count:
            result[coin] = count

    return result, remaining


def dynamic_programming(amount, coins):
    dp = [float("inf")] * (amount + 1)
    previous = [0] * (amount + 1)

    dp[0] = 0

    for value in range(1, amount + 1):
        for coin in coins:
            if coin <= value and dp[value - coin] + 1 < dp[value]:
                dp[value] = dp[value - coin] + 1
                previous[value] = coin

    if dp[amount] == float("inf"):
        return None, None

    result = {}
    current = amount

    while current > 0:
        coin = previous[current]
        result[coin] = result.get(coin, 0) + 1
        current -= coin

    return result, dp[amount]


def task5():
    print("\nTASK 5: GREEDY AND DYNAMIC PROGRAMMING")

    amount = 786
    coins = [500, 200, 100, 50, 20, 10, 5, 2, 1]

    print("Refund Amount:", amount)

    greedy_result, remaining = greedy(amount, coins)

    print("Greedy Result:", greedy_result)
    print("Remaining Amount:", remaining)
    print("Greedy Total Coins:", sum(greedy_result.values()))

    dp_result, minimum = dynamic_programming(amount, coins)

    print("DP Result:", dp_result)
    print("Minimum Number of Coins:", minimum)

    # Example where Greedy fails
    amount = 6
    coins = [4, 3, 1]

    greedy_result, remaining = greedy(amount, coins)
    dp_result, minimum = dynamic_programming(amount, coins)

    print("\nGreedy Failure Example:")
    print("Amount:", amount)
    print("Denominations:", coins)
    print("Greedy Result:", greedy_result)
    print("Greedy Coins:", sum(greedy_result.values()))
    print("DP Result:", dp_result)
    print("DP Minimum Coins:", minimum)

    print("Greedy Time: O(d log d)")
    print("DP Time: O(amount * d)")
    print("DP Space: O(amount)")


# MAIN PROGRAM

def main():
    try:
        orders = load_orders()

        print("RETAIL ORDER DESK")
        print("Total Orders Loaded:", len(orders))

        if not orders:
            print("No orders found.")
            return

        task1(orders)
        task2(orders)
        task3(orders)
        task4(orders)
        task5()

        print("\nALL FIVE TASKS COMPLETED")

    except FileNotFoundError:
        print("Error: Place orders.csv in the same folder.")
    except (KeyError, ValueError) as error:
        print("Invalid CSV data:", error)


if __name__ == "__main__":
    main()
