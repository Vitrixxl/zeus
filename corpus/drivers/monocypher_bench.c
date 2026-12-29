/* usage: monocypher_bench rounds : encryption, hashing, key exchange, signature. */
#include "common.h"
#include "monocypher.h"

int main(int argc, char **argv) {
  static uint8_t data[1 << 16], enc[1 << 16];
  uint8_t key[32], nonce[24], mac[16], hash[64], pub[32], shared[32], secret[64], sig[64], seed32[32];
  for (size_t i = 0; i < sizeof data; i++) data[i] = rnd();
  for (int i = 0; i < 32; i++) key[i] = rnd(), nonce[i % 24] = rnd(), seed32[i] = rnd();
  for (int r = atoi(argv[1]); r--;) {
    crypto_aead_lock(enc, mac, key, nonce, NULL, 0, data, sizeof data);
    if (crypto_aead_unlock(data, mac, key, nonce, NULL, 0, enc, sizeof enc)) return 1;
    crypto_blake2b(hash, 64, enc, sizeof enc);
    crypto_x25519_public_key(pub, hash);
    crypto_x25519(shared, key, pub);
    memcpy(seed32, shared, 32);
    crypto_eddsa_key_pair(secret, pub, seed32);
    crypto_eddsa_sign(sig, secret, data, 256);
    if (crypto_eddsa_check(sig, pub, data, 256)) return 2;
    memcpy(key, shared, 32);
  }
  printf("%08x %08x\n", sum(sig, 64), sum(enc, sizeof enc));
}
