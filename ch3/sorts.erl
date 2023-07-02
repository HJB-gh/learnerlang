-module(sorts).
-import(lists, [partition/2]).
-export([merge/1, quick/1]).

%I'm going to assume that we're allowed to use the lists module library functions
%for this. Otherwise most of the exercise would just be writing helper functions
quick([]) -> [];
quick([H | []]) -> [H];
quick([H | T]) -> 
  %stuff goes here
  %filter based on comparison to the head. 
  %use filter(Pred, List) function or splitwith or partition?
  %then quicksort 'sub-lists'
  Split = lists:partition(fun(A) -> A < H end, T),
  Lesser = element(1, Split),
  Greater = element(2, Split),
  lists:append(quick(Lesser), [H | quick(Greater)]).

merge(List) ->
  %stuff goes here
  false.
