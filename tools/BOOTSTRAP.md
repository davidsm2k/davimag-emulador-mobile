# Bootstrap — DAVIMAG

## Voce precisa de Flutter localmente?
Nao para gerar builds: o GitHub Actions compila APK e iOS. Instale o Flutter so se quiser rodar/depurar no seu PC.

## Primeiro setup do repositorio (na sua maquina)
1. Adicionar o core zelda3 como submodulo:

       git submodule add https://github.com/davidsm2k/zelda3.git native/cores/zelda3

2. Commitar o scaffold:

       git add .
       git commit -m "M0: scaffold inicial (Flutter shell, CI, docs)"
       git push

3. O push dispara o CI (aba Actions do GitHub): baixe os artefatos APK/iOS por la.

## Gerar as pastas de plataforma localmente (opcional)
As pastas android/ e ios/ nao sao versionadas; sao geradas pelo bootstrap:

    flutter create --platforms=android,ios --org com.davimag --project-name davimag_emulador .
    git checkout -- lib pubspec.yaml analysis_options.yaml
    flutter pub get
    flutter run

## Extrair os assets do Zelda (quando chegar no M2)
Com sua ROM USA `zelda3.sfc`:

    python3 native/cores/zelda3/assets/restool.py --extract-from-rom

Importe o `zelda3_assets.dat` gerado no app. Nunca versione a ROM nem o .dat.

## iOS — sideload (quando chegar no M5)
- Instale o SideStore no iPhone (renova a assinatura por Wi-Fi, sem PC ligado).
- Conta Apple gratis: reassinar a cada 7 dias (o SideStore automatiza).
- Conta paga (US$99/ano): assinatura de 1 ano.
