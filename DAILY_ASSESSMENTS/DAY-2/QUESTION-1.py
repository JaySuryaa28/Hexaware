
import time
from collections import deque


# TASK 1: BINARY SEARCH TREE

class Node:
    def __init__(self, value):
        self.value = value
        self.left = None
        self.right = None


class BinarySearchTree:
    def __init__(self):
        self.root = None

    def insert(self, value):
        if self.root is None:
            self.root = Node(value)
            return

        current = self.root

        while True:
            if value < current.value:
                if current.left is None:
                    current.left = Node(value)
                    return
                current = current.left

            elif value > current.value:
                if current.right is None:
                    current.right = Node(value)
                    return
                current = current.right

            else:
                return

    def search(self, value):
        current = self.root

        while current is not None:
            if value == current.value:
                return True

            elif value < current.value:
                current = current.left

            else:
                current = current.right

        return False

    def inorder(self, node):
        if node is not None:
            self.inorder(node.left)
            print(node.value, end=" ")
            self.inorder(node.right)

    def preorder(self, node):
        if node is not None:
            print(node.value, end=" ")
            self.preorder(node.left)
            self.preorder(node.right)

    def postorder(self, node):
        if node is not None:
            self.postorder(node.left)
            self.postorder(node.right)
            print(node.value, end=" ")


def task1():
    print("\n" + "=" * 65)
    print("TASK 1: BINARY SEARCH TREE")
    print("=" * 65)

    categories = [
        "Electronics", "Fashion", "Books", "Grocery",
        "Mobiles", "Laptops", "Shoes", "Furniture",
        "Beauty", "Sports", "Toys", "Watches",
        "Appliances", "Stationery", "Accessories"
    ]

    bst = BinarySearchTree()

    for category in categories:
        bst.insert(category)

    print("\n15 Product Categories:")
    print(", ".join(categories))

    print("\nInorder Traversal:")
    bst.inorder(bst.root)

    print("\n\nPreorder Traversal:")
    bst.preorder(bst.root)

    print("\n\nPostorder Traversal:")
    bst.postorder(bst.root)

    search_category = "Mobiles"

    print("\n\nSearching for:", search_category)

    if bst.search(search_category):
        print("Category found.")
    else:
        print("Category not found.")

    print("\nSearching for: Medicines")

    if bst.search("Medicines"):
        print("Category found.")
    else:
        print("Category not found.")


# TASK 2: HASHING AND HASHMAP
class HashTable:
    def __init__(self, capacity):
        self.capacity = capacity
        self.table = [[] for _ in range(capacity)]

    def hash_function(self, key):
        hash_value = 0

        for character in key:
            hash_value = (hash_value * 31 + ord(character)) % self.capacity

        return hash_value

    def insert(self, key, value):
        index = self.hash_function(key)

        for item in self.table[index]:
            if item[0] == key:
                item[1] = value
                return

        self.table[index].append([key, value])

    def search(self, key):
        index = self.hash_function(key)

        for item in self.table[index]:
            if item[0] == key:
                return item[1]

        return None

    def get_bucket(self, key):
        return self.hash_function(key)


def task2():
    print("\n" + "=" * 65)
    print("TASK 2: HASHING AND HASHMAP")
    print("=" * 65)

    print("\nPART A: CUSTOM HASH TABLE WITH CHAINING")

    small_table = HashTable(5)

    sample_skus = [
        "SKU-1001",
        "SKU-1002",
        "SKU-1003",
        "SKU-1004",
        "SKU-1005"
    ]

    for sku in sample_skus:
        small_table.insert(sku, "Product-" + sku[-4:])

    print("\nSKU Lookup:")

    for sku in sample_skus:
        print(sku, ":", small_table.search(sku))

    # Find two different SKUs that collide
    collision_table = HashTable(5)
    buckets = {}
    collision_found = False

    for number in range(1000, 1100):
        sku = "SKU-" + str(number)
        bucket = collision_table.get_bucket(sku)

        if bucket in buckets:
            first_sku = buckets[bucket]
            second_sku = sku
            collision_found = True
            break

        buckets[bucket] = sku

    if collision_found:
        collision_table.insert(first_sku, "Product A")
        collision_table.insert(second_sku, "Product B")

        print("\nCollision Demonstration:")
        print("First SKU:", first_sku)
        print("Second SKU:", second_sku)
        print("Common Bucket:", bucket)
        print("Chaining Bucket Contents:")
        print(collision_table.table[bucket])

    print("\nPART B: PERFORMANCE COMPARISON")

    total_skus = 100000

    custom_table = HashTable(200003)
    builtin_map = {}

    sku_list = [
        "SKU" + str(number).zfill(6)
        for number in range(total_skus)
    ]

    for sku in sku_list:
        custom_table.insert(sku, "Product-" + sku)

    for sku in sku_list:
        builtin_map[sku] = "Product-" + sku

    # Search all 100,000 SKUs using custom hash table
    start_time = time.perf_counter()

    for sku in sku_list:
        custom_table.search(sku)

    custom_time = time.perf_counter() - start_time

    # Search all 100,000 SKUs using Python dictionary
    start_time = time.perf_counter()

    for sku in sku_list:
        builtin_map.get(sku)

    builtin_time = time.perf_counter() - start_time

    print("\nTotal SKUs:", total_skus)

    print(
        "Custom Hash Table Lookup Time:",
        round(custom_time * 1000, 3), "ms"
    )

    print(
        "Built-in Dictionary Lookup Time:",
        round(builtin_time * 1000, 3), "ms"
    )

    if custom_time < builtin_time:
        print("Custom hash table was faster in this run.")
    elif builtin_time < custom_time:
        print("Built-in dictionary was faster in this run.")
    else:
        print("Both lookup times were equal.")

    print("\nNote: Execution times depend on the computer and Python environment.")


