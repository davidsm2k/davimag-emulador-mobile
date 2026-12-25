import UIKit

// Guarda as capas custom dos jogos em Documents/covers/<id>.jpg.
// A presenca do arquivo indica que o jogo tem capa personalizada; sem ele, a UI
// usa o gradiente placeholder. Nao usa indice JSON: o proprio nome do arquivo
// (o id do jogo) e a chave.
final class CoverStore {
  static let shared = CoverStore()
  private let dir: String

  init() {
    let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    dir = docs.appendingPathComponent("covers").path
    try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
  }

  private func path(_ id: String) -> String {
    let safe = id.replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "\\", with: "_")
    return (dir as NSString).appendingPathComponent("\(safe).jpg")
  }

  func hasCover(for id: String) -> Bool {
    FileManager.default.fileExists(atPath: path(id))
  }

  func image(for id: String) -> UIImage? {
    let p = path(id)
    guard FileManager.default.fileExists(atPath: p) else { return nil }
    return UIImage(contentsOfFile: p)
  }

  @discardableResult
  func save(_ image: UIImage, for id: String) -> Bool {
    let scaled = CoverStore.downscale(image, maxDimension: 1000)
    guard let data = scaled.jpegData(compressionQuality: 0.9) else { return false }
    do {
      try data.write(to: URL(fileURLWithPath: path(id)), options: .atomic)
      dlog("capa: salva para \(id) (\(data.count / 1024) KB)")
      return true
    } catch {
      dlog("capa: erro ao salvar \(id): \(error)")
      return false
    }
  }

  func remove(for id: String) {
    try? FileManager.default.removeItem(atPath: path(id))
    dlog("capa: removida de \(id)")
  }

  // Reduz a imagem para no maximo maxDimension no maior lado, preservando a
  // proporcao. Mantem disco e memoria sob controle sem perder nitidez no hero.
  private static func downscale(_ img: UIImage, maxDimension: CGFloat) -> UIImage {
    let w = img.size.width, h = img.size.height
    let m = max(w, h)
    guard m > maxDimension, m > 0 else { return img }
    let s = maxDimension / m
    let newSize = CGSize(width: (w * s).rounded(), height: (h * s).rounded())
    let fmt = UIGraphicsImageRendererFormat.default()
    fmt.scale = 1
    let renderer = UIGraphicsImageRenderer(size: newSize, format: fmt)
    return renderer.image { _ in img.draw(in: CGRect(origin: .zero, size: newSize)) }
  }
}
