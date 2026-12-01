import Foundation

func getNumberFromString1(_ string: String) -> Int {
    let chars = Array(string)

    guard let firstNum = chars.first(where: {$0.isNumber}) else {
        assertionFailure("No number found in string: \(string)")
    }
    guard let lastNum = chars.last(where: {$0.isNumber}) else {
        assertionFailure("No number found in string: \(string)")
    }
    guard let combinedNum = Int(String(firstNum) + String(lastNum)) else {
        assertionFailure("Failed to combine numbers!")
    }
    return combinedNum
}

func getNumberFromString2(_ string: String) -> Int {
    let numberDict = ["one": "1",
                      "two": "2",
                      "three": "3",
                      "four": "4",
                      "five": "5",
                      "six": "6",
                      "seven": "7",
                      "eight": "8",
                      "nine": "9",
                      "1": "1",
                      "2":"2",
                      "3":"3",
                      "4":"4",
                      "5":"5",
                      "6":"6",
                      "7":"7",
                      "8":"8",
                      "9":"9"]

    let sortedIndeces: [(key: String.Index, value: String)] = {
        var dict: [String.Index : String] = [:]

        for (word, number) in numberDict {
            if let firstIndex = string.range(of: word)?.lowerBound {
                dict[firstIndex] = number
            }
            if let lastIndex = string.range(of: word, options: .backwards)?.lowerBound {
                dict[lastIndex] = number
            }
        }

        return dict.sorted {
            $0.key < $1.key
        }
    }()

    guard let firstNum = sortedIndeces.first?.value else {
        assertionFailure("sortedDict is empty!")
    }
    guard let lastNum = sortedIndeces.last?.value else {
        assertionFailure("sortedDict is empty!")
    }
    guard let combinedNum = Int(String(firstNum) + String(lastNum)) else {
        assertionFailure("Failed to combine numbers!")
    }

    return combinedNum
}

let contents = try! String(contentsOfFile: "input", encoding: .utf8)

let rows = contents.split(separator: "\n")
                   .map{String($0)}

let answer1 = rows.map{getNumberFromString1($0)}
                  .reduce(0, +)
print(answer1)
assert(answer1 == 54390, "Wrong answer! Expected 54390")

let answer2 = rows.map{getNumberFromString2($0)}
                  .reduce(0, +)
print(answer2)
assert(answer2 == 54277, "Wrong answer! Expected 54277")
