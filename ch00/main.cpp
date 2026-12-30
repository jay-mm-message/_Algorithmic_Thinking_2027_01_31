#include <cstdio>
#include <cstdlib>
// This is DMOJ problem lkp18c2p1.
// https://dmoj.ca/problem/lkp18c2p1/resubmit/8070709

int main() {
  // n waiting of line
  // m entry people
  // current how many in wating of line
  int lines[100];
  int n, m;
  // storage waiting number of people
  scanf("%d %d", &n, &m);
  for (int i = 0; i < n; ++i) {
    scanf("%d", &lines[i]);
  }

  while (m > 0) {
    int min_idx = 0;
    for (int i = 1; i < n; ++i) {
      if (lines[i] < lines[min_idx]) {
        min_idx = i;
      }
    }
    --m;
    printf("%d\n", lines[min_idx]);
    lines[min_idx] += 1;
  }
  return 0;
}