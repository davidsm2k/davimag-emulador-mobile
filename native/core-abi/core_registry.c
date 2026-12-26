// Registro dos nucleos compilados neste build do DaveGames.
// Cada adapter expoe um `const DmCore` nomeado; aqui montamos a lista estatica
// e resolvemos por id. Adicionar um nucleo = declarar o extern e incluir no array.
#include "core.h"
#include <string.h>

extern const DmCore dm_core_zelda3;   // native/cores/zelda3-adapter/zelda3_core.c
// Futuro (SDD-003 Fase 1): nucleo emulador de SNES via ponte libretro.
// extern const DmCore dm_core_snes;

static const DmCore *const k_cores[] = {
  &dm_core_zelda3,
  // &dm_core_snes,
};

int dm_core_count(void) {
  return (int)(sizeof(k_cores) / sizeof(k_cores[0]));
}

const DmCore *dm_core_at(int index) {
  if (index < 0 || index >= dm_core_count()) return NULL;
  return k_cores[index];
}

const DmCore *dm_core_get(const char *id) {
  if (!id) return NULL;
  for (int i = 0; i < dm_core_count(); i++) {
    if (k_cores[i]->info.id && strcmp(k_cores[i]->info.id, id) == 0) return k_cores[i];
  }
  return NULL;
}
