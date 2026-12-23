// Executa antes do main() do zelda3:
//  - aponta o diretorio de trabalho para a pasta Documents do app;
//  - redireciona stdout/stderr para Documents/davimag_log.txt (para
//    conseguirmos ver mensagens e erros fatais no iOS);
//  - copia o zelda3.ini empacotado se necessario;
//  - registra diagnostico de startup.
#import <Foundation/Foundation.h>
#include <unistd.h>
#include <stdio.h>

__attribute__((constructor))
static void davimag_ios_setup(void) {
  @autoreleasepool {
    NSArray *paths = NSSearchPathForDirectoriesInDomains(
        NSDocumentDirectory, NSUserDomainMask, YES);
    if (paths.count == 0) return;
    NSString *docs = paths[0];
    chdir([docs fileSystemRepresentation]);

    NSFileManager *fm = [NSFileManager defaultManager];

    NSString *logp = [docs stringByAppendingPathComponent:@"davimag_log.txt"];
    freopen([logp fileSystemRepresentation], "w", stdout);
    freopen([logp fileSystemRepresentation], "a", stderr);
    setvbuf(stdout, NULL, _IONBF, 0);
    setvbuf(stderr, NULL, _IONBF, 0);

    NSString *dst = [docs stringByAppendingPathComponent:@"zelda3.ini"];
    if (![fm fileExistsAtPath:dst]) {
      NSString *src = [[NSBundle mainBundle] pathForResource:@"zelda3"
                                                      ofType:@"ini"];
      if (src) [fm copyItemAtPath:src toPath:dst error:nil];
    }

    fprintf(stderr, "[davimag] cwd=%s\n", [docs fileSystemRepresentation]);
    BOOL hasAssets = [fm fileExistsAtPath:
        [docs stringByAppendingPathComponent:@"zelda3_assets.dat"]];
    BOOL hasIni = [fm fileExistsAtPath:dst];
    fprintf(stderr, "[davimag] assets.dat=%d ini=%d\n",
            (int)hasAssets, (int)hasIni);
    NSArray *items = [fm contentsOfDirectoryAtPath:docs error:nil];
    fprintf(stderr, "[davimag] Documents: %s\n",
            [[items componentsJoinedByString:@", "] UTF8String]);
    fprintf(stderr, "[davimag] --- iniciando zelda3 ---\n");
  }
}
