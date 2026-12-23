// Ponte iOS para o zelda3.
#import <Foundation/Foundation.h>
#include <SDL.h>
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

    // Sempre atualiza o zelda3.ini a partir do bundle, para o config do iOS
    // (Fullscreen=1 etc.) valer mesmo que ja exista um ini antigo em Documents.
    // Temporario ate termos ajustes de configuracao dentro do app.
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *dst = [NSString stringWithFormat:@"%s/zelda3.ini", docs];
    NSString *src = [[NSBundle mainBundle] pathForResource:@"zelda3"
                                                    ofType:@"ini"];
    if (src) {
      [fm removeItemAtPath:dst error:nil];
      [fm copyItemAtPath:src toPath:dst error:nil];
    }
    fprintf(stderr, "[davimag] docs=%s\n", docs);
  }
}

int SDL_main(int argc, char **argv) {
  // Orientacoes permitidas (antes do SDL_Init): gira com o aparelho.
  SDL_SetHint(SDL_HINT_ORIENTATIONS, "LandscapeLeft LandscapeRight Portrait PortraitUpsideDown");

  char docs[4096];
  davimag_docs(docs, sizeof docs);
  if (docs[0]) {
    int r = chdir(docs);
    fprintf(stderr, "[davimag] chdir(%s)=%d\n", docs, r);
  }
  fprintf(stderr, "[davimag] chamando zelda3_game_main...\n");
  return zelda3_game_main(argc, argv);
}
