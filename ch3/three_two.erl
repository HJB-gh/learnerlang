-module(three_two).
-export([create/1, reverse_create/1]).

create(N) when is_integer(N) and (N > 0) ->
  create_acc(N, 1).

create_acc(N, Y) when N > Y ->
  [Y|create_acc(N, Y + 1)];
create_acc(N, Y) when N == Y ->
  [N]. 


reverse_create(N) when is_integer(N) and (N > 0) ->
  [N|reverse_create(N-1)];
reverse_create(0) -> 
  [].
