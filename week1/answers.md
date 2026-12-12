# Question 1: Did `clang-tidy` catch the problem?
No, likely because clang-tidy is a syntactic checker rather than a logical one, and there are no syntactic issues.

# Question 2: Did `Valgrind` observe the issue?
No, because the error is with stack memory access which valgrind cannot track.

# Question 3: Why and how does AddressSanitizer find this error?
It finds it because it tracks stack memory access, which it does by modifying the program at compile time (as opposed to, for example, valgrind which modifies it only at runtime)

# Question 4: Why does clang-tidy report a false positive null ptr dereference on line 38?
My initial hypothesis would be that it is because clang-tidy is a syntactic, rather than logical, analyser, and therfore does not know that the list is 10 nodes long.
Not knowing this, one can see clearly that in the case were the list is less than 10 nodes long there will be a nullprt dereference as the final node will return `NULL` from `curr->next`, which will be dereferenced in the next iteration.
This seems to be supported both by the trace that clang-tidy v18 outputs (given below), and by the fact that the error is alleviated by exiting early if the node is the last in the list (crude guard condition below)
Trace:
```
CS-110L/week1/2-linkedlist.c:38:16: warning: Access to field 'next' results in a dereference of a null pointer (loaded from variable 'curr') [clang-analyzer-core.NullDereference]
   38 |         curr = curr->next;
      |                ^
CS-110L/week1/2-linkedlist.c:53:25: note: Calling 'make_list'
   53 |     struct Node* list = make_list();
      |                         ^~~~~~~~~~~
CS-110L/week1/2-linkedlist.c:17:5: note: Null pointer value stored to field 'next'
   17 |     front->next = NULL;
      |     ^~~~~~~~~~~~~~~~~~
CS-110L/week1/2-linkedlist.c:21:21: note: Assuming 'i' is >= 'kNumElements'
   21 |     for (int i = 1; i < kNumElements; i++) {
      |                     ^~~~~~~~~~~~~~~~
CS-110L/week1/2-linkedlist.c:21:5: note: Loop condition is false. Execution continues on line 31
   21 |     for (int i = 1; i < kNumElements; i++) {
      |     ^
CS-110L/week1/2-linkedlist.c:53:25: note: Returning from 'make_list'
   53 |     struct Node* list = make_list();
      |                         ^~~~~~~~~~~
CS-110L/week1/2-linkedlist.c:56:5: note: Calling 'swap_tenth_node'
   56 |     swap_tenth_node(list);
      |     ^~~~~~~~~~~~~~~~~~~~~
CS-110L/week1/2-linkedlist.c:37:5: note: Loop condition is true.  Entering loop body
   37 |     for (int i = 0; i < 10; i++) {
      |     ^
CS-110L/week1/2-linkedlist.c:38:9: note: Null pointer value stored to 'curr'
   38 |         curr = curr->next;
      |         ^~~~~~~~~~~~~~~~~
CS-110L/week1/2-linkedlist.c:37:5: note: Loop condition is true.  Entering loop body
   37 |     for (int i = 0; i < 10; i++) {
      |     ^
CS-110L/week1/2-linkedlist.c:38:16: note: Access to field 'next' results in a dereference of a null pointer (loaded from variable 'curr')
   38 |         curr = curr->next;
      |                ^~~~
```
Guard condition:
```c
        if (curr->next == NULL) {
            exit(1);
        }
```
The observation that making list length a constant modifies this a little, suggesting that the analyser treats variables as mutable (even if they are not in fact mutated) and thus does not assume that their values will match the supplied ones (presuably as a performance optimisaiton, as although in this program they always will, in general that would require dynamic analysis which goes against the purpose of the tool)

# Question 5: What do the sanitizers find during execution on 2?
2 memory leaks:
   `main` which is presumably the un-freed tail node
   `make_list` which I would reason is the node not freed during the replacement operation.
I would reason that each of these are the last function which held a pointer to the memory reigon.
In the case of `main` this is fairly straightforward as the curr pointer is directed to the unfreed node during the final iteration at line 64.
In the case of `make_list` we can see that in `swap_tenth_node` we never actually acquire a pointer to the thenth node, and thus the last time it was referenced would be at creation in `make_list`.

# Question 6: What do sanitisers find during execution on 3?
A potential memory leak of memory pointed to by `mutable_copy` on line 33.
A static reading of the code seems to support this, in the code path where there is a `[` but no `]` following it

# Question 7: Do the sanitisers catch any problems?
Not on a happy input (such as `hi [hello world]!`), although it should return an issue in the condition described above in Q6.
Strangely I was not able to elicit the error, although I was able to identify it with valgrind on the hypothesised leaky input.

# Question 8: What input did the fuzzer generate?
After a billion iterations I decided to stop. My suspicion is that some aspect of the virtualisation, or possible the apple arch, is interfering with the sanitisers.

# Question 9: Why don't any of the referenced tools detect the correctness porblem in 4?
Becuase they are primarily designed to detect saftey issues (e.g. out of bounds, overflow, etc).
The program does exactly what it is supposed to from a static reading.
The fact that this is not what the programmer wanted it to do is irrelevant from their perspective.

# Question 10
https://github.com/analysis-tools-dev/static-analysis
