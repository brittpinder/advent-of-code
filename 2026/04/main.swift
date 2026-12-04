import Foundation

func validateCodeLength(_ length: Int, barcode: [Character]) -> Bool {
    for i in 0..<length {
        var colour: Character = "?"

        for index in stride(from: i, to: barcode.count, by: length) {
            let letter = barcode[index]

            if letter == "?" {
                continue
            }
            if colour == "?" {
                colour = letter
            } else if letter != colour {
                return false
            }
        }
    }

    return true
}

func findShortestInstruction(_ barcode: [Character]) -> Int {
    var shortest = max(1, Set(barcode.filter {$0.isLetter}).count)

    while !validateCodeLength(shortest, barcode: barcode) {
        if shortest > barcode.count {
            assertionFailure("shortest instruction length shouldn't be longer than the barcode!")
        }
        shortest += 1
    }

    return shortest
}

let contents = try! String(contentsOfFile: "input", encoding: .utf8)

let barcodes: [[Character]] = contents.split(separator: "\n").map { Array($0) }

var answer1 = barcodes.map { findShortestInstruction($0) }.reduce(0, +)

print(answer1)
assert(answer1 == 8144, "Wrong answer! Expected 8144")

let giantBarcode: [Character] = contents.replacingOccurrences(of: "\n", with: "").split(separator: "").flatMap { Array($0) }

let answer2 = findShortestInstruction(giantBarcode)
print(answer2)
assert(answer2 == 1932, "Wrong answer! Expected 1932")
