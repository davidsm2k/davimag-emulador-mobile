// Spike minimo: prova que SDL2 compila, gera IPA e roda no iPhone (via sideload).
// Mostra uma tela que pulsa de cor. Toque na tela ou feche o app para sair.
#include <SDL.h>

int main(int argc, char *argv[]) {
  (void)argc; (void)argv;
  if (SDL_Init(SDL_INIT_VIDEO) != 0) {
    SDL_Log("SDL_Init falhou: %s", SDL_GetError());
    return 1;
  }
  SDL_Window *win = SDL_CreateWindow(
      "Davimag Spike", SDL_WINDOWPOS_UNDEFINED, SDL_WINDOWPOS_UNDEFINED,
      0, 0, SDL_WINDOW_FULLSCREEN | SDL_WINDOW_ALLOW_HIGHDPI);
  if (!win) { SDL_Log("CreateWindow: %s", SDL_GetError()); return 1; }

  SDL_Renderer *ren = SDL_CreateRenderer(
      win, -1, SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC);
  if (!ren) { SDL_Log("CreateRenderer: %s", SDL_GetError()); return 1; }

  int running = 1;
  Uint8 c = 0;
  while (running) {
    SDL_Event e;
    while (SDL_PollEvent(&e)) {
      if (e.type == SDL_QUIT) running = 0;
    }
    c += 2;
    SDL_SetRenderDrawColor(ren, 10, c, 160, 255);
    SDL_RenderClear(ren);
    SDL_RenderPresent(ren);
    SDL_Delay(16);
  }
  SDL_DestroyRenderer(ren);
  SDL_DestroyWindow(win);
  SDL_Quit();
  return 0;
}
