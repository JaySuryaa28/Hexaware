
# ============================================================
# HEXAWARE DAY 2 - QUESTION 2
# INSURANCE CLAIMS PROCESSING
# ============================================================

from collections import deque


# TASK 1: BINARY SEARCH TREE FOR CLAIM IDS

class Node:
    def __init__(self, claim_id):
        self.claim_id = claim_id
        self.left = None
        self.right = None


class BinarySearchTree:
    def __init__(self):
        self.root = None

    def insert(self, claim_id):
        if self.root is None:
            self.root = Node(claim_id)
            return

        current = self.root

        while True:
            if claim_id < current.claim_id:
                if current.left is None:
                    current.left = Node(claim_id)
                    return
                current = current.left

            elif claim_id > current.claim_id:
                if current.right is None:
                    current.right = Node(claim_id)
                    return
                current = current.right

            else:
                return

    def search(self, claim_id):
        current = self.root

        while current is not None:
            if claim_id == current.claim_id:
                return True

            elif claim_id < current.claim_id:
                current = current.left

            else:
                current = current.right

        return False

    def inorder(self, node):
        if node:
            self.inorder(node.left)
            print(node.claim_id, end=" ")
            self.inorder(node.right)

    def preorder(self, node):
        if node:
            print(node.claim_id, end=" ")
            self.preorder(node.left)
            self.preorder(node.right)

    def postorder(self, node):
        if node:
            self.postorder(node.left)
            self.postorder(node.right)
            print(node.claim_id, end=" ")


def task1():
    print("\n" + "=" * 65)
    print("TASK 1: BINARY SEARCH TREE - CLAIM MANAGEMENT")
    print("=" * 65)

    claim_ids = [105, 103, 108, 101, 104, 107, 110]

    bst = BinarySearchTree()

    for claim_id in claim_ids:
        bst.insert(claim_id)

    print("\nClaim IDs:", claim_ids)

    print("\nInorder Traversal:")
    bst.inorder(bst.root)

    print("\n\nPreorder Traversal:")
    bst.preorder(bst.root)

    print("\n\nPostorder Traversal:")
    bst.postorder(bst.root)

    search_id = 104

    print("\n\nSearching Claim ID:", search_id)

    if bst.search(search_id):
        print("Claim ID found.")
    else:
        print("Claim ID not found.")

    print("\nSearching for Claim ID: 999")

    if bst.search(999):
        print("Claim ID found.")
    else:
        print("Claim ID not found.")

    print("\nEmpty BST Test:")

    empty_bst = BinarySearchTree()

    if empty_bst.search(100):
        print("Claim found.")
    else:
        print("Empty BST: Claim not found.")

    print("\nDuplicate Claim ID Test:")

    bst.insert(105)
    print("Duplicate insertion ignored.")
    print("Search for 105:", bst.search(105))

# TASK 2: HASHING FOR DUPLICATE CLAIM DETECTION

def normalize_policy(policy_number):
    return "".join(policy_number.split()).upper()


def detect_duplicate_claims(claims):
    seen_claims = {}
    duplicate_claims = []

    for claim in claims:
        policy = normalize_policy(claim["policy"])
        incident_date = claim["date"]

        key = (policy, incident_date)

        if key in seen_claims:
            duplicate_claims.append({
                "claim_id": claim["claim_id"],
                "original_claim_id": seen_claims[key],
                "policy": policy,
                "date": incident_date
            })
        else:
            seen_claims[key] = claim["claim_id"]

    return duplicate_claims


