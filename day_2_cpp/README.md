# Day 2: C++

### Used before: Yes

---

### Thoughts

I've used C++ a decent amount. However, that was mostly in the past. It's been roughly 1.5 years since my last [C++ project](https://github.com/bglid/Bela-NLMS-ANC). That said, it was my first systems programming language. It's interesting to return to it after a focused period of systems projects in C & Rust.

Biggest thing I'll say is I can't help but write C-style C++ now. It just feels too weird to do the C++-isms, and I don't even mind that. Frankly, this balance was nice here. Frankly, thinking in structs and pointers while having niceties like HashMaps and Tuples is a cool middle ground. Writing a basic weighted graph API for this problem was relatively quick and easy in this style.

As for the problem, loved part one. The key constant here was that the distances were always bound to be the same. With that, building a weighted graph with that knowledge allows for just traversing over the robot's instructions, rather than the instructions + potentially the entire pattern over and over. I found the second half to be not too difficult, but it threw my "approach" a bit out the window... It was harder to come up with a really optimal approach for this part.

Onto Zig for the first time tomorrow.

---
