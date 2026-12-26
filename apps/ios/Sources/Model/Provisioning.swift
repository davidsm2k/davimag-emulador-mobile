import Foundation

// Expiração da assinatura de sideload (US5). O app é instalado por sideload
// (Sideloadly/SideStore), que injeta um `embedded.mobileprovision` no bundle com
// a data de expiração (conta grátis = 7 dias). Lemos essa data p/ avisar o usuário.
// Em build não assinado / simulador / sem provision, retorna nil (a UI omite).
enum Provisioning {
  static func daysUntilExpiry() -> Int? {
    guard let exp = expirationDate() else { return nil }
    return Int(ceil(exp.timeIntervalSinceNow / 86400.0))
  }

  // Texto curto p/ a UI; nil quando não há provision.
  static func expiryText() -> String? {
    guard let d = daysUntilExpiry() else { return nil }
    if d > 1 { return "expira em \(d) dias" }
    if d == 1 { return "expira amanhã" }
    if d == 0 { return "expira hoje" }
    return "expirada"
  }

  static func expirationDate() -> Date? {
    guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
          let data = try? Data(contentsOf: url) else { return nil }
    // O arquivo é um CMS assinado; o plist XML fica embutido entre <?xml e </plist>.
    guard let s = String(data: data, encoding: .isoLatin1),
          let r1 = s.range(of: "<?xml"), let r2 = s.range(of: "</plist>") else { return nil }
    let plistStr = String(s[r1.lowerBound..<r2.upperBound])
    guard let pdata = plistStr.data(using: .isoLatin1),
          let obj = try? PropertyListSerialization.propertyList(from: pdata, options: [], format: nil),
          let dict = obj as? [String: Any] else { return nil }
    return dict["ExpirationDate"] as? Date
  }
}
