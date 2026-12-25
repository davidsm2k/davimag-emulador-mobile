import UIKit

// Biblioteca de jogos. Nesta entrega deriva do CoreRegistry e calcula o status
// pela presenca dos arquivos de dados em Documents. (Persistencia JSON de
// entradas adicionadas pelo usuario fica para quando houver 2+ nucleos.)
final class LibraryModel: ObservableObject {
  @Published var games: [GameEntry] = []
  let dataDir: String

  init() {
    dataDir = LibraryModel.documentsDir()
    reload()
  }

  static func documentsDir() -> String {
    FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].path
  }

  func reload() {
    let fm = FileManager.default
    games = CoreRegistry.all.map { core in
      let present = core.requiredDataFiles.allSatisfy {
        fm.fileExists(atPath: (dataDir as NSString).appendingPathComponent($0))
      }
      return GameEntry(id: core.id, title: core.name, subtitle: core.subtitle,
                       coreId: core.id, coverStyle: core.coverStyle,
                       dataPresent: present,
                       sizeText: present ? LibraryModel.sizeText(dataDir, core.requiredDataFiles) : "",
                       cover: CoverStore.shared.image(for: core.id))
    }
  }

  // Define a capa de um jogo a partir de uma imagem da galeria e recarrega a
  // biblioteca (reconstroi as entradas com a capa nova -> a UI atualiza).
  func setCover(_ image: UIImage, for id: String) {
    CoverStore.shared.save(image, for: id)
    reload()
  }

  // Remove a capa custom e volta ao gradiente placeholder.
  func clearCover(for id: String) {
    CoverStore.shared.remove(for: id)
    reload()
  }

  private static func sizeText(_ dir: String, _ files: [String]) -> String {
    var total: Int64 = 0
    for f in files {
      let p = (dir as NSString).appendingPathComponent(f)
      if let a = try? FileManager.default.attributesOfItem(atPath: p), let s = a[.size] as? Int64 { total += s }
    }
    let mb = Double(total) / (1024 * 1024)
    return mb >= 1 ? String(format: "%.1f MB", mb) : String(format: "%.0f KB", Double(total) / 1024)
  }
}
