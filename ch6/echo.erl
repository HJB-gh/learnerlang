%Example program 4-1, copied for exercise 6-1 an echo process
-module(echo).
-export([start/0, print/1, stop/0, init/0]).

start() ->
  Pid = whereis(echo),
  case Pid of
    undefined -> register(echo, spawn_link(echo, init, [])), ok;
    _Other -> io:fwrite("eloop already waiting.~n")
  end.


stop() -> exit(done).

print(Term) ->
  Pid = whereis(echo),
  case Pid of
    undefined -> io:fwrite("please start the eloop.~n");
    _Other -> Pid ! {print, Term}, ok
  end. 

init() ->
  process_flag(trap_exit, true),
  eloop().

eloop() ->
  receive
    {print, Msg} ->
      io:fwrite("~p~n",[Msg]),
      eloop();
    {'EXIT', _Pid, R} -> 
      unregister(echo),
      io:fwrite("EXIT signal received: ~p~n",[R]),
      true
  end.

