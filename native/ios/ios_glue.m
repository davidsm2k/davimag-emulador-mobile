// Ponte iOS para o zelda3.
//  - O main() do zelda3 e renomeado para zelda3_game_main() no build (ver workflow).
//  - O SDL2main (iOS) sobe o UIKit e chama SDL_main(), definido aqui.
//  - So ENTAO fazemos chdir para Documents (o UIKit ja subiu e nao vai mais
//    trocar o diretorio), garantindo que o fopen relativo do zelda3 ache
//    zelda3_assets.dat / zelda3.ini e grave os saves ali.
#import <Foundation/Foundation.h>
#include <unistd.h>
#include <stdio.h>
#include <string.h>

extern int zelda3_game_main(int argc, char **argv);

static void davimag_docs(char *out, size_t n) {
  out[0] = 0;
  NSArray *paths = NSSearchPathForDirectoriesInDomains(
      NSDocumentDirectory, NSUserDomainMask, YES);
  if (paths.count) {
    const char *p = [paths[0] fileSystemRepresentation];
    strncpy(out, p, n - 1);
    out[n - 1] = 0;
  }
}

// Executa cedo: redireciona logs e copia o ini empacotado se faltar.
__attribute__((constructor))
static void davimag_early(void) {
  @autoreleasepool {
    char docs[4096];
    davimag_docs(docs, sizeof docs);
    if (!docs[0]) return;

    char logp[4200];
    snprintf(logp, sizeof logp, "%s/davimag_log.txt", docs);
    freopen(logp, "w", stdout);
    freopen(logp, "a", stderr);
    setvbuf(stdout, NULL, _IONBF, 0);
    setvbuf(stderr, NULL, _IONBF, 0);

    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *dst = [NSString stringWithFormat:@"%s/zelda3.ini", docs];
    if (![fm fileExistsAtPath:dst]) {
      NSString *src = [[NSBundle mainBundle] pathForResource:@"zelda3"
                                                      ofType:@"ini"];
      if (src) [fm copyItemAtPath:src toPath:dst error:nil];
    }
    fprintf(stderr, "[davimag] docs=%s\n", docs);
  }
}

// Chamado pelo SDL2main depois do UIKit subir.
int SDL_main(int argc, char **argv) {
  char docs[4096];
  davimag_docs(docs, sizeof docs);
  if (docs[0]) {
    int r = chdir(docs);
    fprintf(stderr, "[davimag] SDL_main chdir(%s)=%d\n", docs, r);
  }
  char cwd[4096];
  if (getcwd(cwd, sizeof cwd))
    fprintf(stderr, "[davimag] cwd efetivo=%s\n", cwd);
  fprintf(stderr, "[davimag] chamando zelda3_game_main...\n");
  return zelda3_game_main(argc, argv);
}
