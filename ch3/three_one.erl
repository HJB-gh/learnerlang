-module(three_one).
-export([sum/1, sum/2]).

sum(X) when is_integer(X) and (X > 0) ->
  sum_acc(X, 0, 0).

sum(X, Y) when is_integer(X) and is_integer(Y) and (X >= Y) and (Y >= 0) ->
  sum_acc(X, Y, 0).

%X and Y are inputs, A is accumulator
sum_acc(X, Y, A) -> 
  if
  X == Y -> A+X;
  X /= Y -> sum_acc(X-1, Y, A+X)
  end.
