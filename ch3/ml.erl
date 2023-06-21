-module(ml).
-export([filter/2, reverse/1, concatenate/1, flatten/1]).
%ml as in manipulating lists, exercise 3-5 from orly book.
%base case?
filter([], X) when is_integer(X) ->
  [];

filter(List, X) when is_integer(X) ->
  [H | T] = List,
  case (H =< X) of
    true -> [H | filter(T, X)];
    false -> filter(T, X)
  end.

reverse([]) ->
  [];

reverse(List) when length(List) == 1 ->
  List;

reverse(List) ->
  [H | T] = List,
  reverse(T) ++ [H].

concatenate(List) ->
  List.

flatten(List) ->
  List.
