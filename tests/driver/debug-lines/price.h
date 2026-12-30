#pragma once
void where(int);
static inline int checked(int price) {
  if (price < 0)
    where(price);
  return price;
}
