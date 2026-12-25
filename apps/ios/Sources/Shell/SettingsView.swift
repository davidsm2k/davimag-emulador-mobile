import SwiftUI

struct SettingsView: View {
  @Environment(\.colorScheme) var cs
  @EnvironmentObject var settings: AppSettings
  @ObservedObject private var nav = MenuNav.shared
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
            .buttonStyle(PlainButtonStyle())
            .padding(.horizontal, 10).padding(.vertical, 6)
            .overlay(Capsule().stroke(Color.white.opacity(nav.isFocused("s.close") ? 1 : 0), lineWidth: 2))
        }.padding(18)
        ScrollView {
          group("Aparência", p) {
            toggleRow("Tema escuro", isOn: $settings.isDark, key: "s.theme", p)
            Divider().background(p.stroke)
            toggleRow("Controles de toque", isOn: $settings.touchControls, key: "s.touch", p)
          }
          group("Sobre", p) {
            infoRow("Versão", "0.1 (MVP)", p); Divider().background(p.stroke)
            infoRow("Licença", "GPL-3.0", p)
          }
        }
      }
    }
    .onAppear {
      nav.scope = "settings"
      nav.configure(rail: [], rows: [["s.theme"], ["s.touch"], ["s.close"]])
    }
    .onDisappear { nav.scope = "home" }
    .onChange(of: nav.activateTick) { _ in if nav.scope == "settings" { activate() } }
  }

  private func activate() {
    switch nav.focus {
    case "s.theme": settings.isDark.toggle()
    case "s.touch": settings.touchControls.toggle()
    case "s.close": close()
    default: break
    }
  }

  private func toggleRow(_ label: String, isOn: Binding<Bool>, key: String, _ p: Palette) -> some View {
    Toggle(isOn: isOn) { Text(label).foregroundColor(p.txt).font(.system(size: 14)) }
      .toggleStyle(SwitchToggleStyle(tint: p.accent))
      .padding(.vertical, 12).padding(.horizontal, 6)
      .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(nav.isFocused(key) ? 1 : 0), lineWidth: 2))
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
