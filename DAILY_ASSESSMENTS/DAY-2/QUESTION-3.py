
import re
from collections import deque


# TASK 1: BINARY SEARCH TREE - HUB MANAGEMEN

class Node:
    def __init__(self, hub_code):
        self.hub_code = hub_code
        self.left = None
        self.right = None


class BinarySearchTree:
    def __init__(self):
        self.root = None

    def insert(self, hub_code):
        hub_code = hub_code.strip().upper()

        if not hub_code:
            return

        if self.root is None:
            self.root = Node(hub_code)
            return

        current = self.root

        while True:
            if hub_code < current.hub_code:
                if current.left is None:
                    current.left = Node(hub_code)
                    return
                current = current.left

            elif hub_code > current.hub_code:
                if current.right is None:
                    current.right = Node(hub_code)
                    return
                current = current.right

            else:
                return

    def search(self, hub_code):
        hub_code = hub_code.strip().upper()
        current = self.root

        while current is not None:
            if hub_code == current.hub_code:
                return True

            elif hub_code < current.hub_code:
                current = current.left

            else:
                current = current.right

        return False

    def height(self, node):
        if node is None:
            return 0

        left_height = self.height(node.left)
        right_height = self.height(node.right)

        return 1 + max(left_height, right_height)

    def inorder(self, node):
        if node:
            self.inorder(node.left)
            print(node.hub_code, end=" ")
            self.inorder(node.right)


def task1():
    print("\n" + "=" * 65)
    print("TASK 1: BINARY SEARCH TREE - HUB MANAGEMENT")
    print("=" * 65)

    hub_codes = [
        "HUB50", "HUB30", "HUB70", "HUB20",
        "HUB40", "HUB60", "HUB80"
    ]

    bst = BinarySearchTree()

    for hub in hub_codes:
        bst.insert(hub)

    print("\nHub Insertion Order:")
    print(hub_codes)

    print("\nInorder Traversal:")
    bst.inorder(bst.root)

    print("\n\nHub Search:")

    search_hub = "HUB40"

    if bst.search(search_hub):
        print(search_hub, "found in the network.")
    else:
        print(search_hub, "not found.")

    print("\nSearching for HUB99:")

    if bst.search("HUB99"):
        print("Hub found.")
    else:
        print("Hub not found.")

    print("\nBST Height:")
    print(bst.height(bst.root), "levels")

    # Demonstrate the effect of sorted input
    sorted_hubs = [
        "HUB10", "HUB20", "HUB30",
        "HUB40", "HUB50", "HUB60"
    ]

    skewed_bst = BinarySearchTree()

    for hub in sorted_hubs:
        skewed_bst.insert(hub)

    print("\nSorted Input:")
    print(sorted_hubs)

    print("Height with sorted input:")
    print(skewed_bst.height(skewed_bst.root), "levels")

    print("\nEmpty BST Test:")

    empty_bst = BinarySearchTree()

    print("Height:", empty_bst.height(empty_bst.root))
    print("Search result:", empty_bst.search("HUB10"))

    print("\nDuplicate Hub Test:")

    bst.insert("HUB50")
    print("Duplicate HUB50 insertion ignored.")
    print("Search result:", bst.search("HUB50"))

# TASK 2: HASHMAP - PARCEL TRACKING

def detect_duplicate_scans(scans):
    scan_map = {}
    duplicates = []

    for scan in scans:
        tracking_number = scan["tracking"].strip().upper()
        hub_code = scan["hub"].strip().upper()

        if not tracking_number or not hub_code:
            raise ValueError("Tracking number and hub cannot be empty.")

        key = (tracking_number, hub_code)

        if key in scan_map:
            duplicates.append({
                "tracking": tracking_number,
                "hub": hub_code,
                "first_scan": scan_map[key],
                "duplicate_scan": scan["scan_id"]
            })
        else:
            scan_map[key] = scan["scan_id"]

    return duplicates, scan_map


