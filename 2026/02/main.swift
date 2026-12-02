import Foundation

let program = try! String(contentsOfFile: "input", encoding: .utf8)

let ref: [Character: [Character: Int]] = ["r": ["r": 6, "o": 1, "y": 2, "g": 3, "b": 4, "v": 5],
                                          "o": ["r": 5, "o": 6, "y": 1, "g": 2, "b": 3, "v": 4],
                                          "y": ["r": 4, "o": 5, "y": 6, "g": 1, "b": 2, "v": 3],
                                          "g": ["r": 3, "o": 4, "y": 5, "g": 6, "b": 1, "v": 2],
                                          "b": ["r": 2, "o": 3, "y": 4, "g": 5, "b": 6, "v": 1],
                                          "v": ["r": 1, "o": 2, "y": 3, "g": 4, "b": 5, "v": 6]]

func executeProgram(_ program: String) -> Int {
    var total = 0
    var currentLetter: Character = "r"

    for nextLetter in program {
        guard let distance = ref[currentLetter]?[nextLetter] else {
            assertionFailure("Lookup failed for current letter: \(currentLetter) and next letter: \(nextLetter)")
        }

        total += distance
        currentLetter = nextLetter
    }
    return total
}

let answer1 = executeProgram(program)

print(answer1)
assert(answer1 == 3505, "Wrong answer! Expected 3505")

let rearrangedProgram: String = "rvbgyo"
    .map { c in // Create array of tuples with total of each letter [("r", 8), ("v", 3)...]
        (c, program.filter {$0 == c}.count)
    }
    .map { (letter, count) in // Create array of repeating letters ["rrrrrrrr", "vvv"...]
        String.init(repeating: letter, count: count)
    }
    .joined()

let answer2 = executeProgram(rearrangedProgram)
print(answer2)
assert(answer2 == 5869, "Wrong answer! Expected 5869")
