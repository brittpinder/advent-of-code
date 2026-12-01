import Foundation

let ids = try! String(contentsOfFile: "input", encoding: .utf8)
    .split(separator: "\n")
    .compactMap{Int(String($0))}

let sortedIDs: [(key: Int, value: Int)] = {
    var dict: [Int:Int] = [:]

    for id in ids {
        let count = (dict[id] ?? 0) + 1
        dict[id] = count
    }

    return dict.sorted {
        return $0.value > $1.value
    }
}()

let answer1 = sortedIDs.prefix(3).map(\.key).reduce(1, *)

print(answer1)
assert(answer1 == 57062816, "Wrong answer! Expected 57062816")

let answer2 = sortedIDs[(max(0,sortedIDs.count - 3))...].map(\.key).reduce(1, *)

print(answer2)
assert(answer2 == 163021374, "Wrong answer! Expected 163021374")
