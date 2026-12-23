// No iOS usamos o renderer SDL (Metal), nao o OpenGL desktop.
// opengl.c/glsl_shader.c sao excluidos do build; o unico simbolo GL
// referenciado em main.c e OpenGLRenderer_Create. Stub nunca chamado
// (output_method = SDL), apenas para o link fechar.
#include <stdbool.h>
struct RendererFuncs;
void OpenGLRenderer_Create(struct RendererFuncs *funcs, bool use_opengl_es) {
  (void)funcs;
  (void)use_opengl_es;
}
