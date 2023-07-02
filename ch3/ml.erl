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
%concatenate is designed to operate on a list of lists, as per the book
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
%all this helper does is concatenate two lists using a recursively applied
%cons operator
concat_helper([],[]) -> [];
  %degenerate case which should technically be handled. Uncovered by using
  %the concatenate function in flatten
concat_helper([H | []], Tail) ->
  [H | Tail];
concat_helper([H | T], Tail) ->
  [H | concat_helper(T, Tail)].

%flatten list of lists. This will end up with some redundant traversals.
%one optimization: Check for nested lists, if the base list is already flat we
%can exit early
flatten([]) -> [];
flatten([H | T]) ->
  case is_list(H) of 
    true -> concatenate([flatten(H), flatten(T)]);
    false -> [H | flatten(T)]
  end.
