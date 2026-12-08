import Foundation

enum Instruction {
    case defined(x: Int, y: Int)
    case between(a: String, b: String)
    case relative(x: Int, y: Int, from: String)

    init?(_ input: [String]) {
        guard input.count >= 4, input.count <= 6 else {
            assertionFailure("Invalid input: \(input)")
        }

        if input.contains("at") {
            guard let coordinates = input.last?.split(separator: ",").compactMap({Int($0)}), coordinates.count == 2 else {
                assertionFailure("Failed to parse coordinates!")
            }
            self = .defined(x: coordinates[0], y: coordinates[1])
        } else if input.contains("between") {
            self = .between(a: String(input[input.count - 3]), b: String(input.last!))
        } else if input.contains("from") {
            let vector = input[2].split(separator: ",").compactMap({Int($0)})
            assert(vector.count == 2, "Vector should have exactly two parts!")
            self = .relative(x: vector[0], y: vector[1], from: String(input.last!))
        } else {
            return nil
        }
    }
}

let instructions = try String(contentsOfFile: "input", encoding: .utf8)
    .split(separator: "\n")
    .map {
        $0.split(separator: " ").map {
            String($0)
        }
    }
    .reduce(into: [String: Instruction]()) {
        $0[$1[0]] = Instruction($1)
    }

func calculate(_ instruction: Instruction) -> (x: Int, y: Int) {
    switch instruction {
    case .defined(let x, let y):
        return (x, y)
    case .between(let a, let b):
        guard let instructionA = instructions[a], let instructionB = instructions[b] else {
            assertionFailure("Failed to lookup instructions!")
        }
        let valueA = calculate(instructionA)
        let valueB = calculate(instructionB)
        return ((valueA.x + valueB.x) / 2, (valueA.y + valueB.y) / 2)
    case .relative(let x, let y, let from):
        guard let instructionFrom = instructions[from] else {
            assertionFailure("Failed to lookup instruction!")
        }
        let valueFrom = calculate(instructionFrom)
        return (x + valueFrom.x, y + valueFrom.y)
    }
}

let answer1 = calculate(instructions["SHOVEL"]!)

print(answer1)
assert(answer1 == (x: 13156, y: 13841), "Wrong answer! Expected (x: 13156, y: 13841)")
