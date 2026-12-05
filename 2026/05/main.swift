import Foundation

enum Operation {
    case append(Int)
    case multiply(Int)
    case divide(Int)
    case replace(a: Substring, b: Substring)
    case oct
    case bksp

    init? (_ operation: String) {
        if operation == "oct" {
            self = .oct
            return
        } else if operation == "bksp" {
            self = .bksp
            return
        } else if let value = Int(operation) {
            self = .append(value)
            return
        } else if operation.starts(with: "*"), let value = Int(operation.dropFirst()) {
            self = .multiply(value)
            return
        } else if operation.starts(with: "/"), let value = Int(operation.dropFirst()) {
            self = .divide(value)
            return
        } else if operation.contains("->") {
            let values = operation.split(separator: "->")
            if values.count == 2 {
                self = .replace(a: values[0], b: values[1])
                return
            }
        }

        assertionFailure("Failed to create operation from \(operation)")
        return nil
    }

    func apply(to input: Int) -> Int {
        switch self {
        case .append(let value):
            return input * 10 + value
        case .multiply(let value):
            return input * value
        case .divide(let value):
            return input / value
        case .replace(let a, let b):
            guard let result = Int(String(input).replacingOccurrences(of: a, with: b)) else {
                assertionFailure("Failed to apply 'replace' operation")
            }
            return result
        case .oct:
            guard let result = Int(String(input, radix: 8)) else {
                assertionFailure("Failed to apply 'oct' operation!")
            }
            return result
        case .bksp:
            return input / 10
        }
    }
}

func applyOperations(_ operations: [Operation], to input: [Int]) -> [Int] {
    var results = Set<Int>()

    for value in input {
        for operation in operations {
            results.insert(operation.apply(to: value))
        }
    }

    return Array(results)
}

let allOperations = try! String(contentsOfFile: "input", encoding: .utf8)
    .split(separator: " ")
    .map { $0.replacingOccurrences(of: "[", with: "").replacingOccurrences(of: "]", with: "") }
    .compactMap { Operation($0) }

let answer1 = {
    var foundNumbers = [Int: Bool]()
    var results = [0]

    for _ in 1...3 {
        results = applyOperations(allOperations, to: results)

        for result in results {
            foundNumbers[result] = true
        }
    }

    return foundNumbers.keys.reduce(0, +)
}()

print(answer1)
assert(answer1 == 18787, "Wrong answer!, Expected 18787")

let answer2 = {
    var foundNumbers = [Int: Bool]()
    var results = [0]

    while !results.isEmpty {
        let value = results.removeFirst()

        for operation in allOperations {
            let result = operation.apply(to: value)

            if foundNumbers[result] != nil || result > 9999 {
                continue
            }

            foundNumbers[result] = true
            results.append(result)
        }
    }

    return foundNumbers.keys.reduce(0, +)
}()

print(answer2)
assert(answer2 == 41068008, "Wrong answer! Expected 41068008")
