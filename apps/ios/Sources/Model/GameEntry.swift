import UIKit

// Entrada da lista (um jogo curado). Zelda = núcleo dedicado (dados em Documents);
// Yoshi = núcleo SNES (ROM em Documents/snes).
struct GameEntry: Identifiable {
  let id: String          // "zelda3", "yoshi" (pode diferir do coreId)
  let title: String
  let subtitle: String
  let coreId: String      // núcleo que executa ("zelda3" | "snes")
  let coverStyle: Int
  var dataPresent: Bool
  var sizeText: String
  var cover: UIImage? = nil          // capa custom da galeria; nil = gradiente placeholder
  var contentPath: String? = nil     // caminho da ROM (núcleos emuladores); nil p/ dedicados
  var missingHint: String = ""       // orientação quando faltam dados
  var ready: Bool { dataPresent }
  var statusText: String { dataPresent ? "Pronto" : "Faltam dados" }
}
