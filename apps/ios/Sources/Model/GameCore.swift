import Foundation

// Núcleo nativo compilado no app (modelo RetroArch). id casa com DmCore.info.id na core-abi.
struct GameCore: Identifiable {
  let id: String        // "zelda3", "snes"
  let name: String
  let isEmulator: Bool  // false = dedicado (1 jogo); true = emulador de sistema (N jogos curados)
}

// Núcleos presentes neste build.
enum CoreRegistry {
  static let all: [GameCore] = [
    GameCore(id: "zelda3", name: "The Legend of Zelda: A Link to the Past", isEmulator: false),
    GameCore(id: "snes",   name: "Super Nintendo (bsnes-mercury)",          isEmulator: true),
  ]
  static func core(_ id: String) -> GameCore? { all.first { $0.id == id } }
}

// Um jogo da LISTA CURADA (não é varredura de ROMs). Cada jogo de SNES espera
// uma ROM específica numa subpasta de Documents.
struct CatalogGame: Identifiable {
  let id: String              // "zelda3", "yoshi"
  let title: String
  let subtitle: String
  let coreId: String          // "zelda3" | "snes"
  let coverStyle: Int
  // Núcleo dedicado: arquivo de dados exigido na raiz de Documents.
  let dataFile: String?       // ex.: "zelda3_assets.dat"
  // Núcleo emulador: subpasta da ROM + extensões aceitas + nome preferido.
  let romFolder: String?      // ex.: "snes"
  let romExtensions: [String] // ex.: ["sfc", "smc"]
  let preferredRomName: String?
}

// Catálogo curado do DaveGames. Adicionar um jogo no futuro = mais uma entrada aqui.
enum GameCatalog {
  static let all: [CatalogGame] = [
    CatalogGame(id: "zelda3", title: "Zelda 3", subtitle: "A Link to the Past",
                coreId: "zelda3", coverStyle: 1,
                dataFile: "zelda3_assets.dat",
                romFolder: nil, romExtensions: [], preferredRomName: nil),
    CatalogGame(id: "yoshi", title: "Yoshi's Island", subtitle: "Super Mario World 2",
                coreId: "snes", coverStyle: 2,
                dataFile: nil,
                romFolder: "snes", romExtensions: ["sfc", "smc"],
                preferredRomName: "Super Mario World 2 - Yoshis Island (USA).sfc"),
  ]
}