# TASK 3: GRAPH AND MICROSERVICE DEPENDENCIES
class DependencyGraph:
    def __init__(self):
        self.graph = {}

    def add_service(self, service):
        if service not in self.graph:
            self.graph[service] = []

    def add_dependency(self, service, dependency):
        self.add_service(service)
        self.add_service(dependency)

        if dependency not in self.graph[service]:
            self.graph[service].append(dependency)

    def bfs_deployment_order(self):
        # Each service must wait for all its dependencies.
        remaining = {
            service: len(dependencies)
            for service, dependencies in self.graph.items()
        }

        dependents = {
            service: []
            for service in self.graph
        }

        for service, dependencies in self.graph.items():
            for dependency in dependencies:
                dependents[dependency].append(service)

        queue = deque(
            service
            for service in self.graph
            if remaining[service] == 0
        )

        order = []

        while queue:
            current = queue.popleft()
            order.append(current)

            for dependent in dependents[current]:
                remaining[dependent] -= 1

                if remaining[dependent] == 0:
                    queue.append(dependent)

        if len(order) != len(self.graph):
            return None

        return order

    def dfs_deployment_order(self):
        visited = set()
        active = set()
        order = []

        def dfs(service):
            if service in active:
                return False

            if service in visited:
                return True

            active.add(service)

            for dependency in self.graph[service]:
                if not dfs(dependency):
                    return False

            active.remove(service)
            visited.add(service)
            order.append(service)

            return True

        for service in self.graph:
            if not dfs(service):
                return None

        return order

    def has_cycle(self):
        state = {}

        def dfs(service):
            state[service] = 1

            for dependency in self.graph[service]:
                if state.get(dependency, 0) == 1:
                    return True

                if state.get(dependency, 0) == 0:
                    if dfs(dependency):
                        return True

            state[service] = 2
            return False

        for service in self.graph:
            if state.get(service, 0) == 0:
                if dfs(service):
                    return True

        return False


def task3():
    print("\n" + "=" * 65)
    print("TASK 3: GRAPH AND MICROSERVICE DEPENDENCIES")
    print("=" * 65)

    graph = DependencyGraph()

    graph.add_dependency("cart", "pricing")
    graph.add_dependency("pricing", "inventory")
    graph.add_dependency("cart", "payment")
    graph.add_dependency("notification", "cart")

    print("\nMicroservice Adjacency List:")

    for service, dependencies in graph.graph.items():
        print(service, "->", dependencies)

    print("\nBFS Deployment Order:")

    bfs_order = graph.bfs_deployment_order()

    if bfs_order is not None:
        print(" -> ".join(bfs_order))
    else:
        print("Circular dependency detected.")

    print("\nDFS Deployment Order:")

    dfs_order = graph.dfs_deployment_order()

    if dfs_order is not None:
        print(" -> ".join(dfs_order))
    else:
        print("Circular dependency detected.")

    print("\nCycle Detection:")

    if graph.has_cycle():
        print("Circular dependency found.")
    else:
        print("No circular dependency found.")

    # Create a separate graph with a circular dependency
    circular_graph = DependencyGraph()

    circular_graph.add_dependency("cart", "pricing")
    circular_graph.add_dependency("pricing", "inventory")
    circular_graph.add_dependency("inventory", "cart")

    print("\nTesting Circular Dependency:")

    if circular_graph.has_cycle():
        print("Circular dependency detected in test graph.")
    else:
        print("No circular dependency found.")

    print("\nCircular Graph BFS Result:")
    print(circular_graph.bfs_deployment_order())


# TASK 4: SLIDING WINDOW

