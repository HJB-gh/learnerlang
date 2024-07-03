%Example program 4-1, copied for exercise 6-1 an echo process
-module(echo).
-export([start/0, print/1, stop/0, eloop/0]).

start() ->
  Pid = whereis(echo),
  case Pid of
    undefined -> register(echo, spawn(echo, eloop, [])), ok;
    _Other -> io:fwrite("eloop already waiting.~n")
  end.


stop() ->
  Pid = whereis(echo),
  case Pid of
    undefined -> io:fwrite("eloop isn't running.~n"); 
    _Other -> Pid ! stop, ok
  end.

print(Term) ->
  Pid = whereis(echo),
  case Pid of
    undefined -> io:fwrite("please start the eloop.~n");
    _Other -> Pid ! {print, Term}, ok
  end. 

eloop() ->
  receive
    {print, Msg} ->
      io:fwrite("~p~n",[Msg]),
      eloop();
    stop -> unregister(echo),
      true
  end.

