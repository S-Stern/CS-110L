# Question 1: Did `clang-tidy` catch the problem?
No, likely because clang-tidy is a syntactic checker rather than a logical one, and there are no syntactic issues.

# Question 2: Did `Valgrind` observe the issue?
No, because the error is with stack memory access which valgrind cannot track.

# Question 3: Why and how does AddressSanitizer find this error?
It finds it because it tracks stack memory access, which it does by modifying the program at compile time (as opposed to, for example, valgrind which modifies it only at runtime)
