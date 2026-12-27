import std;
import Queue;
import Stack;

using std::print;
using std::println;

void f() {
  static int g_nVal = 5;g
  println(" {} ", g_nVal);
  ++g_nVal;
}

int main() {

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