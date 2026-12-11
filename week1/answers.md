# Question 1: Did `clang-tidy` catch the problem?
No, likely because clang-tidy is a syntactic checker rather than a logical one, and there are no syntactic issues.

# Question 2: Did `Valgrind` observe the issue?
No, because the error is with stack memory access which valgrind cannot track.
