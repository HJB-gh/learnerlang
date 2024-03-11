%exercise 4.2, a process ring
-module(ring).
-export([start/3, quit/0]).

%Do I need a start helper for process daisy-chaining?
%Should I use a 'ringleader' process?
start(M, N, Message) ->
  end.

quit() ->
  %Is the ringleader registered? 
  % Yes -> Tell it to quit.
  % No -> The loop shouldn't need to be quitted
  end.