def task2():
    print("\n" + "=" * 65)
    print("TASK 2: HASHING - DUPLICATE CLAIM DETECTION")
    print("=" * 65)

    claims = [
        {
            "claim_id": 1001,
            "policy": "POL 1001",
            "date": "2026-12-10"
        },
        {
            "claim_id": 1002,
            "policy": "pol1001",
            "date": "2026-12-10"
        },
        {
            "claim_id": 1003,
            "policy": "POL 2002",
            "date": "2026-12-11"
        },
        {
            "claim_id": 1004,
            "policy": "pol 2002",
            "date": "2026-12-11"
        },
        {
            "claim_id": 1005,
            "policy": "POL 3003",
            "date": "2026-12-12"
        },
        {
            "claim_id": 1006,
            "policy": "POL 1001",
            "date": "2026-12-15"
        }
    ]

    print("\nOriginal Claim Records:")

    for claim in claims:
        print(claim)

    duplicates = detect_duplicate_claims(claims)

    print("\nDuplicate Claims:")

    if duplicates:
        for duplicate in duplicates:
            print(
                "Claim ID:", duplicate["claim_id"],
                "| Original Claim ID:",
                duplicate["original_claim_id"],
                "| Policy:", duplicate["policy"],
                "| Date:", duplicate["date"]
            )
    else:
        print("No duplicate claims found.")

    print("\nEmpty Input Test:")

    empty_result = detect_duplicate_claims([])
    print("Result:", empty_result)

    print("\nNo Duplicate Test:")

    unique_claims = [
        {
            "claim_id": 2001,
            "policy": "POL 5001",
            "date": "2026-12-10"
        },
        {
            "claim_id": 2002,
            "policy": "POL 5002",
            "date": "2026-12-11"
        }
    ]

    print("Result:", detect_duplicate_claims(unique_claims))

    print("\nHash Collision Handling:")
    print(
        "Python dictionaries use hashing and key equality "
        "to resolve hash collisions internally."
    )


# TASK 3: GRAPH - CLAIM APPROVAL PROCESS


class ClaimGraph:
    def __init__(self):
        self.graph = {}

    def add_stage(self, stage):
        if stage not in self.graph:
            self.graph[stage] = []

    def add_connection(self, source, destination):
        self.add_stage(source)
        self.add_stage(destination)

        if destination not in self.graph[source]:
            self.graph[source].append(destination)

    def shortest_path(self, start, destination):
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

    def has_cycle(self):
        visited = set()
        active = set()

        def dfs(stage):
            visited.add(stage)
            active.add(stage)

            for neighbor in self.graph[stage]:
                if neighbor not in visited:
                    if dfs(neighbor):
                        return True

                elif neighbor in active:
                    return True

            active.remove(stage)
            return False

        for stage in self.graph:
            if stage not in visited:
                if dfs(stage):
                    return True

        return False


def task3():
    print("\n" + "=" * 65)
    print("TASK 3: GRAPH - CLAIM APPROVAL PROCESS")
    print("=" * 65)

    graph = ClaimGraph()

    graph.add_connection("Registration", "Assessment")
    graph.add_connection("Assessment", "Surveyor")
    graph.add_connection("Surveyor", "Settlement")

    # Additional approval route
    graph.add_connection("Assessment", "Settlement")

    print("\nClaim Approval Graph:")

    for stage, connections in graph.graph.items():
        print(stage, "->", connections)

    print("\nShortest Path Using BFS:")

    start = "Registration"
    destination = "Settlement"

    path = graph.shortest_path(start, destination)

    if path:
        print(" -> ".join(path))
        print("Number of hops:", len(path) - 1)
    else:
        print("No path available.")

    print("\nCycle Detection Using DFS:")

    if graph.has_cycle():
        print("Circular approval process detected.")
    else:
        print("No circular approval process found.")

    # Test circular dependency
    circular_graph = ClaimGraph()

    circular_graph.add_connection("Registration", "Assessment")
    circular_graph.add_connection("Assessment", "Surveyor")
    circular_graph.add_connection("Surveyor", "Registration")

    print("\nCircular Dependency Test:")

    if circular_graph.has_cycle():
        print("Cycle detected in test graph.")
    else:
        print("No cycle detected.")

    print("\nUnreachable Stage Test:")

    result = graph.shortest_path(
        "Registration", "Rejected"
    )

    print("Shortest path to Rejected:", result)


# TASK 4: SLIDING WINDOW - CLAIM SPIKE ANALYSIS

