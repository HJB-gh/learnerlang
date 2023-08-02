%Exercise 3-8: Evaluating and compiling expressions.
-module(ece).
-export([parse/1, eval/1, pretty_print/1, c/1, sim/1, simp/1]).

%this whole thing is going to need a couple of stack functions

%how do I do parens matching?
%an accumulator?
parse(Exp) -> parse_helper(Exp, []).

parse_helper([], Stack) when length(Stack) == 0 -> {ok, no_unmatched_parens};
parse_helper([], Stack) when length(Stack) /= 0 -> 
  {error, unmatched_parens};
parse_helper([H | T], Stack) when length(Stack) == 0, H == ')' ->
  {error, unmatched_parens};
parse_helper([H | T], Stack) -> 
  if
    H == $( -> parse_helper(T, [H|Stack]); %effectively push
    H == $) -> [Sh | St] = Stack, parse_helper(T, St); %I think this works as a pop?
    true -> io:fwrite("no paren~n"), parse_helper(T, Stack) %Skip non-paren character
  end.

eval(Exp) -> Exp.

pretty_print(Exp) -> Exp.

c(Exp) -> Exp.

sim(Code) -> Code.

simp(Code) -> Code.
