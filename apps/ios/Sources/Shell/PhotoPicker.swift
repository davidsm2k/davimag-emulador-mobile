import SwiftUI
import PhotosUI

// Seletor de imagem da galeria via PHPickerViewController (iOS 14+).
// Roda fora do processo do app: NAO exige permissao de fotos nem chave no
// Info.plist (nenhum prompt aparece). Retorna uma UIImage escolhida.
struct PhotoPicker: UIViewControllerRepresentable {
  var onPick: (UIImage) -> Void
  @Environment(\.presentationMode) private var presentation

  func makeCoordinator() -> Coordinator { Coordinator(self) }

  func makeUIViewController(context: Context) -> PHPickerViewController {
    var config = PHPickerConfiguration()
    config.filter = .images
    config.selectionLimit = 1
    let vc = PHPickerViewController(configuration: config)
    vc.delegate = context.coordinator
    return vc
  }

  func updateUIViewController(_ vc: PHPickerViewController, context: Context) {}

  final class Coordinator: NSObject, PHPickerViewControllerDelegate {
    let parent: PhotoPicker
    init(_ p: PhotoPicker) { parent = p }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
      parent.presentation.wrappedValue.dismiss()
      guard let provider = results.first?.itemProvider,
            provider.canLoadObject(ofClass: UIImage.self) else { return }
      provider.loadObject(ofClass: UIImage.self) { object, _ in
        guard let img = object as? UIImage else { return }
        DispatchQueue.main.async { self.parent.onPick(img) }
      }
    }
  }
}
