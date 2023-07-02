-module(sorts).
-import(lists, [partition/2, split/2]).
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

merge([]) -> [];
merge(List) ->
  %stuff goes here
  Split = lists:split(length(List) div 2, List),
  merge_help(element(1,Split), element(2,Split)).

%This is the part of a merge sort that actually does the work.
merge_help(AList, BList) ->
 false. %implement this later
