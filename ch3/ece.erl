%Exercise 3-8: Evaluating and compiling expressions.
-module(ece).
-export([parse/1, eval/1, pretty_print/1, c/1, sim/1, simp/1]).

parse(Exp) -> parse_helper(Exp, 0).

parse_helper([], 0) -> {ok, no_unmatched_parens};
parse_helper([], Acc) when is_integer(Acc), Acc /= 0 -> 
  {error, unmatched_parens};
parse_helper([_H | _T], Acc) when is_integer(Acc), Acc < 0 ->
  {error, unmatched_parens};
parse_helper([H | T], Acc) -> 
  if
    H == $( -> parse_helper(T, Acc+1); %effectively push
    H == $) -> parse_helper(T, Acc-1);
    true -> io:fwrite("no paren~n"), parse_helper(T, Acc) %Skip non-paren character
  end.

eval(Exp) -> Exp.

pretty_print(Exp) -> Exp.

c(Exp) -> Exp.

sim(Code) -> Code.

simp(Code) -> Code.