def find_busiest_window(requests, window_size):
    if not requests:
        raise ValueError("Request data cannot be empty.")

    if window_size <= 0 or window_size > len(requests):
        raise ValueError("Invalid window size.")

    current_sum = sum(requests[:window_size])
    maximum_sum = current_sum
    best_start = 0

    for index in range(window_size, len(requests)):
        current_sum += requests[index]
        current_sum -= requests[index - window_size]

        if current_sum > maximum_sum:
            maximum_sum = current_sum
            best_start = index - window_size + 1

    return best_start, maximum_sum


def format_time(minutes):
    hours = minutes // 60
    mins = minutes % 60

    return f"{hours:02d}:{mins:02d}"


def task4():
    print("\n" + "=" * 65)
    print("TASK 4: SLIDING WINDOW - PEAK TRAFFIC ANALYSIS")
    print("=" * 65)

    # 24 hours of minute-level request data
    requests = [
        100 + (minute * 17) % 50
        for minute in range(1440)
    ]

    # Simulate a peak traffic period between 12 PM and 3 PM
    for minute in range(720, 900):
        requests[minute] = 600 + (minute * 13) % 100

    window_size = 180

    start, maximum_requests = find_busiest_window(
        requests,
        window_size
    )

    end = start + window_size

    print("\nTotal Duration: 24 Hours")
    print("Total Minute Records:", len(requests))
    print("Window Duration: 3 Hours")

    print("\nBusiest Continuous 3-Hour Window:")

    print("Start Time:", format_time(start))
    print("End Time:", format_time(end))

    print("Total Requests:", maximum_requests)

    print(
        "Average Requests Per Minute:",
        round(maximum_requests / window_size, 2)
    )

    print("\nSliding Window Analysis Completed.")


# TASK 5: TWO POINTER TECHNIQUE

def find_gift_card_pairs(order_values, target):
    if not order_values:
        return []

    if any(
        order_values[index] > order_values[index + 1]
        for index in range(len(order_values) - 1)
    ):
        raise ValueError("Order values must be sorted.")

    left = 0
    right = len(order_values) - 1

    pairs = []

    while left < right:
        current_sum = order_values[left] + order_values[right]

        if current_sum == target:
            pairs.append(
                (order_values[left], order_values[right])
            )

            left_value = order_values[left]
            right_value = order_values[right]

            while left < right and order_values[left] == left_value:
                left += 1

            while left < right and order_values[right] == right_value:
                right -= 1

        elif current_sum < target:
            left += 1

        else:
            right -= 1

    return pairs


def task5():
    print("\n" + "=" * 65)
    print("TASK 5: TWO POINTER - GIFT CARD PAIR FINDER")
    print("=" * 65)

    order_values = [
        10, 20, 20, 30, 40, 50, 50, 60, 70, 80
    ]

    gift_card_value = 80

    print("\nSorted Order Values:")
    print(order_values)

    print("\nGift Card Value:", gift_card_value)

    pairs = find_gift_card_pairs(
        order_values,
        gift_card_value
    )

    print("\nMatching Pairs:")

    if pairs:
        for first, second in pairs:
            print(f"({first}, {second})")
    else:
        print("No matching pairs found.")


def display_decision_table():
    print("\n" + "=" * 65)
    print("DECISION TABLE")
    print("=" * 65)

    print(
        f"{'Problem':<25}"
        f"{'Data Structure / Pattern':<25}"
        f"{'Reason'}"
    )

    print("-" * 85)

    rows = [
        (
            "Category Management",
            "Binary Search Tree",
            "Efficient search and sorted traversal"
        ),
        (
            "SKU Lookup",
            "Hashing / HashMap",
            "Fast key-value lookup"
        ),
        (
            "Deployment",
            "Graph / BFS / DFS",
            "Manage dependencies and detect cycles"
        ),
        (
            "Traffic Analysis",
            "Sliding Window",
            "Find maximum requests in 3 hours"
        ),
        (
            "Gift Card Matching",
            "Two Pointers",
            "Find pairs in a sorted list"
        )
    ]

    for problem, structure, reason in rows:
        print(
            f"{problem:<25}"
            f"{structure:<25}"
            f"{reason}"
        )


def main():
    print("=" * 65)
    print("HEX AWARE - DAY 2 PYTHON ASSIGNMENT")
    print("SET 1: E-COMMERCE CATALOGUE AND TRAFFIC ANALYSIS")
    print("=" * 65)

    task1()
    task2()
    task3()
    task4()
    task5()

    display_decision_table()

    print("\n" + "=" * 65)
    print("ALL FIVE TASKS EXECUTED SUCCESSFULLY")
    print("=" * 65)


if __name__ == "__main__":
    main()
