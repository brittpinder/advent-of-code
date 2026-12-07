import Foundation

// -- Data Structures / Extensions

struct Point {
    let x: Int
    let y: Int

    static func - (lhs: Point, rhs: Point) -> Point {
        return Point(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }

    static func + (lhs: Point, rhs: Point) -> Point {
        return Point(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }

    static func == (lhs: Point, rhs: Point) -> Bool {
        return lhs.x == rhs.x && lhs.y == rhs.y
    }

    static func != (lhs: Point, rhs: Point) -> Bool {
        return lhs.x != rhs.x || lhs.y != rhs.y
    }
}

extension Array where Element == [Int] {
    // Converts rows to columns
    func transposed() -> [[Int]] {
        guard let numColumns = first?.count else { return [] }

        return (0..<numColumns).map { column in
            self.map { row in
                row[column]
            }
        }
    }

    func flippedHorizontally() -> [[Int]] {
        map { $0.reversed() }
    }

    func rotatedClockwise() -> [[Int]] {
        transposed().flippedHorizontally()
    }

    func location(of value: Int) -> Point? {
        for y in 0..<count {
            for x in 0..<self[y].count {
                if self[y][x] == value {
                    return Point(x: x, y: y)
                }
            }
        }
        return nil
    }
}

// -- Parse connections

let instructions = try! String(contentsOfFile: "input", encoding: .utf8)
    .split(separator: "\n")

let connections: [Int : Set<Int>] = {
    func addConnection(id: Int, values: [Int], to dict: inout [Int : Set<Int>] ) {
        var set = dict[id] ?? Set<Int>()
        set = set.union(values)
        dict[id] = set
    }

    var dict = [Int : Set<Int>]()

    for i in instructions {
        let parts = i.split(separator: "-")
        guard parts.count == 2, let id = Int(parts[0]) else {
            assertionFailure("Failed to parse instruction: \(i)")
        }

        let nums = parts[1].split(separator: ",").compactMap { Int($0) }

        addConnection(id: id, values: nums, to: &dict)

        for num in nums {
            addConnection(id: num, values: [id], to: &dict)
        }
    }

    return dict
}()

// -- Build top row of grid

var grid = [[Int]]()

guard let firstCorner = connections.first(where: { $0.value.count == 2 })?.key else {
    assertionFailure("Failed to find a corner!")
}

guard let nextToCorner = connections[firstCorner]?.first else {
    assertionFailure("Failed to find connection to corner!")
}

var row = [firstCorner, nextToCorner]
var current = nextToCorner

while let candidates = connections[current], candidates.count == 3 {
    guard let next = candidates.first(where: {
        row[row.count - 2] != $0 && (connections[$0]?.count == 3 || connections[$0]?.count == 2)
    }) else {
        assertionFailure("Failed to find valid connection!")
    }

    row.append(next)
    current = next
}

grid.append(row)

// -- Build rest of the grid

let rowLength = row.count

for rowIndex in 1..<rowLength {
    let firstInPreviousRow = grid[rowIndex - 1][0]

    guard let firstInNewRow = connections[firstInPreviousRow]?.first(where: {
        !grid[rowIndex - 1].contains($0) &&
        !grid[max(0, rowIndex - 2)].contains($0)
    }) else {
        assertionFailure("Failed to find first element in new row!")
    }

    var row = [firstInNewRow]
    var current = firstInNewRow

    for columnIndex in 1..<rowLength {
        guard let candidates = connections[current], let next = candidates.first(where: {
            !row.contains($0) &&
            !grid[rowIndex - 1].contains($0) &&
            connections[$0]?.contains(grid[rowIndex - 1][columnIndex]) ?? false
        }) else {
            assertionFailure("Failed to find next connection!")
        }
        row.append(next)
        current = next
    }

    grid.append(row)
}

// Calculate answers

let answer1 = grid[rowLength / 2][rowLength / 2]
print(answer1)
assert(answer1 == 770, "Wrong answer! Expected 770")

let point1 = Point(x: 47, y: 30)
let point2 = Point(x: 29, y: 59)
let point3 = Point(x: 56, y: 35)

let targetVectorA = point2 - point1
let targetVectorB = point3 - point1

var location1 = grid.location(of: 1)!
var location2 = grid.location(of: 2)!
var location3 = grid.location(of: 3)!

var currentVectorA = location2 - location1
var currentVectorB = location3 - location1

var count = 0

while currentVectorA != targetVectorA || currentVectorB != targetVectorB {
    grid = grid.rotatedClockwise()
    if count == 4 {
        grid = grid.flippedHorizontally()
    }
    count += 1

    location1 = grid.location(of: 1)!
    location2 = grid.location(of: 2)!
    location3 = grid.location(of: 3)!

    currentVectorA = location2 - location1
    currentVectorB = location3 - location1
}

let location2026 = grid.location(of: 2026)!
let vectorC = location2026 - location1
let answer2 = point1 + vectorC

print(answer2)
assert(answer2 == Point(x: 45, y: 53), "Wrong answer! Expected (45, 53)")
