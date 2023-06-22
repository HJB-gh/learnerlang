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

%concat operator is apparently not very efficient, not sure how to do this
%better
reverse(List) ->
  [H | T] = List,
  reverse(T) ++ [H].

%this makes assumptions about clean input
concatenate([]) -> [];
concatenate([H | []]) -> H;
concatenate([H | T]) ->
  concat_helper(H, concatenate(T)).
%The book (page 84) mentions using a helper function for this, but I've got
%no idea what good that would do. Any helper function I write would still
%need to traverse a list in order to join it's elements to the other list using
%cons.
%Later:
%I think this link explains things nicely:
%https://www.erlang.org/doc/efficiency_guide/listhandling
%need to write a concatenation helper.

concat_helper([H | []], Tail) ->
  [H | Tail];
concat_helper([H | T], Tail) ->
  [H | concat_helper(T, Tail)].

flatten([]) ->
  [];
flatten(List) ->
  CList = concatenate(List),
  [H | T] = CList,
  %is the head another list?
  case (is_list(H)) of
    true -> flatten(H);
    false -> [H] ++ flatten(T)
  end.

