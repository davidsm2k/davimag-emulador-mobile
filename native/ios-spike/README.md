# ios-spike — validacao do pipeline iOS

App SDL2 minimo (tela que pulsa de cor). Objetivo: provar que o GitHub Actions
compila para iOS, gera um IPA nao assinado e que ele roda no iPhone via sideload
(SideStore). Nenhuma logica de jogo aqui — so a logistica.

Quando este IPA rodar no aparelho, trocamos o `main.c` pelo core do zelda3.

- Build: workflow `.github/workflows/ios-spike.yml` (runner macOS).
- Artefato: `davimag-ios-spike.ipa` (nao assinado) na aba Actions.
- Instalacao: via SideStore (assina com seu Apple ID no proprio iPhone).
