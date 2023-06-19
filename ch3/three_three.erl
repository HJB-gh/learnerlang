-module(three_three).
-export([ib/1, eib/1]).

%integers between 1 and N.
ib(N) when N > 1 -> 
  io:format("Number:~p~n",[N]),
  ib(N-1);
ib(1) ->
  io:format("Number:~p~n",[1]).

%even integers between 1 and N.
eib(N) when (N rem 2 == 0) and (N > 2) ->
  io:format("Number:~p~n", [N]),
  eib(N-1);
eib(N) when N > 2 ->
  eib(N-1);
eib(2) ->
  io:format("Number:~p~n",[2]).
  
