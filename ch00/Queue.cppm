export module Queue;

import std;
using std::vector;

export class Queue {
private:
  std::string tags{"<Queue>"};

public:
  Queue() { std::println("{} constructor called", tags); }
  ~Queue() { std::println("{} destructor called", tags); }

private:
  vector<int> buf{};

public:
  void push(int val);
  bool pop(int &ref_val);
};

void Queue::push(int val) { buf.push_back(val); }
bool Queue::pop(int &ref_val) {
  if (buf.empty()) {
    return false;
  }
  ref_val = buf.front();
  buf.erase(buf.begin());
  return true;
}