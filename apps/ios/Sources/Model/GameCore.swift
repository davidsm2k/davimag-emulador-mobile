import Foundation

// Descritor de um nucleo nativo compilado no app (modelo RetroArch).
struct GameCore: Identifiable {
  let id: String
  let name: String
  let subtitle: String
  let fbWidth: Int
  let fbHeight: Int
  let requiredDataFiles: [String]
  let coverStyle: Int   // 1..5: estilo de capa placeholder
}

// Registro dos nucleos disponiveis no build. Ponto de extensao para novos nucleos.
enum CoreRegistry {
  static let all: [GameCore] = [
    GameCore(id: "zelda3",
             name: "Zelda 3",
             subtitle: "A Link to the Past",
             fbWidth: 256, fbHeight: 224,
             requiredDataFiles: ["zelda3_assets.dat"],
             coverStyle: 1)
  ]
  static func core(_ id: String) -> GameCore? { all.first { $0.id == id } }
}
