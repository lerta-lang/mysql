// The bits of the floats that MySQL's binary protocol sends, which Lerta cannot convert itself.
#include <stdint.h>
#include <string.h>

double lerta_mysql_double_of(int64_t bits) {
  double value;
  memcpy(&value, &bits, sizeof value);
  return value;
}

int64_t lerta_mysql_bits_of(double value) {
  int64_t bits;
  memcpy(&bits, &value, sizeof bits);
  return bits;
}

double lerta_mysql_float_of(int64_t bits) {
  uint32_t low = (uint32_t)bits;
  float value;
  memcpy(&value, &low, sizeof value);
  return value;
}
