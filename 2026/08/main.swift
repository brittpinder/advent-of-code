import Foundation

let input = try! String(contentsOfFile: "input", encoding: .utf8)
    .split(separator: "\n")
    .map {
        $0.split(separator: " ")
    }

assert(input.count == 3, "Input should have exactly 3 elements!")

let seed = String(input[0].last!)

guard let passwordStart = Int(input[1].last!),
      let passwordLength = Int(input[2].last!) else
{
    assertionFailure("Failed to cast password values to Int!")
}

var password = seed
var step: Int = 1

while password.count < passwordStart - 1 + passwordLength {
    let offset = step - 1

    let firstIndex = password.index(password.startIndex, offsetBy: offset)
    let lastIndex = password.index(password.startIndex, offsetBy: offset + step)

    let substring = String(password[firstIndex..<lastIndex].reversed())
    password.append(substring)

    step += 1
}

let firstIndex = password.index(password.startIndex, offsetBy: passwordStart - 1)
let lastIndex = password.index(password.startIndex, offsetBy: passwordStart - 1 + passwordLength)

let answer1 = String(password[firstIndex..<lastIndex])

print(answer1)
assert(answer1 == "fqphvmkbmfbhvmfq", "Wrong answer! Expected fqphvmkbmfbhvmfq")
