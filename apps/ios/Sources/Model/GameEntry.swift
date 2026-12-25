import UIKit

// Entrada da biblioteca: um jogo associado a um nucleo.
struct GameEntry: Identifiable {
  let id: String          // = coreId nesta entrega
  let title: String
  let subtitle: String
  let coreId: String
  let coverStyle: Int
  var dataPresent: Bool
  var sizeText: String
  var cover: UIImage? = nil   // capa custom da galeria; nil = usa gradiente placeholder
  var ready: Bool { dataPresent }
  var statusText: String { dataPresent ? "Pronto" : "Faltam dados" }
}
