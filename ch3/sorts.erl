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
merge([H | []]) -> [H];
merge(List) ->
  %stuff goes here
  Split = lists:split(length(List) div 2, List),
  merge_help(merge(element(1,Split)),
             merge(element(2,Split))).

%This is the part of a merge sort that actually does the work.
%invoke this recursively with different args depending on the value of Ha < Hb
merge_help([H | T], []) -> [H | T];
merge_help([], [H | T]) -> [H | T];
%this assumes that the two lists are already themselves sorted
merge_help([Ha | Ta], [Hb | Tb]) ->
  case (Ha < Hb) of
    true -> [Ha | merge_help(Ta, [Hb | Tb])];
    false -> [Hb | merge_help([Ha | Ta], Tb)]
  end.
