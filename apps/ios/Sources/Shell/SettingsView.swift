import SwiftUI

struct SettingsView: View {
  @Environment(\.colorScheme) var cs
  @EnvironmentObject var settings: AppSettings
  var close: () -> Void

  var body: some View {
    let p = Palette.current(cs)
    ZStack {
      p.bg2.ignoresSafeArea()
      VStack(alignment: .leading, spacing: 0) {
        HStack {
          Text("Configurações").font(.system(size: 20, weight: .black)).foregroundColor(p.txt)
          Spacer()
          Button(action: close) { Text("Concluir").foregroundColor(p.accent).fontWeight(.bold) }
        }.padding(18)
        ScrollView {
          group("Aparência", p) {
            Toggle(isOn: $settings.isDark) { Text("Tema escuro").foregroundColor(p.txt).font(.system(size: 14)) }
              .toggleStyle(SwitchToggleStyle(tint: p.accent)).padding(.vertical, 12)
            Divider().background(p.stroke)
            Toggle(isOn: $settings.touchControls) { Text("Controles de toque").foregroundColor(p.txt).font(.system(size: 14)) }
              .toggleStyle(SwitchToggleStyle(tint: p.accent)).padding(.vertical, 12)
          }
          group("Sobre", p) {
            infoRow("Versão", "0.1 (MVP)", p); Divider().background(p.stroke)
            infoRow("Licença", "GPL-3.0", p)
          }
        }
      }
    }
  }

  private func group<C: View>(_ title: String, _ p: Palette, @ViewBuilder _ c: () -> C) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      Text(title.uppercased()).font(.system(size: 12, weight: .bold)).foregroundColor(p.txt2).padding(.leading, 4)
      VStack(spacing: 0) { c() }.padding(.horizontal, 16).background(p.glass)
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(p.stroke, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }.padding(.horizontal, 18).padding(.top, 16)
  }
  private func infoRow(_ k: String, _ v: String, _ p: Palette) -> some View {
    HStack { Text(k).foregroundColor(p.txt); Spacer(); Text(v).foregroundColor(p.txt2) }
      .font(.system(size: 14)).padding(.vertical, 14)
  }
}
