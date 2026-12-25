import SwiftUI

struct DetailView: View {
  @Environment(\.colorScheme) var cs
  @ObservedObject private var nav = MenuNav.shared
  let game: GameEntry
  var play: () -> Void
  var close: () -> Void

  var body: some View {
    let p = Palette.current(cs)
    ZStack(alignment: .top) {
      p.bg2.ignoresSafeArea()
      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          ZStack(alignment: .bottomLeading) {
            coverGradient(game.coverStyle).frame(height: 240)
              .overlay(LinearGradient(colors: [p.bg2, .clear], startPoint: .bottom, endPoint: .center))
            VStack(alignment: .leading, spacing: 3) {
              Text(game.title).font(.system(size: 30, weight: .black)).foregroundColor(p.txt)
              Text(game.subtitle + " · Núcleo nativo").font(.system(size: 13)).foregroundColor(p.txt2)
            }.padding(18)
          }
          VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
              chip("Status", game.statusText, game.ready ? p.ok : p.warn, p)
              chip("Núcleo", "Nativo", p.txt, p)
              if game.ready { chip("Tamanho", game.sizeText, p.txt, p) }
            }
            Button(action: play) {
              Label(game.ready ? "Jogar" : "Faltam dados",
                    systemImage: game.ready ? "play.fill" : "exclamationmark.triangle.fill")
                .font(.system(size: 16, weight: .heavy)).frame(maxWidth: .infinity).padding(.vertical, 16)
                .background(LinearGradient(colors: game.ready ? [p.accent, p.accent2] : [p.warn, p.warn],
                                           startPoint: .leading, endPoint: .trailing))
                .foregroundColor(.white).clipShape(RoundedRectangle(cornerRadius: 16))
            }.disabled(!game.ready).focusGlow(nav.isFocused("d.play"))
            if !game.ready {
              Text("Coloque o arquivo \(CoreRegistry.core(game.coreId)?.requiredDataFiles.first ?? "de dados") na pasta do app pelo app Arquivos (Em Meu iPhone › DaveGames) e volte aqui.")
                .font(.system(size: 12.5)).foregroundColor(p.txt3).fixedSize(horizontal: false, vertical: true)
            }
            infoPanel(p)
          }.padding(18)
        }
      }
      HStack {
        Button(action: close) {
          Label("Voltar", systemImage: "chevron.left").font(.system(size: 13, weight: .bold))
            .padding(.horizontal, 13).padding(.vertical, 8).background(p.glass2).foregroundColor(p.txt).clipShape(Capsule())
        }.focusGlow(nav.isFocused("d.back"))
        Spacer()
      }.padding(14)
    }
    .onAppear {
      nav.scope = "detail"
      nav.configure(rail: [], rows: [["d.back"], ["d.play"]])
      nav.focus = "d.play"
    }
    .onDisappear { nav.scope = "home" }
    .onChange(of: nav.activateTick) { _ in
      guard nav.scope == "detail" else { return }
      if nav.focus == "d.play" { if game.ready { play() } }
      else if nav.focus == "d.back" { close() }
    }
  }

  private func chip(_ k: String, _ v: String, _ vc: Color, _ p: Palette) -> some View {
    HStack(spacing: 5) { Text(k).foregroundColor(p.txt2); Text(v).foregroundColor(vc).fontWeight(.bold) }
      .font(.system(size: 11.5, weight: .semibold)).padding(.horizontal, 12).padding(.vertical, 7)
      .background(p.glass).overlay(Capsule().stroke(p.stroke, lineWidth: 1)).clipShape(Capsule())
  }
  private func infoPanel(_ p: Palette) -> some View {
    VStack(spacing: 0) {
      row("Controles", "Toque + físico", p); Divider().background(p.stroke)
      row("Save automático", "Ativado", p); Divider().background(p.stroke)
      row("Orientação", "Paisagem", p)
    }.padding(.horizontal, 16).background(p.glass)
     .overlay(RoundedRectangle(cornerRadius: 18).stroke(p.stroke, lineWidth: 1))
     .clipShape(RoundedRectangle(cornerRadius: 18))
  }
  private func row(_ k: String, _ v: String, _ p: Palette) -> some View {
    HStack { Text(k).foregroundColor(p.txt); Spacer(); Text(v).foregroundColor(p.txt2) }
      .font(.system(size: 14)).padding(.vertical, 14)
  }
}
