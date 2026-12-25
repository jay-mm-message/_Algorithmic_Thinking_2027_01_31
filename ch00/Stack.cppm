export module Stack;

import std;
using std::println;
using std::vector;

export class Stack {
private:
  std::string tags{"<Stack>"};

public:
  Stack() { std::println("{} constructor called", tags); }
  ~Stack() { std::println("{} destructor called", tags); }

public:
  void push(int val);
  bool pop(int &ref_val);

private:
  vector<int> buf{};
};

void Stack::push(int val) { buf.push_back(val); }
bool Stack::pop(int &ref_val) {
  if (buf.empty()) {
    return false;
  } else {
    ref_val = buf.at(buf.size() - 1);
    buf.pop_back();
  }
  return true;
}