// Executa antes do main() do zelda3: aponta o diretorio de trabalho para a
// pasta Documents do app (acessivel pelo app Arquivos). O zelda3 abre
// zelda3_assets.dat / zelda3.ini e grava saves com caminho relativo, entao
// com o chdir aqui tudo passa a viver em Documents.
#import <Foundation/Foundation.h>
#include <unistd.h>

__attribute__((constructor))
static void davimag_ios_setup(void) {
  @autoreleasepool {
    NSArray *paths = NSSearchPathForDirectoriesInDomains(
        NSDocumentDirectory, NSUserDomainMask, YES);
    if (paths.count == 0) return;
    NSString *docs = paths[0];
    chdir([docs fileSystemRepresentation]);

    // Copia o zelda3.ini empacotado para Documents, se ainda nao existir.
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *dst = [docs stringByAppendingPathComponent:@"zelda3.ini"];
    if (![fm fileExistsAtPath:dst]) {
      NSString *src = [[NSBundle mainBundle] pathForResource:@"zelda3"
                                                      ofType:@"ini"];
      if (src) [fm copyItemAtPath:src toPath:dst error:nil];
    }
  }
}