def longest_claim_run(claim_counts, threshold):
    if not claim_counts:
        return 0, -1, -1

    left = 0
    maximum_length = 0
    best_start = -1
    best_end = -1

    for right in range(len(claim_counts)):

        if claim_counts[right] <= threshold:
            left = right + 1

        current_length = right - left + 1

        if current_length > maximum_length:
            maximum_length = current_length
            best_start = left
            best_end = right

    return maximum_length, best_start, best_end


def task4():
    print("\n" + "=" * 65)
    print("TASK 4: SLIDING WINDOW - CLAIM SPIKE ANALYSIS")
    print("=" * 65)

    daily_claims = [
        80, 120, 130, 150, 90,
        110, 115, 125, 95, 140,
        160, 170, 85, 90, 105
    ]

    threshold = 100

    print("\nDaily Claim Counts:")
    print(daily_claims)

    print("\nThreshold:", threshold)

    length, start, end = longest_claim_run(
        daily_claims,
        threshold
    )

    print("\nLongest Consecutive Run:")

    print("Number of Days:", length)

    if length > 0:
        print("Starting Day:", start + 1)
        print("Ending Day:", end + 1)

        print(
            "Claim Counts:",
            daily_claims[start:end + 1]
        )
    else:
        print("No consecutive days exceeded 100 claims.")

    print("\nEmpty Input Test:")

    print("Result:", longest_claim_run([], 100))

    print("\nNo Claims Exceeding Threshold Test:")

    print("Result:", longest_claim_run([20, 50, 80], 100))


# TASK 5: TWO POINTERS - MERGE SORTED CLAIM LISTS

def merge_claim_lists(list1, list2):
    i = 0
    j = 0

    merged = []

    while i < len(list1) and j < len(list2):

        if list1[i] <= list2[j]:
            merged.append(list1[i])
            i += 1

        else:
            merged.append(list2[j])
            j += 1

    while i < len(list1):
        merged.append(list1[i])
        i += 1

    while j < len(list2):
        merged.append(list2[j])
        j += 1

    return merged


def task5():
    print("\n" + "=" * 65)
    print("TASK 5: TWO POINTERS - MERGE CLAIM LISTS")
    print("=" * 65)

    office1 = [101, 105, 110, 115]
    office2 = [102, 104, 108, 120]

    print("\nRegional Office 1:")
    print(office1)

    print("\nRegional Office 2:")
    print(office2)

    merged = merge_claim_lists(office1, office2)

    print("\nMerged Sorted Claim List:")
    print(merged)

    print("\nEmpty List Test:")

    print(merge_claim_lists([], [101, 102, 103]))

    print("\nDuplicate Values Test:")

    print(
        merge_claim_lists(
            [101, 102, 102, 105],
            [102, 103, 105, 105]
        )
    )

    print("\nBoth Empty Lists Test:")
    print(merge_claim_lists([], []))



def display_complexity_table():
    print("\n" + "=" * 85)
    print("COMPLEXITY AND DECISION TABLE")
    print("=" * 85)

    print(
        f"{'Task':<12}"
        f"{'Data Structure':<23}"
        f"{'Time Complexity':<20}"
        f"{'Reason'}"
    )

    print("-" * 85)

    rows = [
        (
            "Task 1",
            "Binary Search Tree",
            "O(log n) average",
            "Search claim IDs"
        ),
        (
            "Task 2",
            "Hash Map",
            "O(n) overall",
            "Detect duplicate claims"
        ),
        (
            "Task 3",
            "Graph BFS / DFS",
            "O(V + E)",
            "Shortest path and cycles"
        ),
        (
            "Task 4",
            "Sliding Window",
            "O(n)",
            "Longest consecutive run"
        ),
        (
            "Task 5",
            "Two Pointers",
            "O(n + m)",
            "Merge sorted lists"
        )
    ]

    for row in rows:
        print(
            f"{row[0]:<12}"
            f"{row[1]:<23}"
            f"{row[2]:<20}"
            f"{row[3]}"
        )



def main():
    print("=" * 65)
    print("HEXAWARE DAY 2 - PYTHON ASSIGNMENT")
    print("QUESTION 2: INSURANCE CLAIMS PROCESSING")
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
