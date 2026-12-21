#include <stdint.h>
#include <stdio.h>
#include <string.h>

void cylinder_write_text_file(const uint8_t* path, int32_t path_len,
                              const uint8_t* data, int32_t data_len) {
  char p[1024];
  if (path_len <= 0 || path_len >= (int32_t)sizeof(p)) return;
  memcpy(p, path, (size_t)path_len);
  p[path_len] = '\0';
  FILE* f = fopen(p, "wb");
  if (!f) return;
  if (data_len > 0 && data) fwrite(data, 1, (size_t)data_len, f);
  fclose(f);
}
