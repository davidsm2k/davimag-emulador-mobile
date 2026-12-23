// config.c do zelda3 usa SDL_GetKeyFromName para o mapeamento de teclado.
// No mobile nao ha teclado; stub (so headers do SDL sao usados, nao a lib).
#include "SDL_keycode.h"
SDL_Keycode SDL_GetKeyFromName(const char *name) { (void)name; return 0; }
