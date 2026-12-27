import std;
import Queue;
import Stack;

#include <cstdlib>

using std::print;
using std::println;

void f() {
  static int g_nVal = 5;
  println(" {} ", g_nVal);
  ++g_nVal;
}

int main() {

  int *p_nVal = (int *)malloc(sizeof(int));
  *p_nVal = 100;
  println(" *p_nVal: {} ", *p_nVal);
  free(p_nVal);

  for (int t = 0; t < 5; ++t) {
    f();
  }
  std::cout << "hello world" << std::endl;

  Queue queue;
  int data[]{1, 2, 3, 4, 5};

  print("input : ");
  for (int n : data) {
    print(" {} ", n);
    queue.push(n);
  }
  println();

  int ref_val = -1;
  while (queue.pop(ref_val)) {
    print(" {} ", ref_val);
  }
  println();

  Stack stack;
  print("input: ");
  for (int n : data) {
    print(" {} ", n);
    stack.push(n);
  }
  println();

  ref_val = -1;
  while (stack.pop(ref_val)) {
    print(" {} ", ref_val);
  }
  println();

  return 0;
}