def task2():
    print("\n" + "=" * 65)
    print("TASK 2: HASHMAP - PARCEL TRACKING")
    print("=" * 65)

    scans = [
        {
            "scan_id": 1,
            "tracking": "TR1001",
            "hub": "COIMBATORE"
        },
        {
            "scan_id": 2,
            "tracking": "TR1002",
            "hub": "CHENNAI"
        },
        {
            "scan_id": 3,
            "tracking": "TR1001",
            "hub": "COIMBATORE"
        },
        {
            "scan_id": 4,
            "tracking": "TR1001",
            "hub": "CHENNAI"
        },
        {
            "scan_id": 5,
            "tracking": "TR1003",
            "hub": "MADURAI"
        },
        {
            "scan_id": 6,
            "tracking": "tr1002",
            "hub": "chennai"
        },
        {
            "scan_id": 7,
            "tracking": "TR1001",
            "hub": "COIMBATORE"
        }
    ]

    print("\nParcel Scan Records:")

    for scan in scans:
        print(scan)

    duplicates, scan_map = detect_duplicate_scans(scans)

    print("\nDuplicate Scans:")

    if duplicates:
        for duplicate in duplicates:
            print(
                "Tracking:", duplicate["tracking"],
                "| Hub:", duplicate["hub"],
                "| First Scan:", duplicate["first_scan"],
                "| Duplicate Scan:", duplicate["duplicate_scan"]
            )
    else:
        print("No duplicate scans found.")

    print("\nTracking Lookup:")

    search_key = ("TR1001", "COIMBATORE")

    if search_key in scan_map:
        print(
            "Parcel found.",
            "First scan ID:", scan_map[search_key]
        )
    else:
        print("Parcel not found.")

    print("\nEmpty Input Test:")

    empty_duplicates, empty_map = detect_duplicate_scans([])
    print("Duplicate Records:", empty_duplicates)
    print("HashMap:", empty_map)

    print("\nDifferent Hub Test:")

    different_hub_scans = [
        {
            "scan_id": 1,
            "tracking": "TR2001",
            "hub": "CHENNAI"
        },
        {
            "scan_id": 2,
            "tracking": "TR2001",
            "hub": "COIMBATORE"
        }
    ]

    result, _ = detect_duplicate_scans(different_hub_scans)
    print("Duplicates:", result)


# TASK 3: GRAPH - DELIVERY HUB NETWORK

class HubGraph:
    def __init__(self):
        self.graph = {}

    def add_hub(self, hub):
        if hub not in self.graph:
            self.graph[hub] = []

    def add_route(self, hub1, hub2):
        self.add_hub(hub1)
        self.add_hub(hub2)

        # Routes are treated as bidirectional
        if hub2 not in self.graph[hub1]:
            self.graph[hub1].append(hub2)

        if hub1 not in self.graph[hub2]:
            self.graph[hub2].append(hub1)

    def bfs_shortest_path(self, start, destination):
        if start not in self.graph:
            return None

        if destination not in self.graph:
            return None

        queue = deque([(start, [start])])
        visited = {start}

        while queue:
            current, path = queue.popleft()

            if current == destination:
                return path

            for neighbor in self.graph[current]:
                if neighbor not in visited:
                    visited.add(neighbor)
                    queue.append(
                        (neighbor, path + [neighbor])
                    )

        return None

    def dfs_reachable(self, start):
        if start not in self.graph:
            return []

        visited = set()
        result = []

        def dfs(hub):
            visited.add(hub)
            result.append(hub)

            for neighbor in self.graph[hub]:
                if neighbor not in visited:
                    dfs(neighbor)

        dfs(start)

        return result


def task3():
    print("\n" + "=" * 65)
    print("TASK 3: GRAPH - DELIVERY HUB NETWORK")
    print("=" * 65)

    graph = HubGraph()

    hubs = [
        "HUB01", "HUB02", "HUB03", "HUB04", "HUB05",
        "HUB06", "HUB07", "HUB08", "HUB09", "HUB10"
    ]

    for hub in hubs:
        graph.add_hub(hub)

    routes = [
        ("HUB01", "HUB02"),
        ("HUB01", "HUB03"),
        ("HUB02", "HUB04"),
        ("HUB02", "HUB05"),
        ("HUB03", "HUB06"),
        ("HUB03", "HUB07"),
        ("HUB04", "HUB08"),
        ("HUB05", "HUB09"),
        ("HUB06", "HUB10"),
        ("HUB07", "HUB10")
    ]

    for hub1, hub2 in routes:
        graph.add_route(hub1, hub2)

    print("\nAdjacency List:")

    for hub, neighbors in graph.graph.items():
        print(hub, "->", neighbors)

    print("\nBFS - Shortest Route:")

    start = "HUB01"
    destination = "HUB10"

    shortest_path = graph.bfs_shortest_path(
        start, destination
    )

    if shortest_path:
        print("Starting Hub:", start)
        print("Destination Hub:", destination)
        print("Route:", " -> ".join(shortest_path))
        print("Total Hops:", len(shortest_path) - 1)
    else:
        print("No route available.")

    print("\nDFS - Reachable Hubs:")

    central_depot = "HUB01"

    reachable = graph.dfs_reachable(central_depot)

    print("Central Depot:", central_depot)
    print("Reachable Hubs:", reachable)
    print("Total Reachable Hubs:", len(reachable))

    print("\nUnreachable Hub Test:")

    result = graph.bfs_shortest_path(
        "HUB01", "HUB99"
    )

    print("Route to HUB99:", result)


# TASK 4: SLIDING WINDOW - FOUR HOUR PARCEL ANALYSIS

def highest_average_window(parcel_counts, window_size):
    if not parcel_counts:
        raise ValueError("Parcel data cannot be empty.")

    if window_size <= 0 or window_size > len(parcel_counts):
        raise ValueError("Invalid window size.")

    current_sum = sum(parcel_counts[:window_size])

    maximum_sum = current_sum
    best_start = 0

    for index in range(window_size, len(parcel_counts)):
        current_sum += parcel_counts[index]
        current_sum -= parcel_counts[index - window_size]

        if current_sum > maximum_sum:
            maximum_sum = current_sum
            best_start = index - window_size + 1

    average = maximum_sum / window_size

    return best_start, maximum_sum, average


