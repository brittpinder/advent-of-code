import Foundation

enum Condition {
    case lessThan(Int)
    case greaterThan(Int)

    init?(_ input: Array<Substring>) {
        guard input.count == 2, let value = Int(input[1]) else {
            return nil
        }

        if input[0] == "<" {
            self = .lessThan(value)
        } else if input[0] == ">" {
            self = .greaterThan(value)
        } else {
            return nil
        }
    }

    func check(_ acc: Int) -> Bool {
        switch self {
        case .lessThan(let value):
            return acc < value
        case .greaterThan(let value):
            return acc > value
        }
    }
}

enum Operation {
    case add(Int)
    case subtract(Int)

    init?(_ input: Array<Substring>) {
        guard input.count == 3 else {
            return nil
        }

        if input[1] == "+" {
            guard let value = Int(input[2]) else {
                return nil
            }
            self = .add(value)
        } else if input[1] == "-" {
            guard let value = Int(input[0]) else {
                return nil
            }
            self = .subtract(value)
        } else {
            return nil
        }
    }

    func execute(_ acc: Int) -> Int {
        switch self {
        case .add(let value):
            return acc + value
        case .subtract(let value):
            return value - acc
        }
    }
}

struct Instruction {
    let operation: Operation
    let condition: Condition?

    init?(_ input: Array<Substring>) {
        if input.count == 5 {
            guard let operation = Operation(Array(input[2...4])) else {
                return nil
            }
            self.operation = operation
            self.condition = nil
        } else if input.count == 9 {
            guard let operation = Operation(Array(input[2...4])), let condition = Condition(Array(input[7...8])) else {
                return nil
            }
            self.operation = operation
            self.condition = condition
        } else {
            return nil
        }
    }

    func execute(_ acc: Int) -> Int {
        if let condition, !condition.check(acc) {
            return acc
        }

        return operation.execute(acc)
    }
}

let instructions = try! String(contentsOfFile: "input", encoding: .utf8)
    .split(separator: "\n")
    .map {
        $0.split(separator: " ")
    }.compactMap {
        Instruction($0)
    }

var acc = 2026

for i in instructions {
    acc = i.execute(acc)
}

let answer1 = acc

print(answer1)
assert(answer1 == 309390566, "Wrong answer! Expected 309390566")
