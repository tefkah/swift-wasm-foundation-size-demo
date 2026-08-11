import FoundationEssentials

struct Person: Codable {
    let id: UUID
    let name: String
    let createdAt: Date
    let profileURL: URL
}

let person = Person(
    id: UUID(),
    name: "Alice",
    createdAt: Date(),
    profileURL: URL(string: "https://example.com/alice")!
)

let encoder = JSONEncoder()
encoder.dateEncodingStrategy = .iso8601
encoder.outputFormatting = .prettyPrinted

let data = try encoder.encode(person)
print(String(data: data, encoding: .utf8)!)

let decoder = JSONDecoder()
decoder.dateDecodingStrategy = .iso8601
let decoded = try decoder.decode(Person.self, from: data)

print("Decoded: \(decoded.name) (\(decoded.id))")
print("Created: \(decoded.createdAt)")
print("URL: \(decoded.profileURL)")
