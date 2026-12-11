import Foundation

struct Tile: OptionSet {
    let rawValue: Int

    static let up    = Tile(rawValue: 1 << 0)
    static let down  = Tile(rawValue: 1 << 1)
    static let left  = Tile(rawValue: 1 << 2)
    static let right = Tile(rawValue: 1 << 3)

    static let obstruction: Tile = []
    static let vertical: Tile    = [Tile.up, Tile.down]
    static let horizontal: Tile  = [Tile.left, Tile.right]
    static let cornerL: Tile     = [Tile.up, Tile.right]
    static let cornerJ: Tile     = [Tile.up, Tile.left]
    static let cornerF: Tile     = [Tile.down, Tile.right]
    static let corner7: Tile     = [Tile.down, Tile.left]

    static let all: Tile        = [Tile.up, Tile.down, Tile.left, Tile.right]

    var connectsDown: Bool {
        self.contains(.down)
    }

    var connectsUp: Bool {
        self.contains(.up)
    }

    var connectsLeft: Bool {
        self.contains(.left)
    }

    var connectsRight: Bool {
        self.contains(.right)
    }

    var blocksDown: Bool {
        !self.contains(.down)
    }

    var blocksUp: Bool {
        !self.contains(.up)
    }

    var blocksLeft: Bool {
        !self.contains(.left)
    }

    var blocksRight: Bool {
        !self.contains(.right)
    }

    var microseconds: Int {
        switch self {
        case .vertical: 2
        case .horizontal: 3
        case .cornerF: 5
        case .corner7: 7
        case .cornerL: 11
        case .cornerJ: 13
        default:
            0
        }
    }

    var printFriendly: String {
        switch self {
        case .obstruction: return "█"
        case .vertical: return "│"
        case .horizontal: return "─"
        case .cornerF: return "┌"
        case .corner7: return "┐"
        case .cornerL: return "└"
        case .cornerJ: return "┘"
        default: return "."
        }
    }

    static func createFrom(char: Character) -> Tile? {
        switch char {
        case "#": return .obstruction
        case "|": return .vertical
        case "-": return .horizontal
        case "F": return .cornerF
        case "7": return .corner7
        case "L": return .cornerL
        case "J": return .cornerJ
        case ".": return nil

        default:
            return nil
        }
    }

    static func createFrom(connections: Tile) -> Tile? {
        switch connections {
        case .vertical, .horizontal, .corner7, .cornerL, .cornerF, .cornerJ:
            return connections
        default:
            return nil
        }
    }

    static func createFrom(blocks: Tile) -> Tile? {
        switch blocks {
        case .vertical, .horizontal, .corner7, .cornerL, .cornerF, .cornerJ:
            return Tile.all.subtracting(blocks)
        default:
            return nil
        }
    }
}

func countUnknowns(in grid: [[Tile?]]) -> Int {
    return grid.joined().count(where: { $0 == nil })
}

func printGrid(_ grid: [[Tile?]]) {
    for line in grid {
        print(line.map { $0?.printFriendly ?? "." }.joined())
    }
}

func getPrintTime(of grid: [[Tile?]]) -> Int {
    var total = 0

    for y in 0..<grid.count {
        for x in 0..<grid[y].count {
            let factor = (y + 1 + (1000 * x))
            total += (grid[y][x]?.microseconds ?? 0) * factor
        }
    }

    return total
}

func fillGrid(_ grid: inout [[Tile?]]) {
    for y in 0..<grid.count {
        for x in 0..<grid[0].count {
            if grid[y][x] != nil {
                continue
            }
            var connections = Tile()

            // check tile above
            if y > 0, let above = grid[y - 1][x], above.connectsDown {
                connections.insert(.up)
            }

            // check tile below
            if y < grid.count - 1, let below = grid[y + 1][x], below.connectsUp {
                connections.insert(.down)
            }

            // check tile to the left
            if x > 0, let left = grid[y][x - 1], left.connectsRight {
                connections.insert(.left)
            }

            // check tile to the right
            if x < grid[y].count - 1, let right = grid[y][x + 1], right.connectsLeft {
                connections.insert(.right)
            }

            if let tile = Tile.createFrom(connections: connections) {
                grid[y][x] = tile
                continue
            }

            var blocks = Tile()

            // check tile above
            if y == 0 {
                blocks.insert(.up)
            } else if let above = grid[y - 1][x], above.blocksDown {
                blocks.insert(.up)
            }

            // check tile below
            if y == grid.count - 1 {
                blocks.insert(.down)
            } else if let below = grid[y + 1][x], below.blocksUp {
                blocks.insert(.down)
            }

            // check tile to the left
            if x == 0 {
                blocks.insert(.left)
            } else if let left = grid[y][x - 1], left.blocksRight {
                blocks.insert(.left)
            }

            // check tile to the right
            if x == grid[y].count - 1 {
                blocks.insert(.right)
            } else if let right = grid[y][x + 1], right.blocksLeft {
                blocks.insert(.right)
            }

            if let tile = Tile.createFrom(blocks: blocks) {
                grid[y][x] = tile
            }
        }
    }
}

var grid: [[Tile?]] = try! String(contentsOfFile: "input", encoding: .utf8)
    .split(separator: "\n")
    .map { line in
        line.map { char in
            return Tile.createFrom(char: char)
        }
    }

var unknownCount = countUnknowns(in: grid)
fillGrid(&grid)

while countUnknowns(in: grid) < unknownCount {
    unknownCount = countUnknowns(in: grid)
    fillGrid(&grid)
}

let answer1 = getPrintTime(of: grid)

print(answer1)
assert(answer1 == 7947347634, "Wrong answer! Expected 7947347634")
