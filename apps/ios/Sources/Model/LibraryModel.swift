import UIKit

// Biblioteca de jogos. Deriva da LISTA CURADA (GameCatalog), não de varredura
// de pasta. Status por jogo: Zelda pela presença do zelda3_assets.dat; jogos de
// SNES pela presença da ROM esperada na subpasta (ex.: Documents/snes).
final class LibraryModel: ObservableObject {
  @Published var games: [GameEntry] = []
  let dataDir: String

  init() {
    dataDir = LibraryModel.documentsDir()
    LibraryModel.ensureFolders(dataDir)
    reload()
  }

  static func documentsDir() -> String {
    FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].path
  }

  // Garante as subpastas de ROMs dos jogos curados de SNES (p/ aparecerem no app Arquivos).
  static func ensureFolders(_ dir: String) {
    let fm = FileManager.default
    for g in GameCatalog.all {
      if let folder = g.romFolder {
        let p = (dir as NSString).appendingPathComponent(folder)
        try? fm.createDirectory(atPath: p, withIntermediateDirectories: true)
      }
    }
  }

  func reload() {
    games = GameCatalog.all.map { g in
      var present = false
      var romPath: String? = nil
      var size = ""
      var hint = ""

      if let df = g.dataFile {
        // Núcleo dedicado: arquivo de dados na raiz de Documents.
        let p = (dataDir as NSString).appendingPathComponent(df)
        present = FileManager.default.fileExists(atPath: p)
        if present { size = LibraryModel.sizeText([p]) }
        hint = "Coloque o arquivo \(df) na pasta do app (Em Meu iPhone › DaveGames) pelo app Arquivos e volte aqui."
      } else if let folder = g.romFolder {
        // Núcleo emulador: localizar a ROM esperada na subpasta.
        let dir = (dataDir as NSString).appendingPathComponent(folder)
        romPath = LibraryModel.findRom(dir: dir, preferred: g.preferredRomName, exts: g.romExtensions)
        present = (romPath != nil)
        if let rp = romPath { size = LibraryModel.sizeText([rp]) }
        let nome = g.preferredRomName ?? g.romExtensions.first.map { "a ROM (*.\($0))" } ?? "a ROM"
        hint = "Coloque \(nome) na pasta \(folder)/ do app (Em Meu iPhone › DaveGames › \(folder)) pelo app Arquivos e volte aqui."
      }

      return GameEntry(id: g.id, title: g.title, subtitle: g.subtitle, coreId: g.coreId,
                       coverStyle: g.coverStyle, dataPresent: present, sizeText: size,
                       cover: CoverStore.shared.image(for: g.id),
                       contentPath: romPath, missingHint: hint)
    }
  }

  // Procura a ROM: usa o nome preferido se existir; senão o 1º arquivo com extensão aceita.
  static func findRom(dir: String, preferred: String?, exts: [String]) -> String? {
    let fm = FileManager.default
    if let pref = preferred {
      let p = (dir as NSString).appendingPathComponent(pref)
      if fm.fileExists(atPath: p) { return p }
    }
    guard let items = try? fm.contentsOfDirectory(atPath: dir) else { return nil }
    let lowered = exts.map { $0.lowercased() }
    for name in items.sorted() {
      let ext = (name as NSString).pathExtension.lowercased()
      if lowered.contains(ext) { return (dir as NSString).appendingPathComponent(name) }
    }
    return nil
  }

  func setCover(_ image: UIImage, for id: String) { CoverStore.shared.save(image, for: id); reload() }
  func clearCover(for id: String) { CoverStore.shared.remove(for: id); reload() }

  private static func sizeText(_ paths: [String]) -> String {
    var total: Int64 = 0
    for p in paths {
      if let a = try? FileManager.default.attributesOfItem(atPath: p), let s = a[.size] as? Int64 { total += s }
    }
    let mb = Double(total) / (1024 * 1024)
    return mb >= 1 ? String(format: "%.1f MB", mb) : String(format: "%.0f KB", Double(total) / 1024)
  }
}
