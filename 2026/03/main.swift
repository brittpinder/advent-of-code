import Foundation

// -- Data structures

struct Point {
    var x: Int
    var y: Int
}

struct Vector {
    var x: Int
    var y: Int

    func rotate90() -> Vector {
        return .init(x: -y, y: x)
    }
}

func translate(x: Int, y: Int, vector: Vector) -> Point {
    return .init(x: x + vector.x, y: y + vector.y)
}

func translate(_ point: Point, vector: Vector) -> Point {
    return translate(x: point.x, y: point.y, vector: vector)
}

// -- Data parsing

let content = try! String(contentsOfFile: "input", encoding: .utf8)

let forest = content.split(separator: "\n")
                    .map { $0.split(separator: "")}

// -- Helper functions

func treeExistsAt(x: Int, y: Int) -> Bool {
    guard x >= 0, x < forest.count, y >= 0, y < forest[0].count else {
        return false
    }

    return forest[y][x] == "#"
}

func treeExistsAt(_ point: Point) -> Bool {
    return treeExistsAt(x: point.x, y: point.y)
}

func squareExistsAt(x: Int, y: Int, vector: Vector) -> Bool {
    var nextCorner = Point(x: x, y: y)
    var nextVector = vector

    for _ in 1...4 {
        if !treeExistsAt(nextCorner) {
            return false
        }
        nextCorner = translate(x: nextCorner.x, y: nextCorner.y, vector: nextVector)
        nextVector = nextVector.rotate90()
    }

    return true
}

func getVectorsToNextTrees(x: Int, y: Int, includeRotated: Bool) -> [Vector] {
    guard x >= 0, x < forest.count, y >= 0, y < forest[0].count else {
        assertionFailure("Coordinates (\(x), \(y)) are out of bounds!")
    }

    var vectors = [Vector]()

    if includeRotated {
        for i in y..<forest.count {
            for j in (x+1)..<forest[y].count {
                if treeExistsAt(x: j, y: i) {
                    vectors.append(.init(x: j - x, y: i - y))
                }
            }
        }
    } else {
        for i in (x+1)..<forest.count {
            if treeExistsAt(x: i, y: y) {
                vectors.append(.init(x: i - x, y: 0))
            }
        }
    }

    return vectors
}

func countSquares(includeRotated: Bool) -> Int {
    var totalSquares = 0

    for y in 0..<forest.count {
        for x in 0..<forest[y].count {
            if treeExistsAt(x: x, y: y) {
                for vector in getVectorsToNextTrees(x: x, y: y, includeRotated: includeRotated) {
                    if squareExistsAt(x: x, y: y, vector: vector) {
                        totalSquares += 1
                    }
                }
            }
        }
    }

    return totalSquares
}

// -- Answers

let answer1 = countSquares(includeRotated: false)
print(answer1)
assert(answer1 == 347, "Wrong answer! Expected 347")

let answer2 = countSquares(includeRotated: true)
print(answer2)
assert(answer2 == 1579, "Wrong answer! Expected 1579")