def task4():
    print("\n" + "=" * 65)
    print("TASK 4: SLIDING WINDOW - PARCEL DELIVERY ANALYSIS")
    print("=" * 65)

    hourly_parcels = [
        100, 120, 150, 200,
        300, 250, 180, 100,
        150, 170, 220, 280,
        350, 400, 450, 300,
        200, 180, 160, 140,
        120, 110, 100, 90
    ]

    window_size = 4

    print("\nHourly Parcel Counts:")
    print(hourly_parcels)

    print("\nWindow Size:", window_size, "Hours")

    start, total, average = highest_average_window(
        hourly_parcels,
        window_size
    )

    print("\nHighest Average Four-Hour Window:")

    print("Starting Hour:", start)
    print("Ending Hour:", start + window_size - 1)
    print("Total Parcels:", total)
    print("Average Parcels Per Hour:", round(average, 2))

    print(
        "\nParcel Counts in Selected Window:",
        hourly_parcels[start:start + window_size]
    )

    print("\nEmpty Input Test:")

    try:
        highest_average_window([], 4)
    except ValueError as error:
        print("Handled:", error)

    print("\nInvalid Window Test:")

    try:
        highest_average_window([100, 200], 4)
    except ValueError as error:
        print("Handled:", error)

# TASK 5: TWO POINTERS - PALINDROME ROUTE CHECKER

def is_palindrome_route(route_description):
    if not route_description.strip():
        return False

    hub_codes = re.split(
        r"\s*(?:->|[,;|/])\s*|\s+",
        route_description.strip()
    )

    hub_codes = [
        hub.strip().upper()
        for hub in hub_codes
        if hub.strip()
    ]

    if not hub_codes:
        return False

    left = 0
    right = len(hub_codes) - 1

    while left < right:
        if hub_codes[left] != hub_codes[right]:
            return False

        left += 1
        right -= 1

    return True


def task5():
    print("\n" + "=" * 65)
    print("TASK 5: TWO POINTERS - PALINDROME ROUTE CHECKER")
    print("=" * 65)

    route1 = "HUB01 -> HUB02 -> HUB03 -> HUB02 -> HUB01"

    route2 = "HUB01 -> HUB02 -> HUB03"

    route3 = "hub01 -> HUB02 -> hub01"

    print("\nRoute 1:")
    print(route1)

    if is_palindrome_route(route1):
        print("Result: Palindrome route.")
    else:
        print("Result: Not a palindrome route.")

    print("\nRoute 2:")
    print(route2)

    if is_palindrome_route(route2):
        print("Result: Palindrome route.")
    else:
        print("Result: Not a palindrome route.")

    print("\nRoute 3:")
    print(route3)

    if is_palindrome_route(route3):
        print("Result: Palindrome route.")
    else:
        print("Result: Not a palindrome route.")

    print("\nEmpty Route Test:")
    print("Result:", is_palindrome_route(""))

    print("\nSeparator Test:")

    separator_route = "HUB01, hub02, HUB01"
    print(separator_route)
    print("Result:", is_palindrome_route(separator_route))


def display_complexity_table():
    print("\n" + "=" * 90)
    print("COMPLEXITY AND DECISION TABLE")
    print("=" * 90)

    print(
        f"{'Task':<12}"
        f"{'Data Structure':<25}"
        f"{'Time Complexity':<20}"
        f"{'Reason'}"
    )

    print("-" * 90)

    rows = [
        (
            "Task 1",
            "Binary Search Tree",
            "O(log n) average",
            "Store and search hub codes"
        ),
        (
            "Task 2",
            "HashMap",
            "O(n) overall average",
            "Detect duplicate parcel scans"
        ),
        (
            "Task 3",
            "Graph BFS / DFS",
            "O(V + E)",
            "Routing and reachability"
        ),
        (
            "Task 4",
            "Sliding Window",
            "O(n)",
            "Find highest 4-hour average"
        ),
        (
            "Task 5",
            "Two Pointers",
            "O(n)",
            "Check palindrome route"
        )
    ]

    for row in rows:
        print(
            f"{row[0]:<12}"
            f"{row[1]:<25}"
            f"{row[2]:<20}"
            f"{row[3]}"
        )

def main():
    print("=" * 65)
    print("HEXAWARE DAY 2 - PYTHON ASSIGNMENT")
    print("SET 3: LOGISTICS NETWORK AND DELIVERY WINDOWS")
    print("=" * 65)

    task1()
    task2()
    task3()
    task4()
    task5()

    display_complexity_table()

    print("\n" + "=" * 65)
    print("ALL FIVE TASKS COMPLETED SUCCESSFULLY")
    print("=" * 65)


if __name__ == "__main__":
    main()
