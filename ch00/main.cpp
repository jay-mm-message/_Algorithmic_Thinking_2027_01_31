// This is DMOJ problem lkp18c2p1.
// https://dmoj.ca/problem/lkp18c2p1/resubmit/8070709
// #include <cstdio>
// #include <cstdlib>
#include <iostream>
#include <vector>
using namespace std;
// This is DMOJ problem lkp18c2p1.
// https://dmoj.ca/problem/lkp18c2p1/resubmit/8070709

int main() {
  // n waiting of line
  // m entry people
  // current how many in wating of line
  // int lines[100];
  vector<int> lines(100);
  int n, m;
  // storage waiting number of people
  cin >> n;
  if (n > 100) return -1;
  cin >> m;
  if (m > 100) return -1;
  //  scanf("%d %d", &n, &m);
  typedef vector<int>::iterator iter;
  for (iter it = lines.begin(); it != lines.begin() + n; ++it) {
    cin >> *it;
  }
  //   for (int i = 0; i < n; ++i) {
  //     scanf("%d", &lines[i]);
  //   }

  while (m > 0) {
    iter it_min = lines.begin();
    for (iter it = lines.begin() + 1; it != lines.begin() + n; ++it) {
      if (*it < *it_min) {
        it_min = it;
      }
    }
    // int min_idx = 0;
    //  for (int i = 1; i < n; ++i) {
    //    if (lines[i] < lines[min_idx]) {
    //      min_idx = i;
    //    }
    //  }
    // printf("%d\n", lines[min_idx]);
    cout << *it_min << endl;
    // lines[min_idx] += 1;
    *it_min += 1;
	--m;
  }
  return 0;
}